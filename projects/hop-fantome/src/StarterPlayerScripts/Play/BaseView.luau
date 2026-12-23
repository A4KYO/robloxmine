--!strict
-- Bases des joueurs : animaux exposés sur leurs socles, entrée dans ma base, collecte.
-- Décor seulement : ni cibles de tir (Targets ne lit que HerdView et Bodies), ni contour.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Base = require(ReplicatedStorage.Config.Base)
local Zones = require(ReplicatedStorage.Config.Zones)
local MeshModels = require(ReplicatedStorage.Shared.MeshModels)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Signals = require(script.Parent.Parent:WaitForChild("Shared"):WaitForChild("Signals"))
local AnimalModel = require(script.Parent.AnimalModel)
local BaseSigns = require(script.Parent.BaseSigns)
local Camera = require(script.Parent.Camera)
local Effects = require(script.Parent.Effects)
local Rig = require(script.Parent.Rig)
local Sounds = require(script.Parent.Sounds)
local Specs = require(script.Parent.Specs)

local SHOW, HIDE = 150, 175 -- distance à la caméra, avec marge pour ne pas clignoter
local ANIMATE = 60
local TAG = 9 -- distance à mon personnage
local BUILDS_PER_FRAME = 2
local MOVES_PER_FRAME = 6 -- modèles affichés ou cachés
local MAX_SPARE = 16
local PERIOD = 0.25
local PORCH = 7 -- devant l'entrée, où le serveur dépose le joueur
local JUMP = 20 -- déplacement en une image : c'est une téléportation

-- Place d'un animal : largeur (entre deux socles, écart de 5,6) et longueur (entre le mur et l'allée).
local MAX_WIDTH, MAX_LENGTH = 5.3, 5
local NORMAL_SHARE = 0.88 -- le reste est réservé aux XXL

type Resident = {
	key: string,
	species: Types.Species,
	variant: Types.VariantId,
	factor: number,
	frame: CFrame, -- repère des pieds
	rig: AnimalModel.Rig?,
}
type View = BaseSigns.Owner & {
	animals: string,
	residents: { [number]: Resident },
}

local views: { [Player]: View } = {}
local dirty: { [Player]: boolean } = {}
local spare: { { key: string, rig: AnimalModel.Rig } } = {}
local bounds: { [string]: { low: Vector3, high: Vector3 } } = {}
local folder = Instance.new("Folder")
folder.Name = "HopResidents"

local elapsed = PERIOD
local inside = false
local lastPosition: Vector3? = nil

local BaseView = {}

-- Boîte de l'animal à l'échelle 1, selon le modèle réellement affiché.
local function boundsOf(species: Types.Species): (Vector3, Vector3)
	local known = bounds[species.id]
	if known then
		return known.low, known.high
	end
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	if MeshModels.has(species.id) then
		low, high = MeshModels.bounds(species.id)
	else
		local plan = Specs[species.id]
		for _, piece in if plan then plan.pieces else {} do
			local rot = piece.rot * (math.pi / 180)
			local turn = CFrame.fromOrientation(rot.X, rot.Y, rot.Z)
			local x, y, z = turn.XVector * piece.size.X, turn.YVector * piece.size.Y, turn.ZVector * piece.size.Z
			local half = (x:Abs() + y:Abs() + z:Abs()) / 2
			low = low:Min((piece.pos - half) * species.height)
			high = high:Max((piece.pos + half) * species.height)
		end
	end
	bounds[species.id] = { low = low, high = high }
	return low, high
end

-- Réduction à appliquer au modèle, et recul qui le centre sur son socle.
local function fit(species: Types.Species, variant: Types.VariantId): (number, number)
	local low, high = boundsOf(species)
	local size = high - low
	local info = Balance.VariantById[variant]
	local scale = if info then info.scale else 1
	local share = if variant == "geant" then 1 else NORMAL_SHARE
	local room = math.min(Base.DISPLAY_HEIGHT / size.Y, MAX_WIDTH / size.X, MAX_LENGTH / size.Z) * share
	local final = math.min(scale, room)
	return final / scale, -(low.Z + high.Z) / 2 * final
end

local function drop(resident: Resident)
	local rig = resident.rig
	if not rig then
		return
	end
	resident.rig = nil
	BaseSigns.tag(rig, false)
	rig.model.Parent = nil
	table.insert(spare, { key = resident.key, rig = rig })
	if #spare > MAX_SPARE then
		local oldest = table.remove(spare, 1)
		if oldest then
			oldest.rig.model:Destroy()
		end
	end
end

local function clear(player: Player)
	local view = views[player]
	if view then
		views[player] = nil
		for _, resident in view.residents do
			drop(resident)
		end
	end
end

local function sync(player: Player)
	local index = player:GetAttribute("BaseIndex")
	if not player.Parent or type(index) ~= "number" or index < 1 or index > Base.COUNT then
		clear(player)
		return
	end
	local slots, list = player:GetAttribute("BaseSlots"), player:GetAttribute("BaseAnimals")
	local animals = if type(list) == "string" then list else ""
	local view: View = views[player] or { player = player :: Player, index = index, slots = Base.START_SLOTS, animals = "", residents = {} }
	views[player] = view
	view.slots = if type(slots) == "number" then slots else Base.START_SLOTS
	if view.animals == animals and view.index == index then
		return
	end
	view.animals = animals
	view.index = index
	-- Les animaux déjà là changent seulement de socle.
	local old: { [string]: Resident } = {}
	for _, resident in view.residents do
		old[resident.key] = resident
	end
	local residents: { [number]: Resident } = {}
	for slot, key in string.split(animals, ",") do
		local speciesId, variant = string.match(key, "^(%a+):(%a+)$")
		local species = if speciesId then Animals.ById[speciesId] else nil
		if not species or not variant or slot > Base.MAX_SLOTS then
			continue
		end
		local kind = variant :: Types.VariantId
		local factor, shift = fit(species, kind)
		local frame = Base.origin(index) * Base.pedestal(slot) * CFrame.new(0, Base.PEDESTAL_TOP, shift)
		local resident: Resident = old[key]
			or { key = key, species = species, variant = kind, factor = factor, frame = frame, rig = nil :: AnimalModel.Rig? }
		old[key] = nil
		resident.frame = frame
		if resident.rig then
			resident.rig.root.CFrame = frame
		end
		residents[slot] = resident
	end
	view.residents = residents
	for _, resident in old do
		drop(resident)
	end
end

local function take(resident: Resident): AnimalModel.Rig?
	for i, item in spare do
		if item.key == resident.key then
			table.remove(spare, i)
			return item.rig
		end
	end
	return nil
end

local function build(resident: Resident): AnimalModel.Rig?
	local rig = AnimalModel.build(resident.species.id, resident.variant, resident.factor)
	if rig then
		-- Jusqu'à 96 animaux : pas de lumière dynamique, la teinte et le reflet suffisent.
		local light = rig.body:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = false
		end
	end
	return rig
end

local function animals(dt: number, eye: CFrame, body: Vector3?)
	local now = workspace:GetServerTimeNow()
	local builds, moves = 0, 0
	for _, view in views do
		for _, resident in view.residents do
			local offset = resident.frame.Position - eye.Position
			local distance = offset.Magnitude
			local rig = resident.rig
			local shown = rig ~= nil and rig.model.Parent ~= nil
			if shown and rig and distance > HIDE then
				if moves < MOVES_PER_FRAME then
					moves += 1
					rig.model.Parent = nil
				end
				continue
			elseif not shown then
				if distance > SHOW or moves >= MOVES_PER_FRAME then
					continue
				end
				if not rig then
					rig = take(resident)
				end
				if not rig then
					if builds >= BUILDS_PER_FRAME then
						continue
					end
					builds += 1
					rig = build(resident)
				end
				if not rig then
					continue
				end
				moves += 1
				resident.rig = rig
				rig.root.CFrame = resident.frame
				rig.model.Parent = folder
			end
			if rig then
				BaseSigns.tag(rig, body ~= nil and (resident.frame.Position - body).Magnitude < TAG)
				-- Au repos, l'animation ne déplace pas la racine.
				if distance < ANIMATE and offset:Dot(eye.LookVector) > -5 then
					Rig.animate(rig, dt, now, 0, false)
				end
			end
		end
	end
end

local function contains(index: number, position: Vector3, margin: number): boolean
	local at = Base.origin(index):PointToObjectSpace(position)
	return math.abs(at.X) <= Base.WIDTH / 2 + margin and -at.Z >= -PORCH - margin and -at.Z <= Base.DEPTH + margin
end

-- Suit mon personnage : dans ma base ou non, et caméra bien tournée après une téléportation.
local function follow(position: Vector3?)
	local player = Players.LocalPlayer
	local mine = views[player]
	local before = lastPosition
	lastPosition = position
	local now = mine ~= nil and position ~= nil and contains(mine.index, position, if inside then 2 else 0)
	if now ~= inside then
		inside = now
		BaseSigns.setInside(inside)
		Signals.InBase:Fire(inside)
	end
	if not position or not before or (position - before).Magnitude < JUMP or (player:GetAttribute("Body") or "") ~= "" then
		return
	end
	if inside and mine then
		Camera.face(Base.origin(mine.index).LookVector)
	elseif ((position - Zones.SPAWN) * Vector3.new(1, 0, 1)).Magnitude < 14 then
		Camera.face(Vector3.zAxis)
	end
end

local function rootPosition(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position else nil
end

local function collected()
	local position = rootPosition()
	if position then
		Effects.swirl(position, Color3.fromRGB(255, 208, 50), 3)
		Effects.puff(position, Color3.fromRGB(80, 220, 255), 1.6)
	end
	Sounds.play("touche", 1.2)
	task.delay(0.12, Sounds.play, "touche", 1.5)
end

local function watch(player: Player)
	dirty[player] = true
	for _, name in { "BaseIndex", "BaseSlots", "BaseAnimals" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			dirty[player] = true
		end)
	end
end

function BaseView.start()
	folder.Parent = workspace
	BaseSigns.start()
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player: Player)
		dirty[player] = nil
		clear(player)
	end)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Net.BaseCollected.OnClientEvent:Connect(collected)
end

function BaseView.update(dt: number)
	-- Les attributs d'une même mise à jour sont lus ensemble.
	for player in dirty do
		sync(player)
	end
	table.clear(dirty)
	local position = rootPosition()
	follow(position)
	local camera = workspace.CurrentCamera
	if camera then
		animals(dt, camera.CFrame, position)
	end
	elapsed += dt
	if elapsed >= PERIOD then
		elapsed = 0
		local owners: { [number]: BaseSigns.Owner } = {}
		for _, view in views do
			owners[view.index] = view
		end
		BaseSigns.refresh(owners, views[Players.LocalPlayer], position)
	end
end

return BaseView
