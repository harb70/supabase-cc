FROM kong:2.8.1

USER root

# Install envsubst (gettext-base)
RUN apk add --no-cache gettext

# Créer le répertoire declarative avec les bonnes permissions
RUN mkdir -p /usr/local/kong/declarative && chown -R kong:kong /usr/local/kong/declarative

# Copier les fichiers (contexte = racine du repo car CC_DOCKERFILE=docker/kong/Dockerfile)
COPY docker/kong/kong.yml /home/kong/kong.yml.template
COPY docker/kong/docker-entrypoint.sh /home/kong/docker-entrypoint.sh

# Permissions pour l'utilisateur kong
RUN chown kong:kong /home/kong/kong.yml.template /home/kong/docker-entrypoint.sh && \
    chmod 644 /home/kong/kong.yml.template && \
    chmod +x /home/kong/docker-entrypoint.sh

ENV KONG_DATABASE=off
ENV KONG_DECLARATIVE_CONFIG=/usr/local/kong/declarative/kong.yml
ENV KONG_PROXY_LISTEN=0.0.0.0:8080
ENV KONG_ADMIN_LISTEN=0.0.0.0:8001
ENV KONG_LOG_LEVEL=debug

EXPOSE 8080 8001

USER kong

ENTRYPOINT ["/home/kong/docker-entrypoint.sh"]
