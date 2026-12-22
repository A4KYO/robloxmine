--!strict
-- Effets dans le monde : cercles annoncés, projectiles, chiffres, foudre, explosions, éclats.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Parent.Ui.Theme)
local Widgets = require(script.Parent.Parent.Ui.Widgets)
local Models = require(script.Parent.Models)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local Fx = {}

local RED = Color3.fromRGB(255, 45, 45)
local FLAT = CFrame.Angles(0, 0, math.pi / 2)
local MAX_NUMBERS = 18

type Warning = {
	outer: BasePart,
	inner: BasePart,
	ball: BasePart?,
	pos: Vector3,
	from: Vector3?,
	radius: number,
	start: number,
	lands: number,
	owner: string?,
	arc: boolean,
}

local warnings: { Warning } = {}
local numbers = 0

local folder = Instance.new("Folder")
folder.Name = "GouffreEffets"
folder.Parent = Workspace

-- Pièce temporaire qui s'anime puis disparaît.
local function fade(part: BasePart, time: number, goal: { [string]: any })
	TweenService:Create(part, TweenInfo.new(time, Enum.EasingStyle.Quad), goal):Play()
	task.delay(time, part.Destroy, part)
end

local function disc(pos: Vector3, diameter: number, height: number, transparency: number, color: Color3): BasePart
	local part = Models.part(folder, Vector3.new(0.15, diameter, diameter), color, "disc", Enum.Material.Neon)
	part.Transparency = transparency
	part.CFrame = CFrame.new(pos + Vector3.new(0, height, 0)) * FLAT
	return part
end

-- Cercle de danger qui se remplit jusqu'à `lands` (heures serveur).
function Fx.warn(pos: Vector3, radius: number, start: number, lands: number, from: Vector3?, color: Color3?, owner: string?)
	local ball: BasePart? = nil
	if from then
		-- Venu du plafond : un rocher. Sinon, le tir d'un mage.
		local rock = (from - pos).Unit.Y > 0.99
		ball = if rock
			then Models.part(folder, Vector3.one * 5, Color3.fromRGB(125, 115, 135), "ball", Enum.Material.Slate)
			else Models.part(folder, Vector3.one * 1.8, color or Color3.fromRGB(230, 90, 255), "ball", Enum.Material.Neon)
		ball.CFrame = CFrame.new(from)
	end
	table.insert(warnings, {
		outer = disc(pos, radius * 2, 0.1, 0.72, color or RED),
		inner = disc(pos, 0.1, 0.2, 0.4, color or RED),
		ball = ball,
		pos = pos,
		from = from,
		radius = radius,
		start = start,
		lands = lands,
		owner = owner,
		arc = from ~= nil and (from - pos).Unit.Y <= 0.99,
	})
end

local function destroyWarning(warning: Warning)
	warning.outer:Destroy()
	warning.inner:Destroy()
	if warning.ball then
		warning.ball:Destroy()
	end
end

-- Le monstre est battu : ses coups annoncés disparaissent.
function Fx.cancel(owner: string)
	for index = #warnings, 1, -1 do
		if warnings[index].owner == owner then
			destroyWarning(warnings[index])
			table.remove(warnings, index)
		end
	end
end

function Fx.step()
	local now = Workspace:GetServerTimeNow()
	for index = #warnings, 1, -1 do
		local warning = warnings[index]
		local t = math.clamp((now - warning.start) / math.max(0.05, warning.lands - warning.start), 0, 1)
		local diameter = math.max(0.1, warning.radius * 2 * t)
		warning.inner.Size = Vector3.new(0.15, diameter, diameter)
		local ball, from = warning.ball, warning.from
		if ball and from then
			local height = if warning.arc then 48 * t * (1 - t) else 0
			ball.CFrame = CFrame.new(from:Lerp(warning.pos, t) + Vector3.new(0, height, 0))
		end
		if now >= warning.lands then
			local flash = disc(warning.pos, warning.radius * 2, 0.3, 0.2, Color3.fromRGB(255, 190, 120))
			fade(flash, 0.22, { Transparency = 1 })
			destroyWarning(warning)
			table.remove(warnings, index)
		end
	end
end

-- Texte qui monte au-dessus d'un point.
function Fx.text(pos: Vector3, text: string, color: Color3, size: number)
	if numbers >= MAX_NUMBERS then
		return
	end
	numbers += 1
	local anchor = Models.part(folder, Vector3.one * 0.1, color)
	anchor.Transparency = 1
	anchor.CFrame = CFrame.new(pos + Vector3.new(math.random() * 2 - 1, 3, math.random() * 2 - 1))
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(size * 6, size + 6)
	gui.AlwaysOnTop = true
	gui.Adornee = anchor
	local label = Widgets.label(gui, { text = text, size = UDim2.fromScale(1, 1), color = color, maxSize = size })
	label.Font = Theme.font
	gui.Parent = playerGui
	TweenService:Create(gui, TweenInfo.new(0.7, Enum.EasingStyle.Quad), { StudsOffsetWorldSpace = Vector3.new(0, 3, 0) }):Play()
	task.delay(0.7, function()
		numbers -= 1
		gui:Destroy()
		anchor:Destroy()
	end)
end

-- Foudre : segments en zigzag entre les points.
function Fx.chain(points: { Vector3 })
	local up = Vector3.new(0, 2, 0)
	for index = 1, #points - 1 do
		local a, b = points[index] + up, points[index + 1] + up
		local middle = a:Lerp(b, 0.5) + Vector3.new(math.random() * 3 - 1.5, math.random() * 2, math.random() * 3 - 1.5)
		for _, segment in { { a, middle }, { middle, b } } do
			local from, to = segment[1], segment[2]
			local length = (to - from).Magnitude
			if length > 0.1 then
				local bolt = Models.part(folder, Vector3.new(0.35, 0.35, length), Color3.fromRGB(150, 230, 255), nil, Enum.Material.Neon)
				bolt.CFrame = CFrame.lookAt(from:Lerp(to, 0.5), to)
				fade(bolt, 0.25, { Transparency = 1, Size = Vector3.new(0.05, 0.05, length) })
			end
		end
	end
end

function Fx.boom(pos: Vector3, radius: number)
	local ball = Models.part(folder, Vector3.one * radius * 0.5, Color3.fromRGB(255, 165, 50), "ball", Enum.Material.Neon)
	ball.CFrame = CFrame.new(pos + Vector3.new(0, 1, 0))
	fade(ball, 0.3, { Size = Vector3.one * radius * 2, Transparency = 1 })
end

-- Éclats qui giclent (mort d'un monstre, pièces de la météorite).
function Fx.shards(pos: Vector3, color: Color3, count: number, size: number)
	for _ = 1, count do
		local shard = Models.part(folder, Vector3.one * size, color, nil, Enum.Material.Neon)
		local start = pos + Vector3.new(0, 1.5, 0)
		shard.CFrame = CFrame.new(start) * CFrame.Angles(math.random() * 3, math.random() * 3, 0)
		local angle = math.random() * math.pi * 2
		local reach = 2 + math.random() * size * 6
		local goal = start + Vector3.new(math.cos(angle) * reach, math.random() * 4 - 1, math.sin(angle) * reach)
		fade(shard, 0.45, { CFrame = CFrame.new(goal) * CFrame.Angles(3, 2, 1), Size = Vector3.one * 0.1, Transparency = 0.6 })
	end
end

function Fx.clear()
	for _, warning in warnings do
		destroyWarning(warning)
	end
	table.clear(warnings)
end

return Fx
