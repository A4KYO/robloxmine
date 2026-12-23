--!strict
-- Textes, cadenas et achat de socle posés sur les bases (le serveur ne construit que les pièces).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Config.Balance)
local Base = require(ReplicatedStorage.Config.Base)
local MeshModels = require(ReplicatedStorage.Shared.MeshModels)
local Net = require(ReplicatedStorage.Shared.Net)
local Signals = require(script.Parent.Parent:WaitForChild("Shared"):WaitForChild("Signals"))
local AnimalModel = require(script.Parent.AnimalModel)
local Effects = require(script.Parent.Effects)
local Sounds = require(script.Parent.Sounds)

-- Le dossier « Ui » a le même nom que son script : on le cherche par classe.
local function uiFolder(): Instance
	local scripts = script.Parent.Parent :: Instance
	while true do
		for _, child in scripts:GetChildren() do
			if child:IsA("Folder") and child.Name == "Ui" then
				return child
			end
		end
		scripts.ChildAdded:Wait()
	end
end
local ui = uiFolder()
local load = require :: any
local Format = load(ui:WaitForChild("Format"))
local Theme = load(ui:WaitForChild("Theme"))
local Widgets = load(ui:WaitForChild("Widgets"))

export type Owner = { player: Player, index: number, slots: number }

type Site = {
	index: number,
	names: { TextLabel },
	pots: { TextLabel }, -- réserve, sous le nom
	open: boolean, -- fronton effacé : je suis dans cette base
	locks: { [number]: Instance },
	colors: { [BasePart]: Color3 }, -- couleur d'origine des socles assombris
}

local DARK = Color3.fromRGB(30, 24, 44)
local LOCK_SCALE = 1.1
local LOCKS_PER_REFRESH = 8

local sites: { [number]: Site } = {}
local folder = Instance.new("Folder")
folder.Name = "HopBases"
local prompt = Instance.new("ProximityPrompt")
local seller: Part -- repère du prochain socle à acheter
local priceGui: BillboardGui
local price: TextLabel
local buying = false
local lockBudget = 0

local BaseSigns = {}

-- Repère droit et invisible : les socles et la dalle sont des cylindres couchés.
local function anchor(name: string, at: CFrame): Part
	local part: Part = AnimalModel.part(name, Vector3.one * 0.2, DARK)
	part.Transparency = 1
	part.Anchored = true
	part.CFrame = at
	part.Parent = folder
	return part
end

local function billboard(name: string, size: UDim2, height: number, distance: number): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = name
	gui.Size = size
	gui.StudsOffsetWorldSpace = Vector3.new(0, height, 0)
	gui.MaxDistance = distance
	gui.LightInfluence = 0
	return gui
end

local function line(parent: Instance, y: number, height: number, color: Color3): TextLabel
	return Widgets.label(parent, { size = UDim2.fromScale(1, height), position = UDim2.fromScale(0, y), maxSize = 60, body = true, color = color })
end

local function write(label: TextLabel, text: string)
	if label.Text ~= text then
		label.Text = text
	end
end

-- 1,6 -> « 1,6 » ; 1234 -> « 1 234 ».
local function perMinute(rate: number): string
	return `+{if rate < 10 then Format.decimal(rate) else Format.number(rate)} / min`
end

-- Étiquette d'un animal exposé ; elle reste sur le modèle quand il est réutilisé.
function BaseSigns.tag(rig: AnimalModel.Rig, visible: boolean)
	local gui = rig.root:FindFirstChild("Etiquette") :: BillboardGui?
	if not gui then
		if not visible then
			return
		end
		local made = billboard("Etiquette", UDim2.new(3, 40, 1.1, 14), rig.height + 1.2, 50)
		local info = Balance.VariantById[rig.variant]
		local suffix = if info and info.name ~= "" then ` {info.name}` else ""
		line(made, 0, 0.52, Theme.text).Text = rig.species.name .. suffix
		line(made, 0.5, 0.48, Theme.cyan).Text = perMinute(Base.income(`{rig.species.id}:{rig.variant}`))
		made.Parent = rig.root
		gui = made
	end
	if gui and gui.Enabled ~= visible then
		gui.Enabled = visible
	end
end

local function nameSign(site: Site, sign: BasePart)
	-- Écrit sur les deux grandes faces, quelle que soit l'orientation de la pièce.
	local faces = if sign.Size.X < sign.Size.Z
		then { Enum.NormalId.Left, Enum.NormalId.Right }
		else { Enum.NormalId.Front, Enum.NormalId.Back }
	for _, face in faces do
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Nom"
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 30
		gui.LightInfluence = 0
		gui.MaxDistance = 160
		local label: TextLabel = Widgets.label(gui, { size = UDim2.fromScale(0.92, 0.54), position = UDim2.fromScale(0.04, 0.04), maxSize = 100 })
		table.insert(site.names, label)
		local pot: TextLabel = Widgets.label(gui, { size = UDim2.fromScale(0.92, 0.34), position = UDim2.fromScale(0.04, 0.6), maxSize = 100, body = true, color = Theme.gold })
		table.insert(site.pots, pot)
		gui.Parent = sign
	end
end

local function socleFrame(index: number, slot: number): CFrame
	return Base.origin(index) * Base.pedestal(slot) * CFrame.new(0, Base.PEDESTAL_TOP, 0)
end

local function padlock(index: number, slot: number): Instance
	local at = socleFrame(index, slot) * CFrame.new(0, 0.3, 0)
	local model = Instance.new("Model")
	model.Name = "Cadenas"
	local data = if MeshModels.has("icone_cadenas") then MeshModels.model("icone_cadenas") else nil
	if data then
		local scale = Vector3.one * LOCK_SCALE
		for _, spec in data.parts do
			local part = MeshModels.clone(spec, scale)
			if part then
				part.Anchored = true
				part.CFrame = at * MeshModels.placement(spec, scale)
				part.Parent = model
			end
		end
	else
		local holder = anchor("Repere", at)
		holder.Parent = model
		local gui = billboard("Cadenas", UDim2.fromScale(2, 2), 1, 60)
		line(gui, 0, 1, Theme.text).Text = "🔒"
		gui.Parent = holder
	end
	model.Parent = folder
	return model
end

local function dim(site: Site, socle: Instance, dark: boolean)
	local parts = socle:GetDescendants()
	table.insert(parts, socle)
	for _, part in parts do
		if part:IsA("BasePart") then
			local color = site.colors[part]
			if dark and not color then
				site.colors[part] = part.Color
				part.Color = part.Color:Lerp(DARK, 0.6)
			elseif not dark and color then
				site.colors[part] = nil
				part.Color = color
			end
		end
	end
end

local function drawLocks(site: Site, base: Instance, owner: Owner?)
	for slot = 1, Base.MAX_SLOTS do
		local locked = owner ~= nil and slot > owner.slots
		local lock = site.locks[slot]
		if locked == (lock ~= nil) then
			continue
		end
		local socle = base:FindFirstChild(`Socle_{slot}`)
		if not socle or (locked and lockBudget <= 0) then
			continue
		end
		dim(site, socle, locked)
		if lock then
			site.locks[slot] = nil
			lock:Destroy()
			if owner and owner.player == Players.LocalPlayer then
				Effects.puff(socleFrame(site.index, slot).Position + Vector3.new(0, 1.2, 0), Theme.gold, 2)
				Sounds.play("rebond", 0.8)
			end
		else
			lockBudget -= 1
			site.locks[slot] = padlock(site.index, slot)
		end
	end
end

local function drawPot(site: Site, owner: Owner?)
	local text = ""
	if owner then
		local amount, rate, full = BaseSigns.pot(owner.player)
		if rate <= 0 then
			text = if owner.player == Players.LocalPlayer then "Possède des animaux !" else "Pas encore d'animal"
		elseif full then
			text = `Réserve pleine : {Format.number(amount)}`
		else
			text = `{Format.number(amount)} âme{if amount >= 2 then "s" else ""}  •  {perMinute(rate)}`
		end
	end
	for _, label in site.pots do
		write(label, text)
	end
end

-- Réserve d'un joueur : âmes, âmes par minute, pleine ou non.
function BaseSigns.pot(player: Player): (number, number, boolean)
	local pot, rate = player:GetAttribute("BasePot"), player:GetAttribute("BaseRate")
	local amount = if type(pot) == "number" then pot else 0
	local flow = if type(rate) == "number" then rate else 0
	return amount, flow, flow > 0 and amount >= Base.capacity(flow)
end

local inside = false -- le bouton d'achat ne s'affiche que dans ma base

function BaseSigns.setInside(value: boolean)
	inside = value
end

local function drawPrompt(bases: Instance, mine: Owner?)
	local cost = if mine then Base.slotCost(mine.slots) else nil
	local forSale = mine ~= nil and cost ~= nil and bases:FindFirstChild(`Base_{mine.index}`) ~= nil
	seller.Parent = if forSale then folder else nil
	prompt.Enabled = forSale and inside and not buying and Players.LocalPlayer:GetAttribute("InRun") ~= true
	if forSale and mine and cost then
		seller.CFrame = socleFrame(mine.index, mine.slots + 1) * CFrame.new(0, 1.4, 0)
		local text = `{Format.number(cost)} âmes`
		write(price, text)
		if prompt.ObjectText ~= text then
			prompt.ObjectText = text
		end
	end
end

local function buy()
	if buying then
		return
	end
	buying = true
	prompt.Enabled = false
	local ok, done, message = pcall(function(): (any, any)
		return Net.BuySlot:InvokeServer()
	end)
	buying = false
	if not ok then
		Signals.Toast:Fire("alerte", "Achat impossible pour le moment, réessaie.")
		return
	end
	if type(message) == "string" then
		Signals.Toast:Fire(if done == true then "bien" else "alerte", message)
	end
	Sounds.play(if done == true then "touche" else "tropfort", 1.2)
end

function BaseSigns.start()
	folder.Parent = workspace
	prompt.Name = "AcheterSocle"
	prompt.ActionText = "Débloquer ce socle"
	prompt.KeyboardKeyCode = Enum.KeyCode.F
	prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
	prompt.HoldDuration = 0.35
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(buy)
	seller = anchor("Vente", CFrame.identity)
	seller.Parent = nil
	prompt.Parent = seller
	priceGui = billboard("Prix", UDim2.new(4, 40, 1, 12), 2, 60)
	price = line(priceGui, 0, 1, Theme.gold)
	priceGui.Parent = seller
	-- Le bouton d'achat affiche déjà le prix.
	prompt.PromptShown:Connect(function()
		priceGui.Enabled = false
	end)
	prompt.PromptHidden:Connect(function()
		priceGui.Enabled = true
	end)
end

-- Dans une base, son fronton passerait entre la caméra et moi : il s'efface, chez moi seulement.
local function clearView(site: Site, lintel: Instance, position: Vector3?)
	local open = false
	if position then
		local at = Base.origin(site.index):PointToObjectSpace(position)
		open = math.abs(at.X) <= Base.WIDTH / 2 and -at.Z > 1 and -at.Z <= Base.DEPTH + 2
	end
	if open == site.open then
		return
	end
	site.open = open
	for _, item in lintel:GetDescendants() do
		if item:IsA("BasePart") then
			item.LocalTransparencyModifier = if open then 1 else 0
		elseif item:IsA("SurfaceGui") then
			item.Enabled = not open
		end
	end
end

-- Appelé quelques fois par seconde : chaque pièce est habillée dès qu'elle arrive.
function BaseSigns.refresh(owners: { [number]: Owner }, mine: Owner?, position: Vector3?)
	local bases = workspace:FindFirstChild("Bases")
	if not bases then
		return
	end
	lockBudget = LOCKS_PER_REFRESH
	for index = 1, Base.COUNT do
		local base = bases:FindFirstChild(`Base_{index}`)
		if not base then
			continue
		end
		local site: Site = sites[index] or { index = index, names = {}, pots = {}, open = false, locks = {}, colors = {} }
		sites[index] = site
		local lintel = base:FindFirstChild("Fronton")
		local sign = if lintel then lintel:FindFirstChild("Pancarte") else nil
		if #site.names == 0 and sign and sign:IsA("BasePart") then
			nameSign(site, sign)
		end
		if lintel then
			clearView(site, lintel, position)
		end
		local owner = owners[index]
		local title = if not owner then "Base libre" elseif owner == mine then "Ta base" else `Base de {owner.player.DisplayName}`
		for _, label in site.names do
			write(label, title)
		end
		drawPot(site, owner)
		drawLocks(site, base, owner)
	end
	drawPrompt(bases, mine)
end

return BaseSigns
