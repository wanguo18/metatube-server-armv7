FROM --platform=$BUILDPLATFORM golang:1.25-alpine AS builder
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

WORKDIR /src
RUN apk add --no-cache git
RUN git clone --depth 1 https://github.com/metatube-community/metatube-sdk-go.git .
RUN head -n 10 go.mod && find . -maxdepth 3 -name "main.go"

ENV CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH}
RUN GOARM=${TARGETVARIANT#v} go build -v -trimpath -ldflags="-s -w" -o /out/metatube-server ./cmd/metatube-server
