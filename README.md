# Ma Ville

Jeu 3D pour Android et ordinateur, realise avec le moteur libre **Godot 4**.

## Version actuelle : le paysage de l'ile

Une **ile de 100 x 100 cases** generee automatiquement, entouree de **mer**, avec :

- des **cotes** de sable
- du **denivele** : collines et relief genere par du bruit
- **150 arbres** et **80 roches** repartis sur l'ile

**Comment jouer :** touche un **arbre** ou une **roche** a l'ecran (souris sur ordinateur) pour l'**enlever**. Le compteur en haut de l'ecran indique le nombre d'arbres et de roches restants.

## Prochaines evolutions prevues

- construction de batiments (routes, maisons, commerces, parcs)
- gestion de la ville : argent, population, bonheur

## Technologies

- Godot 4 (GDScript)
- Rendu OpenGL Compatibility, compatible Android et Linux
- Controles tactiles (Godot convertit le tactile en evenements souris)

## Ouvrir le projet

1. Installer [Godot 4](https://godotengine.org/download)
2. Dans le gestionnaire de projets Godot, cliquer sur **Importer** et choisir ce depot
3. Lancer la scene principale `scenes/main.tscn` (touche F5)

Ou langsung depuis un terminal Linux :

```bash
~/Godot_v4.2.2-stable_linux.x86_64 --path ~/Jeu-3DD-vibe-jeu-3d-android-f32f55
```

## Structure

- `project.godot` : configuration du projet Godot (affichage portrait, rendu compatible mobile)
- `scenes/main.tscn` : scene principale
- `scripts/main.gd` : camera, lumiere, interface et gestion des clics
- `scripts/island.gd` : generation du terrain, de la mer, des arbres et des roches
- `icon.svg` : icone du projet
