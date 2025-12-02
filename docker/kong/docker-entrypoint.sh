#!/bin/sh
set -e

# Substitute environment variables in kong.yml template
# Write to /tmp because /app is not writable by kong user
envsubst < /app/kong.yml.template > /tmp/kong.yml

# Execute Kong with the generated config
export KONG_DECLARATIVE_CONFIG=/tmp/kong.yml
exec kong docker-start
