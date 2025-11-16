FROM golang:1.25-alpine@sha256:aee43c3ccbf24fdffb7295693b6e33b21e01baec1b2a55acc351fde345e9ec34 AS go-builder

# renovate: datasource=github-releases depName=AztecProtocol/aztec-packages versioning=loose
ARG VERSION=v2.1.4

# Set up dependencies
ENV PACKAGES="curl make git libc-dev bash gcc linux-headers eudev-dev python3"

RUN apk update && apk add --no-cache $PACKAGES

WORKDIR /go

# Download barretenberg binary
ADD https://github.com/AztecProtocol/aztec-packages/releases/download/${VERSION}/barretenberg-arm64-linux.tar.gz ./

# Extract barretenberg
RUN tar -xzf "barretenberg-arm64-linux.tar.gz" && \
    chmod +x bb && \
    rm -f "barretenberg-arm64-linux.tar.gz"

# Final image
FROM alpine:latest@sha256:4b7ce07002c69e8f3d704a9c5d6fd3053be500b7f1c69fc0d80990c2ad8dd412

# Install ca-certificates and nodejs (needed for entrypoint script)
RUN apk update && apk add --no-cache ca-certificates jq nodejs npm

WORKDIR /AZTEC

# Copy over binaries from the build-env
COPY --from=go-builder /go/bb /usr/bin/barretenberg

ENV DATADIR=/root/.aztec
ENV GOBIN=/go/bin

CMD ["aztec"]
