
FROM golang:1.26-alpine AS builder

WORKDIR /app
# 克隆 mieru 官方源码并编译
RUN apk add --no-cache git && \
    git clone https://github.com/enfein/mieru.git . && \
    go build -o mita ./cmd/mita

FROM alpine:latest

RUN apk add --no-cache ca-certificates tzdata jq
WORKDIR /app

COPY --from=builder /app/mita /app/mita

# 启动脚本：
# 1. 自动使用环境变量 $PORT（若无则默认 8080）
# 2. 在 portBindings 中同时生成 TCP 和 UDP 监听配置
CMD ["sh", "-c", "PORT=${PORT:-8080} && jq -n --arg user \"$MIERU_USER\" --arg pass \"$MIERU_PASS\" --argjson port \"$PORT\" '{users: [{name: $user, password: $pass}], portBindings: [{port: $port, protocol: \"TCP\"}, {port: $port, protocol: \"UDP\"}]}' > /app/config.json && /app/mita apply config /app/config.json"]
