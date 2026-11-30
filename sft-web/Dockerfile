# Landing site for www.simflightstracker.com, served by nginx (unprivileged image: runs as a non-root user on 8080).
# Build context is the monorepo root, like the other images:
#   docker build -f sft-web/Dockerfile -t $IMAGE_NAME/sft-web:v26.12.N .

FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY sft-web/nginx.conf /etc/nginx/conf.d/default.conf
COPY sft-web/site/ /usr/share/nginx/html/
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
