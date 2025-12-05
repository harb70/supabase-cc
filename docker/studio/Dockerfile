FROM supabase/studio:20241202-71e5240

# Clever Cloud requires port 8080 by default, but Studio uses 3000
# We configure CC_DOCKER_EXPOSED_HTTP_PORT=3000 in environment

# Studio runs on port 3000 by default
EXPOSE 3000

# Default command
CMD ["node", "server.js"]
