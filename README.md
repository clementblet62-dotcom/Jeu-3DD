# Jeu 3DD

Jeu 3D pour Android, realise avec le moteur libre **Godot 4**.

Le but du jeu : deplace ton personnage sur l'aire de jeu et **ramasse un maximum de pieces d'or** ! Chaque piece ramassee fait augmenter ton score.

## Regles

- **Deplacement** : glisse ton doigt sur l'ecran (a la souris sur ordinateur). Plus tu glisses loin, plus le personnage va vite.
- **Objectif** : touche les pieces d'or pour les ramasser. Elles reapparaissent ailleurs sur l'aire de jeu.
- Le score s'affiche en haut de l'ecran.

## Technologies

- Godot 4 (GDScript)
- Rendu OpenGL Compatibility, compatible Android
- Controles tactiles (Godot convertit le tactile en evenements souris)

## Ouvrir le projet

1. Installer [Godot 4](https://godotengine.org/download)
2. Dans le gestionnaire de projets Godot, cliquer sur **Importer** et choisir ce depot
3. Lancer la scene principale `scenes/main.tscn` (touche F6 ou F5)

## Structure

- `project.godot` : configuration du projet Godot (affichage portrait, rendu compatible mobile)
- `scenes/main.tscn` : scene principale
- `scripts/main.gd` : decoration, pieces d'or, score et interface
- `scripts/player.gd` : personnage, camera et deplacement tactile
- `icon.svg` : icone du projet

## Compiler en APK Android

1. Installer le [Android Studio SDK](https://developer.android.com/studio) (ou Android SDK command-line tools)
2. Dans Godot : **Projet > Exporter... > Ajouter... > Android**
3. Cliquer sur **Exporter** pour generer le fichier APK installable sur ton telephone
