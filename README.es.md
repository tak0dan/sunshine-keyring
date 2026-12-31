[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# sunshine-keyring

Versión actual: 2026.12.31. El repositorio y las herramientas usan la clave de firma 2026-D `D529E172B85954614BE625CDA74372511A583EBA`, en `repo-2026d` y `tools-2026d`. La primera declaración del repositorio revoca la clave 2026-C perdida `3C3DAF1291CF343D16E2C11C606C659613D69B87`. También están fijadas cuatro claves de reserva 2026-E1 a E4 (`AD58505A08F7C325CC2C9496A0C2463DF066CBAF`, `419BB4D4FB37D12368561FD644F5F1932BA97882`, `651622D3032B01332C4A3C50C15FA0F3098D9045`, `2D02D512B11CE348129D42793B5237161B56F2BD`); los paquetes siguen firmados con 2026-D. La declaración de claves n.º 2 las añade en los sistemas que ya tienen el paquete anterior.

La única fuente de confianza para las actualizaciones de Sunshine OS:

| archivo | se instala como |
|---|---|
| `channels.conf` | `/usr/share/sunshine/channels.conf`: direcciones de publicación del repositorio y las herramientas |
| `pins/sunshine.pins` | `/usr/share/repo-keys/sunshine.pins`: huellas en las que se confía sin más pruebas |
| `keyrings/sunshine-2026{.gpg,-trusted}` | `/usr/share/pacman/keyrings/`: claves públicas para `pacman-key --populate` |
| `hooks/10-repo-keys` | `/usr/lib/sunshine/pre-update.d/`: lo ejecuta `sunshine-update` antes de pacman |

Cambiar claves: publica primero una declaración de clave (`repo-keys statement`, véase el paquete repo-keys) y luego publica aquí el mismo cambio. El antiguo canal `repo-2026c` está congelado. El hook previo a la actualización puede recuperar una instalación que ya tenga el `sunshine-update` compatible con 2026-D: tras rechazarse una sincronización normal de claves, ese actualizador comprueba la clave pública descargada con la huella completa compilada, añade temporalmente esa huella exacta como pin local y luego deja que `repo-keys` verifique el historial firmado de claves y la base de datos del repositorio y firme localmente las claves aceptadas para pacman. Cualquier validación fallida restaura los pines locales anteriores y detiene la actualización de paquetes. Un actualizador anterior a 2026-D aún necesita una fuente de recuperación de confianza; no puede autenticar por sí solo y de forma segura un actualizador de reemplazo. `tests/run.sh` comprueba que los archivos concuerdan.

`release/lib.sh` no se instala: lo cargan los scripts de publicación de `sunshineos-repo` y de SunshineOS (ruta del checkout en `SUNSHINE_KEYRING_SRC`), de modo que las direcciones, los pines y las reglas de firma no se escriben dos veces.

## Licencia

Código: GPL-3.0-or-later, véase [LICENSE](LICENSE).
