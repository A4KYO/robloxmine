--!strict
-- Les 12 animaux. Chaque corps change la vitesse, le saut et surtout le tir suivant.

local Types = require(script.Parent.Parent.Shared.Types)

local rgb = Color3.fromRGB

local List: { Types.Species } = {
	{ id = "souris", name = "Souris", tier = 1, value = 5, height = 2, radius = 2.4, altitude = 0, wander = 7, walkSpeed = 30, jumpPower = 45, flaps = false, shot = "simple", range = 0.8, cooldown = 0.35, power = "Tir éclair : tu retires presque tout de suite", color = rgb(150, 150, 165), accent = rgb(255, 170, 190) },
	{ id = "lapin", name = "Lapin", tier = 1, value = 6, height = 2.6, radius = 2.6, altitude = 0, wander = 9, walkSpeed = 28, jumpPower = 100, flaps = false, shot = "simple", range = 1, cooldown = 0.7, power = "Super saut : vise depuis les airs", color = rgb(245, 235, 225), accent = rgb(255, 170, 190) },
	{ id = "mouton", name = "Mouton", tier = 2, value = 12, height = 4, radius = 3.2, altitude = 0, wander = 5, walkSpeed = 24, jumpPower = 55, flaps = false, shot = "rebond", range = 1.2, cooldown = 0.8, power = "Tir rebond : ton fantôme rebondit sur le décor", color = rgb(255, 255, 255), accent = rgb(60, 55, 65) },
	{ id = "renard", name = "Renard", tier = 2, value = 14, height = 3.4, radius = 2.8, altitude = 0, wander = 13, walkSpeed = 34, jumpPower = 60, flaps = false, shot = "guide", range = 1, cooldown = 0.8, power = "Tir rusé : ton fantôme tourne vers sa cible", color = rgb(240, 120, 40), accent = rgb(255, 245, 235) },
	{ id = "singe", name = "Singe", tier = 3, value = 26, height = 4, radius = 2.8, altitude = 0, wander = 18, walkSpeed = 30, jumpPower = 85, flaps = false, shot = "triple", range = 1, cooldown = 0.9, power = "Triple tir : trois fantômes d'un coup", color = rgb(130, 80, 45), accent = rgb(240, 200, 160) },
	{ id = "sanglier", name = "Sanglier", tier = 3, value = 28, height = 4, radius = 3.2, altitude = 0, wander = 20, walkSpeed = 44, jumpPower = 50, flaps = false, shot = "simple", range = 1, cooldown = 0.7, power = "Charge : tu cours très vite", color = rgb(95, 65, 55), accent = rgb(250, 240, 220) },
	{ id = "pingouin", name = "Pingouin", tier = 4, value = 50, height = 4, radius = 2.8, altitude = 0, wander = 15, walkSpeed = 36, jumpPower = 50, flaps = false, shot = "perce", range = 1.2, cooldown = 0.8, power = "Tir glacé : ton fantôme traverse le décor", color = rgb(40, 50, 80), accent = rgb(255, 180, 40) },
	{ id = "ours", name = "Ours", tier = 4, value = 55, height = 7, radius = 4.4, altitude = 0, wander = 13, walkSpeed = 28, jumpPower = 50, flaps = false, shot = "large", range = 1, cooldown = 1, power = "Gros fantôme : il touche bien plus large", color = rgb(235, 242, 250), accent = rgb(60, 70, 90) },
	{ id = "girafe", name = "Girafe", tier = 5, value = 95, height = 14, radius = 4.6, altitude = 0, wander = 17, walkSpeed = 32, jumpPower = 50, flaps = false, shot = "simple", range = 2, cooldown = 0.9, power = "Longue-vue : ton tir va deux fois plus loin", color = rgb(250, 200, 90), accent = rgb(150, 85, 40) },
	{ id = "elephant", name = "Éléphant", tier = 5, value = 105, height = 10, radius = 5.6, altitude = 0, wander = 12, walkSpeed = 26, jumpPower = 45, flaps = false, shot = "onde", range = 1, cooldown = 1, power = "Séisme : ton arrivée fige les animaux autour", color = rgb(140, 150, 175), accent = rgb(255, 250, 235) },
	{ id = "aigle", name = "Aigle", tier = 6, value = 190, height = 5, radius = 4, altitude = 22, wander = 28, walkSpeed = 40, jumpPower = 60, flaps = true, shot = "simple", range = 1.5, cooldown = 0.6, power = "Vol : appuie plusieurs fois sur Saut", color = rgb(110, 70, 40), accent = rgb(255, 255, 255) },
	{ id = "dragon", name = "Dragon", tier = 7, value = 600, height = 12, radius = 6.5, altitude = 34, wander = 32, walkSpeed = 46, jumpPower = 70, flaps = true, shot = "explosif", range = 2, cooldown = 0.35, power = "RÈGNE DU DRAGON : vole et dévore tout, rien ne peut t'arrêter !", color = rgb(150, 50, 200), accent = rgb(255, 150, 40) },
}

local ById: { [string]: Types.Species } = {}
for _, species in List do
	ById[species.id] = species
end

return { List = List, ById = ById }
