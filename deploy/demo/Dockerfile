# 自包含 Demo 镜像：Node 应用 + 内置 MariaDB + 演示数据（首次启动自动灌 5000 行）
# 适用于 Render / 任意容器平台的免费实例（约 400-500MB 内存）
FROM node:22-alpine

RUN apk add --no-cache python3 py3-pandas py3-openpyxl mariadb mariadb-client \
    && python3 -c "import pandas, openpyxl" \
    && mkdir -p /run/mysqld /app
ENV PYTHON_BIN=/usr/bin/python3

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev \
    && ./node_modules/.bin/codex --version \
    && npm cache clean --force

COPY . .
RUN mkdir -p /app/data /app/mysql-data && chmod +x /app/deploy/demo/entrypoint.sh

ENV PORT=8088
EXPOSE 8088

CMD ["sh", "/app/deploy/demo/entrypoint.sh"]
