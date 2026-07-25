FROM alpine:latest

WORKDIR /app

# 1. 安装 glibc 兼容库，防止 Alpine 报 ELF 找不到错误
RUN apk add --no-cache ca-certificates tzdata gcompat

# 2. 复制二进制文件和配置文件
COPY mita /app/mita
COPY config.json /app/config.json

RUN chmod +x /app/mita

# 3. 直接读取 config.json 启动
CMD ["/app/mita", "apply", "config", "/app/config.json"]
