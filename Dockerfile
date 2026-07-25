FROM ubuntu:22.04

# 安装 curl 和安装 .deb 所需的依赖
RUN apt-get update && apt-get install -y \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# 指定版本号
ENV MIERU_VERSION=3.34.1

# 下载 .deb 包并用 dpkg 安装
RUN curl -fSsLO "https://mirror.ghproxy.com/https://github.com/enfein/mieru/releases/download/v${MIERU_VERSION}/mita_${MIERU_VERSION}_amd64.deb" && \
    dpkg -i "mita_${MIERU_VERSION}_amd64.deb" && \
    rm "mita_${MIERU_VERSION}_amd64.deb"

# 复制你的配置文件
COPY server_config.json /app/server_config.json

# 暴露 10000 端口
EXPOSE 10000

# 启动服务
CMD ["mita", "run", "--config", "/app/server_config.json"]
