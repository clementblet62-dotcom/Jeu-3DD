# Ma Ville

Jeu 3D de **paysage, construction, gestion économique et progression** pour Android et ordinateur, realise avec le moteur libre **Godot 4**.

Explore une **ile de 100 x 100 cases**, construis ta ville, fais produire tes batiments, **collecte leurs revenues** en touchant les **pieces dorees**, gagne de **l'XP** et **deblocque de nouveaux batiments** sur **100 niveaux** !

## Commandes

- **Glisser du doigt** (ou glisser a la souris avec le bouton gauche) : tourner la vue a **360 degres**
- **Deux doigts** (ou **clic droit maintenu**, ou **fleches du clavier**) : se **deplacer**
- **Zoom** : **molette de la souris** ou **pincer/ecarteler deux doigts**
- **Toucher brièvement** : collecter une piece doree, enlever un arbre/roche (mode Explorer) ou construire

## Collecte des revenus

Chaque batiment productif fabrique de l'argent toutes les petites, moyennes ou longues periodes. Quand un revenu est pret, une **piece doree apparition au-dessus du batiment**.

**Touche la piece doree** pour recevoir **l'argent ET l'XP** correspondants. La piece disparait, et réapparaitra au prochain revenu.

Le total des revenus en attente est affiche en haut de l'ecran (« En attente »).

## Les categories de batiments

| Catégorie | Rendement | Temps de production | Types |
|---|---|---|---|
| Commerce de proximité | Faible | Court (moins de 5 min) | Commerce, Épicerie, Boulangerie, Poissonnerie, Boucherie, Bar, Restaurant, Pharmacie |
| Centre commercial | Moyen | Moyen (moins de 20 min) | Centre commercial (grand batiment, 4 cases) |
| Entreprise | Variable (profit aléatoire) | Moyen à long | Bureau, Entreprise BTP, Entreprise Tech |
| Usine | Élevé | Long (1 h à 3 h) | Usine — nécessite d'avoir construit au moins une **entreprise** |
| Services | — | — | Route, Maison, Parc, École, Hôpital |

## XP et niveaux

- Tu commences **niveau 1**, avec un objectif de **100 niveaux**.
- L'**XP se gagne** en **construisant des batiments** et en **collectant les pieces dorees**.
- Les batiments sont **debloques par niveau** (boutons grises avec le niveau requis tant qu'ils sont bloques).

## Construction et gestion

- Choisis une **catégorie**, puis un **batiment**, puis touche une case d'**herbe libre**.
- Tu commences avec **500** d'argent.
- Les habitants **arrivent** si le bonheur est d'au moins 50 ; s'il passe sous 40, des habitants **partent**.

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
- `scripts/main.gd` : camera 360 et zoom, interface par categories, production, collecte par pieces dorees, XP et niveaux
- `scripts/island.gd` : generation du terrain, de la mer, des arbres et des roches
- `icon.svg` : icone du projet
