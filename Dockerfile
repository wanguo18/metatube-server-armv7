FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS builder
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT
ARG ENTRY_PKG=.

WORKDIR /src
COPY . .
ENV CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} GOTOOLCHAIN=auto
RUN GOARM=${TARGETVARIANT#v} go build -trimpath -ldflags="-s -w" -o /out/metatube-server "${ENTRY_PKG}"

FROM alpine:3.21
RUN apk add --no-cache ca-certificates tzdata
COPY --from=builder /out/metatube-server /usr/local/bin/metatube-server
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/metatube-server"]
