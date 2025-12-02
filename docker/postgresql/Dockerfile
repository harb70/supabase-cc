FROM supabase/postgres:15.8.1.085

ENV POSTGRES_HOST_AUTH_METHOD=scram-sha-256

EXPOSE 5432

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD pg_isready -U postgres -d postgres || exit 1

CMD ["postgres", "-c", "config_file=/etc/postgresql/postgresql.conf"]
