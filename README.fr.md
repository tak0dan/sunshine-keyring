[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# sunshine-keyring

Version actuelle : 2026.12.15. Le dépôt et les outils utilisent la clé de signature 2026-D `D529E172B85954614BE625CDA74372511A583EBA`, sur `repo-2026d` et `tools-2026d`. La première déclaration du dépôt révoque la clé 2026-C perdue `3C3DAF1291CF343D16E2C11C606C659613D69B87`.

L'unique source de confiance pour les mises à jour de Sunshine OS :

| fichier | installé comme |
|---|---|
| `channels.conf` | `/usr/share/sunshine/channels.conf` : adresses de publication du dépôt et des outils |
| `pins/sunshine.pins` | `/usr/share/repo-keys/sunshine.pins` : empreintes approuvées sans preuve supplémentaire |
| `keyrings/sunshine-2026{.gpg,-trusted}` | `/usr/share/pacman/keyrings/` : clés publiques pour `pacman-key --populate` |
| `hooks/10-repo-keys` | `/usr/lib/sunshine/pre-update.d/` : exécuté par `sunshine-update` avant pacman |

Changer de clés : publiez d'abord une déclaration de clé (`repo-keys statement`, voir le paquet repo-keys), puis publiez le même changement ici. L'ancien canal `repo-2026c` est gelé. Le hook de pré-mise à jour peut récupérer une installation qui possède déjà le `sunshine-update` compatible 2026-D : après le refus d'une synchronisation normale des clés, ce programme de mise à jour vérifie la clé publique téléchargée par rapport à l'empreinte complète compilée, ajoute temporairement cette empreinte exacte comme épingle locale, puis laisse `repo-keys` vérifier l'historique signé des clés et la base de données du dépôt et signer localement les clés acceptées pour pacman. Toute validation échouée restaure les épingles locales précédentes et arrête la mise à jour des paquets. Un programme de mise à jour antérieur à 2026-D a encore besoin d'une source de récupération de confiance ; il ne peut pas authentifier seul, de façon sûre, un programme de mise à jour de remplacement. `tests/run.sh` vérifie que les fichiers concordent.

`release/lib.sh` n'est pas installé : les scripts de publication de `sunshineos-repo` et de SunshineOS le chargent (chemin du checkout dans `SUNSHINE_KEYRING_SRC`), de sorte que les adresses, les épingles et les règles de signature ne sont pas écrites deux fois.

## Licence

Code : GPL-3.0-or-later, voir [LICENSE](LICENSE).
