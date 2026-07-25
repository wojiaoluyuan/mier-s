FROM debian:bookworm-slim

WORKDIR /app

RUN apt update && apt install -y curl ca-certificates tar

RUN curl -LSO https://github.com/enfein/mieru/releases/download/v3.34.1/mita_3.34.1_linux_amd64.tar.gz \
    && tar -xzf mita_3.34.1_linux_amd64.tar.gz \
    && mv mita /usr/local/bin/mita \
    && chmod +x /usr/local/bin/mita

RUN mkdir -p /var/run/mita

COPY app/server_config.json /app/server_config.json

CMD ["sh", "-c", "mita apply config /app/server_config.json && mita start && tail -f /dev/null"]
