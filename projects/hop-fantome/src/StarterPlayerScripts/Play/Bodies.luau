--!strict
-- Habille chaque joueur : fantôme translucide en humain, modèle d'animal quand il en possède un.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local Animals = require(ReplicatedStorage.Config.Animals)
local MeshModels = require(ReplicatedStorage.Shared.MeshModels)
local GhostModel = require(script.Parent.GhostModel)
local AnimalModel = require(script.Parent.AnimalModel)
local Rig = require(script.Parent.Rig)
local Effects = require(script.Parent.Effects)

local GHOST_TINT = Color3.fromRGB(170, 210, 255)
local GHOST_RADIUS = 2.5 -- donne un fantôme d'environ 4 studs de haut

export type Worn = {
	player: Player,
	rig: AnimalModel.Rig?,
	ghost: GhostModel.Visual?, -- maillage porté en humain (sinon personnage translucide)
	name: BillboardGui?,
	key: string, -- "espece:variante", "" en humain
	yaw: number,
	fall: number, -- vitesse de chute la plus forte depuis le dernier atterrissage
	eyes: Weld?,
	hidden: { [Instance]: { transparency: number, color: Color3? } },
	connections: { RBXScriptConnection },
	character: Model?,
	characterConnection: RBXScriptConnection?,
}

local worn: { [Player]: Worn } = {}
local onStomp: (Vector3, number) -> () = function() end

local Bodies = { worn = worn }

local function dress(entry: Worn, item: Instance)
	local animal = entry.key ~= "" or entry.ghost ~= nil -- personnage entièrement caché
	if item:IsA("BasePart") then
		if entry.hidden[item] or item.Transparency >= 1 then
			return
		end
		entry.hidden[item] = { transparency = item.Transparency, color = item.Color }
		if animal then
			item.Transparency = 1
		else
			item.Transparency = 0.45
			item.Color = item.Color:Lerp(GHOST_TINT, 0.6)
		end
	elseif item:IsA("Decal") then
		if entry.hidden[item] then
			return
		end
		entry.hidden[item] = { transparency = item.Transparency }
		item.Transparency = if animal then 1 else 0.3
	end
end

local function restore(entry: Worn)
	for _, connection in entry.connections do
		connection:Disconnect()
	end
	table.clear(entry.connections)
	for item, original in entry.hidden do
		if item:IsA("BasePart") then
			item.Transparency = original.transparency
			item.Color = original.color or item.Color
		elseif item:IsA("Decal") then
			item.Transparency = original.transparency
		end
	end
	table.clear(entry.hidden)
	local humanoid = if entry.character then entry.character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	end
	if entry.rig then
		entry.rig.model:Destroy()
		entry.rig = nil
	end
	entry.eyes = nil
	if entry.ghost then
		GhostModel.give(entry.ghost)
		entry.ghost = nil
	end
	if entry.name then
		entry.name:Destroy()
		entry.name = nil
	end
end

local function nameTag(player: Player, offset: number): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(160, 22)
	gui.StudsOffsetWorldSpace = Vector3.new(0, offset, 0)
	gui.MaxDistance = 200
	gui.AlwaysOnTop = false
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = player.DisplayName
	label.Parent = gui
	return gui
end

local function weldTo(root: BasePart, part: Part, offset: CFrame): Weld
	local weld = Instance.new("Weld")
	weld.Part0 = root
	weld.Part1 = part
	weld.C0 = offset
	part.Parent = root.Parent
	weld.Parent = part
	return weld
end

-- Deux petits yeux fantômes et le pseudo : on distingue les joueurs des animaux sauvages.
local function mark(entry: Worn, rig: AnimalModel.Rig)
	local holder: Part = AnimalModel.part("Fantome", Vector3.one * 0.2, GHOST_TINT)
	holder.Transparency = 1
	entry.eyes = weldTo(rig.root, holder, CFrame.new(0, rig.height + 1.4, 0))
	for side = -1, 1, 2 do
		local white: Part = AnimalModel.part("Oeil", Vector3.new(0.8, 1, 0.5), Color3.new(1, 1, 1))
		white.Shape = Enum.PartType.Block
		white.Material = Enum.Material.Neon
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = white
		weldTo(holder, white, CFrame.new(side * 0.55, 0, 0))
		white.Parent = rig.model
		local pupil: Part = AnimalModel.part("Pupille", Vector3.one * 0.35, Color3.fromRGB(20, 18, 40))
		pupil.Shape = Enum.PartType.Ball
		weldTo(holder, pupil, CFrame.new(side * 0.55, -0.05, -0.28))
		pupil.Parent = rig.model
	end

	nameTag(entry.player, rig.height + 3).Parent = rig.root
end

local function apply(entry: Worn)
	local character = entry.player.Character
	local body = entry.player:GetAttribute("Body")
	local variant = entry.player:GetAttribute("Variant")
	local speciesId = if type(body) == "string" and Animals.ById[body] then body else ""
	local variantId = (if type(variant) == "string" and variant ~= "" then variant else "normal") :: Types.VariantId
	local key = if speciesId ~= "" then speciesId .. ":" .. variantId else ""
	if key == entry.key and character == entry.character then
		return
	end
	local changedBody = key ~= entry.key
	restore(entry)
	entry.key = key
	entry.character = character
	if not character then
		return
	end

	if speciesId ~= "" then
		local rig = AnimalModel.build(speciesId, variantId)
		if rig then
			entry.rig = rig
			mark(entry, rig)
			local root = character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				rig.root.CFrame = root.CFrame
				if changedBody then
					Effects.puff(root.Position, rig.species.color, rig.height * 0.4)
				end
			end
			rig.model.Parent = workspace
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	elseif MeshModels.has("fantome") then
		local ghost = GhostModel.take(GHOST_RADIUS)
		entry.ghost = ghost
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		if entry.player ~= Players.LocalPlayer then
			local gui = nameTag(entry.player, 3.2)
			gui.Parent = ghost.root
			entry.name = gui
		end
		local root = character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			ghost.root.CFrame = root.CFrame
		end
	end
	for _, item in character:GetDescendants() do
		dress(entry, item)
	end
	table.insert(entry.connections, character.DescendantAdded:Connect(function(item)
		task.defer(function()
			if entry.character == character then
				dress(entry, item)
			end
		end)
	end))
end

local function add(player: Player)
	local entry: Worn = { player = player, rig = nil, ghost = nil, name = nil, key = "", yaw = 0, fall = 0, eyes = nil, hidden = {}, connections = {}, character = nil, characterConnection = nil }
	worn[player] = entry
	local function refresh()
		task.defer(function()
			if worn[player] == entry then
				apply(entry)
			end
		end)
	end
	player:GetAttributeChangedSignal("Body"):Connect(refresh)
	player:GetAttributeChangedSignal("Variant"):Connect(refresh)
	entry.characterConnection = player.CharacterAdded:Connect(refresh)
	refresh()
end

function Bodies.start(stomp: (Vector3, number) -> ())
	onStomp = stomp
	Players.PlayerAdded:Connect(add)
	Players.PlayerRemoving:Connect(function(player)
		local entry = worn[player]
		if entry then
			worn[player] = nil
			if entry.characterConnection then
				entry.characterConnection:Disconnect()
			end
			restore(entry)
		end
	end)
	for _, player in Players:GetPlayers() do
		add(player)
	end
end

function Bodies.update(dt: number)
	local now = workspace:GetServerTimeNow()
	for player, entry in worn do
		local rig = entry.rig
		local ghost = entry.ghost
		local character = entry.character
		if ghost and character then
			local root = character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				local look = root.CFrame.LookVector
				if Vector3.new(look.X, 0, look.Z).Magnitude > 0.01 then
					entry.yaw = math.atan2(-look.X, -look.Z)
				end
				local velocity = root.AssemblyLinearVelocity
				local trail = math.clamp(Vector3.new(velocity.X, 0, velocity.Z).Magnitude / 20, 0, 1)
				GhostModel.float(ghost, root.Position, entry.yaw, now, trail)
			end
			continue
		end
		if not rig or not character then
			continue
		end
		local root = character:FindFirstChild("HumanoidRootPart")
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not (root and root:IsA("BasePart") and humanoid) then
			continue
		end
		local hip = if humanoid.RigType == Enum.HumanoidRigType.R6 then 2 else humanoid.HipHeight
		local feet = root.Position - Vector3.new(0, root.Size.Y / 2 + hip, 0)
		if humanoid.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		local velocity = root.AssemblyLinearVelocity
		local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
		local airborne = math.abs(velocity.Y) > 3
		if velocity.Y < entry.fall then
			entry.fall = velocity.Y
		elseif not airborne and entry.fall < -25 then
			entry.fall = 0
			if rig.species.id == "elephant" then
				onStomp(feet, 1)
				Effects.puff(feet, Color3.fromRGB(190, 170, 140), rig.height * 0.4)
			end
		end
		local look = root.CFrame.LookVector
		if Vector3.new(look.X, 0, look.Z).Magnitude > 0.01 then
			entry.yaw = math.atan2(-look.X, -look.Z)
		end
		local offset = Rig.animate(rig, dt, now, speed, airborne)
		rig.root.CFrame = CFrame.new(feet) * CFrame.Angles(0, entry.yaw, 0) * offset
		if entry.eyes then
			entry.eyes.C0 = CFrame.new(0, rig.height + 1.4 + math.sin(now * 3 + player.UserId % 7) * 0.3, 0)
		end
	end
end

return Bodies
