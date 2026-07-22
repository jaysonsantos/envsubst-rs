# syntax=docker/dockerfile:1

ARG RUST_VERSION=1.88.0

FROM --platform=$BUILDPLATFORM rust:${RUST_VERSION}-slim-bookworm AS builder

ARG TARGETARCH
ARG ZIG_VERSION=0.14.1
ARG CARGO_ZIGBUILD_VERSION=0.22.3

WORKDIR /build

RUN set -eux; \
    case "$(dpkg --print-architecture)" in \
      amd64) zig_arch="x86_64" ;; \
      arm64) zig_arch="aarch64" ;; \
      *) echo "Unsupported builder architecture" >&2; exit 1 ;; \
    esac; \
    apt-get update; \
    apt-get install --no-install-recommends -y ca-certificates curl xz-utils; \
    rm -rf /var/lib/apt/lists/*; \
    curl -fsSL "https://ziglang.org/download/${ZIG_VERSION}/zig-${zig_arch}-linux-${ZIG_VERSION}.tar.xz" -o /tmp/zig.tar.xz; \
    mkdir -p /usr/local/zig; \
    tar -xJf /tmp/zig.tar.xz -C /usr/local/zig --strip-components=1; \
    ln -s /usr/local/zig/zig /usr/local/bin/zig; \
    rm /tmp/zig.tar.xz; \
    cargo install cargo-zigbuild --version "${CARGO_ZIGBUILD_VERSION}" --locked

COPY Cargo.toml Cargo.lock ./
COPY src ./src
COPY benches ./benches

RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) rust_target="x86_64-unknown-linux-musl" ;; \
      arm64) rust_target="aarch64-unknown-linux-musl" ;; \
      *) echo "Unsupported TARGETARCH=${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    rustup target add "${rust_target}"; \
    cargo zigbuild --locked --release --target "${rust_target}"; \
    install -D "target/${rust_target}/release/envsubst" /out/envsubst

FROM gcr.io/distroless/static-debian12:nonroot

COPY --from=builder --chown=nonroot:nonroot /out/envsubst /usr/local/bin/envsubst

LABEL org.opencontainers.image.title="envsubst-rs" \
      org.opencontainers.image.description="Small Rust implementation of envsubst" \
      org.opencontainers.image.source="https://github.com/jaysonsantos/envsubst-rs" \
      org.opencontainers.image.licenses="MIT"

RUN ["/usr/local/bin/envsubst", "--help"]

ENTRYPOINT ["/usr/local/bin/envsubst"]
