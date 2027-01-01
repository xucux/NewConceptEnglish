# syntax=docker/dockerfile:1
# ---- 构建阶段：纯 Go 静态编译（CGO 关闭，无 glibc 依赖）----
FROM golang:1.26-alpine AS build
WORKDIR /src
# 国内网络可追加：-e GOPROXY=https://goproxy.cn,direct
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags "-s -w" -o /out/nce-server ./cmd/nce-server

# ---- 运行阶段：极小镜像 + 非 root 用户 ----
FROM alpine:3.20
RUN apk add --no-cache ca-certificates tzdata \
    && adduser -D -H -u 10001 -s /sbin/nologin nce \
    && mkdir -p /data /dist \
    && chown -R nce:nce /data
COPY --from=build /out/nce-server /usr/local/bin/nce-server
USER nce
VOLUME ["/data"]
EXPOSE 8080
ENV NCE_ADDR=:8080 \
    NCE_DATA_DIR=/data \
    NCE_DIST_DIR=/dist
# 健康检查用 busybox wget（alpine 自带）
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -q -O - http://127.0.0.1:8080/health >/dev/null 2>&1 || exit 1
ENTRYPOINT ["/usr/local/bin/nce-server"]
