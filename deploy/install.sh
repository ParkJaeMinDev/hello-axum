#!/usr/bin/env bash
# EC2에서 SSM(root)으로 실행된다. 사용법: install.sh <s3 접두사>  예) s3://bucket/hello-axum/<sha>
set -euo pipefail

SRC="$1"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

aws s3 cp "$SRC/hello-axum" "$WORK/hello-axum"
aws s3 cp "$SRC/hello-axum.service" "$WORK/hello-axum.service"

install -D -m 755 "$WORK/hello-axum" /opt/hello-axum/hello-axum
install -m 644 "$WORK/hello-axum.service" /etc/systemd/system/hello-axum.service

# 3000번을 점유하던 임시 테스트 서버가 있으면 정리한다.
systemctl stop tmp-web 2>/dev/null || true

systemctl daemon-reload
systemctl enable hello-axum
systemctl restart hello-axum

for i in $(seq 1 10); do
  if curl -fsS http://127.0.0.1:3000/health; then
    echo
    echo "deploy ok: $SRC"
    exit 0
  fi
  sleep 1
done

echo "health check failed" >&2
journalctl -u hello-axum -n 30 --no-pager >&2
exit 1
