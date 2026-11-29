# OpenCode agent image — pinned Bun, non-root user, MCP config baked in.
# Multi-stage: install the CLI in a builder stage (pruning other-platform
# binaries) so the final image only carries what this platform needs.

FROM oven/bun:1.4.5-slim AS cli
ENV BUN_INSTALL=/usr/local
RUN bun add -g --trust @opencode/cli && \
    ARCH="$(uname -m | sed -e 's/x86_64/x64/' -e 's/aarch64/arm64/')" && \
    cd /usr/local/install/global/node_modules/@opencode && \
    for d in cli-*; do case "$d" in cli-"$ARCH") ;; *) rm -rf "$d" ;; esac; done

FROM oven/bun:1.4.5-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends git ca-certificates && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/* /tmp/* && \
    bun --version

COPY --from=cli /usr/local/install/global /usr/local/install/global
RUN ln -s /usr/local/install/global/node_modules/@opencode/cli/bin/opencode.exe /usr/local/bin/opencode && \
    opencode --version

# Default MCP config: reaches the Laravel app container over the Compose network.
# The token is NOT baked in — ${MCP_TOKEN} is resolved from the container env at runtime.
COPY /configurations/agent/opencode.jsonc /home/bun/.config/opencode/opencode.jsonc
RUN chown -R bun:bun /home/bun

USER bun
WORKDIR /home/bun

CMD ["sleep", "infinity"]
