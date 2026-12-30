# Ma Ville

Jeu de **gestion et de construction de ville** pour Android, inspiré de SimCity, réalisé avec le moteur libre **Godot 4**.

Construis ta ville case par case et surveille son argent, sa population et son bonheur !

## Comment jouer

1. **Choisis un élément** dans les boutons en bas de l'écran : Route, Maison, Commerce ou Parc.
2. **Touche une case** de la grille 3D pour y placer l'élément (souris sur ordinateur).
3. Surveille les indicateurs en haut de l'écran : **Argent**, **Population**, **Bonheur**.

## Les éléments

| Élément | Coût | Effet |
|---|---|---|
| 🛣️ Route | 10 | Relie les quartiers de la ville |
| 🏠 Maison | 50 | Accueille jusqu'à 4 habitants, fait baisser un peu le bonheur |
| 🏪 Commerce | 80 | Rapporte davantage d'impôts |
| 🌳 Parc | 30 | Augmente le bonheur |

## La gestion

- Tu commences avec **500** d'argent.
- Les **impôts rentrent automatiquement** toutes les 3 secondes : 2 par maison et 5 par commerce.
- Les habitants **arrivent** dans les maisons toutes les 2 secondes, si le bonheur est d'au moins 50.
- Si le **bonheur passe sous 40**, des habitants **partent**.
- Une maison fait baisser le bonheur de 5, un parc le remonte de 10 (maximum 100).

## Technologies

- Godot 4 (GDScript)
- Rendu OpenGL Compatibility, compatible Android
- Contrôles tactiles (Godot convertit le tactile en événements souris)

## Ouvrir le projet

1. Installer [Godot 4](https://godotengine.org/download)
2. Dans le gestionnaire de projets Godot, cliquer sur **Importer** et choisir ce dépôt
3. Lancer la scène principale `scenes/main.tscn` (touche F5)

## Structure

- `project.godot` : configuration du projet Godot (affichage portrait, rendu compatible mobile)
- `scenes/main.tscn` : scène principale
- `scripts/main.gd` : gestion (argent, population, bonheur, impôts), interface et placement
- `scripts/city.gd` : grille de la ville et apparition des bâtiments en 3D
- `icon.svg` : icône du projet

## Compiler en APK Android

1. Installer le [Android SDK](https://developer.android.com/studio)
2. Dans Godot : **Projet > Exporter... > Ajouter... > Android**
3. Cliquer sur **Exporter** pour générer le fichier APK installable sur ton telephone
