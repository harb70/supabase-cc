FROM supabase/gotrue:v2.183.0

ENV GOTRUE_API_HOST=0.0.0.0
ENV GOTRUE_API_PORT=8080

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8080/health || exit 1

CMD ["gotrue"]
