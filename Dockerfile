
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

EXPOSE 8080

# 启动脚本：将环境变量动态写入 config.json，然后启动 mita
CMD ["sh", "-c", "jq -n --arg user \"$MIERU_USER\" --arg pass \"$MIERU_PASS\" '{users: [{name: $user, password: $pass}], portBindings: [{port: 8080, transport: \"TCP\"}]}' > /app/config.json && /app/mita apply config /app/config.json"]
