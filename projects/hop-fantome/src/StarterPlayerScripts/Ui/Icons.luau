--!strict
-- Emojis des espèces et couleurs des variantes.

local rgb = Color3.fromRGB

local species: { [string]: string } = {
	souris = "🐭", lapin = "🐰", mouton = "🐑", renard = "🦊", singe = "🐵", sanglier = "🐗",
	pingouin = "🐧", ours = "🐻", girafe = "🦒", elephant = "🐘", aigle = "🦅", dragon = "🐉",
}

local variants: { [string]: Color3 } = {
	normal = rgb(245, 242, 255),
	dore = rgb(255, 210, 72),
	geant = rgb(255, 150, 70),
	cristal = rgb(120, 225, 255),
}

local marks: { [string]: string } = { normal = "", dore = "★", geant = "⬆", cristal = "💎" }

-- Modèles 3D des marques de variante et des améliorations, avec leur emoji de repli.
local markModels: { [string]: string } = { dore = "icone_etoile", geant = "icone_fleche", cristal = "icone_cristal" }

local upgrades: { [string]: { model: string, emoji: string } } = {
	portee = { model = "icone_cible", emoji = "🎯" },
	vitesse = { model = "icone_eclair", emoji = "⚡" },
	duree = { model = "icone_sablier", emoji = "⏳" },
	coeur = { model = "icone_coeur", emoji = "❤️" },
	chance = { model = "icone_trefle", emoji = "🍀" },
}

return { species = species, variants = variants, marks = marks, markModels = markModels, upgrades = upgrades }
