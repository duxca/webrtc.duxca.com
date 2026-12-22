# syntax=docker/dockerfile:1@sha256:4edf897a3ffa55b89f906fc8cc78afdb3f1834cc9c7083565e611a8a7d5fe99e
# Base images are pinned by digest; Dependabot (docker) proposes updates.
FROM rust:1.96.0-trixie@sha256:58fe97504a0e4cbba5d85599619a589923d3e779472a6fb0840d58d1c4ba99d7 AS builder

WORKDIR /app

ENV CARGO_HOME=/var/cache/cargo

COPY . .

RUN \
  --mount=type=cache,target=/var/cache/cargo \
  cargo fetch --locked

RUN \
  --mount=type=cache,target=/var/cache/cargo \
  cargo build --offline --locked --release

FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

WORKDIR /app

# The GitHub API client verifies TLS against the system CA store (I1); same
# pattern as river.duxca.com and mcp.duxca.com.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/target/release/server /app/server
COPY --from=builder /app/dist /app/dist

USER 65532:65532
EXPOSE 8080
CMD ["/app/server"]
