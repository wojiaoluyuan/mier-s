FROM alpine:latest

WORKDIR /app

# 1. 安装基础依赖与 glibc 兼容库
RUN apk add --no-cache ca-certificates tzdata gcompat

# 2. 复制二进制文件和配置文件
COPY mita /app/mita
COPY config.json /app/config.json

RUN chmod +x /app/mita

# 3. 先应用配置，然后直接启动服务（使用 mita start 或前台运行）
CMD ["sh", "-c", "/app/mita apply config /app/config.json && /app/mita start --foreground"]
