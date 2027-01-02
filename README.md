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

Un **bouton livre en bas a droite de l'ecran** ouvre une **fenetre** avec tous les menus. Choisis une categorie, puis un element : une **fiche d'information** s'ouvre avec son nom, son icône, son coût, son emprise et ses informations utiles. **PLACER** (vert, texte blanc et gras) active le mode de construction ; **RETOUR** ferme la fiche et conserve le menu précédent. Aucun bâtiment n'est placé avant l'appui sur **PLACER**. Le bouton **Fermer** ferme le menu sans changer de mode. La catégorie **Services publics** propose sept sections réunies : **Électricité**, **Eau**, **Gaz**, **Pompiers**, **Police**, **Santé** et **Éducation**.

## Sauvegarde, vente et objectifs

- **Sauvegarde automatique** : ta ville est sauvegardée toutes les 30 secondes et à la fermeture. À la réouverture, tout est restauré (argent, bâtiments, niveaux, revenus en attente, arbres/roches enlevés, caméra, objectifs).
- **Écriture sécurisée** : le JSON est écrit dans `sauvegarde.json.tmp`, relu et validé avant de remplacer `sauvegarde.json`. Une copie `sauvegarde.json.bak` sert au retour arrière si le remplacement échoue. Godot 4.2 et les systèmes de fichiers ne garantissent pas une atomicité universelle : une coupure d’alimentation, un crash entre deux opérations ou une écriture concurrente peuvent laisser des fichiers temporaires ou des copies à vérifier. En cas d’échec résiduel, ne pas écraser la copie `.bak` et vérifier son contenu avant toute restauration manuelle.
- **Vendre un bâtiment** : dans le menu, choisis **Vendre**, puis touche un bâtiment pour le vendre et récupérer **50 %** de l'investissement.
- **Améliorer tous les bâtiments productifs** (habitations, commerces, entreprises, usine, mairie) : touche le bâtiment pour le faire monter jusqu'au **niveau 10**. Coût d'une amélioration : **50 × le niveau actuel** (50, 100, 150... 450), pour que ce soit rapide et accessible.
- **Objectifs** : des quêtes guident le jeu en haut de l'écran (première habitation, 10 habitants, 3 commerces, niveau 5, 500 000 W collectés), avec des récompenses en argent et en XP.

## Barème économique

- Les prix de construction, les revenus de référence et les coûts génériques sont centralisés dans `scripts/economy_config.gd` ; les profils de frequentation, marchandises et marges sont dans `scripts/commercial_config.gd`.
- Les coûts explicites des services publics et infrastructures restent dans `scripts/utility_services.gd` et ne sont pas écrasés par le barème générique des commerces.
- Impôt des habitants : **500 W par habitant par cycle de taxe de la mairie** au taux résidentiel par défaut de **100 %**, collecté dans la trésorerie municipale.
- **Fiscalité configurable** dans **Mairie → FISCALITÉ** : taxe résidentielle de **0 à 200 %**, taxes commerciale et industrielle de **0 à 50 %**, avec des réglages indépendants par pas de 5 points. Les taux commerciale et industrielle commencent à **0 %** pour ne pas modifier arbitrairement les comptes existants ; ils deviennent actifs dès que le joueur les règle. La base commerciale et industrielle est le chiffre d’affaires du cycle ; pour un commerce privé, l’impôt est déduit du net privé puis transféré à la mairie. La taxe résidentielle porte sur la population installée, tandis que les revenus locatifs des logements restent des autres recettes municipales.
- Les taux s’appliquent aux nouveaux cycles produits. Les recettes et impôts déjà en attente conservent leur montant lors d’un changement de taux ou d’un rechargement, sans double encaissement ni recalcul rétroactif.

## Besoins en services publics

Clique sur le cadre **Habitants** en haut de l'écran pour ouvrir la fenêtre **Habitants et services publics**. Elle présente le bonheur global et une jauge pour chaque service actif : **Électricité**, **Eau**, **Gaz** lorsque son besoin est débloqué, **Pompiers**, **Police**, **Santé** et **Éducation**.

Chaque jauge compare la capacité réelle disponible aux besoins de la population. Elle est **verte** lorsque la couverture est suffisante et **rouge** lorsqu'un déficit existe. Le déficit est affiché en **kWh**, **m³** ou **unités de couverture**, avec une recommandation calculée à partir des bâtiments réellement débloqués et de leurs capacités. Les jauges et la mairie utilisent le même calcul centralisé que la facturation.

## Services publics unifiés : électricité, eau et gaz

La catégorie **Services publics** du menu de construction contient **huit infrastructures** réparties dans les sections **Électricité**, **Eau** et **Gaz**, aux côtés des services pompiers, police, santé et éducation. Les modèles, les coûts, les niveaux de déblocage, les tarifs et les constantes de progression sont centralisés dans `scripts/utility_services.gd`.

| Ressource | Infrastructure | Emprise | Déblocage |
|---|---|---:|---:|
| Électricité | Éolienne | 2×2 | Niveau 1 |
| Électricité | Centrale électrique | 5×5 | Niveau 5 |
| Électricité | Champ de panneaux solaires | 7×7 | Niveau 10 |
| Électricité | Usine nucléaire | 10×12 | Niveau 20 |
| Eau | Château d'eau | 2×2 | Niveau 1 |
| Eau | Réservoir d'eau | 4×6 | Niveau 5 |
| Gaz | Station de compression | 4×4 | Niveau 12 |
| Gaz | Terminal gazier | 6×8 | Niveau 20 |

L’électricité est produite en **kWh**. L’eau et le gaz sont des **m³** fournis par un approvisionnement externe associé aux infrastructures ; le château d’eau, le réservoir, la station de compression et le terminal ne créent pas ces ressources gratuitement. Leur stockage, leur distribution et leur entretien sont pris en compte dans le bilan.

Les habitations, les commerces et les services publics consomment selon leur type et leur niveau. L’eau et l’électricité sont nécessaires dès le début ; le gaz devient un besoin progressif au **niveau 12**, en même temps que la station de compression est débloquée. Chaque infrastructure et chaque bâtiment public a des coûts de fonctionnement, d’entretien, de personnel et d’équipement distincts. Les manques sont signalés et réduisent progressivement le bonheur, sans suppression brutale des habitations.

Le tableau de bord est accessible dans **Paramètres → Gestion des services publics**. Il affiche les sept sections, leurs bâtiments, leurs coûts quotidiens, leur couverture et, pour les ressources, la production, la consommation, le stock et les quantités disponibles ou manquantes.

### Horloge, factures et boîte mail

L’horloge du jeu est interne et sauvegardée, indépendamment de l’heure de l’ordinateur ou du téléphone. Elle avance de **2 minutes de jeu par seconde réelle**. À **16 h**, **une seule facture globale** est créée pour la journée et arrive dans la **boîte mail**, accessible par l’enveloppe au-dessus du bouton du menu. Les messages non lus sont numérotés.

La facture globale comporte sept sections — électricité, eau, gaz, pompiers, police, santé et éducation — avec le nombre de bâtiments, le fonctionnement, l’entretien, le personnel, les équipements, la consommation et le total de chaque catégorie. Le **TOTAL DES CHARGES QUOTIDIENNES** est affiché avant le paiement. Le bouton de paiement débite le solde principal une seule fois ; un solde insuffisant conserve la facture et indique le montant manquant. Une facture payée disparaît de la boîte de réception mais reste conservée dans **Paramètres → Historique financier**, avec son type, son montant, ses dates et sa période. Les factures, messages, stocks, paiements et états sont conservés dans la sauvegarde, sans duplication après rechargement.

La courbe XP et les seuils de déblocage sont également centralisés dans `scripts/utility_services.gd`. Les premiers niveaux restent accessibles, puis le nombre d’XP nécessaires augmente progressivement.

## Fenêtre d informations d un bâtiment

La fiche des objets placés est agrandie pour le tactile. Un **cadre blanc horizontal** en haut présente le **nom centré en Rubik gras noir** et, à droite, **uniquement le compte à rebours en noir**, sans texte supplémentaire. Les informations utiles — niveau, coût, recette, amélioration, rotation et déplacement — restent disponibles dans une fenêtre plus grande et mieux organisée. Les infrastructures et services publics affichent leurs **charges journalières détaillées** et leur consommation ; les habitations et commerces affichent leur consommation sans inventer de charge.

## Commodités et bonheur

La catégorie **Commodités** du menu contient **30 éléments de décoration** :

- **Catalogue Aménagement urbain (106 modèles)** : 10 arbres aux couleurs variées (Chêne, Pin, Palmier, Bouleau, Sapin, Cerisier, Olivier, Bambou, Magnolia, If), 5 rochers (Granit, Basalte, Calcaire, Schiste, Porphyre) et 5 fontaines (Ronde, Carrée, Cascade, Luxe, Moderne).
- **Résidences collectives (15 modèles)** : 10 parcs (Fleuri, Zen, Japonais, Aventure, Aquatique, Romantique, Sportif, Écologique, Médiéval, Futuriste).

Les decorations ne modifient plus directement le bonheur. Le nouvel indicateur **Bonheur des habitants** est un pourcentage de **0 à 100 %**, calculé par moyenne pondérée des couvertures des services publics ; l’eau et l’électricité ont un poids plus important. **80–100 % : Très joyeux** (vert), **60–79 % : Moyennement joyeux** (orange), **moins de 60 % : Mécontents** (rouge). Au-dessus de 80 %, la population peut croître ; entre 60 et 79 %, elle reste stable ; sous 60 %, les départs sont progressifs selon le temps interne du jeu, sans supprimer les habitations.

## Nouveaux graphismes SimCity

Les anciens modèles 3D ont été remplacés par un **nouveau module graphique** (`scripts/city_graphics.gd`), inspiré de la photo SimCity :

- façades vitrées denses, fenêtres sur plusieurs côtés, balcons et toits techniques ;
- gratte-ciele très hauts avec jusqu'à trois retraits, façades plus denses, poteaux, bandes d'étages et antennes ;
- commerces avec enseignes et objets liés à leur fonction ;
- routes simples et gratuites à **deux voies**, avec ligne centrale pointillée continue sur les lignes droites, les virages, les intersections en T et les carrefours ;
- île, eau, arbres et rochers avec un nouveau style low-poly.

**Le système de jeu, les niveaux, l'économie, les contrôles et les sauvegardes sont conservés.**

## Interface

En haut de l'écran, des **cadres blancs compacts de hauteur uniforme** affichent **Habitants**, **Argent**, **Bonheur des habitants** et **Niveau**. Le cadre Argent conserve sa hauteur de référence et ne montre que le billet et le montant. Le cadre Bonheur affiche un pourcentage avec une bordure verte, orange ou rouge selon l'état. Le cadre Niveau affiche le niveau en permanence ; un appui maintenu ouvre les XP. Les largeurs restent compactes, le fond est blanc et le texte noir en gras.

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
- **Toucher brièvement** : collecter un billet vert pour les batiments non résidentiels, ouvrir la fiche d'une habitation par double-tap pour consulter ses revenus à récupérer à la mairie ou enlever un arbre/roche (mode Explorer). En mode construction d'un objet non routier, un toucher déplace l'aperçu mais ne construit pas.
- **Double-tap sur un batiment ou decoration** : touche deux fois rapidement pour ouvrir sa fiche. Les **statistiques** sont en haut, les boutons **Tourner** et **Déplacer** en bas, et **Fermer** en dernier. **Tous les objets** (batiments, decorations, mairie, parcs) ont un bouton **Déplacer** dans leur fiche pour les transformer en **fantome**. Glisse pour choisir la nouvelle position, puis utilise la **troisième icône à quatre flèches** pour valider ; une position invalide reste rouge et ne peut pas être validée.
- **Compte a rebours** : pour les batiments productifs, la fiche affiche uniquement le **temps restant au prochain paiement**, mis à jour en temps réel.
- **Double-tap sur une route** : active le **mode edition routiere**. Touche les segments pour les **selectionner** (ils s'illuminent en jaune), puis utilise le **X rouge** pour les vendre ou la **fleche circulaire** pour les tourner. Les routes non selectionnees gardent leur apparence normale. Touche le vide pour quitter.
- **Curseur discret** : aucune main artificielle n'est affichée, sur ordinateur comme sur téléphone. La souris conserve sa flèche normale et le doigt sert directement à interagir.
- **Maintien sur le vide** : deplace la camera en glissant le doigt ou la souris.
- **Deplacement en fantome** : maintiens le doigt/souris sur un batiment pour le transformer en **fantome**. Glisse pour le deplacer, puis utilise la **troisième icône à quatre flèches** pour le poser définitivement. **Sur Android**, le doigt qui touche le fantome le deplace sans bouger la camera ; un doigt sur une zone autour deplace la carte sans modifier le fantome. Le **X rouge** annule le deplacement et restaure la position initiale sans vendre le batiment, la **fleche circulaire** le tourne. La suppression d'un batiment est disponible uniquement dans le **mode Vendre**. **Les routes, trottoirs et decorations ne se transforment pas en fantome** : les maintenir deplace la camera.
- **Placement harmonisé** : pour tout objet non routier, les trois icônes du déplacement sont affichées en bas à gauche dans le même ordre : **croix rouge** pour annuler sans construire, **flèche** pour tourner le fantôme, **quatre flèches directionnelles** pour valider et construire. Un toucher ou un relâchement du doigt ne valide jamais seul la construction.
- **Rotation** : bouton **Rotation** ou touche **R**, par pas de **90°** jusqu'à **360°**. La fiche d'un bâtiment déjà placé propose aussi **Tourner 90°**.
- **Aperçu transparent** : le fantôme de construction apparaît dès la sélection. Sur téléphone, le toucher du fantôme le déplace sur la grille ; le toucher d'une autre zone déplace la camera sans le déplacer. Une case valide est bleue, une case invalide est rouge.
- **Pose des voiries** : les routes conservent leur tracé par glisser-déposer et leur validation au relâchement. Après une construction non routière validée, le jeu revient au mode Explorer.
- **Notifications** : les messages, objectifs et rappels de revenus apparaissent en pile **à droite de l'écran**, avec une police Rubik discrète et un fondu progressif.
- **Route** : gratuite, **2x2 cases**, avec **deux voies séparées par une ligne centrale pointillée**. Le **X rouge** arrête le mode pose ; le **bouton flèche circulaire** change sa rotation. Les routes voisines forment automatiquement des lignes droites, des **virages à 90°**, des intersections en T et des carrefours.
- **Chemin** : gratuit, **2x2 cases**, style **terre** (marron), avec le même système de deux voies et de connexions automatiques. Les chemins et routes se connectent entre eux.
- **Trottoirs** : **1x1 case**, avec le même tracé par glisser-déposer, les fantômes et les validations que les routes et chemins. Les voitures restent limitées aux routes et chemins.
- **Trafic** : des **personnages variés** se déplacent vers les abords des bâtiments, commerces, parcs et équipements, en privilégiant les trottoirs et les traversées aux carrefours. Des **voitures variées** circulent à droite, ralentissent dans les virages, gardent leurs distances et réagissent aux obstacles. Une collision fait temporairement tomber le piéton, sans modifier la population réelle ; il se relève ensuite. Les agents sont limités pour les performances et leur état est sauvegardé.

## Collecte des revenus

Chaque batiment productif non résidentiel fabrique de l'argent selon sa periode. Quand un revenu est prêt, le **pictogramme W barré** apparaît au-dessus du batiment.

**Touche le pictogramme W** pour encaisser les revenus municipaux correspondants, sans gain d'XP. Le billet disparait, et réapparaitra au prochain revenu. Les habitations continuent de générer leurs revenus, mais **aucune collecte individuelle n'est possible** : ouvre la fiche de la **mairie**, qui affiche le total de tous les revenus des habitations et permet de tout récupérer en un seul clic. Les revenus en attente sont remis à zéro après la récupération pour éviter les doubles paiements.

Les nouveaux commerces utilisent un **compte privé distinct** : leur chiffre d'affaires, leurs marchandises, leurs salaires, leurs charges et leur bénéfice net sont affichés séparément. Seul le bénéfice net privé des commerces est crédité sur le compte privé ; il n'est pas ajouté à la trésorerie municipale. Les anciens revenus commerciaux marqués municipaux dans une sauvegarde conservent leur traitement historique.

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
| Services publics | **Électricité** : éolienne 2×2, centrale 5×5, solaire 7×7, nucléaire 10×12 ; **Eau** : château 2×2, réservoir 4×6 ; **Gaz** : station 4×4, terminal 6×8 ; **Pompiers** : Caserne 5×5, Centre de secours 7×7 ; **Police** : Commissariat 5×5, Hôtel de police 7×7 ; **Santé** : Clinique 5×5, Hôpital 7×7 ; **Éducation** : École primaire 5×5, Collège 7×7, Lycée 7×7 |
| Habitations | Petite maison classique + Maison familiale, contemporaine, de campagne, bourgeoise et méditerranéenne —emprise **4 × 4 cases** pour les cinq nouvelles architectures |
| Commerce de proximité | Épicerie, Boucherie, Poissonnerie, Fleuriste, Primeur, Café, Restaurant —maximum 5 de chaque catégorie |
| Commercial | Centre commercial (grand batiment, 4 cases) —cycles moyens |
| Entreprise | Bureau, Entreprise BTP, Entreprise Tech —profit aléatoire |
| Usine | Usine —cycles longs (1 h à 3 h), nécessite une entreprise construite |
| Gouvernement | **Mairie 8 × 7 cases** —beffroi arrière droit, collecte de l'impôt des habitants et services publics |

Chaque commerce de proximité a son **design 3D unique** selon sa spécialité.

## Services publics

La catégorie **Services publics** réunit ces neuf architectures indépendantes et les huit infrastructures d’électricité, d’eau et de gaz, avec leur aperçu, leur nom et leur emprise dans le menu. Chaque modèle respecte sa zone de construction et conserve sa façade vers l'avant :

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
  - **les variations visuelles déjà prévues suivent le niveau réel** : hauteur, étages et détails évoluent pour les habitations standards ; les architectures personnalisées et les résidences collectives conservent leur modèle.
- **Progression des noms des habitations** :

| Niveau | Nom affiché dans la fiche du bâtiment |
|---|---|
| 1 | Bungalow |
| 2-3 | Maison |
| 4-5 | Appartement |
| 6-7 | Immeuble |
| 8-9 | Gratte-ciel |
| 10 | Ville |

- **Gratte-ciele** : le nom et le modèle 3D suivent la progression déjà prévue de **10 étages au niveau 1** à **50 étages au niveau 10**. Les architectures personnalisées, résidences collectives, transports, infrastructures techniques et la mairie n’ont pas de variation de niveau existante et restent visuellement statiques.
- Les façades style **SimCity** ont des vitres sur plusieurs côtés et plusieurs rangées ; les modèles sont regroupés en **MultiMesh** pour rester légers sur Chromebook.
- **Impôt des habitants** : toutes les **30 minutes**, chaque habitant rapporte un petit impôt, **collecté à la mairie** (billet vert au-dessus de la mairie, comme pour les autres batiments non résidentiels).

## XP et niveaux

- Tu commences **niveau 1**, avec un objectif de **100 niveaux**.
- L'**XP se gagne** en **construisant des batiments** et en **validant des objectifs**. La collecte de revenus résidentiels ou commerciaux ne donne pas d'XP.
- Les batiments sont **debloques par niveau** (boutons grises avec le niveau requis tant qu'ils sont bloques).

## Construction et gestion

- Choisis une **catégorie** et un **bâtiment**, appuie sur **PLACER**, positionne le fantôme sur une case d’**herbe libre**, puis valide avec les **quatre flèches directionnelles**. Les voiries conservent leur tracé par glisser-déposer.
- Tu commences avec **1 000 000 W**.
- Les habitants **arrivent progressivement** si le bonheur est d'au moins 80 %, restent **stables** entre 60 et 79 %, et **partent progressivement** sous 60 % selon le temps interne du jeu.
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

- Les **personnages** apparaissent progressivement selon la population réelle, avec un quota maximal adapté aux performances.
- Les **voitures** circulent sur les routes et chemins à droite, avec deux voies et des pointillés centraux continus. La suppression d'une route retire ou arrête proprement les véhicules concernés.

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

## Économie W, résidences et aménagement urbain

La monnaie du jeu est le **W**, représentée par un W majuscule traversé horizontalement. Le solde municipal est stocké en entier 64 bits et le compte privé est arrondi au centime ; les tarifs sont centralisés dans `scripts/economy_config.gd` : électricité **0,35 W/kWh**, eau **4,50 W/m³**, gaz **3,50 W/m³**. La facture globale reste émise à **16 h** avec les sept catégories de services publics.

Les anciennes sauvegardes sont migrées sans recalculer les montants historiques : les bâtiments, la progression, les factures payées ou impayées, les revenus, les soldes et les historiques financiers sont conservés. Le versionnage de sauvegarde reste **`save_version = 2`** ; les comptes commerciaux sont versionnés séparément avec **`commercial_accounts_version = 2`** pour ne pas modifier rétroactivement les anciens revenus municipaux.

Le menu **RÉSIDENCES** contient 15 architectures collectives réparties en petites, intermédiaires et grandes résidences. Leur capacité, leur occupation, leurs revenus fiscaux et leur consommation dépendent de la population réelle.

Le menu **AMÉNAGEMENT URBAIN** contient 106 modèles 3D : 20 arbres, 15 plantations, 10 haies, 10 petits espaces verts, 10 parcs de quartier, 8 grands parcs, 10 places, 15 mobiliers et 8 fontaines/bassins. Les emprises, rotations, collisions, aperçus et sauvegardes utilisent le système de placement existant.

La **mairie** propose les onglets **Vue générale**, **Services publics**, **Population**, **Commerces** et **Finances municipales**, actualisés depuis le rapport centralisé. Le solde municipal et le solde privé des commerces y sont distingués. Un didacticiel interactif accompagne une nouvelle partie et peut être relancé dans les paramètres. Les éoliennes et châteaux d'eau occupent désormais **2×2 cases**.
