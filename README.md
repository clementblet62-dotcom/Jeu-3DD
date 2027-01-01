# Ma Ville

Jeu 3D de **paysage, construction, gestion économique et progression** pour Android et ordinateur, realise avec le moteur libre **Godot 4**.

Explore une **ile plate de 100 x 100 cases**, avec des **cotes irregulieres**, seulement **12 arbres** et aucune roche. Construis ta ville, fais produire tes batiments, **collecte leurs revenues** avec les **billets verts** ou à la **mairie** pour les habitations, gagne de **l'XP** et **deblocque de nouveaux batiments** sur **100 niveaux** !

## Reinitialiser la ville

Pour supprimer l'ancienne sauvegarde sur Linux/Chromebook, ferme Godot puis execute :

```bash
rm -f "$HOME/.local/share/godot/app_userdata/Ma Ville/sauvegarde.json"
```

La prochaine ouverture creera une nouvelle ile plate et presque vide.

## Menu de construction

Un **bouton livre en bas a droite de l'ecran** ouvre une **fenetre** avec tous les menus. Choisis une categorie, puis un element : une **fiche d'information** s'ouvre avec son nom, son icône, son coût, son emprise et ses informations utiles. **PLACER** (vert, texte blanc et gras) active le mode de construction ; **RETOUR** ferme la fiche et conserve le menu précédent. Aucun bâtiment n'est placé avant l'appui sur **PLACER**. Le bouton **Fermer** ferme le menu sans changer de mode. La catégorie **Services publics** propose quatre sous-catégories : **Pompiers**, **Police**, **Santé** et **Éducation**.

## Sauvegarde, vente et objectifs

- **Sauvegarde automatique** : ta ville est sauvegardée toutes les 30 secondes et à la fermeture. À la réouverture, tout est restauré (argent, bâtiments, niveaux, revenus en attente, arbres/roches enlevés, caméra, objectifs).
- **Vendre un bâtiment** : dans le menu, choisis **Vendre**, puis touche un bâtiment pour le vendre et récupérer **50 %** de l'investissement.
- **Améliorer tous les bâtiments productifs** (habitations, commerces, entreprises, usine, mairie) : touche le bâtiment pour le faire monter jusqu'au **niveau 10**. Coût d'une amélioration : **50 × le niveau actuel** (50, 100, 150... 450), pour que ce soit rapide et accessible.
- **Objectifs** : des quêtes guident le jeu en haut de l'écran (première habitation, 10 habitants, 3 commerces, niveau 5, 500 d'argent collecté), avec des récompenses en argent et en XP.

## Barème économique

- Commerces de proximité et habitations : revenu ≈ **20 % du prix par cycle**.
- Entreprises et centre commercial : ≈ **30 % du prix par cycle** (profit aléatoire pour les entreprises).
- Usine : ≈ **65 % du prix par cycle**, mais cycle long (1 h 30).
- Impôt des habitants : **1 par habitant toutes les 30 minutes**, collecté à la mairie.

## Besoins en services publics

Selon le **nombre d'habitants**, la ville a besoin d'un certain nombre de chaque service public. La **capacité** d'un bâtiment indique combien d'habitants il dessert :

| Service | Habitants desservis par bâtiment |
|---|---|
| Pompiers | 100 |
| Police (commissariat) | 150 |
| Eau (station d'eau) | 50 |
| Électricité (centrale) | 60 |
| Assainissement | 50 |

Le nombre nécessaire = population ÷ capacité (arrondi supérieur). **Clique sur la mairie** pour voir les **infos détaillées des services publics** : bâtiments construits / nécessaires et pourcentage de couverture pour chaque service, plus la couverture globale.

## Services urbains : électricité, eau et gaz

La catégorie **Services urbains** du menu de construction contient **huit infrastructures** réparties en trois ressources. Les modèles, les coûts, les niveaux de déblocage, les tarifs et les constantes de progression sont centralisés dans `scripts/utility_services.gd`.

| Ressource | Infrastructure | Emprise | Déblocage |
|---|---|---:|---:|
| Électricité | Éolienne | 1×1 | Niveau 1 |
| Électricité | Centrale électrique | 5×5 | Niveau 5 |
| Électricité | Champ de panneaux solaires | 7×7 | Niveau 10 |
| Électricité | Usine nucléaire | 10×12 | Niveau 20 |
| Eau | Château d'eau | 1×1 | Niveau 1 |
| Eau | Réservoir d'eau | 4×6 | Niveau 5 |
| Gaz | Station de compression | 4×4 | Niveau 12 |
| Gaz | Terminal gazier | 6×8 | Niveau 20 |

L’électricité est produite en **kWh**. L’eau et le gaz sont des **m³** fournis par un approvisionnement externe associé aux infrastructures ; le château d’eau, le réservoir, la station de compression et le terminal ne créent pas ces ressources gratuitement. Leur stockage, leur distribution et leur entretien sont pris en compte dans le bilan.

Les habitations et les commerces consomment selon leur type et leur niveau. L’eau et l’électricité sont nécessaires dès le début ; le gaz devient un besoin progressif au **niveau 12**, en même temps que la station de compression est débloquée. Les manques sont signalés dans le tableau de bord et réduisent progressivement le bonheur, sans suppression brutale des habitations.

Le tableau de bord est accessible dans **Paramètres → Services urbains**. Il affiche pour chaque ressource la production ou l’approvisionnement, la consommation, le stock, les quantités disponibles et manquantes, l’entretien quotidien, l’état vert/orange/rouge et la liste des infrastructures.

### Horloge, factures et boîte mail

L’horloge du jeu est interne et sauvegardée, indépendamment de l’heure de l’ordinateur ou du téléphone. Elle avance de **2 minutes de jeu par seconde réelle**. À **16 h**, les factures sont créées une seule fois pour la période concernée et arrivent dans la **boîte mail**, accessible par l’enveloppe au-dessus du bouton du menu. Les messages non lus sont numérotés.

Chaque facture indique la consommation, le tarif, l’entretien, le total, la date et le statut. Le bouton de paiement débite le solde une seule fois ; une facture payée reste consultable dans l’historique. Les factures, messages, stocks, paiements et états sont conservés dans la sauvegarde. Si le jeu était fermé à l’échéance, elle est traitée à la réouverture sans duplication.

La courbe XP et les seuils de déblocage sont également centralisés dans `scripts/utility_services.gd`. Les premiers niveaux restent accessibles, puis le nombre d’XP nécessaires augmente progressivement.

## Fenêtre d informations d un bâtiment

La fiche des objets placés est agrandie pour le tactile. Un **cadre blanc horizontal** en haut présente le **nom centré en Rubik gras noir** et, à droite, **uniquement le compte à rebours en noir**, sans texte supplémentaire. Les informations utiles — niveau, coût, recette, amélioration, rotation et déplacement — restent disponibles dans une fenêtre plus grande et mieux organisée.

## Commodités et bonheur

La catégorie **Commodités** du menu contient **30 éléments de décoration** :

- **1×1 (10 argent, +1 bonheur)** : 10 arbres aux couleurs variées (Chêne, Pin, Palmier, Bouleau, Sapin, Cerisier, Olivier, Bambou, Magnolia, If), 5 rochers (Granit, Basalte, Calcaire, Schiste, Porphyre) et 5 fontaines (Ronde, Carrée, Cascade, Luxe, Moderne).
- **2×2 (50 argent, +15 bonheur)** : 10 parcs (Fleuri, Zen, Japonais, Aventure, Aquatique, Romantique, Sportif, Écologique, Médiéval, Futuriste).

**Règles du bonheur** :
- Les décorations 1×1 donnent **+1 bonheur**, les parcs 2×2 **+15 bonheur**.
- Chaque **service public** donne **+30 bonheur** par bâtiment.
- **1 habitant nécessite 1 point de bonheur** (non consommé) : un habitant arrive seulement si le bonheur est supérieur au nombre d'habitants actuel. Si le bonheur est inférieur à la population, des habitants partent.
- Le cadre **Bonheur** en haut affiche les points de bonheur.

## Nouveaux graphismes SimCity

Les anciens modèles 3D ont été remplacés par un **nouveau module graphique** (`scripts/city_graphics.gd`), inspiré de la photo SimCity :

- façades vitrées denses, fenêtres sur plusieurs côtés, balcons et toits techniques ;
- gratte-ciele très hauts avec jusqu'à trois retraits, façades plus denses, poteaux, bandes d'étages et antennes ;
- commerces avec enseignes et objets liés à leur fonction ;
- routes simples et gratuites avec trottoirs et lignes blanches, sans passage piéton, avec virages en arc et carrefours automatiques ;
- île, eau, arbres et rochers avec un nouveau style low-poly.

**Le système de jeu, les niveaux, l'économie, les contrôles et les sauvegardes sont conservés.**

## Interface

En haut de l'écran, des **cadres blancs compacts de hauteur uniforme** affichent **Habitants**, **Argent**, **Bonheur** et **Niveau**. Le cadre Argent conserve sa hauteur de référence et ne montre que le billet et le montant. Le cadre Niveau affiche le niveau en permanence ; un appui maintenu ouvre les XP. Les largeurs restent compactes, le fond est blanc et le texte noir en gras.

La typographie utilise exclusivement **Rubik**, intégré au projet en **Regular**, **Medium**, **SemiBold** et **Bold** (licence OFL dans `assets/fonts/`). Les boutons du menu de construction sont **agrandis a 144×144 pixels** (**160×160 pour les services publics**) pour une meilleure lisibilité. Les **habitations** affichent leur **capacite en habitants** (ex : « 2 hab. »).

## Commandes

- **Glisser du doigt** : deplacer la carte sans la faire tourner. **Glisser a la souris avec le bouton gauche** : tourner la vue a **360 degres**. Quand le zoom est rapproche, glisser a la souris deplace la vue.
- **Deux doigts verticaux en sens opposes** : faire tourner la carte a **360 degres**.
- **Deux doigts verticaux dans le meme sens** : baisser ou augmenter l'inclinaison de la camera.
- **Deux doigts horizontaux** : ecarteler pour **zoomer**, rapprocher pour **dezoomer**.
- **Deux doigts qui se deplacent ensemble** : deplacer la vue.
- **Tracer une voirie** : avec **Route**, **Chemin**, **Trottoir**, **Trottoir pavé fin** ou **Voirie pavée** sélectionné, maintiens le **clic gauche** ou le doigt sur une case puis glisse. Les fantômes bleus suivent les cases traversées ; les cases rouges sont invalides et seront ignorées. Relâche pour construire tout le tracé d'un coup. Sur téléphone, une petite zone de tolérance et un verrouillage horizontal/vertical filtrent les tremblements sans ralentir le doigt.
- **Clic droit maintenu** ou **fleches du clavier** : deplacer la vue.
- **Zoom** : **molette de la souris** ou gestes horizontaux a deux doigts sur Android.
- **Toucher brièvement** : collecter un billet vert pour les batiments non résidentiels, ouvrir la fiche d'une habitation par double-tap pour consulter ses revenus à récupérer à la mairie, enlever un arbre/roche (mode Explorer) ou construire
- **Double-tap sur un batiment ou decoration** : touche deux fois rapidement pour ouvrir sa fiche. Les **statistiques** sont en haut, les boutons **Tourner** et **Déplacer** en bas, et **Fermer** en dernier. **Tous les objets** (batiments, decorations, mairie, parcs) ont un bouton **Déplacer** dans leur fiche pour les transformer en **fantome**. Glisse pour choisir la nouvelle position, puis utilise la **troisième icône à quatre flèches** pour valider ; une position invalide reste rouge et ne peut pas être validée.
- **Compte a rebours** : pour les batiments productifs, la fiche affiche uniquement le **temps restant au prochain paiement**, mis à jour en temps réel.
- **Double-tap sur une route** : active le **mode edition routiere**. Touche les segments pour les **selectionner** (ils s'illuminent en jaune), puis utilise le **X rouge** pour les vendre ou la **fleche circulaire** pour les tourner. Les routes non selectionnees gardent leur apparence normale. Touche le vide pour quitter.
- **Curseur discret** : aucune main artificielle n'est affichée, sur ordinateur comme sur téléphone. La souris conserve sa flèche normale et le doigt sert directement à interagir.
- **Maintien sur le vide** : deplace la camera en glissant le doigt ou la souris.
- **Deplacement en fantome** : maintiens le doigt/souris sur un batiment pour le transformer en **fantome**. Glisse pour le deplacer, puis utilise la **troisième icône à quatre flèches** pour le poser définitivement. **Sur Android**, le doigt qui touche le fantome le deplace sans bouger la camera ; un doigt sur une zone autour deplace la carte sans modifier le fantome. Le **X rouge** annule le deplacement et restaure la position initiale sans vendre le batiment, la **fleche circulaire** le tourne. La suppression d'un batiment est disponible uniquement dans le **mode Vendre**. **Les routes, trottoirs et decorations ne se transforment pas en fantome** : les maintenir deplace la camera.
- **Pose prioritaire** : en mode construction, toucher une case place l'objet sans ouvrir la fiche du bâtiment voisin.
- **Rotation** : bouton **Rotation** ou touche **R**, par pas de **90°** jusqu'à **360°**. La fiche d'un bâtiment déjà placé propose aussi **Tourner 90°**.
- **Aperçu transparent** : le fantôme de construction apparaît dès la sélection. Sur téléphone, le toucher du fantôme le déplace sur la grille ; le toucher d'une autre zone déplace la camera sans le déplacer. Une case valide est bleue, une case invalide est rouge.
- **Pose continue** : apres chaque placement, le jeu **reste en mode pose** avec le fantome de l'objet. Tu peux poser plusieurs objets de suite. En bas a gauche : le **X rouge** annule le mode pose, et a sa **droite** la **fleche circulaire** change la rotation.
- **Notifications** : les messages, objectifs et rappels de revenus apparaissent en pile **à droite de l'écran**, avec une police Rubik discrète et un fondu progressif.
- **Route** : gratuite, **2x2 cases**, avec trottoirs et lignes blanches, sans passage piéton. Le **X rouge** arrête le mode pose ; le **bouton flèche circulaire** change sa rotation. Les routes voisines forment automatiquement des lignes droites, des **virages a 90°** et des carrefours.
- **Chemin** : gratuit, **2x2 cases**, style **terre** (marron). Meme systeme de connexion automatique que les routes (lignes, virages, carrefours). Les chemins et routes se connectent entre eux.
- **Trottoirs** : **1x1 case**, avec le même tracé par glisser-déposer, les fantômes et les validations que les routes et chemins. Les voitures restent limitées aux routes et chemins.
- **Trafic** : des **personnages** (petits bonhommes) marchent librement sur toute la terre (pas dans l'eau), et des **voitures** circulent sur les routes de ta ville. Ils apparaissent regulierement.

## Collecte des revenus

Chaque batiment productif non résidentiel fabrique de l'argent selon sa periode. Quand un revenu est prêt, un **billet de banque vert** apparaît au-dessus du batiment.

**Touche le billet vert** pour recevoir **l'argent ET l'XP** correspondants. Le billet disparait, et réapparaitra au prochain revenu. Les habitations continuent de générer leurs revenus, mais **aucune collecte individuelle n'est possible** : ouvre la fiche de la **mairie**, qui affiche le total de tous les revenus des habitations et permet de tout récupérer en un seul clic. Les revenus en attente sont remis à zéro après la récupération pour éviter les doubles paiements.

Quand plusieurs batiments non résidentiels ont de l'argent en attente, une **notification discrète à droite de l'écran** rappelle le nombre de batiments et le montant à collecter.

## Batiments

La version propose la **Petite maison classique**, **cinq architectures résidentielles distinctes** — **Maison familiale, Maison contemporaine, Maison de campagne, Maison bourgeoise et Maison méditerranéenne** — et **sept commerces de proximité** : **Épicerie, Boucherie, Poissonnerie, Fleuriste, Primeur, Café et Restaurant**.

La **Voirie pavée** reprend le motif des terrasses des commerces et fonctionne comme une véritable voirie : grille, tracé continu, fantômes, connexions, suppression et déplacement. Les routes et chemins conservent leurs surfaces continues sans séparations parasites. La **Mairie** occupe désormais **8 × 7 cases**, avec un beffroi arrière droit et une façade remaniée.

Les anciens types de bâtiments conservés dans les sauvegardes restent lisibles. Si l'agrandissement d'une emprise provoque un chevauchement au chargement, le bâtiment est replacé sur une case libre plutôt que de corrompre la partie.

## Les categories de batiments

| Catégorie | Contenu |
|---|---|
| Services | Route, Parc |
| Voirie | Route, Chemin, Trottoir, Trottoir pavé fin, **Voirie pavée** — surfaces continues et connexions automatiques |
| Services publics | **Pompiers** : Caserne 5×5, Centre de secours 7×7 ; **Police** : Commissariat 5×5, Hôtel de police 7×7 ; **Santé** : Clinique 5×5, Hôpital 7×7 ; **Éducation** : École primaire 5×5, Collège 7×7, Lycée 7×7 |
| Services urbains | **Électricité** : éolienne 1×1, centrale 5×5, solaire 7×7, nucléaire 10×12 ; **Eau** : château 1×1, réservoir 4×6 ; **Gaz** : station 4×4, terminal 6×8 |
| Habitations | Petite maison classique + Maison familiale, contemporaine, de campagne, bourgeoise et méditerranéenne —emprise **4 × 4 cases** pour les cinq nouvelles architectures |
| Commerce de proximité | Épicerie, Boucherie, Poissonnerie, Fleuriste, Primeur, Café, Restaurant —maximum 5 de chaque catégorie |
| Commercial | Centre commercial (grand batiment, 4 cases) —cycles moyens |
| Entreprise | Bureau, Entreprise BTP, Entreprise Tech —profit aléatoire |
| Usine | Usine —cycles longs (1 h à 3 h), nécessite une entreprise construite |
| Gouvernement | **Mairie 8 × 7 cases** —beffroi arrière droit, collecte de l'impôt des habitants et services publics |

Chaque commerce de proximité a son **design 3D unique** selon sa spécialité.

## Services publics

La catégorie **Services publics** contient neuf architectures indépendantes, avec leur aperçu, leur nom et leur emprise dans le menu. Chaque modèle respecte sa zone de construction et conserve sa façade vers l'avant :

| Sous-catégorie | Bâtiment | Emprise | Architecture |
|---|---|---:|---|
| Pompiers | Caserne de pompiers | 5×5 | Deux niveaux, deux portes de garage avec véhicules, tour de séchage et parking |
| Pompiers | Centre de secours principal | 7×7 | Trois portes de garage, tour identifiable, plusieurs niveaux et grand parking |
| Police | Commissariat de police | 5×5 | Accueil central, signalétique, fenêtres latérales et place pour véhicule de police |
| Police | Hôtel de police | 7×7 | Façade symétrique, ailes latérales, tour, drapeau et parking |
| Santé | Clinique | 5×5 | Façade claire, grandes vitres, auvent, croix médicale et accès ambulance |
| Santé | Hôpital | 7×7 | Ailes multiples, entrée principale avec auvent, accès ambulance et grand parking |
| Éducation | École primaire | 5×5 | Façade colorée, cour de récréation, jeux, clôture et végétation |
| Éducation | Collège | 7×7 | Volumes en U, cour aménagée et espace sportif compact |
| Éducation | Lycée | 7×7 | Ailes contemporaines, atrium vitré, entrée monumentale et cour paysagère |

Les neuf bâtiments utilisent le système existant d'aperçu fantôme, de grille, de validation, de déplacement, de suppression et de sauvegarde. Les anciennes définitions de services publics restent conservées pour lire les parties existantes.

## Habitations et améliorations

Cinq architectures originales sont disponibles en plus de la Petite maison classique, toutes en **4 × 4 cases** : **familiale traditionnelle** (deux niveaux, toit à deux pans, porche et jardin), **contemporaine** (volumes géométriques, toit plat, grandes vitres et terrasse), **de campagne** (pierre, tuiles, volets, cheminée et clôture rustique), **bourgeoise** (symétrie, moulures, balcon et jardin structuré) et **méditerranéenne** (couleurs chaudes, tuiles rouges, volets colorés et olivier). Leurs décorations restent dans l'emprise et leurs statistiques résidentielles suivent les catégories existantes.

- **5 categories** : Petite maison, Grande maison, Appartement de banlieue, Grand appartement, Gratte-ciel.
- **3 styles** pour chacune : **classique**, **moderne**, **luxe** (couleurs, toits et couts différents).
- Chaque habitation peut monter jusqu'au **niveau 10**, en **dépensant de l'argent** en la touchant :
  - **plus d'habitants** (capacité augmentée),
  - **plus d'impôts** (revenus augmentés),
  - **le même design au fil des niveaux** : façade, fenêtres, couleurs, matériaux, hauteur et forme ne changent pas ; seules les statistiques évoluent.
- **Progression des noms des habitations** :

| Niveau | Nom affiché dans la fiche du bâtiment |
|---|---|
| 1 | Bungalow |
| 2-3 | Maison |
| 4-5 | Appartement |
| 6-7 | Immeuble |
| 8-9 | Gratte-ciel |
| 10 | Ville |

- **Gratte-ciele** : le nom indique la progression de **10 étages au niveau 1** à **50 étages au niveau 10**, mais le modèle 3D reste identique à tous les niveaux.
- Les façades style **SimCity** ont des vitres sur plusieurs côtés et plusieurs rangées ; les modèles sont regroupés en **MultiMesh** pour rester légers sur Chromebook.
- **Impôt des habitants** : toutes les **30 minutes**, chaque habitant rapporte un petit impôt, **collecté à la mairie** (billet vert au-dessus de la mairie, comme pour les autres batiments non résidentiels).

## XP et niveaux

- Tu commences **niveau 1**, avec un objectif de **100 niveaux**.
- L'**XP se gagne** en **construisant des batiments** et en **collectant les billets verts**.
- Les batiments sont **debloques par niveau** (boutons grises avec le niveau requis tant qu'ils sont bloques).

## Construction et gestion

- Choisis une **catégorie**, puis un **batiment**, puis touche une case d'**herbe libre**.
- Tu commences avec **500** d'argent.
- Les habitants **arrivent** si le bonheur est d'au moins 50 ; s'il passe sous 40, des habitants **partent**.
- **Taille des objets** : les **routes**, **chemins** et la **voirie pavée** occupent **2x2 cases**, les **trottoirs** **1x1**, les **decorations** (arbres, rochers, fontaines) **2x2**, les **parcs** **3x3**, les **commerces** reservent **3x3 cases** avec un batiment **2x3** et une terrasse pavee **1x3** a l'avant, les **cinq nouvelles maisons** **4x4**, la **mairie 8x7**, les **services publics** **5x5 ou 7x7**, les **infrastructures urbaines** selon leurs emprises **1x1 à 10x12**, et les autres **batiments** **4x4** (le centre commercial aussi **4x4**).
- **Limite des commerces** : au maximum **5 commerces par categorie**, independamment des autres. Le compteur est affiche dans le menu et verifie une nouvelle fois lors de la pose ; vendre un commerce libere une place.
- **Pas d'empilement** : tu ne peux pas poser un objet sur une case deja occupee. Le fantome devient **rouge** quand la position est invalide.
- **Socle en beton** : les batiments ont un socle en beton (gris clair, comme les trottoirs) qui remplit leur empreinte et joint parfaitement les routes voisines.
- **Après une vente** : le jeu retourne automatiquement à l'**écran de base** (mode Explorer, panneaux fermés).

## Messages et notifications

- Les **notifications** apparaissent à **droite de l'écran**, sans se superposer, puis disparaissent en fondu.
- Le cadre **Argent** affiche seulement le billet et le montant disponible.
- Le cadre **Niveau** affiche seulement le niveau ; maintiens le doigt ou le clic gauche dessus pour voir les XP actuels et le nombre restant avant le niveau suivant.
- Les quatre cadres du haut ont la **même hauteur que le cadre Argent**, avec des largeurs compactes et un alignement homogène.

## Trafic

- Les **personnages** (piétons) n'apparaissent que si tu as au moins **une habitation** construite.
- Les **voitures** circulent sur les routes et chemins.

## Paramètres

- Le bouton **Paramètres** est en bas du menu (livre en bas a droite).
- Il permet de **refaire une partie** : supprime la sauvegarde et recharge le jeu avec une ville vide.
- Il permet d'**afficher une grille** qui suit le cadrage de la carte.

## Technologies

- Godot 4 (GDScript)
- Rendu OpenGL Compatibility, compatible Android et Linux
- Controles tactiles (multi-touch natif)

## Jouer sur un Samsung S23 (Android)

Le projet est configuré pour Android en **paysage**, avec le rendu **OpenGL Compatibility** et les commandes tactiles (un doigt pour déplacer ou tourner, deux doigts pour se déplacer et pincer pour zoomer). Le preset `Android` de `export_presets.cfg` cible l'architecture **ARM64** du S23.

**Aucun APK n'est inclus dans ce dépôt.** Pour le créer, utilise un ordinateur Linux, Windows ou macOS avec :

- Godot **4.2.2** ;
- les modèles d'export Android de Godot 4.2.2 (`Modifier > Gérer les modèles d'export…`) ;
- un JDK et le SDK Android requis par Godot pour l'export Android ;
- une clé de débogage Godot, ou ta propre clé de signature pour une version Release.

Ouvre ensuite `project.godot` dans Godot, va dans **Projet > Exporter…**, choisis le preset **Android**, puis exporte une version **Debug** ou **Release**. Tu peux aussi utiliser la ligne de commande depuis la racine du projet :

```bash
mkdir -p build
godot --headless --path . --export-debug Android build/ma-ville-debug.apk
```

Transfère ensuite le fichier `ma-ville-debug.apk` vers le téléphone (USB ou Drive), autorise l'installation depuis la source utilisée, puis installe l'APK. Pour une version Release, configure ta propre clé de signature dans les options d'export Android et ne committe jamais de mot de passe ou de clé privée dans le dépôt.

Les boutons de l'interface utilisent l'émulation souris tactile de Godot. Un court filtre empêche les événements souris générés par un toucher d'être exécutés une seconde fois dans la carte 3D. Le comportement tactile reste à vérifier sur le téléphone après installation.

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
- `scripts/main.gd` : camera 360 et zoom, interface Rubik, habitations et improvements, production, collecte groupée à la mairie, XP et niveaux
- `scripts/city_graphics.gd` : nouveaux modeles 3D SimCity pour les batiments, commerces, routes et decorations
- `scripts/island.gd` : generation du terrain, de la mer, des arbres et des roches au nouveau style low-poly
- `assets/fonts/` : polices Rubik Regular, Medium, SemiBold et Bold avec leur licence OFL
- `icon.svg` : icone du projet
