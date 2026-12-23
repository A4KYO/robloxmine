--!strict
-- Contour sombre (Highlight) : mon corps, mon fantôme en vol et les quelques proies les plus proches.
-- Réserve fixe : Roblox limite le nombre de Highlight et les téléphones le paient.

local Players = game:GetService("Players")

local Targets = require(script.Parent.Targets)
local Bodies = require(script.Parent.Bodies)
local Ghosts = require(script.Parent.Ghosts)
local Aim = require(script.Parent.Aim)

local MAX_ANIMALS = 8
local RANGE = 160
local PERIOD = 0.25
local COLOR = Color3.fromRGB(14, 10, 24)

local mine: Highlight
local flying: Highlight
local pool: { Highlight } = {}
local elapsed = PERIOD

type Found = { model: Model, distance: number }

local Outline = {}

local function make(name: string): Highlight
	local highlight = Instance.new("Highlight")
	highlight.Name = name
	highlight.FillTransparency = 1
	highlight.OutlineColor = COLOR
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.Enabled = false
	highlight.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return highlight
end

local function show(highlight: Highlight, adornee: Instance?, aimed: Instance?)
	if highlight.Adornee ~= adornee then
		highlight.Adornee = adornee
	end
	local enabled = adornee ~= nil and adornee.Parent ~= nil and adornee ~= aimed
	if highlight.Enabled ~= enabled then
		highlight.Enabled = enabled
	end
end

local function nearest(): { Model }
	local found: { Found } = {}
	local camera = workspace.CurrentCamera
	if camera then
		local eye = camera.CFrame.Position
		Targets.each(Players.LocalPlayer.UserId, function(target)
			local model = target.model
			if not target.possessable or not model then
				return
			end
			local distance = (target.center(0) - eye).Magnitude
			if distance < RANGE then
				table.insert(found, { model = model, distance = distance })
			end
		end)
	end
	table.sort(found, function(a: Found, b: Found)
		return a.distance < b.distance
	end)
	local models: { Model } = {}
	for i = 1, math.min(#found, MAX_ANIMALS) do
		table.insert(models, found[i].model)
	end
	return models
end

-- Un Highlight déjà posé sur une proie encore retenue ne bouge pas.
local function assign()
	local wanted = nearest()
	local free: { Highlight } = {}
	for _, highlight in pool do
		local index = table.find(wanted, highlight.Adornee :: any)
		if index then
			table.remove(wanted, index)
		else
			highlight.Adornee = nil
			table.insert(free, highlight)
		end
	end
	for i, model in wanted do
		free[i].Adornee = model
	end
end

function Outline.start()
	mine = make("HopContourCorps")
	flying = make("HopContourFantome")
	for i = 1, MAX_ANIMALS do
		pool[i] = make("HopContourProie")
	end
end

function Outline.update(dt: number)
	local aimed = Aim.target()
	local worn = Bodies.worn[Players.LocalPlayer]
	local body: Model? = nil
	if worn then
		if worn.rig then
			body = worn.rig.model
		elseif worn.ghost then
			body = worn.ghost.model
		end
	end
	show(mine, body, aimed)
	show(flying, Ghosts.localModel(), aimed)
	elapsed += dt
	if elapsed >= PERIOD then
		elapsed = 0
		assign()
	end
	for _, highlight in pool do
		show(highlight, highlight.Adornee, aimed)
	end
end

return Outline
