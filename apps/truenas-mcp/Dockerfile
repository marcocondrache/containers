# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM docker.io/library/golang:1.27-alpine3.24 AS builder
ARG VERSION
ARG TARGETOS
ARG TARGETARCH

ENV CGO_ENABLED=0 \
    GOOS=${TARGETOS} \
    GOARCH=${TARGETARCH}

RUN apk add --no-cache git

WORKDIR /src
RUN git clone --depth 1 --branch "${VERSION}" https://github.com/truenas/truenas-mcp.git . \
    && go build -trimpath -ldflags "-s -w -X main.Version=${VERSION#v}" -o /out/truenas-mcp ./cmd/truenas-mcp

FROM docker.io/library/alpine:3.24

RUN apk add --no-cache ca-certificates tzdata

COPY --from=builder /out/truenas-mcp /usr/local/bin/truenas-mcp

USER 65534:65533

ENTRYPOINT ["/usr/local/bin/truenas-mcp"]
