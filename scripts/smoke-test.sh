#!/bin/bash
set -e

SUPABASE_URL="${1:-$SUPABASE_URL}"
ANON_KEY="${2:-$SUPABASE_ANON_KEY}"

if [ -z "$SUPABASE_URL" ] || [ -z "$ANON_KEY" ]; then
    echo "Usage: $0 <supabase_url> <anon_key>"
    echo "   or: SUPABASE_URL=... SUPABASE_ANON_KEY=... $0"
    exit 1
fi

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASSED=0
FAILED=0

test_endpoint() {
    local name=$1
    local endpoint=$2
    local expected_code=${3:-200}

    printf "Testing %-20s ... " "$name"

    response=$(curl -s -o /dev/null -w "%{http_code}" \
        -H "apikey: $ANON_KEY" \
        -H "Authorization: Bearer $ANON_KEY" \
        "$SUPABASE_URL$endpoint" 2>/dev/null || echo "000")

    if [ "$response" = "$expected_code" ]; then
        echo -e "${GREEN}PASS${NC} (HTTP $response)"
        ((PASSED++))
    else
        echo -e "${RED}FAIL${NC} (HTTP $response, expected $expected_code)"
        ((FAILED++))
    fi
}

echo "============================================"
echo "  Supabase Smoke Test"
echo "  URL: $SUPABASE_URL"
echo "============================================"
echo ""

echo "--- Kong Gateway ---"
test_endpoint "Kong Status" "/status"

echo ""
echo "--- Auth Service ---"
test_endpoint "Auth Health" "/auth/v1/health"
test_endpoint "Auth Settings" "/auth/v1/settings"

echo ""
echo "--- REST API ---"
test_endpoint "PostgREST Root" "/rest/v1/"

echo ""
echo "--- Realtime ---"
test_endpoint "Realtime Health" "/realtime/v1/api/health"

echo ""
echo "--- Storage ---"
test_endpoint "Storage Status" "/storage/v1/status"

echo ""
echo "============================================"
echo "  Results: ${GREEN}$PASSED passed${NC}, ${RED}$FAILED failed${NC}"
echo "============================================"

if [ $FAILED -gt 0 ]; then
    exit 1
fi
