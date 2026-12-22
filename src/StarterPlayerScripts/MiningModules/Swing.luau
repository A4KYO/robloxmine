--!strict
-- Coup de pioche procédural sur tout le corps : combo de 3 coups, sans animation importée.

local PlayerPoses = require(script.Parent.Parent.AbyssModules.PlayerPoses)

local Swing = {}

-- Instant de la frappe (fraction de la durée), pour caler l'arc lumineux.
Swing.impact = { 0.3, 0.3, 0.46 }

local MAX_LENGTH = 0.55

-- 1 : taille diagonale depuis la droite.
local first: { PlayerPoses.Frame } = {
	{
		at = 0.3,
		ease = "out",
		pose = {
			rShoulder = { 150, -30, 40 }, rElbow = { 55, 0, 0 }, lShoulder = { 45, 0, -30 }, lElbow = { 40, 0, 0 },
			waist = { 10, -38, 0 }, neck = { -5, 28, 0 }, root = { 0, -12, 0 }, lHip = { 16, 0, 0 }, lKnee = { -20, 0, 0 },
		},
	},
	{
		at = 0.44,
		ease = "in",
		pose = {
			rShoulder = { 45, 55, -20 }, rElbow = { 8, 0, 0 }, lShoulder = { -30, 0, -38 }, lElbow = { 20, 0, 0 },
			waist = { -18, 36, 0 }, neck = { 8, -24, 0 }, root = { 0, 12, 0, 0, -0.18, 0 },
			lHip = { 30, 0, 0 }, lKnee = { -34, 0, 0 }, rHip = { -18, 0, 0 },
		},
	},
	{
		at = 0.62,
		ease = "out",
		pose = {
			rShoulder = { 22, 75, -28 }, rElbow = { 20, 0, 0 }, lShoulder = { -38, 0, -40 },
			waist = { -22, 48, 0 }, neck = { 8, -30, 0 }, root = { 0, 16, 0, 0, -0.22, 0 },
			lHip = { 30, 0, 0 }, lKnee = { -34, 0, 0 }, rHip = { -18, 0, 0 },
		},
	},
	{ at = 1, pose = {} },
}

-- 2 : revers depuis la gauche.
local second: { PlayerPoses.Frame } = {
	{
		at = 0.3,
		ease = "out",
		pose = {
			rShoulder = { 95, 82, -10 }, rElbow = { 75, 0, 0 }, lShoulder = { 20, 0, -50 }, lElbow = { 30, 0, 0 },
			waist = { 4, 42, 0 }, neck = { 0, -30, 0 }, root = { 0, 12, 0 }, rHip = { 16, 0, 0 }, rKnee = { -20, 0, 0 },
		},
	},
	{
		at = 0.44,
		ease = "in",
		pose = {
			rShoulder = { 92, -45, 22 }, rElbow = { 4, 0, 0 }, lShoulder = { 38, 0, -12 }, lElbow = { 55, 0, 0 },
			waist = { -10, -36, 0 }, neck = { 4, 24, 0 }, root = { 0, -14, 0, 0, -0.18, 0 },
			rHip = { 30, 0, 0 }, rKnee = { -34, 0, 0 }, lHip = { -18, 0, 0 },
		},
	},
	{
		at = 0.62,
		ease = "out",
		pose = {
			rShoulder = { 100, -75, 35 }, rElbow = { 10, 0, 0 }, lShoulder = { 45, 0, -8 }, lElbow = { 60, 0, 0 },
			waist = { -12, -48, 0 }, neck = { 4, 32, 0 }, root = { 0, -18, 0, 0, -0.22, 0 },
			rHip = { 30, 0, 0 }, rKnee = { -34, 0, 0 }, lHip = { -18, 0, 0 },
		},
	},
	{ at = 1, pose = {} },
}

-- 3 : élan accroupi, saut, puis coup vertical lourd.
local third: { PlayerPoses.Frame } = {
	{
		at = 0.12,
		ease = "out",
		pose = {
			rShoulder = { 60, 0, 20 }, lShoulder = { 60, 0, -20 }, waist = { -18, 0, 0 },
			root = { 0, 0, 0, 0, -0.55, 0 }, rHip = { 45, 0, 0 }, lHip = { 45, 0, 0 }, rKnee = { -80, 0, 0 }, lKnee = { -80, 0, 0 },
		},
	},
	{
		at = 0.36,
		ease = "out",
		pose = {
			rShoulder = { 188, 0, 8 }, rElbow = { 50, 0, 0 }, lShoulder = { 175, 0, -8 }, lElbow = { 55, 0, 0 },
			waist = { 28, 0, 0 }, neck = { -14, 0, 0 }, root = { 8, 0, 0, 0, 1.7, 0 },
			rHip = { 35, 0, 0 }, rKnee = { -75, 0, 0 }, lHip = { -5, 0, 0 }, lKnee = { -55, 0, 0 },
		},
	},
	{
		at = 0.5,
		ease = "in",
		pose = {
			rShoulder = { 38, 8, 0 }, lShoulder = { 38, -8, 0 }, rElbow = { 5, 0, 0 }, lElbow = { 5, 0, 0 },
			waist = { -40, 0, 0 }, neck = { 24, 0, 0 }, root = { -8, 0, 0, 0, -0.5, 0 },
			rHip = { 62, 0, 8 }, rKnee = { -70, 0, 0 }, lHip = { -14, 0, -8 }, lKnee = { -60, 0, 0 },
		},
	},
	{
		at = 0.72,
		ease = "out",
		pose = {
			rShoulder = { 18, 12, 0 }, lShoulder = { 18, -12, 0 }, rElbow = { 14, 0, 0 }, lElbow = { 14, 0, 0 },
			waist = { -48, 0, 0 }, neck = { 30, 0, 0 }, root = { -10, 0, 0, 0, -0.65, 0 },
			rHip = { 68, 0, 8 }, rKnee = { -78, 0, 0 }, lHip = { -14, 0, -8 }, lKnee = { -66, 0, 0 },
		},
	},
	{ at = 1, pose = {} },
}

local COMBO = { first, second, third }

function Swing.length(duration: number): number
	return math.min(duration, MAX_LENGTH)
end

function Swing.play(character: Model, duration: number, combo: number?)
	PlayerPoses.play(character, COMBO[combo or 1] or first, Swing.length(duration))
end

return Swing
