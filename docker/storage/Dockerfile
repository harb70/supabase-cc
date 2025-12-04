FROM supabase/storage-api:v1.32.0

ENV PORT=8080
ENV SERVER_PORT=8080

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8080/status || exit 1

CMD ["node", "dist/start/server.js"]
