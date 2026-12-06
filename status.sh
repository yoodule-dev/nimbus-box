#!/usr/bin/env bash
cd "$(dirname "${BASH_SOURCE[0]}")"
. lib/common.sh
load_env
rc=0
for s in postgres:$PG_PORT redis:$REDIS_PORT qdrant:$QDRANT_PORT gateway:$GATEWAY_PORT dashboard:$DASHBOARD_PORT proxy:$PROXY_PORT desktop:${DESKTOP_PORT:-6080}; do
  n=${s%%:*}; p=${s##*:}; pid="-"; [ -f "$H/run/$n.pid" ] && pid=$(cat "$H/run/$n.pid")
  if port_open "$p"; then printf '  %-10s up    :%-5s pid %s\n' "$n" "$p" "$pid"; else printf '  %-10s DOWN  :%-5s\n' "$n" "$p"; rc=1; fi
done
[ -f "$H/release/VERSION" ] && echo "  version    $(cat "$H/release/VERSION")"

# OpenPort is outbound-only: report its supervisor and latest TCP forwarding.
if [ "${NIMBUS_OPENPORT_ENABLED:-0}" = "1" ]; then
  pid="-"; [ -f "$H/run/openport.pid" ] && pid=$(cat "$H/run/openport.pid")
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
    forward=$(grep -E 'Forwarding[[:space:]]' "$H/logs/openport.log" 2>/dev/null | tail -1 | sed -E 's/[[:space:]]+/ /g' | sed 's/^ *//' || true)
    if [ -n "$forward" ]; then printf '  %-10s up    %s (supervisor pid %s)\n' openport "$forward" "$pid"
    else printf '  %-10s starting/reconnecting (supervisor pid %s)\n' openport "$pid"; fi
  else printf '  %-10s DOWN  (enabled)\n' openport; rc=1; fi
else printf '  %-10s disabled\n' openport
fi
exit $rc
