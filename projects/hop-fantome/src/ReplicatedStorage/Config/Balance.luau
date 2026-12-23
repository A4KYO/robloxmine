--!strict
-- Réglages chiffrés du jeu.

local Types = require(script.Parent.Parent.Shared.Types)

export type Upgrade = { id: Types.UpgradeId, name: string, info: string, max: number, cost: number, growth: number }
export type Variant = { id: Types.VariantId, name: string, chance: number, multiplier: number, scale: number }

local Balance = {
	-- Tir
	GHOST_SPEED = 120,
	GHOST_RANGE = 95,
	GHOST_RADIUS = 1.4,
	LARGE_RADIUS = 5, -- tir "large"
	EXPLOSIVE_RADIUS = 7, -- tir "explosif"
	TRIPLE_ANGLE = 9, -- degrés entre les tirs du "triple"
	HOMING_ANGLE = 28, -- cône de recherche du tir "guide"
	HOMING_TURN = 110, -- degrés par seconde
	STUN_RADIUS = 45, -- "onde" de l'éléphant
	STUN_TIME = 4,
	MAX_REWIND = 0.35, -- décalage réseau accepté pour firedAt
	MAX_ORIGIN_DRIFT = 14, -- écart accepté entre l'origine envoyée et le serveur

	-- Série
	BODY_TIME = 12, -- secondes dans le premier corps
	BODY_TIME_LOSS = 0.25, -- secondes perdues à chaque possession
	BODY_TIME_MIN = 5,
	DRAGON_TIME = 20,
	REPEAT_TIME = 0.7, -- temps dans une espèce déjà possédée, à chaque répétition
	REPEAT_TIME_MIN = 1.5,
	SCARE_FROM_CHAIN = 3, -- à partir de ce maillon, ton arrivée fait fuir les voisins
	SCARE_RADIUS = 32,
	SCARE_SPEED = 1.7,

	-- Règne du dragon : chaque tir dévore tous les animaux autour de l'impact
	DEVOUR_RADIUS = 24,
	CROWN_POT = 1.5, -- cagnotte multipliée à la fin du règne
	CROWN_BONUS = 0.1, -- +10 % d'âmes par couronne
	CROWN_TIME = 0.95, -- chaque couronne raccourcit le temps dans les corps
	CROWN_TIME_MIN = 0.6,
	CROWN_MAX = 20,
	CHAIN_BONUS = 0.12, -- +12 % d'âmes par maillon
	REPEAT_FACTOR = 0.35, -- espèce déjà possédée dans la série
	SWAP_GAIN = 15, -- âmes de base par maillon pour un échange avec un ami
	RESTART_DELAY = 1.2,
	RESPAWN_TIME = 4, -- réapparition d'un animal possédé

	-- Pleine lune : animaux rares bien plus fréquents
	MOON_EVERY = 150,
	MOON_DURATION = 35,
	MOON_LUCK = 5,

	ALBUM_BONUS = 0.02, -- +2 % d'âmes par case d'album remplie
}

local Variants: { Variant } = {
	{ id = "normal", name = "", chance = 0, multiplier = 1, scale = 1 },
	{ id = "dore", name = "en or", chance = 0.04, multiplier = 3, scale = 1 },
	{ id = "geant", name = "XXL", chance = 0.025, multiplier = 4, scale = 1.7 },
	{ id = "cristal", name = "de cristal", chance = 0.008, multiplier = 10, scale = 1.1 },
}

local Upgrades: { Upgrade } = {
	{ id = "portee", name = "Portée", info = "Ton fantôme va plus loin", max = 10, cost = 40, growth = 1.7 },
	{ id = "vitesse", name = "Vitesse", info = "Ton fantôme vole plus vite", max = 10, cost = 40, growth = 1.7 },
	{ id = "duree", name = "Emprise", info = "Tu restes plus longtemps dans un corps", max = 10, cost = 60, growth = 1.5 },
	{ id = "coeur", name = "Seconde chance", info = "Un tir raté pardonné par série", max = 3, cost = 150, growth = 3 },
	{ id = "chance", name = "Chance", info = "Plus d'animaux dorés, géants et de cristal", max = 8, cost = 120, growth = 1.6 },
}

local variantById: { [string]: Variant } = {}
for _, variant in Variants do
	variantById[variant.id] = variant
end
local upgradeById: { [string]: Upgrade } = {}
for _, upgrade in Upgrades do
	upgradeById[upgrade.id] = upgrade
end

local Formulas = {}

-- Prix du niveau suivant, ou nil si le maximum est atteint.
function Formulas.upgradeCost(id: string, level: number): number?
	local upgrade = upgradeById[id]
	if not upgrade or level >= upgrade.max then
		return nil
	end
	return math.floor(upgrade.cost * upgrade.growth ^ level)
end

function Formulas.ghostRange(level: number, bodyRange: number): number
	return Balance.GHOST_RANGE * (1 + 0.08 * level) * bodyRange
end

function Formulas.ghostSpeed(level: number): number
	return Balance.GHOST_SPEED * (1 + 0.08 * level)
end

-- Temps dans un corps ; `chain` compte la possession en cours (1 = première).
-- `repeats` : fois où l'espèce a déjà été possédée dans la série.
function Formulas.bodyTime(speciesId: string, chain: number, level: number, repeats: number, crowns: number): number
	local bonus = 0.6 * level
	if speciesId == "dragon" then
		return Balance.DRAGON_TIME + bonus
	end
	local base = math.max(Balance.BODY_TIME_MIN, Balance.BODY_TIME - Balance.BODY_TIME_LOSS * (chain - 1)) + bonus
	local pressure = math.max(Balance.CROWN_TIME_MIN, Balance.CROWN_TIME ^ crowns)
	return math.max(Balance.REPEAT_TIME_MIN, base * pressure * Balance.REPEAT_TIME ^ repeats)
end

function Formulas.crownBonus(crowns: number): number
	return 1 + Balance.CROWN_BONUS * math.min(crowns, Balance.CROWN_MAX)
end

function Formulas.chainMultiplier(chain: number): number
	return 1 + Balance.CHAIN_BONUS * math.max(0, chain - 1)
end

return {
	Values = Balance,
	Variants = Variants,
	VariantById = variantById,
	Upgrades = Upgrades,
	UpgradeById = upgradeById,
	Formulas = Formulas,
}
