# Ma Ville

Jeu 3D de **paysage, construction et gestion de ville** pour Android et ordinateur, realise avec le moteur libre **Godot 4**.

Explore une **ile de 100 x 100 cases** entouree de mer, construis ta ville dessus et gere son argent, sa population et son bonheur !

## Commandes

- **Glisser du doigt** (ou glisser a la souris avec le bouton gauche) : tourner la vue a **360 degres** autour de l'ile, verticalement pour incliner
- **Deux doigts** (ou **clic droit maintenu**, ou **fleches du clavier**) : se **deplacer** sur l'ile
- **Zoom** : **molette de la souris** ou **pincer/ecarteler deux doigts** sur ecran tactile (la vue se rapproche ou s'eloigne)
- **Toucher brièvement** : agir a l'endroit touche

## Mode Explorer

Sélectionne le bouton **Explorer**, puis touche un **arbre** ou une **roche** pour l'**enlever**. Le compteur en haut indique ce qui reste.

## Construction

Choisis un élément dans les boutons du bas, puis touche une case d'**herbe libre** pour le construire (impossible dans la mer, sur le sable, sur une case occupee ou pres d'un arbre/rocher) :

| Élément | Coût | Effet |
|---|---|---|
| Route | 10 | Relie les quartiers |
| Maison | 50 | Accueille jusqu'a 4 habitants, fait baisser le bonheur de 5 |
| Commerce | 80 | Rapporte davantage d'impots |
| Parc | 30 | Augmente le bonheur de 10 (maximum 100) |

Les batiments se placent a la **hauteur du sol**, sur le relief de l'ile.

## Gestion

- Tu commences avec **500** d'argent.
- Les **impots rentrent automatiquement** toutes les 3 secondes : 2 par maison et 5 par commerce.
- Les habitants **arrivent** dans les maisons toutes les 2 secondes si le bonheur est d'au moins 50.
- Si le **bonheur passe sous 40**, des habitants **partent**.

## Technologies

- Godot 4 (GDScript)
- Rendu OpenGL Compatibility, compatible Android et Linux
- Controles tactiles (multi-touch natif)

## Ouvrir le projet

1. Installer [Godot 4](https://godotengine.org/download)
2. Dans le gestionnaire de projets Godot, cliquer sur **Importer** et choisir ce depot
3. Lancer la scene principale `scenes/main.tscn` (touche F5)

Ou directement depuis un terminal Linux :

```bash
~/Godot_v4.2.2-stable_linux.x86_64 --path ~/Jeu-3DD-vibe-jeu-3d-android-f32f55
```

## Structure

- `project.godot` : configuration du projet Godot
- `scenes/main.tscn` : scene principale
- `scripts/main.gd` : camera 360, interface, construction, gestion et entrees tactiles/souris
- `scripts/island.gd` : generation du terrain, de la mer, des arbres et des roches
- `icon.svg` : icone du projet
