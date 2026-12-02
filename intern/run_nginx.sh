#!/bin/sh
# Mục 4.1.2 – chạy trang tĩnh bằng image nginx có sẵn. Viết lệnh bên dưới.
# Script phải chạy được nhiều lần liên tiếp mà không lỗi.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if docker container inspect nginx-tinh >/dev/null 2>&1; then
    docker rm -f nginx-tinh
fi

docker run -d \
    --name nginx-tinh \
    --restart always \
    -p 8083:80 \
    -v "$SCRIPT_DIR/site:/usr/share/nginx/html:ro" \
    nginx:1.26-alpine
