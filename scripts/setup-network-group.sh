#!/bin/bash
# Setup Network Group for Supabase on Clever Cloud
# This script creates a Network Group and links all Supabase services
#
# Usage: ./setup-network-group.sh [create|delete|status]

set -e

# Configuration
NG_NAME="supabase-ng"
ORG_ID="orga_9483dd23-5dae-4c60-953a-ac797b7c4ef4"

# Application IDs
declare -A APPS=(
    ["kong"]="app_22564caa-bc84-4a7d-a5b9-dbab3b291d45"
    ["gotrue"]="app_c7d7cbb6-2e51-4dad-bf62-7753cad24346"
    ["postgrest"]="app_1b3a6b20-d982-47c4-8cb4-a9366a817d8b"
    ["realtime"]="app_4af313ad-aaf3-4f7c-bd93-7e7d42265c8c"
    ["storage"]="app_87b5d1d3-8061-42ec-88af-cc0ab1c5ca30"
    ["studio"]="app_a3286bf1-e69a-4ef0-8a3a-fca4f513ffb1"
    ["pg-meta"]="app_1698f8e4-2433-4867-9bc1-922e3ec0e020"
    ["supavisor"]="app_58eeefc8-5855-4be7-b288-d3c9d78384b9"
)

# Addon IDs
declare -A ADDONS=(
    ["postgresql"]="addon_1bdca392-b76c-4953-8aec-c0190c81edd6"
)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

check_clever_cli() {
    if ! command -v clever &> /dev/null && ! command -v ~/.local/bin/clever &> /dev/null; then
        log_error "Clever CLI not found. Install with: npm install -g clever-tools"
        exit 1
    fi

    # Use local clever if available
    if command -v ~/.local/bin/clever &> /dev/null; then
        CLEVER=~/.local/bin/clever
    else
        CLEVER=clever
    fi
}

enable_ng_feature() {
    log_info "Enabling Network Groups feature..."
    $CLEVER features enable ng 2>/dev/null || log_warn "Feature already enabled or not available"
}

create_network_group() {
    log_info "Creating Network Group: $NG_NAME"

    # Check if already exists
    if $CLEVER ng get $NG_NAME -o $ORG_ID &>/dev/null; then
        log_warn "Network Group '$NG_NAME' already exists"
        return 0
    fi

    $CLEVER ng create $NG_NAME -o $ORG_ID
    log_info "Network Group created successfully"
}

link_applications() {
    log_info "Linking applications to Network Group..."

    for name in "${!APPS[@]}"; do
        app_id="${APPS[$name]}"
        log_info "  Linking $name ($app_id)..."
        $CLEVER ng link $app_id $NG_NAME -o $ORG_ID 2>/dev/null || log_warn "    Already linked or error"
    done
}

link_addons() {
    log_info "Linking addons to Network Group..."

    for name in "${!ADDONS[@]}"; do
        addon_id="${ADDONS[$name]}"
        log_info "  Linking $name ($addon_id)..."
        $CLEVER ng link $addon_id $NG_NAME -o $ORG_ID 2>/dev/null || log_warn "    Already linked or error"
    done
}

show_status() {
    log_info "Network Group status:"
    $CLEVER ng get $NG_NAME -o $ORG_ID -F json 2>/dev/null || log_error "Network Group not found"
}

show_internal_urls() {
    log_info "Getting Network Group ID..."

    NG_INFO=$($CLEVER ng get $NG_NAME -o $ORG_ID -F json 2>/dev/null)
    if [ -z "$NG_INFO" ]; then
        log_error "Cannot get Network Group info"
        return 1
    fi

    NG_ID=$(echo "$NG_INFO" | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)

    if [ -z "$NG_ID" ]; then
        log_error "Cannot extract Network Group ID"
        return 1
    fi

    log_info "Network Group ID: $NG_ID"
    echo ""
    log_info "Internal URLs for Kong configuration:"
    echo ""
    echo "# Add these to Kong environment variables:"

    # Format app IDs for internal URLs (replace _ with -)
    for name in "${!APPS[@]}"; do
        if [ "$name" != "kong" ]; then
            app_id="${APPS[$name]}"
            app_id_formatted=$(echo "$app_id" | tr '_' '-')

            case $name in
                "gotrue")
                    echo "GOTRUE_URL=http://${app_id_formatted}.m.${NG_ID}.cc-ng.cloud:9999"
                    ;;
                "postgrest")
                    echo "POSTGREST_URL=http://${app_id_formatted}.m.${NG_ID}.cc-ng.cloud:3000"
                    ;;
                "realtime")
                    echo "REALTIME_URL=http://${app_id_formatted}.m.${NG_ID}.cc-ng.cloud:4000"
                    ;;
                "storage")
                    echo "STORAGE_URL=http://${app_id_formatted}.m.${NG_ID}.cc-ng.cloud:5000"
                    ;;
                "studio")
                    echo "STUDIO_URL=http://${app_id_formatted}.m.${NG_ID}.cc-ng.cloud:3000"
                    ;;
                "pg-meta")
                    echo "PG_META_URL=http://${app_id_formatted}.m.${NG_ID}.cc-ng.cloud:8080"
                    ;;
            esac
        fi
    done
}

delete_network_group() {
    log_warn "Deleting Network Group: $NG_NAME"
    read -p "Are you sure? (y/N) " confirm
    if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then

        # Unlink all resources first
        log_info "Unlinking applications..."
        for app_id in "${APPS[@]}"; do
            $CLEVER ng unlink $app_id $NG_NAME -o $ORG_ID 2>/dev/null || true
        done

        log_info "Unlinking addons..."
        for addon_id in "${ADDONS[@]}"; do
            $CLEVER ng unlink $addon_id $NG_NAME -o $ORG_ID 2>/dev/null || true
        done

        log_info "Deleting Network Group..."
        $CLEVER ng delete $NG_NAME -o $ORG_ID
        log_info "Network Group deleted"
    else
        log_info "Cancelled"
    fi
}

usage() {
    echo "Usage: $0 [command]"
    echo ""
    echo "Commands:"
    echo "  create    Create Network Group and link all services"
    echo "  delete    Delete Network Group (with confirmation)"
    echo "  status    Show Network Group status"
    echo "  urls      Show internal URLs for Kong configuration"
    echo "  help      Show this help"
    echo ""
}

# Main
check_clever_cli

case "${1:-help}" in
    create)
        enable_ng_feature
        create_network_group
        link_applications
        link_addons
        echo ""
        show_status
        echo ""
        show_internal_urls
        ;;
    delete)
        delete_network_group
        ;;
    status)
        show_status
        ;;
    urls)
        show_internal_urls
        ;;
    help|*)
        usage
        ;;
esac
