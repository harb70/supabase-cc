FROM kong:2.8.1

USER root

# Le contexte Docker est la racine du repo
COPY docker/kong/kong.yml /app/kong.yml

RUN chmod 644 /app/kong.yml

ENV KONG_DATABASE=off
ENV KONG_DECLARATIVE_CONFIG=/app/kong.yml
ENV KONG_PROXY_LISTEN=0.0.0.0:8080
ENV KONG_ADMIN_LISTEN=0.0.0.0:8001
ENV KONG_LOG_LEVEL=info

EXPOSE 8080 8001

HEALTHCHECK --interval=30s --timeout=10s --start-period=10s --retries=3 \
    CMD kong health || exit 1

USER kong

CMD ["kong", "docker-start"]
