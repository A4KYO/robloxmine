--!strict
-- Poses procédurales des monstres : fonctions pures (nombres seulement, testables hors Roblox).
-- Décalages en fractions de la taille, angles en radians, face vers -Z, +rx lève un bras devant.

export type Offset = {
	x: number, y: number, z: number,
	rx: number, ry: number, rz: number,
	k: number, -- échelle de l'os
	h: number, -- hauteur de l'os (clignement)
}
export type Pose = {
	root: Offset,
	pivot: number, -- hauteur du centre de rotation du corps
	squash: number, -- hauteur ; la largeur compense
	grow: number,
	fade: number, -- 0 visible, 1 invisible
	bones: { [string]: Offset },
}
export type Input = {
	time: number,
	move: number, -- vitesse réelle, 0..1
	stride: number, -- phase de marche, avance avec la distance
	turn: number, -- -1..1
	windup: number, -- progression 0..1, -1 hors préparation
	strike: number, -- secondes depuis le coup
	hurt: number, -- secondes depuis la blessure
	spawn: number, -- secondes depuis l'apparition
	death: number, -- secondes depuis la mort, -1 vivant
	slam: boolean, -- roi : écrasement (sinon rugissement)
}

local Poses = {}

local BONES = { "body", "head", "eyes", "wing_l", "wing_r", "arm_l", "arm_r", "leg_l", "leg_r", "orb", "lid" }
local SPAWN = 0.7
local STRIKE = 0.55
local HURT = 0.25

local sin, cos, abs, min, max, pi = math.sin, math.cos, math.abs, math.min, math.max, math.pi

local function clamp(v: number): number
	return max(0, min(1, v))
end

-- Arrive en dépassant un peu puis revient.
local function backOut(q: number): number
	local u = q - 1
	return 1 + u * u * (2.7 * u + 1.7)
end

local function offset(): Offset
	return { x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0, k = 1, h = 1 }
end

local function reset(o: Offset)
	o.x, o.y, o.z, o.rx, o.ry, o.rz, o.k, o.h = 0, 0, 0, 0, 0, 0, 1, 1
end

function Poses.new(): Pose
	local bones: { [string]: Offset } = {}
	for _, name in BONES do
		bones[name] = offset()
	end
	return { root = offset(), pivot = 0, squash = 1, grow = 1, fade = 0, bones = bones }
end

function Poses.duration(kind: string): number
	return if kind == "coffre" then 0.8 elseif kind == "roi" then 0.9 else 0.6
end

type Kind = (Pose, Input, number, number) -> () -- pose, entrée, montée de préparation, ressort du coup

-- Ressort amorti après le relâchement : 1 puis rebonds.
local function spring(s: number): number
	return if s >= STRIKE then 0 else math.exp(-7 * s) * cos(s * 22) * (1 - s / STRIKE)
end

local kinds: { [string]: Kind } = {}

function kinds.blob(p: Pose, i: Input, wind: number, hit: number)
	local t, a = i.time, i.move
	local hop = abs(sin(i.stride * 0.5))
	p.squash = 1 + sin(t * 3) * 0.04 + (hop - 0.45) * 0.4 * a - 0.45 * wind + 0.5 * hit
	p.root.y = hop * 0.35 * a + max(0, hit) * 0.3
	p.root.z = -max(0, hit) * 0.2
	p.root.x = sin(t * 55) * 0.02 * wind
	if t % 3.7 < 0.12 then
		p.bones.eyes.h = 0.15
	end
end

function kinds.chauve(p: Pose, i: Input, wind: number, hit: number)
	local t = i.time
	local flap = sin(t * (16 + 10 * wind)) * (0.7 - 0.3 * wind)
	p.pivot = 1.1
	p.bones.wing_l.rz = -flap - 0.6 * wind
	p.bones.wing_r.rz = flap + 0.6 * wind
	p.bones.head.ry = sin(t * 1.1) * 0.2
	p.root.y = sin(t * 3) * 0.1
	p.root.rz = i.turn * 0.45
	p.root.rx = -0.3 * i.move + 0.5 * wind - 0.6 * max(0, hit)
	p.root.z = 0.5 * wind - 0.6 * max(0, hit)
end

function kinds.mage(p: Pose, i: Input, wind: number, hit: number)
	local t = i.time
	local bones = p.bones
	p.root.y = 0.14 + sin(t * 2.5) * 0.06 + 0.08 * wind
	bones.body.rz = sin(t * 1.3) * 0.05
	bones.body.rx = -0.2 * i.move + 0.12 * wind - 0.2 * max(0, hit)
	bones.head.ry = sin(t * 0.8) * 0.3 * (1 - wind)
	bones.arm_l.rx = sin(t * 2) * 0.1 + 1.6 * wind
	bones.arm_l.rz = -0.3 * wind
	bones.arm_r.y = 0.2 * wind
	bones.arm_r.rx = 0.25 * wind - 0.9 * hit
	bones.orb.y = sin(t * 4) * 0.02
	bones.orb.ry = t * 2 % (2 * pi)
	bones.orb.k = 1 + 1.3 * wind - 0.3 * max(0, hit)
end

local function stone(p: Pose, i: Input, wind: number, hit: number)
	local t, a, bones = i.time, i.move, p.bones
	local swing = sin(i.stride)
	p.root.y = abs(cos(i.stride)) * 0.05 * a
	bones.body.y = sin(t * 2) * 0.012
	bones.body.rz = swing * 0.09 * a
	bones.head.ry = sin(t * 0.7) * 0.3 * (1 - a)
	bones.leg_l.rx = swing * 0.65 * a
	bones.leg_r.rx = -swing * 0.65 * a
	bones.arm_l.rx = -swing * 0.5 * a
	bones.arm_r.rx = swing * 0.5 * a
	local breathe = sin(t * 2) * 0.05
	bones.arm_l.rz = -breathe
	bones.arm_r.rz = breathe
	local slam = i.slam
	-- Après la préparation, les bras retombent en 0,1 s.
	local release = if i.strike < 0.1 then 1 - i.strike / 0.1 else 0
	local raise = max(wind, release)
	if slam then
		local arms = 2.7 * raise - (if i.strike >= 0.1 then hit * 0.9 else 0) + (if i.strike < STRIKE then 0.5 * (1 - release) * max(0, hit) else 0)
		bones.arm_l.rx += arms
		bones.arm_r.rx += arms
		bones.body.rx = 0.28 * wind - 0.4 * max(0, hit)
		bones.head.rx = 0.2 * wind
		p.squash = 1 - 0.22 * max(0, hit) + 0.06 * wind
	else
		bones.arm_l.rz -= 1.5 * raise
		bones.arm_r.rz += 1.5 * raise
		bones.arm_l.rx += 0.7 * raise
		bones.arm_r.rx += 0.7 * raise
		bones.head.rx = 0.55 * raise
		bones.body.rx = 0.15 * raise
		p.root.y += max(0, hit) * 0.18
		p.squash = 1 + 0.1 * raise - 0.1 * max(0, -hit)
	end
	if wind > 0.85 then
		p.root.x = sin(t * 60) * 0.012
	end
end
kinds.golem = stone
kinds.roi = stone

function kinds.coffre(p: Pose, i: Input)
	if i.hurt < HURT then
		local env = 1 - i.hurt / HURT
		p.root.rz = sin(i.hurt * 60) * 0.16 * env
		p.bones.lid.rx = abs(sin(i.hurt * 40)) * 0.35 * env
		p.root.y = 0.12 * env
	end
end

local function dead(p: Pose, kind: string, d: number)
	local u = clamp(d / Poses.duration(kind))
	local bones = p.bones
	p.fade = clamp((u - 0.6) / 0.4)
	if kind == "blob" then
		p.squash = 1 - 0.8 * clamp(u * 2.2)
	elseif kind == "chauve" then
		p.root.y = -1.05 * u * u
		p.root.rz = u * 7
		p.root.rx = u * 2
		bones.wing_l.rz, bones.wing_r.rz = -u, u
	elseif kind == "mage" then
		p.root.rx = pi / 2 * clamp(u * 1.6) ^ 2
		bones.orb.y = 0.7 * u
		bones.orb.k = if u < 0.7 then 1 + 2.5 * u else max(0.05, (1 - u) * 9)
	elseif kind == "coffre" then
		bones.lid.rx = 2.1 * backOut(clamp(u * 2.5))
		p.squash = 1 - 0.25 * sin(clamp(u * 3) * pi)
	else
		-- Le golem se disloque : chaque morceau part en arc puis retombe.
		local arc = 1.6 * u - 2.6 * u * u
		local limbs: { [string]: number } = { arm_l = -1, arm_r = 1, leg_l = -0.5, leg_r = 0.5 }
		for name, way in limbs do
			local bone = bones[name]
			local leg = string.sub(name, 1, 3) == "leg"
			bone.x = way * 0.8 * u
			bone.y = if leg then -0.1 * u else arc - 0.2 * u
			bone.rz = way * 3 * u
			bone.rx = 1.5 * u
		end
		bones.head.y = arc - 0.35 * u
		bones.head.z = -0.5 * u
		bones.head.rx = -3 * u
		bones.body.y = -0.3 * u * u
		bones.body.rx = -0.6 * u
	end
end

function Poses.compute(kind: string, i: Input, p: Pose): Pose
	reset(p.root)
	for _, bone in p.bones do
		reset(bone)
	end
	p.pivot, p.squash, p.grow, p.fade = 0, 1, 1, 0

	if i.death >= 0 then
		p.pivot = if kind == "chauve" then 1.1 else 0
		dead(p, kind, i.death)
		return p
	end

	local wind = 0
	if i.windup >= 0 then
		local q = clamp(i.windup * 1.35)
		wind = 1 - (1 - q) * (1 - q)
	end
	local hit = if i.windup >= 0 or i.strike >= STRIKE then 0 else spring(i.strike)
	local animate = kinds[kind] or kinds.blob
	animate(p, i, wind, hit)

	if i.hurt < HURT then
		local env = 1 - i.hurt / HURT
		p.root.z += 0.14 * env
		p.root.rx += 0.16 * env
		p.root.x += sin(i.hurt * 75) * 0.05 * env
		p.squash *= 1 - 0.1 * env
	end
	if i.spawn < SPAWN then
		local q = clamp(i.spawn / SPAWN)
		p.root.y -= 1 - backOut(q)
		p.root.ry = (1 - q) * (1 - q) * 2 * pi
		p.grow = 0.35 + 0.65 * backOut(q)
	end
	return p
end

return Poses
