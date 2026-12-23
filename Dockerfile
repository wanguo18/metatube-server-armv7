FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS builder
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

WORKDIR /src
COPY . .
RUN go version && head -n 10 go.mod

ENV CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} GOTOOLCHAIN=auto
RUN GOARM=${TARGETVARIANT#v} go build -trimpath -ldflags="-s -w" -o /out/metatube-server .

FROM alpine:latest
RUN apk add --no-cache ca-certificates tzdata
COPY --from=builder /out/metatube-server /usr/local/bin/metatube-server

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/metatube-server"]
