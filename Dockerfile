# syntax=docker/dockerfile:1

# ---- build: Blood compiles one static program --------------------------------
FROM debian:trixie-slim AS build

ARG BLOOD_VERSION=0.0.21
ARG TARGETARCH

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates clang curl lld musl-dev \
 && rm -rf /var/lib/apt/lists/*

RUN set -eu; \
    case "$TARGETARCH" in amd64) arch=x86_64 ;; arm64) arch=arm64 ;; *) echo "unsupported: $TARGETARCH" >&2; exit 1 ;; esac; \
    release="https://github.com/anomalyco/blood/releases/download/v$BLOOD_VERSION"; \
    file="blood-$BLOOD_VERSION-linux-$arch.tar.gz"; \
    cd /tmp; \
    curl -fsSLO "$release/$file"; \
    curl -fsSL "$release/SHA256SUMS.txt" | grep " \*\?$file\$" | sha256sum -c -; \
    mkdir /opt/blood; \
    tar -xzf "$file" -C /opt/blood; \
    rm "$file"; \
    ln -s "$(find /opt/blood -type f -name blood | head -n 1)" /usr/local/bin/blood

WORKDIR /app
COPY package.blood ./
COPY src ./src
RUN blood build tarot.main --target "$(uname -m)-linux-musl" -o /out/tarot

# ---- runtime: the program and the pictures, nothing else ----------------------
FROM scratch

COPY --from=build /out/tarot /app/tarot
COPY assets/images /app/assets/images

# stdio by default, so `docker run -i --rm tarot-mcp-blood` speaks MCP on stdin/stdout.
# Compose sets MCP_TRANSPORT=http to run it as a service instead.
ENV MCP_TRANSPORT=stdio \
    MCP_HTTP_HOST=0.0.0.0 \
    MCP_HTTP_PORT=8787 \
    MCP_HTTP_PATH=/mcp

EXPOSE 8787

USER 65534:65534

ENTRYPOINT ["/app/tarot"]
