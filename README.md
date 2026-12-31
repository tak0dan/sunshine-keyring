[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# sunshine-keyring

Current version: 2026.12.31. Repository and tools use the 2026-D signing key `D529E172B85954614BE625CDA74372511A583EBA`, on `repo-2026d` and `tools-2026d`. The first repository statement revokes the lost 2026-C key `3C3DAF1291CF343D16E2C11C606C659613D69B87`. Four spare signing keys 2026-E1 to E4 are pinned too (`AD58505A08F7C325CC2C9496A0C2463DF066CBAF`, `419BB4D4FB37D12368561FD644F5F1932BA97882`, `651622D3032B01332C4A3C50C15FA0F3098D9045`, `2D02D512B11CE348129D42793B5237161B56F2BD`); packages stay signed by 2026-D. Key statement serial 2 adds them for systems that already have this package's predecessor.

The one source of Sunshine OS update trust:

| file | installed as |
|---|---|
| `channels.conf` | `/usr/share/sunshine/channels.conf`: repository and tools release addresses |
| `pins/sunshine.pins` | `/usr/share/repo-keys/sunshine.pins`: fingerprints trusted without further proof |
| `keyrings/sunshine-2026{.gpg,-trusted}` | `/usr/share/pacman/keyrings/`: public keys for `pacman-key --populate` |
| `hooks/10-repo-keys` | `/usr/lib/sunshine/pre-update.d/`: run by `sunshine-update` before pacman |

Changing keys: publish a key statement first (`repo-keys statement`, see the repo-keys package), then ship the same
change here. The old `repo-2026c` channel is frozen. The pre-update hook can recover an installation that already has
the 2026-D-aware `sunshine-update`: after a normal key sync is refused, that updater checks the downloaded public key
against the compiled full fingerprint, temporarily adds that exact fingerprint as a local pin, then lets `repo-keys`
verify the signed key history and repository database and locally sign accepted keys for pacman. Any failed validation
restores the previous local pins and stops the package update. A pre-2026-D updater still needs a trusted recovery
source; it cannot securely authenticate a replacement updater on its own. `tests/run.sh` checks that the files agree.

`release/lib.sh` is not installed: the release scripts of `sunshineos-repo` and SunshineOS source it (checkout path in
`SUNSHINE_KEYRING_SRC`), so addresses, pins and the signing rules are not written a second time.

## Licence

Code: GPL-3.0-or-later, see [LICENSE](LICENSE).
