FROM alpine:latest

WORKDIR /app

# 1. 安装必要的解压和工具组件
RUN apk add --no-cache curl jq ca-certificates tzdata dpkg

# 2. 锁定版本（或手动指定最新版号），直接组合固定直链下载，不查 API
ENV MIERU_VERSION="v3.1.0"

RUN ARCH=$(uname -m) && \
    if [ "$ARCH" = "x86_64" ]; then ARCH="amd64"; elif [ "$ARCH" = "aarch64" ]; then ARCH="arm64"; fi && \
    # 剥离版本号前缀 v
    VER=$(echo $MIERU_VERSION | sed 's/^v//') && \
    DOWNLOAD_URL="https://github.com/enfein/mieru/releases/download/${MIERU_VERSION}/mita_${VER}_${ARCH}.deb" && \
    echo "Downloading directly from: $DOWNLOAD_URL" && \
    curl -sSL "$DOWNLOAD_URL" -o /tmp/mita.deb && \
    dpkg-deb -x /tmp/mita.deb /tmp/extracted && \
    mv /tmp/extracted/usr/bin/mita /app/mita && \
    chmod +x /app/mita && \
    rm -rf /tmp/*

# 3. 启动并配置端口与凭据
CMD ["sh", "-c", "PORT=${PORT:-8000} && jq -n --arg user \"$MIERU_USER\" --arg pass \"$MIERU_PASS\" --argjson port \"$PORT\" '{users: [{name: $user, password: $pass}], portBindings: [{port: $port, protocol: \"TCP\"}, {port: $port, protocol: \"UDP\"}]}' > /app/config.json && /app/mita apply config /app/config.json"]
