# Hop Fantôme ! – Game Design Document

## 1. Pitch
Tu es un fantôme : tu tires sur un animal, tu deviens cet animal, puis tu tires encore depuis son corps avec un tir différent, en enchaînant les possessions de la souris jusqu'au dragon avant de rater.

## 2. Target Audience
- Joueurs Roblox de 8 à 14 ans, seuls ou entre amis (échange de corps en série, voir section 4).
- Plateformes Roblox : PC, mobile (bouton de tir tactile, `FireButton`), console.
- Session cible : environ 10 minutes. Une série dure de quelques secondes à une minute ; on relance tout de suite (`RESTART_DELAY` = 1,2 s).
- Lisibilité : textes courts en français, une couleur et une forme par type de tir.

## 3. Core Loop (30 secondes)
1. Viser un animal sauvage avec le fantôme -> toucher -> il devient ton corps.
2. Tirer depuis ce corps : chaque espèce a son propre tir (rebond, guidé, triple, explosif...), qui sert à atteindre le maillon suivant.
3. Gagner des âmes à chaque maillon (multiplicateur de chaîne), puis rater ou tomber : la cagnotte est versée. Dépenser les âmes en améliorations -> recommencer.

## 4. Progression
**Série et âmes.** Gain = valeur de l'espèce x variante x multiplicateur de chaîne (+12 % par maillon) x 0,35 si l'espèce est déjà dans la série x album (+2 % par case remplie) x 2 si le tir vient d'un dragon. Les âmes sont mises en cagnotte et versées à la fin de la série.

**Rang.** Tu ne peux posséder qu'un animal de rang <= ton rang + 1 (12 espèces, rangs 1 à 7). Le manoir (rang 0) permet des tirs illimités.

**Améliorations (dépense des âmes).** Coût = coût de base x croissance^niveau.

| Amélioration | Effet | Niveaux | Coût total approximatif (valeurs actuelles) |
|---|---|---|---|
| Portée | Tir plus loin | 10 | ~11 000 |
| Vitesse | Fantôme plus rapide | 10 | ~11 000 |
| Emprise | Plus de temps dans un corps | 10 | ~21 500 |
| Seconde chance | Un tir raté pardonné | 3 | ~6 450 |
| Chance | Animaux dorés, géants, de cristal plus probables | 8 | ~22 500 |

Les premiers niveaux coûtent 40 à 150 âmes : la première amélioration arrive vite. Les derniers niveaux sont les objectifs de plusieurs sessions (voir section 9, point de réglage).

## 5. Retention
**Pourquoi chaque tir est différent.** Le but n'est pas de répéter le même tir mais de choisir le bon corps. Chaque tir pose une question différente :

| Tir | Espèce(s) | Question qu'il pose |
|---|---|---|
| Simple, éclair | Souris | Vise vite : le tir part presque tout de suite (cooldown 0,35 s). |
| Simple, super saut | Lapin | Monte d'abord, puis tire depuis les airs. |
| Simple, charge | Sanglier | Court très vite : atteins une cible loin en peu de temps. |
| Simple, longue-vue | Girafe | Ta portée est doublée : vise les cibles lointaines. |
| Simple, vol | Aigle | Tire depuis le ciel, en volant. |
| Rebond | Mouton | Pense aux murs : le fantôme rebondit sur le décor. |
| Guidé | Renard | Tire approximativement : le fantôme tourne vers la cible la plus proche de l'axe. |
| Triple | Singe | Trois fantômes à la fois : couvre une zone au lieu de viser un point. |
| Perce | Pingouin | Ignore le décor : vise à travers les obstacles. |
| Large | Ours | Touche bien plus large : pardonne un tir imprécis. |
| Onde | Éléphant | Ton arrivée fige les animaux autour : prépare la suite avant de sauter. |
| Explosif | Dragon | Tir de zone et âmes doublées : le but du voyage. |

Ce choix évite la répétition pour trois raisons :
- Chaque espèce ne vaut plein tarif qu'une fois par série (0,35 pour une répétition) : il faut changer de corps pour gagner.
- Chaque corps change la vitesse, le saut, la portée ou la forme du tir, donc le même animal ne se joue pas deux fois de la même façon.
- Le temps dans un corps baisse de 0,4 s à chaque possession (minimum 5 s) : il faut enchaîner vite, donc réagir à la situation (pleine lune, troupeau, positions des amis).

**Objectifs courts.** Première touche (commence la série), premier dragon, album de 12 espèces, une variante dorée, une série sans cœur.
**Pleine lune** (toutes les 150 s, 35 s) : au moins 3 animaux deviennent rares, donc plus de dorés et de géants pendant un moment. C'est un événement à regarder, pas une récompense à farmer.
**Social.** Toucher un ami en série échange vos corps et positions ; le tireur gagne un maillon et 15 âmes x maillon (une fois par paire et par série). C'est le moment où jouer à deux rapporte.
**Quotidien (M2).** Défi quotidien (voir section 9).

## 6. Monetization (no pay-to-win)
**Aucune monétisation en v1.** Pas de passe, pas de produit développeur, pas de cosmétique payant. Les améliorations ne s'achètent qu'avec des âmes gagnées en jouant. Les cosmétiques (skins de fantôme) seront étudiés en M2, gratuits ou à coût réduit, sans effet sur le gameplay.

## 7. Content
- **Zones (6)** : Prairie, Forêt, Jungle, Banquise, Savane, Volcan. Chaque zone fait 170 studs de long, dans un couloir plat (sol Y = 0). Le manoir de départ fait 80 studs.
- **Animaux (12)** : souris, lapin, mouton, renard, singe, sanglier, pingouin, ours, girafe, éléphant, aigle, dragon. Chaque espèce est définie dans `Animals.luau` (rang, valeur, tir, portée, cooldown).
- **Variantes (4)** : normal, doré (4 %, x3), géant (2,5 %, x4, taille x1,7), de cristal (0,8 %, x10).
- **Améliorations (5)** : voir section 4.
- **PNJ** : aucun en v1. Le manoir sert d'autel de départ.

## 8. Technical Notes
- **Serveur autoritaire.** Le serveur valide chaque tir (type, NaN, vecteur unitaire, recharge, écart d'origine, `firedAt` borné à `MAX_REWIND`, un tir en vol à la fois), puis simule avec `Motion` et renvoie `ShotEnd`.
- **Troupeau.** Le serveur ne crée aucune instance pour les animaux sauvages : il envoie les changements par `Net.Herd`, regroupés toutes les 0,15 s au plus. Le client dessine avec `Motion.position`.
- **Données client par attributs du Player** : `Body`, `Variant`, `Chain`, `BodyEndsAt`, `BodyTime`, `Hearts`, `Pot`, `InRun`.
- **Source de vérité des chiffres** : `Balance.luau`, `Animals.luau`, `Zones.luau`. `CONTRAT.md` décrit les règles.
- **DataStore** : la sauvegarde des améliorations et des albums est dans le périmètre de T-002, mais la clé n'est pas encore définie dans `CONTRAT.md`.
- **Remotes** : `Fire` (client -> serveur), `ShotEnd` (serveur -> client), `Herd` (serveur -> client, débit limité).

## 9. Roadmap
| Milestone | Slice | Status |
|---|---|---|
| M1 | Tout le contenu de `CONTRAT.md` : tirs, séries, échanges, pleine lune, améliorations, sauvegarde, 6 zones, interface | En cours (T-001 à T-005) |
| M1 | Réglage après playtest : seuils de coûts (voir ci-dessous) | À faire |
| M2 | Skins de fantôme (cosmétiques gratuits, sans effet sur le jeu) | Idée |
| M2 | Défi quotidien (un objectif par jour, récompense en âmes) | Idée |
| M2 | Nouvelles zones après le Volcan | Idée |
| M2 | Vrais modèles 3D (Blender) à la place des formes construites par code | Idée |
| M1 | Bases des joueurs : voir `BASES.md` | En cours |

**Point de réglage (M1) :** le coût total pour tout améliorer est d'environ 73 000 âmes. Les coûts de « Seconde chance » (x6 par niveau : 150, 900, 5 400) et d'« Emprise » et « Chance » (croissance 1,75 et 1,9) montent trop vite pour une session de 10 minutes. Voir `HANDOFF.md` pour les valeurs proposées. À valider en playtest avec des joueurs de 8 à 14 ans, car le gain par session n'est pas encore mesuré.
