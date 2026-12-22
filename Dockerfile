# Multi-Stage Production Build for Safe Spaces AI Innovation Hub Grafana
FROM rust:1.96-alpine AS builder

WORKDIR /usr/src/grafana
RUN apk add --no-cache musl-dev

# Copy project files
COPY Cargo.toml ./
COPY Cargo.lock ./
COPY src/ ./src/
COPY web/ ./web/
COPY logo.png ./

# Compile release binary with full optimizations
RUN cargo build --release

# Minimal scratch/alpine runtime container
FROM alpine:3.20

WORKDIR /app
RUN apk add --no-cache curl ca-certificates tzdata \
    && addgroup -S grafana \
    && adduser -S -G grafana grafana

# Copy binary and assets
COPY --from=builder /usr/src/grafana/target/release/grafana /app/grafana
COPY --chown=grafana:grafana web/ /app/web/
COPY --chown=grafana:grafana logo.png /app/logo.png
RUN mkdir -p /app/data && chown -R grafana:grafana /app

ENV GRAFANA_PORT=7878
ENV GRAFANA_SFU_PORT=8765
ENV GRAFANA_DISABLE_BROWSER=1
ENV GRAFANA_NO_CONSOLE=1
EXPOSE 7878 8765/udp 50000-50100/udp

USER grafana

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD curl --fail --silent http://127.0.0.1:7878/api/health || exit 1

ENTRYPOINT ["/app/grafana"]
