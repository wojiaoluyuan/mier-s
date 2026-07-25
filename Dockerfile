# 阶段 1：使用 Go 官方环境编译真正的 Linux amd64 二进制文件
FROM golang:1.22-bookworm AS builder

WORKDIR /src

# 下载 mieru 官方源码包并编译 mita
RUN apt-get update && apt-get install -y git && \
    git clone https://github.com/enfein/mieru.git . && \
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /mita ./cmd/mita

# 阶段 2：构建运行环境
FROM debian:bookworm-slim

WORKDIR /app

# 安装基础证书
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates tzdata && \
    rm -rf /var/lib/apt/lists/*

# 从编译阶段复制编译好的 mita，以及仓库里的 config.json
COPY --from=builder /mita /app/mita
COPY config.json /app/config.json

RUN chmod +x /app/mita

# 应用配置并启动服务，同时挂起进程防止 Docker 退出
CMD ["sh", "-c", "/app/mita apply config /app/config.json && /app/mita start && tail -f /dev/null"]
