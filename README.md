# sunshine-keyring

Current version: 2026.12.02. Repository keys: `E748DE96A5233ECCEA291583D3967EB8630509CB` and `79E9CC8785123550DA3A8DD907A5CF31B9E0AC54` (2026-B, signs the packages built after 2026-12-09); channels `repo-2026` (packages) and
`tools-2026` (tools). Systems that trust the earlier key need a transition package, which is not published yet.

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

## Licence

Code: GPL-3.0-or-later, see [LICENSE](LICENSE).
