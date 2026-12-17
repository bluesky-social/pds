# Build goat with the toolchain required by its pinned release.
FROM golang:1.27.3-alpine3.23 AS goat-build

ENV CGO_ENABLED=0
ENV GODEBUG="netdns=go"
ENV GOTOOLCHAIN=local
WORKDIR /tmp
RUN apk add --no-cache git
RUN git clone https://github.com/bluesky-social/goat.git && cd goat && git checkout v0.2.11 && go build -o /tmp/goat-build .

# NOTE there is an additional build stage below that should match
FROM node:24.22.1-alpine3.23 AS build

RUN corepack enable

# Move files into the image and install
WORKDIR /app
COPY ./service ./
RUN corepack prepare --activate
RUN pnpm install --production --frozen-lockfile > /dev/null

# Uses assets from build stage to reduce build size
FROM node:24.22.1-alpine3.23

RUN apk add --update dumb-init

# Pick up CA bundle updates without waiting for an upstream node image rebuild
RUN apk upgrade --no-cache ca-certificates-bundle

# Avoid zombie processes, handle signal forwarding
ENTRYPOINT ["dumb-init", "--"]

WORKDIR /app
COPY --from=build /app /app
COPY --from=goat-build /tmp/goat-build /usr/local/bin/goat

EXPOSE 3000
ENV PDS_PORT=3000
ENV NODE_ENV=production
ENV PDS_SPACES_MIGRATION_JITTER_WINDOW_MS=0
# potential perf issues w/ io_uring on this version of node
ENV UV_USE_IO_URING=0

CMD ["node", "--enable-source-maps", "index.ts"]

# Marks the container unhealthy when /xrpc/_health stops responding. Uses
# node's built-in fetch, so no extra packages are needed in the image.
# NODE_OPTIONS is dropped so options meant for the PDS process (e.g. loading
# @atproto/pds/telemetry) are not applied to every healthcheck run.
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
  CMD ["env", "-u", "NODE_OPTIONS", "node", "healthcheck.js"]

LABEL org.opencontainers.image.source=https://github.com/bluesky-social/pds
LABEL org.opencontainers.image.description="AT Protocol PDS"
LABEL org.opencontainers.image.licenses=MIT

# Indicates that the bundled @atproto/pds exposes "./telemetry", so operators who
# want metrics can load the OTel SDK with
# NODE_OPTIONS=--import=@atproto/pds/telemetry in pds.env (see monitoring/).
LABEL social.bsky.pds.telemetry="otel"
