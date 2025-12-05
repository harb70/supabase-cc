FROM supabase/postgres-meta:v0.83.2

# Clever Cloud requires HTTP service
# pg-meta listens on port 8080 by default

EXPOSE 8080

CMD ["node", "dist/server/server.js"]
