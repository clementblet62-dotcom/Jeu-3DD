# Ma Ville

Jeu 3D de **paysage, construction, gestion et progression** pour Android et ordinateur, realise avec le moteur libre **Godot 4**.

Explore une **ile de 100 x 100 cases**, construis ta ville, gagne de **l'XP** et **deblocque de nouveaux batiments** sur **100 niveaux** !

## Commandes

- **Glisser du doigt** (ou glisser a la souris avec le bouton gauche) : tourner la vue a **360 degres**
- **Deux doigts** (ou **clic droit maintenu**, ou **fleches du clavier**) : se **deplacer**
- **Zoom** : **molette de la souris** ou **pincer/ecarteler deux doigts**
- **Toucher brièvement** : agir a l endroit touche

## XP et niveaux

- Tu commences **niveau 1**, avec un objectif de **100 niveaux**.
- L'**XP se gagne** en **construisant des batiments** et en **collectant des impots** (automatiques toutes les 3 secondes).
- Chaque niveau demande un peu plus d'XP que le precedent.
- En montant de niveau, de **nouveaux batiments sont debloques** (leurs boutons sont grises tant qu'ils sont bloques, avec le niveau requis).

| Bâtiment | Débloqué au niveau | Coût | XP gagnée | Effet |
|---|---|---|---|---|
| Route | 1 | 10 | 5 | Relie les quartiers |
| Maison | 1 | 50 | 15 | +4 de population max, -5 de bonheur |
| Parc | 2 | 30 | 10 | +10 de bonheur |
| Commerce | 3 | 80 | 20 | +5 d'impôts par collecte |
| École | 5 | 120 | 25 | +2 de population max, +5 de bonheur |
| Hôpital | 10 | 200 | 30 | +10 de bonheur |
| Usine | 15 | 250 | 35 | +10 d'impôts par collecte, -3 de bonheur |

Chaque **collecte d'impôts** rapporte aussi **2 XP**.

## Mode Explorer

Sélectionne le bouton **Explorer**, puis touche un **arbre** ou une **roche** pour l'**enlever**.

## Construction et gestion

- Choisis un élément débloqué, puis touche une case d'**herbe libre** pour le construire.
- Tu commences avec **500** d'argent.
- Les habitants **arrivent** dans ta ville si le bonheur est d'au moins 50 ; s'il passe sous 40, des habitants **partent**.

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
- `scripts/main.gd` : camera 360 et zoom, interface, construction, gestion, XP et niveaux
- `scripts/island.gd` : generation du terrain, de la mer, des arbres et des roches
- `icon.svg` : icone du projet
