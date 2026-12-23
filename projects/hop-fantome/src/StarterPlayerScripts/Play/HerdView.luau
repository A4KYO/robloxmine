--!strict
-- Dessine les animaux sauvages à partir des données du serveur.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local Net = require(ReplicatedStorage.Shared.Net)
local Motion = require(ReplicatedStorage.Shared.Motion)
local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local AnimalModel = require(script.Parent.AnimalModel)
local Rig = require(script.Parent.Rig)
local Effects = require(script.Parent.Effects)

local NEAR, FAR = 250, 450
local BUILDS_PER_FRAME = 4
local POP_TIME = 0.35

export type Entry = {
	state: Types.AnimalState,
	species: Types.Species,
	scale: number,
	rig: AnimalModel.Rig?,
	yaw: number,
	pop: number, -- 0..POP_TIME depuis l'apparition
}

local entries: { [number]: Entry } = {}
local spare: { [string]: { AnimalModel.Rig } } = {}
local folder = Instance.new("Folder")
folder.Name = "HopAnimaux"

local movedParts: { BasePart } = {}
local movedFrames: { CFrame } = {}
local frame = 0

local HerdView = { entries = entries }

local function release(entry: Entry)
	local rig = entry.rig
	if not rig then
		return
	end
	entry.rig = nil
	AnimalModel.setFrozen(rig, false)
	rig.model.Parent = nil
	local key = rig.species.id .. ":" .. rig.variant
	local list = spare[key] or {}
	spare[key] = list
	if #list < 8 then
		table.insert(list, rig)
	else
		rig.model:Destroy()
	end
end

local function acquire(entry: Entry): (AnimalModel.Rig?, boolean)
	local list = spare[entry.species.id .. ":" .. entry.state.variant]
	local rig = if list then table.remove(list) else nil
	if rig then
		return rig, false
	end
	return AnimalModel.build(entry.species.id, entry.state.variant), true
end

local function upsert(state: Types.AnimalState, announce: boolean)
	local species = Animals.ById[state.species]
	if not species then
		return
	end
	local old = entries[state.id]
	if old and old.state.species == state.species and old.state.variant == state.variant then
		if state.leg.t0 >= old.state.leg.t0 - 0.001 or state.frozenUntil > old.state.frozenUntil then
			old.state = state
		end
		return
	end
	if old then
		release(old)
	end
	local info = Balance.VariantById[state.variant]
	local scale = if info then info.scale else 1
	local direction = state.leg.to - state.leg.from
	entries[state.id] = {
		state = state,
		species = species,
		scale = scale,
		rig = nil,
		yaw = math.atan2(-direction.X, -direction.Z),
		pop = if announce then 0 else POP_TIME,
	}
	if announce then
		local at = Motion.center(species, scale, state.leg, workspace:GetServerTimeNow())
		Effects.puff(at, Color3.fromRGB(255, 255, 255), species.height * scale * 0.35)
	end
end

-- Retire un animal (aussi appelé dès que mon tir l'a pris, sans attendre la mise à jour du troupeau).
local function remove(id: number)
	local entry = entries[id]
	if not entry then
		return
	end
	local rig = entry.rig
	if rig then
		Effects.puff(rig.root.Position + Vector3.new(0, rig.height * 0.5, 0), entry.species.color, rig.height * 0.4)
	end
	release(entry)
	entries[id] = nil
end

HerdView.remove = remove

function HerdView.start()
	folder.Parent = workspace
	-- Tant que l'instantané n'est pas arrivé, on retient ce que les mises à jour ont déjà dit.
	local seen: { [number]: boolean } = {}
	local loading = true
	Net.Herd.OnClientEvent:Connect(function(update: Types.HerdUpdate)
		for _, id in update.remove do
			if loading then
				seen[id] = true
			end
			remove(id)
		end
		for _, state in update.upsert do
			if loading then
				seen[state.id] = true
			end
			upsert(state, not loading)
		end
	end)
	while loading do
		local ok, result = pcall(function()
			return Net.GetHerd:InvokeServer()
		end)
		if ok and type(result) == "table" then
			for _, state in result :: { Types.AnimalState } do
				if not seen[state.id] then
					upsert(state, false)
				end
			end
			loading = false
		else
			task.wait(1)
		end
	end
end

local function turnToward(yaw: number, wanted: number, alpha: number): number
	local delta = (wanted - yaw + math.pi) % (math.pi * 2) - math.pi
	return yaw + delta * alpha
end

function HerdView.update(dt: number)
	frame += 1
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	local now = workspace:GetServerTimeNow()
	local builds = 0
	table.clear(movedParts)
	table.clear(movedFrames)

	for id, entry in entries do
		local leg = entry.state.leg
		local position = Motion.position(leg, now)
		local distance = (position - eye).Magnitude
		if distance > FAR then
			release(entry)
			continue
		end
		local fresh = false
		if not entry.rig then
			local key = entry.species.id .. ":" .. entry.state.variant
			local pooled = spare[key] ~= nil and #spare[key] > 0
			if not pooled and builds >= BUILDS_PER_FRAME then
				continue
			end
			local rig, built = acquire(entry)
			if not rig then
				continue
			end
			builds += if built then 1 else 0
			entry.rig = rig
			rig.root.CFrame = CFrame.new(position) * CFrame.Angles(0, entry.yaw, 0)
			rig.model.Parent = folder
			fresh = true
		end
		local rig = entry.rig :: AnimalModel.Rig
		local near = distance < NEAR
		-- Les animaux lointains ne sont replacés qu'une image sur quatre.
		if not fresh and not near and (frame + id) % 4 ~= 0 and entry.pop >= POP_TIME then
			continue
		end
		local frozen = entry.state.frozenUntil > now
		AnimalModel.setFrozen(rig, frozen)

		local direction = leg.to - leg.from
		local flat = Vector3.new(direction.X, 0, direction.Z)
		local moving = not frozen and now < leg.t1 and flat.Magnitude > 0.1
		if moving then
			entry.yaw = turnToward(entry.yaw, math.atan2(-flat.X, -flat.Z), math.min(1, dt * 8))
		end
		local offset = CFrame.identity
		if near and not frozen then
			local speed = if moving then flat.Magnitude / math.max(0.05, leg.t1 - leg.t0) else 0
			offset = Rig.animate(rig, dt, now, speed, position.Y > 1.5)
		end
		if entry.pop < POP_TIME then
			entry.pop += dt
			-- Sort du sol avec un petit rebond.
			local a = math.clamp(entry.pop / POP_TIME, 0, 1)
			local back = 1 + 2.7 * (a - 1) ^ 3 + 1.7 * (a - 1) ^ 2
			offset = CFrame.new(0, -(1 - back) * rig.height, 0) * offset
		end
		table.insert(movedParts, rig.root)
		table.insert(movedFrames, CFrame.new(position) * CFrame.Angles(0, entry.yaw, 0) * offset)
	end

	if #movedParts > 0 then
		workspace:BulkMoveTo(movedParts, movedFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return HerdView
