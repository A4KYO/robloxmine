# Design et animations du Gouffre (v6)

But : « ça manque clairement de design et d'animation ». Style cartoon, silhouettes rondes et lisibles, couleurs vives sur grottes sombres.
Le gameplay et le serveur (dégâts, positions, durées) ne changent pas. Tout est visuel, côté client, sauf le décor de `Arena.luau`.

## Contrat des modèles
- Source : `assets/gouffre/build_gouffre.py` (bpy), qui réutilise les primitives de `~/work/blend/build.py`. Sorties : `assets/gouffre/gouffre-modeles.fbx` et `.blend`, aperçus `assets/apercus/gouffre-*.png`, et `src/ReplicatedStorage/Config/AbyssModels.luau` (généré).
- 1 unité = 1 stud, taille réelle (`Abyss.Monsters[kind].size`), origine au sol au centre, face vers -Z dans Roblox.
- Un maillage par couple (os, matière), sans texture. Nom : `<modele>__<os>__<matiere>`, unique dans tout le fichier.
- Format généré :
  `AbyssModels[modele] = { bones = { [os] = { pivot = Vector3, parent = "body"? } }, parts = { { name, bone, size, offset, color, material } } }`
  `pivot` et `offset` (centre de la boîte englobante) sont dans le repère du modèle, axes Roblox.
- Dans le jeu, les MeshPart arrivent dans `ReplicatedStorage.GouffreModeles` (fichier `assets/Gouffre.rbxm`), recherchés par nom. Le dossier peut manquer : il faut alors un repli propre.

| modèle | os |
|---|---|
| blob | body, eyes |
| chauve | body, head, wing_l, wing_r |
| mage | body, head, arm_l, arm_r (tient le bâton), orb |
| golem, roi | body, head, arm_l, arm_r, leg_l, leg_r |
| coffre | body, lid |

Décor (os unique `body`) : `grotte_paroi_a`, `grotte_paroi_b` (panneau de paroi d'environ 20 x 30 x 8, relief vers -Z), `grotte_pilier` (hauteur 30, diamètre 6), `grotte_stalactites` (origine au plafond, pend vers le bas), `grotte_champignons`, `grotte_cristaux`, `grotte_rochers`, `grotte_torche`, `portail_arche` (ouverture de 12 de large et 14 de haut).
Les matières `roche`, `roche_sombre` et `lueur` du décor sont recolorées par biome.

## Partage des fichiers
- 3d-artist : `assets/gouffre/`, `assets/apercus/gouffre-*`, `Config/AbyssModels.luau`.
- tech-developer (monstres et effets) : `AbyssModules/{Models,Monsters,Fx,Meteor}.luau`, nouveaux `AbyssModules/{Rig,Poses,Particles}.luau`, `Abyss/Arena.luau`, `Abyss/Portal.luau`, `AbyssModules/Ambiance.luau`.
- ui-ux-designer (joueur et interface) : `MiningModules/Swing.luau`, `AbyssModules/{Attack,Dash,Feel}.luau`, nouveau `AbyssModules/{Slash,PlayerPoses}.luau`, `Ui/Abyss*.luau`, nouveau `Ui/Motion.luau`.
- Personne d'autre ne modifie `Abyss.client.luau` : chaque agent indique au PM les lignes à y brancher.
