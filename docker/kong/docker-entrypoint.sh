#!/bin/sh
set -e

echo "=== Kong Entrypoint Starting ==="
echo "GOTRUE_URL: ${GOTRUE_URL:-NOT SET}"
echo "POSTGREST_URL: ${POSTGREST_URL:-NOT SET}"
echo "REALTIME_URL: ${REALTIME_URL:-NOT SET}"
echo "STORAGE_URL: ${STORAGE_URL:-NOT SET}"
echo "FUNCTIONS_URL: ${FUNCTIONS_URL:-NOT SET}"

# Substitute environment variables in kong.yml template
echo "Generating kong.yml from template..."
envsubst < /home/kong/kong.yml.template > /usr/local/kong/declarative/kong.yml

echo "Generated config:"
cat /usr/local/kong/declarative/kong.yml

# Validate configuration
echo "Validating Kong configuration..."
kong config parse /usr/local/kong/declarative/kong.yml || {
    echo "ERROR: Kong configuration validation failed!"
    exit 1
}

echo "Starting Kong in foreground mode..."
export KONG_NGINX_DAEMON=off
exec kong start --vv
