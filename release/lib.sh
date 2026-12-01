# shellcheck shell=bash
# Release-side helpers shared by the release scripts of sunshineos-repo and SunshineOS. Source it; it reads the channel
# addresses, pins and public keys from this checkout, so they are written in one place only. Never reads a private key
# directory other than the one the caller names. Passphrase: gpg-agent asks (pinentry), or SUNSHINE_PASSPHRASE_FILE=PATH.
KEYRING_SRC=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
channel() { sed -n "s/^$1=//p" "$KEYRING_SRC/channels.conf" | tail -n 1; }
pinned_keys() { sed -n 's/^\([0-9A-F]\{40\}\)$/\1/p' "$KEYRING_SRC/pins/sunshine.pins"; }
public_keyring() { echo "$KEYRING_SRC/keyrings/$(channel SUNSHINE_KEYRING).gpg"; }

# release_of URL: sets REL_REPO (owner/name) and REL_TAG. Refuses the two releases of the retired key.
release_of() {
  [[ $1 =~ ^https://github\.com/([^/]+/[^/]+)/releases/download/([^/]+)$ ]] || die "not a GitHub release address: $1"
  REL_REPO=${BASH_REMATCH[1]}; REL_TAG=${BASH_REMATCH[2]}
  case $REL_TAG in repo|tools) die "the release '$REL_TAG' belongs to systems with the earlier key and is not replaced by this script" ;; esac
}

# use_key DIR [FINGERPRINT]: DIR is the GnuPG home with the private key. Sets KEYHOME and KEY. The fingerprint is the
# argument, else DIR/key-fingerprint, else the only secret key in DIR.
use_key() {
  [ -d "${1:-}" ] || die "key directory not found: ${1:-<none>}"
  KEYHOME=$(cd "$1" && pwd); KEY=${2:-}
  [ -n "$KEY" ] || { [ -f "$KEYHOME/key-fingerprint" ] && KEY=$(tr -d '[:space:]' < "$KEYHOME/key-fingerprint"); }
  if [ -z "$KEY" ]; then
    KEY=$(gpg --homedir "$KEYHOME" --batch --with-colons --list-secret-keys 2>/dev/null |
      awk -F: '$1=="sec"{p=1;next} p&&$1=="fpr"{print $10;p=0}')
    [ "$(printf '%s\n' "$KEY" | grep -c .)" = 1 ] || die "$KEYHOME does not hold exactly one secret key: write the one to use into $KEYHOME/key-fingerprint"
  fi
  KEY=${KEY^^}
  [[ $KEY =~ ^[0-9A-F]{40}$ ]] || die "not a full fingerprint: $KEY"
  gpg --homedir "$KEYHOME" --batch --list-secret-keys "$KEY" >/dev/null 2>&1 || die "$KEYHOME has no secret key $KEY"
}

# the signing key of a new release must be one that installed systems pin
require_pinned() { pinned_keys | grep -qx "$KEY" || die "$KEY is not in $KEYRING_SRC/pins/sunshine.pins: installed systems would refuse the release"; }

sign_file() {   # sign_file FILE -> FILE.sig (binary, detached)
  local -a pass=()
  [ -n "${SUNSHINE_PASSPHRASE_FILE:-}" ] && pass=(--pinentry-mode loopback --passphrase-file "$SUNSHINE_PASSPHRASE_FILE")
  rm -f "$1.sig"
  gpg --homedir "$KEYHOME" --batch --yes "${pass[@]}" --digest-algo SHA512 --no-armor --local-user "$KEY" \
    --output "$1.sig" --detach-sign "$1" || die "could not sign $1"
}

# check_sig PUBLIC_KEYRING FINGERPRINT FILE SIG: good signature by exactly that primary key, judged with only that keyring
check_sig() {
  local home status rc=1
  home=$(mktemp -d) || return 1
  if gpg --homedir "$home" --batch --quiet --no-autostart --import "$1" >/dev/null 2>&1; then
    status=$(gpg --homedir "$home" --batch --no-autostart --trust-model always --status-fd 1 --verify "$4" "$3" 2>/dev/null)
    if [ $? = 0 ] && ! grep -qE '^\[GNUPG:\] (BADSIG|ERRSIG|EXPSIG|EXPKEYSIG|REVKEYSIG) ' <<<"$status" &&
       awk -v k="$2" '$2=="VALIDSIG" && $NF==k {ok=1} END {exit !ok}' <<<"$status"; then rc=0; fi
  fi
  rm -rf "$home"; return $rc
}
