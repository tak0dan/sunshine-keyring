# sunshine-keyring

The one source of Sunshine OS update trust:

| file | installed as |
|---|---|
| `channels.conf` | `/usr/share/sunshine/channels.conf`: repository and tools release addresses |
| `pins/sunshine.pins` | `/usr/share/repo-keys/sunshine.pins`: fingerprints trusted without further proof |
| `keyrings/sunshine-2026{.gpg,-trusted}` | `/usr/share/pacman/keyrings/`: public keys for `pacman-key --populate` |
| `hooks/10-repo-keys` | `/usr/lib/sunshine/pre-update.d/`: run by `sunshine-update` before pacman |

Changing keys: publish a key statement first (`repo-keys statement`, see the repo-keys package), then ship the same
change here. `tests/run.sh` checks that the files agree.

`release/lib.sh` is not installed: the release scripts of `sunshineos-repo` and SunshineOS source it (checkout path in
`SUNSHINE_KEYRING_SRC`), so addresses, pins and the signing rules are not written a second time.
