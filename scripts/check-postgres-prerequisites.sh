#!/bin/bash
# Check PostgreSQL addon prerequisites for Supabase deployment
# Run this script BEFORE tofu apply to ensure all requirements are met
#
# Usage: ./check-postgres-prerequisites.sh [--fix]
#        --fix: Attempt to fix issues that can be auto-fixed (requires superuser)

set -e

# Configuration - Update these values for your environment
DB_HOST="${DB_HOST:-bnbjiakg2xtjufhjdkw3-postgresql.services.clever-cloud.com}"
DB_PORT="${DB_PORT:-7303}"
DB_NAME="${DB_NAME:-bnbjiakg2xtjufhjdkw3}"
DB_USER="${DB_USER:-u9bjut5fwuivtmrvddtn}"
DB_PASS="${DB_PASS:-}"

# Required extensions for Supabase
REQUIRED_EXTENSIONS=(
    "uuid-ossp"      # UUID generation
    "pgcrypto"       # Cryptography
    "pgjwt"          # JWT authentication (CRITICAL)
    "pgsodium"       # Vault encryption (CRITICAL)
    "pg_graphql"     # GraphQL API (CRITICAL)
    "wal2json"       # Realtime replication (CRITICAL)
    "pg_net"         # HTTP webhooks
)

OPTIONAL_EXTENSIONS=(
    "vector"              # pgvector for AI embeddings
    "pg_stat_statements"  # Query monitoring
    "postgis"             # Geospatial
    "pg_cron"             # Scheduled jobs
)

# Required roles for Supabase
REQUIRED_ROLES=(
    "anon"
    "authenticated"
    "service_role"
    "authenticator"
    "supabase_admin"
)

# Required schemas
REQUIRED_SCHEMAS=(
    "auth"
    "storage"
    "_realtime"
    "extensions"
)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Counters
ERRORS=0
WARNINGS=0
FIXES=0

FIX_MODE=false
if [ "$1" = "--fix" ]; then
    FIX_MODE=true
fi

log_ok() { echo -e "  ${GREEN}✓${NC} $1"; }
log_error() { echo -e "  ${RED}✗${NC} $1"; ERRORS=$((ERRORS + 1)); }
log_warn() { echo -e "  ${YELLOW}⚠${NC} $1"; WARNINGS=$((WARNINGS + 1)); }
log_info() { echo -e "  ${BLUE}ℹ${NC} $1"; }
log_fix() { echo -e "  ${GREEN}⚡${NC} $1 (fixed)"; FIXES=$((FIXES + 1)); }

section() {
    echo ""
    echo -e "${BLUE}━━━ $1 ━━━${NC}"
}

# Build connection string
get_connstring() {
    if [ -n "$DB_PASS" ]; then
        echo "postgresql://${DB_USER}:${DB_PASS}@${DB_HOST}:${DB_PORT}/${DB_NAME}"
    else
        echo "postgresql://${DB_USER}@${DB_HOST}:${DB_PORT}/${DB_NAME}"
    fi
}

run_sql() {
    local query="$1"
    PGPASSWORD="$DB_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -t -A -c "$query" 2>/dev/null
}

run_sql_quiet() {
    local query="$1"
    PGPASSWORD="$DB_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -t -A -c "$query" 2>&1
}

# Check database connectivity
check_connection() {
    section "Database Connection"

    echo "  Host: $DB_HOST"
    echo "  Port: $DB_PORT"
    echo "  Database: $DB_NAME"
    echo "  User: $DB_USER"
    echo ""

    if run_sql "SELECT 1" > /dev/null 2>&1; then
        log_ok "Connection successful"

        # Get PostgreSQL version
        PG_VERSION=$(run_sql "SHOW server_version")
        log_info "PostgreSQL version: $PG_VERSION"
    else
        log_error "Connection failed"
        echo ""
        echo "Please set environment variables:"
        echo "  export DB_PASS='your-password'"
        echo ""
        exit 1
    fi
}

# Check user privileges
check_user_privileges() {
    section "User Privileges"

    # Check superuser
    IS_SUPER=$(run_sql "SELECT rolsuper FROM pg_roles WHERE rolname = '$DB_USER'")
    if [ "$IS_SUPER" = "t" ]; then
        log_ok "User is SUPERUSER"
    else
        log_error "User is NOT SUPERUSER (required for extensions and roles)"
    fi

    # Check CREATEROLE (SUPERUSER implies CREATEROLE)
    CAN_CREATEROLE=$(run_sql "SELECT rolcreaterole FROM pg_roles WHERE rolname = '$DB_USER'")
    if [ "$CAN_CREATEROLE" = "t" ]; then
        log_ok "User has CREATEROLE"
    elif [ "$IS_SUPER" = "t" ]; then
        log_ok "User has CREATEROLE (via SUPERUSER)"
    else
        log_error "User does NOT have CREATEROLE (required to create Supabase roles)"
    fi

    # Check REPLICATION
    CAN_REPL=$(run_sql "SELECT rolreplication FROM pg_roles WHERE rolname = '$DB_USER'")
    if [ "$CAN_REPL" = "t" ]; then
        log_ok "User has REPLICATION"
    else
        log_warn "User does NOT have REPLICATION (required for Realtime)"
    fi
}

# Check WAL configuration
check_wal_config() {
    section "WAL Configuration"

    WAL_LEVEL=$(run_sql "SHOW wal_level")
    if [ "$WAL_LEVEL" = "logical" ]; then
        log_ok "wal_level = logical"
    else
        log_error "wal_level = $WAL_LEVEL (must be 'logical' for Realtime)"
        log_info "Request Clever Cloud support to: ALTER SYSTEM SET wal_level = 'logical'"
    fi

    # Check max_replication_slots
    MAX_SLOTS=$(run_sql "SHOW max_replication_slots")
    if [ "$MAX_SLOTS" -ge 1 ]; then
        log_ok "max_replication_slots = $MAX_SLOTS"
    else
        log_warn "max_replication_slots = $MAX_SLOTS (need at least 1)"
    fi
}

# Check shared_preload_libraries
check_preload_libraries() {
    section "Shared Preload Libraries"

    PRELOAD=$(run_sql "SHOW shared_preload_libraries")
    log_info "Current: $PRELOAD"

    # Check for critical libraries
    REQUIRED_LIBS=("pgsodium" "pg_net")

    for lib in "${REQUIRED_LIBS[@]}"; do
        if echo "$PRELOAD" | grep -q "$lib"; then
            log_ok "$lib loaded"
        else
            log_error "$lib NOT in shared_preload_libraries"
            log_info "Request support: ALTER SYSTEM SET shared_preload_libraries = '..., $lib'"
        fi
    done

    # Check pgsodium event trigger
    PGSODIUM_TRIGGER=$(run_sql "SHOW pgsodium.enable_event_trigger" 2>/dev/null || echo "not set")
    if [ "$PGSODIUM_TRIGGER" = "on" ]; then
        log_ok "pgsodium.enable_event_trigger = on"
    else
        log_warn "pgsodium.enable_event_trigger = $PGSODIUM_TRIGGER (should be 'on')"
    fi
}

# Check required extensions
check_extensions() {
    section "Required Extensions"

    for ext in "${REQUIRED_EXTENSIONS[@]}"; do
        INSTALLED=$(run_sql "SELECT 1 FROM pg_extension WHERE extname = '$ext'" 2>/dev/null)
        if [ "$INSTALLED" = "1" ]; then
            log_ok "$ext"
        else
            # Check if extension is available
            AVAILABLE=$(run_sql "SELECT 1 FROM pg_available_extensions WHERE name = '$ext'" 2>/dev/null)
            if [ "$AVAILABLE" = "1" ]; then
                if $FIX_MODE; then
                    result=$(run_sql_quiet "CREATE EXTENSION IF NOT EXISTS \"$ext\" CASCADE")
                    if [ $? -eq 0 ]; then
                        log_fix "$ext created"
                    else
                        log_error "$ext available but failed to install: $result"
                    fi
                else
                    log_error "$ext NOT installed (available, use --fix to install)"
                fi
            else
                log_error "$ext NOT available (request Clever Cloud support)"
            fi
        fi
    done

    section "Optional Extensions"

    for ext in "${OPTIONAL_EXTENSIONS[@]}"; do
        INSTALLED=$(run_sql "SELECT 1 FROM pg_extension WHERE extname = '$ext'" 2>/dev/null)
        if [ "$INSTALLED" = "1" ]; then
            log_ok "$ext"
        else
            log_warn "$ext not installed (optional)"
        fi
    done
}

# Check required schemas
check_schemas() {
    section "Required Schemas"

    for schema in "${REQUIRED_SCHEMAS[@]}"; do
        EXISTS=$(run_sql "SELECT 1 FROM information_schema.schemata WHERE schema_name = '$schema'" 2>/dev/null)
        if [ "$EXISTS" = "1" ]; then
            log_ok "Schema: $schema"
        else
            if $FIX_MODE; then
                run_sql "CREATE SCHEMA IF NOT EXISTS $schema" 2>/dev/null
                log_fix "Schema: $schema created"
            else
                log_warn "Schema: $schema missing (will be created by init scripts)"
            fi
        fi
    done
}

# Check required roles
check_roles() {
    section "Required Roles"

    for role in "${REQUIRED_ROLES[@]}"; do
        EXISTS=$(run_sql "SELECT 1 FROM pg_roles WHERE rolname = '$role'" 2>/dev/null)
        if [ "$EXISTS" = "1" ]; then
            log_ok "Role: $role"
        else
            log_warn "Role: $role missing (will be created by init scripts)"
        fi
    done

    # Check authenticator grants
    AUTH_GRANTS=$(run_sql "SELECT string_agg(b.rolname, ', ') FROM pg_auth_members m JOIN pg_roles a ON m.member = a.oid JOIN pg_roles b ON m.roleid = b.oid WHERE a.rolname = 'authenticator'" 2>/dev/null)
    if [ -n "$AUTH_GRANTS" ]; then
        log_info "authenticator has grants to: $AUTH_GRANTS"
    fi
}

# Check replication slot
check_replication() {
    section "Replication Configuration"

    # Check for existing replication slot
    SLOT_EXISTS=$(run_sql "SELECT 1 FROM pg_replication_slots WHERE slot_name = 'supabase_realtime_rls'" 2>/dev/null)
    if [ "$SLOT_EXISTS" = "1" ]; then
        log_ok "Replication slot: supabase_realtime_rls exists"

        # Check slot status
        SLOT_ACTIVE=$(run_sql "SELECT active FROM pg_replication_slots WHERE slot_name = 'supabase_realtime_rls'" 2>/dev/null)
        if [ "$SLOT_ACTIVE" = "t" ]; then
            log_info "Slot is active"
        else
            log_info "Slot is inactive"
        fi
    else
        log_warn "Replication slot: supabase_realtime_rls not found (will be created)"
    fi

    # Check publication
    PUB_EXISTS=$(run_sql "SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime'" 2>/dev/null)
    if [ "$PUB_EXISTS" = "1" ]; then
        log_ok "Publication: supabase_realtime exists"
    else
        log_warn "Publication: supabase_realtime not found (will be created)"
    fi
}

# Check auth helper functions
check_auth_functions() {
    section "Auth Helper Functions"

    FUNCTIONS=("auth.uid" "auth.role" "auth.email" "auth.jwt")

    for func in "${FUNCTIONS[@]}"; do
        schema="${func%%.*}"
        name="${func##*.}"
        EXISTS=$(run_sql "SELECT 1 FROM pg_proc p JOIN pg_namespace n ON p.pronamespace = n.oid WHERE n.nspname = '$schema' AND p.proname = '$name'" 2>/dev/null)
        if [ "$EXISTS" = "1" ]; then
            log_ok "$func()"
        else
            log_warn "$func() missing (will be created by init scripts)"
        fi
    done
}

# Generate summary report
generate_summary() {
    section "Summary"

    echo ""
    if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
        echo -e "  ${GREEN}All prerequisites met! Ready for deployment.${NC}"
    elif [ $ERRORS -eq 0 ]; then
        echo -e "  ${YELLOW}$WARNINGS warning(s) - deployment may proceed with limitations${NC}"
    else
        echo -e "  ${RED}$ERRORS error(s), $WARNINGS warning(s) - FIX REQUIRED before deployment${NC}"
    fi

    if [ $FIXES -gt 0 ]; then
        echo -e "  ${GREEN}$FIXES issue(s) auto-fixed${NC}"
    fi

    echo ""

    if [ $ERRORS -gt 0 ]; then
        echo -e "${RED}━━━ ACTION REQUIRED ━━━${NC}"
        echo ""
        echo "Contact Clever Cloud support with:"
        echo ""
        echo "  Subject: PostgreSQL configuration for Supabase"
        echo "  Addon ID: addon_1bdca392-b76c-4953-8aec-c0190c81edd6"
        echo ""
        echo "  Requests:"
        echo "  1. Grant SUPERUSER and CREATEROLE to user"
        echo "  2. Install extensions: pgjwt, pgsodium, pg_graphql, wal2json, pg_net"
        echo "  3. Set wal_level = 'logical'"
        echo "  4. Add to shared_preload_libraries: pgsodium, pg_net, wal2json"
        echo "  5. Set pgsodium.enable_event_trigger = 'on'"
        echo "  6. Restart addon after configuration"
        echo ""
        exit 1
    fi

    exit 0
}

# Main
echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Supabase PostgreSQL Prerequisites Check                 ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════╝${NC}"

if $FIX_MODE; then
    echo -e "${YELLOW}Running in FIX mode - will attempt to auto-fix issues${NC}"
fi

check_connection
check_user_privileges
check_wal_config
check_preload_libraries
check_extensions
check_schemas
check_roles
check_replication
check_auth_functions
generate_summary
