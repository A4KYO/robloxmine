# Île Minière

Jeu Roblox pour 1 à 6 joueurs : descends dans le Gouffre, bats des monstres, choisis tes pouvoirs et remonte avant de tout perdre. Entre deux expéditions, mine des cristaux et construis ton île.

![Île Minière](assets/miniature.png)

## Jouer
Ouvre `ile-miniere.rbxl` dans Roblox Studio, puis appuie sur **Play** (F5).
La sauvegarde ne fonctionne qu'une fois le jeu publié sur Roblox.

## Contenu
| Dossier | Rôle |
|---|---|
| `src/` | Code du jeu, synchronisé avec [Rojo](https://rojo.space) 7.8 |
| `assets/` | Modèles Blender (`.blend`, `.fbx`) et aperçus |
| `docs/` | Règles du jeu, suivi des tâches, notes techniques |
| `outils/blender/` | Scripts qui génèrent les modèles |
| `tests/` | Tests de la logique du jeu |

Les chiffres se règlent dans `src/ReplicatedStorage/Config/` : `Economy.luau` (île, mine) et `Abyss.luau` (Gouffre).

## Images et modèles
- `assets/Modeles.rbxm` : modèles Blender déjà importés dans Roblox. Rojo les place dans `ServerStorage.Modeles`.
- `assets/interface/` : icônes de l'interface. Leurs identifiants Roblox sont dans `src/ReplicatedStorage/Config/Images.luau`.
- `assets/icone-jeu.png` et `assets/miniature.png` : images pour la page du jeu.

Si un modèle manque, le jeu affiche une version simple faite de pièces de base.

## Reconstruire le fichier de jeu
```bash
rojo build default.project.json -o ile-miniere.rbxl
```
