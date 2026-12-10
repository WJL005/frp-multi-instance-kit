#!/bin/sh
# Verify one FRP instance end-to-end: dashboard API + proxy port.
set -eu

INSTANCE=${1:-A}
case "$INSTANCE" in
  A) BIND=920; PROXY=921; DASH=955 ;;
  B) BIND=930; PROXY=931; DASH=956 ;;
  *) echo "usage: $0 A|B" >&2; exit 2 ;;
esac

HOST=${FRP_HOST:-vpn-a.example.com}

echo "== checking bind port $BIND =="
if nc -z -w 3 "$HOST" "$BIND"; then
  echo "OK: bind port open"
else
  echo "FAIL: bind port closed" >&2
  exit 1
fi

echo "== checking dashboard $DASH (local only) =="
if curl -fsS --max-time 5 -u "${DASH_USER:-<SET_ME>}:${DASH_PASS:-<SET_ME>}" \
   "http://127.0.0.1:$DASH/api/proxy/tcp" >/dev/null; then
  echo "OK: dashboard API reachable"
else
  echo "WARN: dashboard not reachable locally (check SSH tunnel)" >&2
fi

echo "== checking proxy port $PROXY =="
if nc -z -w 3 "$HOST" "$PROXY"; then
  echo "OK: proxy port open"
else
  echo "FAIL: proxy port closed - frpc likely did not register" >&2
  exit 1
fi

echo "RESULT: $INSTANCE data plane OK"
