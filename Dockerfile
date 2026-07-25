FROM alpine:latest

WORKDIR /app

# 1. 安装必要的工具：curl (下载), jq (生成JSON), ca-certificates (证书)
RUN apk add --no-cache curl jq ca-certificates tzdata

# 2. 从 Github Releases 动态下载最新版 mita 二进制文件 (linux/amd64)
RUN ARCH=$(uname -m) && \
    if [ "$ARCH" = "x86_64" ]; then ARCH="amd64"; fi && \
    DOWNLOAD_URL=$(curl -s https://api.github.com/repos/enfein/mieru/releases/latest | jq -r ".assets[] | select(.name | contains(\"mita\")) | select(.name | contains(\"linux-$ARCH\")) | .browser_download_url" | head -n 1) && \
    echo "Downloading from $DOWNLOAD_URL" && \
    curl -sSL "$DOWNLOAD_URL" -o /app/mita && \
    chmod +x /app/mita

# 3. 动态配置并启动：
#    - 如果环境变量未传 PORT，默认降级使用 8000
#    - 自动生成同时支持 TCP 与 UDP 的 config.json 并启动 mita
CMD ["sh", "-c", "PORT=${PORT:-8000} && jq -n --arg user \"$MIERU_USER\" --arg pass \"$MIERU_PASS\" --argjson port \"$PORT\" '{users: [{name: $user, password: $pass}], portBindings: [{port: $port, protocol: \"TCP\"}, {port: $port, protocol: \"UDP\"}]}' > /app/config.json && /app/mita apply config /app/config.json"]
