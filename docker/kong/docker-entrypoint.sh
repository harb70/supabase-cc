#!/bin/sh
set -e

# Substitute environment variables in kong.yml template
envsubst < /app/kong.yml.template > /app/kong.yml

# Execute Kong
exec kong docker-start
