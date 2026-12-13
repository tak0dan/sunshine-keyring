# sunshine-keyring

Current version: 2026.12.12. Repository and tools use the 2026-D signing key `D529E172B85954614BE625CDA74372511A583EBA`, on `repo-2026d` and `tools-2026d`. The first repository statement revokes the lost 2026-C key `3C3DAF1291CF343D16E2C11C606C659613D69B87`.

The one source of Sunshine OS update trust:

| file | installed as |
|---|---|
| `channels.conf` | `/usr/share/sunshine/channels.conf`: repository and tools release addresses |
| `pins/sunshine.pins` | `/usr/share/repo-keys/sunshine.pins`: fingerprints trusted without further proof |
| `keyrings/sunshine-2026{.gpg,-trusted}` | `/usr/share/pacman/keyrings/`: public keys for `pacman-key --populate` |
| `hooks/10-repo-keys` | `/usr/lib/sunshine/pre-update.d/`: run by `sunshine-update` before pacman |

Changing keys: publish a key statement first (`repo-keys statement`, see the repo-keys package), then ship the same
change here. The old `repo-2026c` channel is frozen: installations still on it cannot follow the new trust root because
the 2026-C signing passphrase is unavailable. `tests/run.sh` checks that the files agree.

`release/lib.sh` is not installed: the release scripts of `sunshineos-repo` and SunshineOS source it (checkout path in
`SUNSHINE_KEYRING_SRC`), so addresses, pins and the signing rules are not written a second time.

## Licence

Code: GPL-3.0-or-later, see [LICENSE](LICENSE).
