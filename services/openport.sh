#!/usr/bin/env bash
# Supervised persistent public TCP relay for Nimbus VNC.
set -uo pipefail
. "$(dirname "$0")/../lib/common.sh"
load_env
LOCAL_PORT="${NIMBUS_OPENPORT_LOCAL_PORT:-5900}"
export HOME="$H/data/openport-home"
export PATH="$H/bin:$PATH"
mkdir -p "$HOME"
mkdir -p "$HOME/.openport/bin"
if ! cmp -s "$H/bin/openport-core" "$HOME/.openport/bin/openport-core"; then install -m 0755 "$H/bin/openport-core" "$HOME/.openport/bin/openport-core"; fi
[ -x "$H/bin/openport" ] || die "OpenPort is not installed; run ./setup.sh"
backoff=5
while true; do
  log "connecting OpenPort TCP relay to 127.0.0.1:$LOCAL_PORT"
  "$H/bin/openport" "$LOCAL_PORT" --tcp
  rc=$?
  warn "OpenPort exited ($rc); retrying in ${backoff}s"
  sleep "$backoff"
  if [ "$backoff" -lt 60 ]; then backoff=$((backoff * 2)); [ "$backoff" -le 60 ] || backoff=60; fi
done
