--!strict
-- Le Gouffre : tous les chiffres des expéditions (voir docs/GOUFFRE.md).

export type Monster = {
	name: string,
	health: number,
	damage: number,
	speed: number,
	reach: number, -- distance à laquelle il attaque
	radius: number, -- rayon de la zone de danger
	windup: number, -- secondes entre l'avertissement et le coup
	rest: number, -- pause après le coup
	size: number,
	from: number, -- premier étage où il apparaît
	weight: number,
}
export type Perk = { id: string, name: string, text: string, max: number }
export type Relic = { id: string, name: string, text: string }
export type Biome = { name: string, rock: Color3, floor: Color3, glow: Color3 }

local Abyss = {}

Abyss.MaxRuns = 6
Abyss.Gather = 5 -- compte à rebours sur le portail
Abyss.Choice = 20 -- secondes pour choisir ; sans réponse, on remonte
Abyss.Radius = 46 -- rayon d'une salle
Abyss.PlayerHealth = 100
Abyss.HealPerFloor = 35
Abyss.KeepOnDeath = 0.25
Abyss.HurtPause = 0.4 -- répit après un coup reçu
Abyss.AttackersPerPlayer = 2 -- monstres qui attaquent en même temps, +1 tous les 4 étages

Abyss.Swing = { cooldown = 0.42, range = 11, angle = 75 } -- demi-angle du coup, en degrés
Abyss.Damage = { 2, 3, 5, 8, 13, 21 } -- selon la pioche
Abyss.Crit = { chance = 0.08, multiplier = 2.5 }

Abyss.Growth = { health = 1.32, damage = 1.1, value = 1.42 }
Abyss.FloorValue = 60 -- pièces de l'étage 1
Abyss.KillShare = 0.6 -- part gagnée sur les monstres, le reste en fin d'étage
Abyss.BossEvery = 5
Abyss.BossValue = 3 -- un étage de boss vaut 3 étages
Abyss.PartyHealth = 0.6 -- vie des monstres en plus par coéquipier

-- Salles possibles en dehors des boss. L'étage 1 est toujours un combat.
Abyss.Rooms = {
	{ id = "combat", name = "Nid de monstres", goal = "Bats tous les monstres", weight = 6, time = 0 },
	{ id = "tresor", name = "Salle au trésor", goal = "Casse un maximum de coffres", weight = 2, time = 18 },
	{ id = "eboulement", name = "Éboulement", goal = "Évite les rochers", weight = 2, time = 22 },
}
Abyss.Chests = 14

Abyss.Monsters = {
	blob = { name = "Blob", health = 5, damage = 12, speed = 11, reach = 6, radius = 5, windup = 0.65, rest = 0.7, size = 4, from = 1, weight = 5 },
	chauve = { name = "Chauve-souris", health = 3, damage = 8, speed = 19, reach = 6, radius = 4, windup = 0.5, rest = 1.1, size = 3, from = 2, weight = 3 },
	mage = { name = "Mage de cristal", health = 6, damage = 15, speed = 8, reach = 38, radius = 6, windup = 1.1, rest = 1.6, size = 4.5, from = 3, weight = 2 },
	golem = { name = "Golem", health = 18, damage = 28, speed = 7, reach = 9, radius = 11, windup = 1.0, rest = 1.2, size = 7, from = 4, weight = 2 },
	roi = { name = "Roi Golem", health = 90, damage = 30, speed = 9, reach = 14, radius = 15, windup = 1.15, rest = 0.9, size = 14, from = 5, weight = 0 },
} :: { [string]: Monster }

-- Améliorations d'une expédition : une au choix parmi trois à chaque étage.
Abyss.Perks = {
	{ id = "force", name = "Bras d'acier", text = "+30 % de dégâts", max = 6 },
	{ id = "rapidite", name = "Pioche légère", text = "Coups 18 % plus rapides", max = 4 },
	{ id = "vitesse", name = "Bottes ailées", text = "Cours plus vite", max = 3 },
	{ id = "coeur", name = "Gros cœur", text = "+30 de vie max et soin", max = 5 },
	{ id = "critique", name = "Œil de lynx", text = "+15 % de coups critiques", max = 4 },
	{ id = "vampire", name = "Vampire", text = "+5 de vie par monstre battu", max = 3 },
	{ id = "explosion", name = "Dynamite", text = "Les monstres battus explosent", max = 3 },
	{ id = "foudre", name = "Foudre", text = "Un coup sur 4 frappe 3 monstres", max = 3 },
	{ id = "bouclier", name = "Bouclier", text = "Bloque un coup par étage", max = 3 },
	{ id = "butin", name = "Aimant à butin", text = "+25 % de butin", max = 4 },
} :: { Perk }

-- Reliques : bonus permanents, gagnés sur les boss si on remonte vivant.
Abyss.Relics = {
	{ id = "lanterne", name = "Lanterne du mineur", text = "+10 % de pièces partout" },
	{ id = "gant", name = "Gant de titan", text = "+20 % de dégâts au Gouffre" },
	{ id = "coeur_roche", name = "Cœur de roche", text = "+25 de vie au Gouffre" },
	{ id = "plume", name = "Plume du vent", text = "Cours plus vite partout" },
	{ id = "oeil", name = "Œil du dragon", text = "+10 % de coups critiques" },
	{ id = "corde", name = "Corde de secours", text = "Garde 50 % du butin en cas de chute" },
	{ id = "phenix", name = "Plume de phénix", text = "Une seconde chance par expédition" },
	{ id = "carte", name = "Carte ancienne", text = "Commence avec une amélioration" },
} :: { Relic }

-- Un décor tous les BossEvery étages, en boucle.
Abyss.Biomes = {
	{ name = "Grotte bleue", rock = Color3.fromRGB(142, 156, 212), floor = Color3.fromRGB(152, 162, 210), glow = Color3.fromRGB(70, 200, 255) },
	{ name = "Forge de lave", rock = Color3.fromRGB(188, 112, 94), floor = Color3.fromRGB(174, 106, 86), glow = Color3.fromRGB(255, 120, 30) },
	{ name = "Caverne de glace", rock = Color3.fromRGB(110, 150, 185), floor = Color3.fromRGB(170, 205, 230), glow = Color3.fromRGB(190, 245, 255) },
	{ name = "Vide stellaire", rock = Color3.fromRGB(148, 112, 204), floor = Color3.fromRGB(152, 118, 206), glow = Color3.fromRGB(215, 100, 255) },
} :: { Biome }

-- Météorite dans la mine commune.
Abyss.Meteor = { interval = 150, warning = 8, duration = 45, health = 60, partyHealth = 0.6, value = 120, range = 16 }

return Abyss
