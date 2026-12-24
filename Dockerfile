# Build the server first: see "Docker" in README.md.
FROM scratch

COPY --chmod=755 out/tarot /app/tarot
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
