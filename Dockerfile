FROM debian:bookworm-slim

WORKDIR /app

# 安装必要的系统证书与基础工具
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates tzdata && \
    rm -rf /var/lib/apt/lists/*

# 复制你提交到仓库里的 mita 和 config.json
COPY mita /app/mita
COPY config.json /app/config.json

RUN chmod +x /app/mita

# 先应用配置，然后启动后台服务并挂起，防止容器退出
CMD ["sh", "-c", "/app/mita apply config /app/config.json && /app/mita start && tail -f /dev/null"]
