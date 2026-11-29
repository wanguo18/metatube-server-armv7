FROM --platform=$BUILDPLATFORM golang:1.25-alpine AS builder
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

WORKDIR /src
RUN apk add --no-cache git
RUN git clone --depth 1 https://github.com/metatube-community/metatube-sdk-go.git .

# 将 TARGETVARIANT (如 v7) 转换为 GOARM 需要的数字 (如 7)
ENV CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH}
RUN GOARM=${TARGETVARIANT#v} go build -trimpath -ldflags="-s -w" -o /out/metatube-server ./cmd/metatube-server

FROM alpine:latest
RUN apk add --no-cache ca-certificates tzdata
COPY --from=builder /out/metatube-server /usr/local/bin/metatube-server

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/metatube-server"]
