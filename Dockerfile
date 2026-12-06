# 1) Génération du site : pages minifiées, assets versionnés, précompression gzip/Brotli, image de partage
FROM python:3.13-slim AS site
WORKDIR /src
COPY requirements-build.txt ./
RUN pip install --no-cache-dir -r requirements-build.txt
COPY site-settings.json ./
COPY scripts ./scripts
COPY site ./site
ARG SITE_URL
RUN SITE_URL="$SITE_URL" python3 scripts/build_site.py

# 2) Compilation du serveur Rust : le contenu de dist/ est embarqué dans le binaire
FROM rust:1-bookworm AS builder
WORKDIR /usr/src/hub
COPY Cargo.toml Cargo.lock* ./
COPY src ./src
COPY --from=site /src/dist ./dist
RUN cargo build --release

# 3) Image d'exécution minimale, sans shell ni outil
FROM gcr.io/distroless/cc-debian12:nonroot
COPY --from=builder /usr/src/hub/target/release/arthur-hub /usr/local/bin/arthur-hub
ENV BIND_ADDR=0.0.0.0:8080
EXPOSE 8080
USER nonroot:nonroot
ENTRYPOINT ["/usr/local/bin/arthur-hub"]
