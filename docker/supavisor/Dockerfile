FROM supabase/supavisor:2.7.4

ENV PORT=8080

EXPOSE 8080 5432 6543

HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8080/api/health || exit 1

CMD ["/app/bin/supavisor", "start"]
