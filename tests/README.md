# Tests Godot headless

La suite est composée de scripts Godot `SceneTree` autonomes, organisés par système :

- `capacity/` : capacité résidentielle et croissance démographique.
- `financial_migrations/` : migrations financières, anciennes sauvegardes et paiements.
- `transport/` : lignes, arrêts, bus, itinéraires et tracés routiers.
- `commercial_economy/` : fréquentation, marges et comptes commerciaux.
- `resources/` : échanges interurbains et ressources locales/importées.
- `fiscal/` : taux, recettes et impôts en attente.
- `private_municipal_accounts/` : séparation des comptes privés et municipaux.
- `interface/` : fiches, menus, navigation et régression d'interface.
- `performance/` : profils graphiques, FPS et suspension en arrière-plan.

## Exécution

Depuis la racine du projet :

```bash
tests/run_tests.sh
```

Si Godot n'est pas dans le `PATH`, indique son binaire :

```bash
GODOT_BIN=/chemin/vers/godot tests/run_tests.sh
```

Le lanceur exécute chaque script dans un processus Godot headless distinct, avec un `HOME` et des dossiers utilisateur isolés. Il affiche `PASS`, `FAIL`, `SKIP` et un résumé final. Il retourne un code non nul si un test échoue, expire ou produit une erreur de script, de parsing ou de chargement, même si Godot retourne lui-même `0`.

`TEST_TIMEOUT` permet de changer le délai maximal par test (180 secondes par défaut). `VERBOSE=1` affiche aussi les logs des tests réussis. En cas d'échec, les logs sont conservés dans le dossier temporaire indiqué par le lanceur.
