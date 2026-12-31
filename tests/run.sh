#!/bin/sh
# The pins, the pacman keyring files and the channel addresses must agree with each other. Needs gpg; changes nothing.
cd "$(dirname "$0")/.." || exit 1
fail=0; bad() { echo "FAIL: $*"; fail=1; }
home=$(mktemp -d); trap 'gpgconf --homedir "$home" --kill all 2>/dev/null; rm -rf "$home"' EXIT
ring=$(sed -n 's/^SUNSHINE_KEYRING=//p' channels.conf)
pins=$(sed -n 's/^\([0-9A-F]\{40\}\)$/\1/p' pins/sunshine.pins | sort)
trusted=$(sed -n 's/^\([0-9A-F]\{40\}\):4:$/\1/p' "keyrings/$ring-trusted" | sort)
have=$(gpg --homedir "$home" --batch --with-colons --show-keys "keyrings/$ring.gpg" |
  awk -F: '$1=="pub"{p=1;next} p&&$1=="fpr"{print $10;p=0}' | sort)
[ -n "$pins" ] || bad "no pinned fingerprint"
[ "$pins" = "$trusted" ] || bad "pins/sunshine.pins and keyrings/$ring-trusted differ"
[ "$pins" = "$have" ] || bad "keyrings/$ring.gpg must hold exactly the pinned keys"
gpg --homedir "$home" --batch --list-packets "keyrings/$ring.gpg" | grep -q 'secret .*packet' && bad "secret key material in the keyring"
for v in SUNSHINE_REPO_URL SUNSHINE_TOOLS_URL; do
  grep -Eq "^$v=https://github\.com/[A-Za-z0-9._-]+/[A-Za-z0-9._-]+/releases/download/[A-Za-z0-9._-]+$" channels.conf || bad "$v is missing or malformed"
done
grep -q "pacman-key --populate $ring\$" sunshine-keyring.install || bad "the install script populates another keyring than channels.conf names"
grep -qx 'SUNSHINE_REPO_URL=https://github.com/tak0dan/sunshineos-repo/releases/download/repo-2026d' channels.conf || bad "the repository channel is not repo-2026d"
grep -qx 'SUNSHINE_TOOLS_URL=https://github.com/tak0dan/sunshine-tools/releases/download/tools-2026d' channels.conf || bad "the tools channel is not tools-2026d"
grep -qx 'D529E172B85954614BE625CDA74372511A583EBA' pins/sunshine.pins || bad "2026-D fingerprint is not pinned"
grep -q '3C3DAF1291CF343D16E2C11C606C659613D69B87' pins/sunshine.pins && bad "revoked 2026-C key remains pinned"
[ "$(head -n 1 <<EOF
$(sed -n 's/^\([0-9A-F]\{40\}\)$/\1/p' pins/sunshine.pins)
EOF
)" = D529E172B85954614BE625CDA74372511A583EBA ] || bad "2026-D must stay the first pin (release checks use it)"
for k in AD58505A08F7C325CC2C9496A0C2463DF066CBAF 419BB4D4FB37D12368561FD644F5F1932BA97882 651622D3032B01332C4A3C50C15FA0F3098D9045 2D02D512B11CE348129D42793B5237161B56F2BD; do grep -qx "$k" pins/sunshine.pins || bad "2026-E key $k is not pinned"; done
sh -n hooks/10-repo-keys || bad "hook syntax"
[ -x tests/test_recovery_hook.sh ] || bad "recovery hook integration test is missing or not executable"
tests/test_recovery_hook.sh || bad "recovery hook integration failed"
[ $fail = 0 ] && echo "sunshine-keyring: consistent"
exit $fail
