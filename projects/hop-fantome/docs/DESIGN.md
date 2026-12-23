# Design 3D (contrat)

Style : jouet cartoon rond et brillant, grosses têtes, grands yeux, silhouettes reconnaissables de loin (30 px de haut), couleurs vives et franches, 2 à 4 teintes par modèle, petits détails drôles. Pas de texture : une couleur et une matière Roblox par maillage.

## Fichiers
Les modèles se font avec Sculta (https://github.com/wrong-nebula/sculta, commit f761697), pas avec Blender. `assets/blender/` est l'ancienne version, gardée comme référence de formes.
- `assets/sculta/animaux/<modele>.sculta`, `assets/sculta/decor/<modele>.sculta` : un script par modèle.
- `assets/sculta/commun.sculta` : aides communes. `assets/sculta/matieres.json` : couleur et matière Roblox de chaque matière.
- `assets/sculta/build.py` : vérifie, rend les aperçus (`assets/sculta/apercus/`), et avec `--tout` écrit `assets/hop-fantome-modeles.glb` et `Config/Models.luau`.

## Règles des modèles
- 1 unité = 1 stud. Sculta : Z en haut, façade -Y. Roblox : (-x, z, y), façade -Z. Origine au sol, au centre.
- Un maillage par couple (os, matière), nommé `<modele>__<os>__<matiere>`, unique. Moins de 5 000 triangles par maillage, moins de 6 000 par animal, moins de 4 500 par petit décor. Coques fermées, normales vers l'extérieur, lissage propre.
- Format généré, identique à `/home/user/robloxmine/src/ReplicatedStorage/Config/AbyssModels.luau` : `Models[modele] = { bones = { [os] = { pivot, parent? } }, parts = { { name, bone, size, offset, color, material } } }`.
- Dans le jeu, les MeshPart sont dans `ReplicatedStorage.HopModeles` (peut manquer : repli sur les formes simples).

## Animaux (`Config/Animals.luau` : hauteur, couleurs)
Modèles : souris, lapin, mouton, renard, singe, sanglier, pingouin, ours, girafe, elephant, aigle, dragon (id identiques), hauteur totale = `height`. Plus `fantome` (hauteur 2, os body, armL, armR) : corps rond blanc bleuté à bas ondulé, grands yeux, sourire, petites joues.
Os permis, noms exacts : body, head, tail, wingL, wingR, armL, armR, earL, earR, trunk, legFL, legFR, legBL, legBR. L = côté -X dans Roblox. Parents : head, tail, wing*, arm* -> body ; ear*, trunk -> head ; leg* -> aucun. Utiliser les mêmes os que `Play/Specs.luau` pour chaque animal. Les yeux et la bouche sont dans l'os head.
Matières au nom réservé : `oeil_blanc`, `oeil_noir`, `reflet` (jamais recolorées pour les variantes doré et cristal).
Chaque animal garde 6 à 14 maillages.

## Décor (os unique `body`)
Dimensions prises dans `Game/World.luau` pour rester aligné avec les collisions, qui restent les pièces simples actuelles rendues invisibles. Matière `sol` : recolorée selon la zone.
