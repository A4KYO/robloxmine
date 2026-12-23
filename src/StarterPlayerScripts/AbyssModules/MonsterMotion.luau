--!strict
-- Animation d'un monstre : préparation et coup, pas au sol, application de la pose.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Feel = require(script.Parent.Feel)
local Fx = require(script.Parent.Fx)
local Particles = require(script.Parent.Particles)
local Poses = require(script.Parent.Poses)
local Rig = require(script.Parent.Rig)

export type Monster = {
	config: Instance,
	kind: string,
	size: number,
	model: Model,
	rig: Rig.Rig,
	pose: Poses.Pose,
	input: Poses.Input,
	position: Vector3,
	yaw: number,
	phase: number,
	spawned: number,
	hurtAt: number,
	windupAt: number?,
	strikeAt: number,
	diedAt: number?,
	steps: number, -- pas déjà marqués au sol
	tint: number, -- teinte appliquée (évite de réécrire les couleurs)
	fade: number,
	see: number, -- translucidité quand il cache le personnage (hors fondu de mort)
	bar: BillboardGui,
	fill: Frame,
}

local Motion = {}

local RED = Color3.fromRGB(255, 60, 50)
local WHITE = Color3.new(1, 1, 1)
local DUST = Color3.fromRGB(190, 180, 170)

local function number(config: Instance, name: string, fallback: number): number
	local value = config:GetAttribute(name)
	return if type(value) == "number" then value else fallback
end

-- Préparation puis coup, d'après le seul booléen Windup.
function Motion.attacks(monster: Monster, name: string, now: number)
	local input = monster.input
	if monster.config:GetAttribute("Windup") == true then
		if not monster.windupAt then
			monster.windupAt = now
			input.slam = monster.kind ~= "roi"
		end
		local stats = Abyss.Monsters[monster.kind]
		local enraged = number(monster.config, "Health", 1) < number(monster.config, "MaxHealth", 1) / 2
		local duration = (if stats then stats.windup else 1) * (if enraged then 0.85 else 1)
		input.windup = math.clamp((now - (monster.windupAt :: number)) / duration, 0, 1)
		-- Le roi n'écrase que si le cercle est le sien ; sinon il rugit (rochers, renforts).
		if monster.kind == "roi" and Fx.owns(name) then
			input.slam = true
		end
	else
		if monster.windupAt then
			monster.windupAt = nil
			monster.strikeAt = now
			Particles.burst("dust", monster.position, 6, DUST, monster.size / 4)
		end
		input.windup = -1
	end
end

-- Poussière à chaque pas ; le roi fait trembler la caméra quand il est proche.
function Motion.footsteps(monster: Monster)
	local count = math.floor(monster.input.stride / (if monster.kind == "blob" then 2 * math.pi else math.pi))
	if count == monster.steps then
		return
	end
	monster.steps = count
	local heavy = monster.kind == "golem" or monster.kind == "roi"
	if monster.input.move < 0.4 or not (heavy or monster.kind == "blob") then
		return
	end
	Particles.burst("dust", monster.position, if heavy then 5 else 3, DUST, monster.size / 6)
	local camera = Workspace.CurrentCamera
	if monster.kind == "roi" and camera then
		local near = 1 - (camera.CFrame.Position - monster.position).Magnitude / 60
		if near > 0 then
			Feel.shake(0.4 * near)
		end
	end
end

-- Pose de l'instant, teinte et fondu ; les pièces à déplacer s'ajoutent à `parts`.
function Motion.animate(monster: Monster, now: number, parts: { BasePart }, frames: { CFrame })
	local pose = Poses.compute(monster.kind, monster.input, monster.pose)
	local base = CFrame.new(monster.position) * CFrame.Angles(0, monster.yaw, 0)
	Rig.apply(monster.rig, base, pose, parts, frames)
	if math.abs(pose.fade - monster.fade) > 0.04 then
		monster.fade = pose.fade
		Rig.fade(monster.rig, pose.fade)
	end
	-- Blanc bref à la blessure, rouge qui monte pendant la préparation (par paliers).
	local tint = 0
	if now - monster.hurtAt < 0.09 and not monster.diedAt then
		tint = -1
	elseif monster.input.windup >= 0 then
		tint = math.ceil((0.35 + 0.65 * monster.input.windup) * 8) / 8 * 0.65
	end
	if tint ~= monster.tint then
		monster.tint = tint
		Rig.tint(monster.rig, if tint < 0 then WHITE else RED, math.abs(tint))
	end
end

return Motion
