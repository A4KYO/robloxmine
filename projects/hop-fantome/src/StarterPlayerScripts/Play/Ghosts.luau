--!strict
-- Projectiles fantômes (affichage seulement : le serveur décide) et fin de tir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local Net = require(ReplicatedStorage.Shared.Net)
local Motion = require(ReplicatedStorage.Shared.Motion)
local Balance = require(ReplicatedStorage.Config.Balance)
local Signals = require(script.Parent.Parent:WaitForChild("Shared"):WaitForChild("Signals"))
local Me = require(script.Parent.Me)
local Targets = require(script.Parent.Targets)
local HerdView = require(script.Parent.HerdView)
local Effects = require(script.Parent.Effects)
local Camera = require(script.Parent.Camera)
local Sounds = require(script.Parent.Sounds)
local GhostModel = require(script.Parent.GhostModel)

local WHITE = Color3.fromRGB(225, 240, 255)
local SETTLE = 0.35 -- le temps que la caméra et le personnage arrivent
local LOCAL_ID = Players.LocalPlayer.UserId

type Ghost = {
	visual: GhostModel.Visual,
	userId: number,
	position: Vector3,
	direction: Vector3,
	kind: Types.ShotKind,
	speed: number,
	range: number,
	radius: number,
	travelled: number,
	bounced: boolean,
	stopped: boolean,
	age: number,
	trail: number,
}

local ghosts: { Ghost } = {}
local returning: { { visual: GhostModel.Visual, from: Vector3, to: Vector3, age: number } } = {}
local decor = RaycastParams.new()
decor.FilterType = Enum.RaycastFilterType.Include

local readyAt = 0
local inFlightUntil = 0 -- 0 : aucun tir à moi en vol
local lastOrigin = Vector3.zero
local settledAt = 0 -- fin de l'arrivée dans un nouveau corps

local Ghosts = {}

local function launch(userId: number, origin: Vector3, direction: Vector3, kind: Types.ShotKind, speed: number, range: number, radius: number)
	table.insert(ghosts, {
		visual = GhostModel.take(radius),
		userId = userId,
		position = origin,
		direction = direction.Unit,
		kind = kind,
		speed = speed,
		range = range,
		radius = radius,
		travelled = 0,
		bounced = false,
		stopped = false,
		age = 0,
		trail = 0,
	})
end

local function clear(userId: number)
	for i = #ghosts, 1, -1 do
		if ghosts[i].userId == userId then
			GhostModel.give(ghosts[i].visual)
			table.remove(ghosts, i)
		end
	end
end

local function homing(ghost: Ghost, dt: number)
	local best: Vector3? = nil
	local bestAngle = math.rad(Balance.Values.HOMING_ANGLE)
	Targets.each(ghost.userId, function(target)
		if not target.possessable then
			return
		end
		local offset = target.center(0) - ghost.position
		if offset.Magnitude < 0.1 or offset.Magnitude > ghost.range - ghost.travelled + target.radius then
			return
		end
		local angle = ghost.direction:Angle(offset)
		if angle < bestAngle then
			bestAngle = angle
			best = offset.Unit
		end
	end)
	if best then
		ghost.direction = Motion.turn(ghost.direction, best, math.rad(Balance.Values.HOMING_TURN) * dt)
	end
end

-- Avance un fantôme ; il se colle sur le premier animal ou obstacle rencontré.
local function advance(ghost: Ghost, dt: number)
	if ghost.kind == "guide" then
		homing(ghost, dt)
	end
	local distance = math.min(ghost.speed * dt, ghost.range - ghost.travelled)
	local from = ghost.position
	local to = from + ghost.direction * distance
	local fraction = 2
	Targets.each(ghost.userId, function(target)
		local t = Motion.segmentSphere(from, to, target.center(0), target.radius + ghost.radius)
		if t and t < fraction then
			fraction = t
		end
	end)
	if ghost.kind ~= "perce" and distance > 0 then
		local hit = workspace:Raycast(from, to - from, decor)
		if hit and hit.Distance / distance < fraction then
			if ghost.kind == "rebond" and not ghost.bounced then
				ghost.bounced = true
				ghost.position = hit.Position + hit.Normal * 0.2
				ghost.direction = ghost.direction - hit.Normal * 2 * ghost.direction:Dot(hit.Normal)
				ghost.travelled += hit.Distance
				Effects.flash(hit.Position, WHITE, 3)
				Sounds.play("rebond")
				return
			end
			ghost.position = hit.Position
			ghost.stopped = true
			return
		end
	end
	if fraction <= 1 then
		ghost.position = from:Lerp(to, fraction)
		ghost.stopped = true
		return
	end
	ghost.position = to
	ghost.travelled += distance
	if ghost.travelled >= ghost.range - 0.01 then
		ghost.stopped = true
	end
end

-- Tire vers `point` si la recharge le permet et qu'aucun fantôme à moi n'est en vol.
function Ghosts.fire(point: Vector3)
	local now = os.clock()
	if now < readyAt or now < settledAt or inFlightUntil > now then
		return
	end
	local player = Players.LocalPlayer
	if (player:GetAttribute("Body") or "") ~= "" and player:GetAttribute("InRun") == false then
		return -- série finie : retour à l'autel en cours
	end
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not (root and root:IsA("BasePart")) then
		return
	end
	local origin = root.Position + Vector3.new(0, 1.5, 0)
	local offset = point - origin
	if offset.Magnitude < 0.5 then
		return
	end
	local direction = offset.Unit
	local kind, range, speed, radius, cooldown = Me.shot()
	local firedAt = workspace:GetServerTimeNow()
	readyAt = now + cooldown
	inFlightUntil = now + range / speed + 1.5
	lastOrigin = origin
	Net.Fire:FireServer(origin, direction, firedAt)
	for _, turned in Motion.directions(kind, direction, Balance.Values.TRIPLE_ANGLE) do
		launch(LOCAL_ID, origin, turned, kind, speed, range, radius)
	end
	Effects.puff(origin + direction * 2, WHITE, 1.2)
	Camera.kick(3)
	Sounds.play("tir")
	Signals.Fired:Fire(cooldown)
end

local function onShot(shot: Types.ShotInfo)
	if shot.userId == LOCAL_ID then
		return
	end
	clear(shot.userId)
	local late = math.clamp(workspace:GetServerTimeNow() - shot.firedAt, 0, 0.5)
	for _, direction in shot.directions do
		launch(shot.userId, shot.origin, direction, shot.kind, shot.speed, shot.range, shot.radius)
		local ghost = ghosts[#ghosts]
		if late > 0 then
			advance(ghost, late)
		end
	end
end

local function positionOf(userId: number): Vector3?
	local player = Players:GetPlayerByUserId(userId)
	local character = if player then player.Character else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function onShotEnd(result: Types.ShotResult)
	local mine = result.userId == LOCAL_ID
	local origin = if mine then lastOrigin else positionOf(result.userId)
	local explosive = false
	for _, ghost in ghosts do
		if ghost.userId == result.userId and ghost.kind == "explosif" then
			explosive = true
		end
	end
	clear(result.userId)
	if mine then
		inFlightUntil = 0
	end
	if result.animalId and (result.result == "touche" or result.result == "devore") then
		-- Sinon la visée accroche encore l'animal où l'on vient d'entrer.
		HerdView.remove(result.animalId)
	end
	if mine and (result.result == "touche" or result.result == "echange") then
		settledAt = os.clock() + SETTLE
	end
	local at = result.position
	local chain = result.chain or 1
	local pitch = 1 + math.min(chain, 12) * 0.07
	if result.result == "touche" then
		Effects.flash(at, Color3.new(1, 1, 1), 10)
		Effects.swirl(at, WHITE, 4)
		if explosive then
			-- Tir du dragon : grosse explosion orange.
			Effects.flash(at, Color3.fromRGB(255, 150, 40), 22)
			Effects.puff(at, Color3.fromRGB(255, 90, 30), 6)
			Camera.shakeAt(at, 1)
			Sounds.play("boum", 1.3)
		end
		if mine then
			Camera.fly()
			Sounds.play("touche", pitch)
			Sounds.play("entree", pitch)
			if result.species == "elephant" then
				Camera.shakeAt(at, 1)
				Sounds.play("boum")
			end
		end
	elseif result.result == "devore" then
		Effects.flash(at, Color3.fromRGB(255, 150, 40), 40)
		Effects.puff(at, Color3.fromRGB(255, 90, 30), 8)
		Effects.swirl(at, Color3.fromRGB(255, 220, 90), 8)
		Camera.shakeAt(at, 1)
		if mine then
			Camera.kick(6)
			Sounds.play("boum", 1.2)
			Sounds.play("touche", 1 + math.min(result.count or 1, 8) * 0.1)
		end
	elseif result.result == "echange" then
		if result.partnerId then
			Targets.markSwap(result.userId, result.partnerId)
		end
		local other = positionOf(result.partnerId or result.userId)
		Effects.swirl(at, Color3.fromRGB(255, 120, 230), 5)
		if other then
			Effects.swirl(other, Color3.fromRGB(100, 220, 255), 5)
		end
		if mine then
			Camera.fly()
		end
		if mine or (at - (workspace.CurrentCamera :: Camera).CFrame.Position).Magnitude < 100 then
			Sounds.play("echange", pitch)
		end
	elseif result.result == "tropfort" then
		Effects.flash(at, Color3.fromRGB(255, 60, 60), 6)
		if origin then
			-- Le fantôme est renvoyé à l'envoyeur, avec un cadenas.
			table.insert(returning, { visual = GhostModel.take(1.4), from = at, to = origin, age = 0 })
		end
		if mine then
			GhostModel.lock(at)
			Camera.shakeAt(at, 0.5)
			Sounds.play("tropfort")
		end
	else
		Effects.puff(at, Color3.fromRGB(180, 190, 210), 2)
		if mine then
			Sounds.play("rate")
		end
	end
end

-- Mon fantôme en vol (pour son contour).
function Ghosts.localModel(): Model?
	for _, ghost in ghosts do
		if ghost.userId == LOCAL_ID then
			return ghost.visual.model
		end
	end
	return nil
end

function Ghosts.start()
	task.spawn(function()
		decor.FilterDescendantsInstances = { workspace:WaitForChild("Carte") }
	end)
	local function watch(player: Player)
		player:GetAttributeChangedSignal("InRun"):Connect(function()
			Targets.clearSwaps(player.UserId)
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		Targets.clearSwaps(player.UserId)
	end)
	Net.Shot.OnClientEvent:Connect(onShot)
	Net.ShotEnd.OnClientEvent:Connect(onShotEnd)
end

function Ghosts.update(dt: number)
	local now = os.clock()
	if inFlightUntil > 0 and now >= inFlightUntil then
		-- Le serveur n'a pas répondu : on libère le tir.
		inFlightUntil = 0
		clear(LOCAL_ID)
	end
	for i = #ghosts, 1, -1 do
		local ghost = ghosts[i]
		ghost.age += dt
		if not ghost.stopped then
			advance(ghost, dt)
			ghost.trail -= dt
			if ghost.trail <= 0 then
				ghost.trail = 0.035
				Effects.trail(ghost.position - ghost.direction * ghost.radius, ghost.radius * 2)
			end
		end
		GhostModel.place(ghost.visual, ghost.position, ghost.direction, ghost.age)
		if ghost.userId ~= LOCAL_ID and ghost.age > ghost.range / ghost.speed + 1 then
			GhostModel.give(ghost.visual)
			table.remove(ghosts, i)
		end
	end
	for i = #returning, 1, -1 do
		local back = returning[i]
		back.age += dt
		local a = back.age / 0.45
		if a >= 1 then
			Effects.puff(back.to, WHITE, 1.5)
			GhostModel.give(back.visual)
			table.remove(returning, i)
		else
			local position = back.from:Lerp(back.to, a) + Vector3.new(0, math.sin(a * math.pi) * 6, 0)
			local direction = back.from - back.to
			GhostModel.place(back.visual, position, if direction.Magnitude > 0.1 then direction.Unit else Vector3.zAxis, back.age * 8)
		end
	end
	GhostModel.update(dt)
end

return Ghosts
