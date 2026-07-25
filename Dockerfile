FROM alpine:latest

WORKDIR /app

# 安装动态生成 JSON 所需的轻量工具
RUN apk add --no-cache jq ca-certificates tzdata

# 直接将本地的 mita 二进制文件复制进容器镜像
COPY mita /app/mita
RUN chmod +x /app/mita

# 启动时读取 Koyeb 传入的环境变量生成 config.json 并运行
CMD ["sh", "-c", "PORT=${PORT:-8000} && jq -n --arg user \"$MIERU_USER\" --arg pass \"$MIERU_PASS\" --argjson port \"$PORT\" '{users: [{name: $user, password: $pass}], portBindings: [{port: $port, protocol: \"TCP\"}, {port: $port, protocol: \"UDP\"}]}' > /app/config.json && /app/mita apply config /app/config.json"]
