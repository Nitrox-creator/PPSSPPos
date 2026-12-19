# PPSSPPos

PPSSPPos transforme un Raspberry Pi 3 en console dédiée à PPSSPP. L'image
minimaliste démarre directement sur l'interface de l'émulateur, sans bureau à
parcourir. Linux reste nécessaire en arrière-plan pour démarrer le Pi et gérer
l'affichage et les manettes.

## Utiliser l'image avec Raspberry Pi Imager

Le workflow GitHub Actions construit une image SD 64 bits pour Raspberry Pi 3
à chaque tag de release (`v*`) ou lancement manuel. Téléchargez l'artefact
`.img.xz` depuis une exécution du workflow, ou l'image jointe à une release.
Dans Raspberry Pi Imager, choisissez **Choose OS → Use custom**, sélectionnez
ce fichier, puis choisissez la carte SD et lancez l'écriture. Une carte d'au
moins 8 Go est recommandée.

Au premier démarrage, le système agrandit la partition et lance PPSSPP en plein
écran. Branchez une manette ou un clavier. Aucun jeu n'est fourni : ajoutez vos
fichiers de jeu obtenus légalement dans `/home/ppsspp/PSP/GAME` sur la partition
Linux de la carte.

## Construire une image localement

Utilisez une machine de construction Debian 64 bits ARM avec `sudo`, un accès
réseau et au moins 25 Go d'espace disque libre. Le workflow officiel utilise un
runner ARM64 hébergé par GitHub.

```sh
git clone --depth 1 --branch arm64 https://github.com/RPi-Distro/pi-gen.git
cp image-config pi-gen/config
cp -a stage-ppsspp pi-gen/
cd pi-gen
sudo ./build.sh
```

L'image compressée est créée dans `pi-gen/deploy/`. La construction récupère
PPSSPP `v2.0.1` et ses sous-modules depuis
[hrydgard/PPSSPP](https://github.com/hrydgard/ppsspp).

## Détails

- Prévu pour un Raspberry Pi 3 64 bits avec écran HDMI.
- SSH est désactivé et le mot de passe du compte borne est verrouillé.
- PPSSPP et Raspberry Pi OS restent soumis à leurs licences amont respectives.
