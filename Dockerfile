FROM alpine:latest

WORKDIR /app

# 1. 安装下载、JSON 处理和解压 deb 包所需的工具
RUN apk add --no-cache curl jq ca-certificates tzdata dpkg

# 2. 自动匹配最新 Release 并解压出 mita 执行文件
RUN ARCH=$(uname -m) && \
    if [ "$ARCH" = "x86_64" ]; then ARCH="amd64"; elif [ "$ARCH" = "aarch64" ]; then ARCH="arm64"; fi && \
    DOWNLOAD_URL=$(curl -s https://api.github.com/repos/enfein/mieru/releases/latest | jq -r ".assets[] | select(.name | endswith(\"_${ARCH}.deb\")) | .browser_download_url") && \
    echo "Downloading DEB from $DOWNLOAD_URL" && \
    curl -sSL "$DOWNLOAD_URL" -o /tmp/mita.deb && \
    dpkg-deb -x /tmp/mita.deb /tmp/extracted && \
    mv /tmp/extracted/usr/bin/mita /app/mita && \
    chmod +x /app/mita && \
    rm -rf /tmp/*

# 3. 动态生成配置并启动 (默认绑定 PORT，缺省 8000)
CMD ["sh", "-c", "PORT=${PORT:-8000} && jq -n --arg user \"$MIERU_USER\" --arg pass \"$MIERU_PASS\" --argjson port \"$PORT\" '{users: [{name: $user, password: $pass}], portBindings: [{port: $port, protocol: \"TCP\"}, {port: $port, protocol: \"UDP\"}]}' > /app/config.json && /app/mita apply config /app/config.json"]
