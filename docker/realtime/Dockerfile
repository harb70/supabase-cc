FROM supabase/realtime:v2.65.3

ENV PORT=8080
ENV RLIMIT_NOFILE=1048576

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8080/api/health || exit 1

CMD ["/app/bin/realtime", "start"]
