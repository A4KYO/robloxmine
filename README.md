# Île Minière

Jeu Roblox pour 1 à 6 joueurs : mine des cristaux, vends-les et construis ton île.

![Aperçu Blender](assets/apercus/scene.png)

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

Tous les prix et gains se règlent dans `src/ReplicatedStorage/Config/Economy.luau`.

## Modèles 3D
Le jeu utilise les modèles Blender s'ils sont importés dans `ServerStorage.Modeles`.
Sinon, il affiche une version simple faite de pièces de base.

## Reconstruire le fichier de jeu
```bash
rojo build default.project.json -o ile-miniere.rbxl
```
Ce fichier ne contient pas les modèles importés dans Studio.
