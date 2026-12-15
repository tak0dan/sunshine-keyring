#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin"
cat > "$T/bin/repo-keys" <<'SH'
#!/bin/sh
exit "$REPO_KEYS_STATUS"
SH
cat > "$T/bin/recover" <<'SH'
#!/bin/sh
printf '%s\n' "$*" >> "$RECOVERY_LOG"
exit "${RECOVERY_STATUS:-0}"
SH
chmod +x "$T/bin/"*
export REPO_KEYS="$T/bin/repo-keys"
export SUNSHINE_CHANNELS="$ROOT/channels.conf"
export SUNSHINE_KEYRING_DIR="$ROOT/keyrings"
export SUNSHINE_UPDATE_BIN="$T/bin/recover"
export RECOVERY_LOG="$T/recovery.log"

REPO_KEYS_STATUS=5; RECOVERY_STATUS=0; export REPO_KEYS_STATUS RECOVERY_STATUS
"$ROOT/hooks/10-repo-keys"
grep -Fqx -- '--repair-current-repo-trust' "$RECOVERY_LOG"
echo 'PASS: rejected old-key database invokes the pinned recovery path'

rm -f "$RECOVERY_LOG"
REPO_KEYS_STATUS=3; export REPO_KEYS_STATUS
"$ROOT/hooks/10-repo-keys"
[ ! -e "$RECOVERY_LOG" ]
echo 'PASS: offline key sync does not invoke trust recovery'

rm -f "$RECOVERY_LOG"
REPO_KEYS_STATUS=4; RECOVERY_STATUS=1; export REPO_KEYS_STATUS RECOVERY_STATUS
if "$ROOT/hooks/10-repo-keys" >/dev/null 2>&1; then
  echo 'FAIL: failed recovery allowed the update' >&2; exit 1
else
  rc=$?
fi
[ "$rc" = 4 ]
grep -Fqx -- '--repair-current-repo-trust' "$RECOVERY_LOG"
echo 'PASS: failed recovery preserves the refusal and blocks the update'
