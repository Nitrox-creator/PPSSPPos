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

## Écran tactile SPI 3,5 pouces

L'écran GoodTFT/LCDWiki MPI3501 est configuré avec l'overlay `tft35a` et son
initialisation ILI9486 dédiée, selon le profil `LCD35-show` de
[goodtft/LCD-show](https://github.com/goodtft/LCD-show). Le tactile XPT2046
utilise le pilote noyau `ads7846` intégré à cet overlay et le calibrage Xorg du
profil. Le brochage est celui fourni : SPI0 MOSI/MISO/SCLK sur GPIO10/9/11,
LCD CS sur GPIO8, tactile CS sur GPIO7, D/C sur GPIO24, reset sur GPIO25 et IRQ
tactile sur GPIO17. L'écran est configuré en paysage, avec les ports
USB/Ethernet à gauche; PPSSPP démarre en plein écran.

L'image conserve HDMI comme récupération : créez le fichier vide
`PPSSPP_HDMI` à la racine de la partition `boot` pour forcer le démarrage sur
HDMI, puis redémarrez. Supprimez ce fichier pour réessayer l'écran SPI. Les
instructions sont aussi présentes dans `PPSSPPos-RECOVERY.txt` sur cette
partition.

La résolution est volontairement limitée à 480 × 320. Le rendu SPI sollicite
davantage le processeur qu'un écran HDMI accéléré; le fonctionnement, le
calibrage tactile et les performances doivent être confirmés sur l'écran réel.

## Détails

- Prévu pour un Raspberry Pi 3 64 bits, écran HDMI ou SPI ILI9486/XPT2046 décrit
  ci-dessus.
- SSH est désactivé. La console dédiée ouvre automatiquement la session borne
  et lance PPSSPP sans demander de mot de passe. Si une invite de connexion
  apparaît, utiliser `ppsspp` comme nom d'utilisateur et `raspberry` comme mot
  de passe. Change ce mot de passe si tu actives un accès réseau.
- PPSSPP et Raspberry Pi OS restent soumis à leurs licences amont respectives.
