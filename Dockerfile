# syntax=docker/dockerfile:1@sha256:4edf897a3ffa55b89f906fc8cc78afdb3f1834cc9c7083565e611a8a7d5fe99e
# Base images are pinned by digest; Dependabot (docker) proposes updates.
FROM rust:1.100.0-trixie@sha256:e84068000361bf3d4a5ba2b7647f62893528b1eb9f847d7a23b493f5ce8ea254 AS builder

WORKDIR /app

ENV CARGO_HOME=/var/cache/cargo

COPY . .

RUN \
  --mount=type=cache,target=/var/cache/cargo \
  cargo fetch --locked

RUN \
  --mount=type=cache,target=/var/cache/cargo \
  cargo build --offline --locked --release

FROM debian:trixie-slim@sha256:a72b4433de1cf7d6bae0c4cee74d0547f58601a643b3375f070c51600d63b6b2

WORKDIR /app

# The GitHub API client verifies TLS against the system CA store (I1); same
# pattern as river.duxca.com and mcp.duxca.com.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/target/release/server /app/server
COPY --from=builder /app/dist /app/dist

USER 65532:65532
EXPOSE 8080
CMD ["/app/server"]
