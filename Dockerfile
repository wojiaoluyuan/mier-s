FROM alpine:latest

WORKDIR /app

# 安装 jq (生成配置) 以及 gcompat (解决 glibc/musl 运行库兼容问题)
RUN apk add --no-cache jq ca-certificates tzdata gcompat

# 将上传到 GitHub 仓库根目录的 mita 复制进容器
COPY mita /app/mita
RUN chmod +x /app/mita

# 动态生成配置并启动
CMD ["sh", "-c", "PORT=${PORT:-8000} && jq -n --arg user \"$MIERU_USER\" --arg pass \"$MIERU_PASS\" --argjson port \"$PORT\" '{users: [{name: $user, password: $pass}], portBindings: [{port: $port, protocol: \"TCP\"}, {port: $port, protocol: \"UDP\"}]}' > /app/config.json && /app/mita apply config /app/config.json"]
