--!strict
-- Effets ponctuels : ondes de choc, fissures, éclats, foudre et pièces qui volent vers le joueur.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Danger = require(script.Parent.Danger)
local Feel = require(script.Parent.Feel)
local Models = require(script.Parent.Models)
local Particles = require(script.Parent.Particles)

local player = Players.LocalPlayer

local MAX_CRACKS = 8
local MAX_COINS = 40
local GOLD = Color3.fromRGB(255, 205, 50)
local ROCK = Color3.fromRGB(110, 100, 120)
local BOLT = Color3.fromRGB(150, 230, 255)

type Coin = { part: BasePart, velocity: Vector3, age: number, floor: number }

local SHINE = Color3.fromRGB(255, 244, 170)

local Impacts = {}

local folder = Instance.new("Folder")
folder.Name = "GouffreEffets"
folder.Parent = Workspace
Impacts.folder = folder

local cracks: { Model } = {}
local coins: { Coin } = {}
local last = os.clock()

-- Pièce temporaire qui s'anime puis disparaît.
local function fade(part: BasePart, time: number, goal: { [string]: any })
	TweenService:Create(part, TweenInfo.new(time, Enum.EasingStyle.Quad), goal):Play()
	task.delay(time, part.Destroy, part)
end

local function wave(pos: Vector3, radius: number, color: Color3)
	local anchor = Models.part(folder, Vector3.one * 0.1, color)
	anchor.Transparency = 1
	anchor.CFrame = CFrame.new(pos + Vector3.new(0, 0.2, 0))
	local ring = Danger.ring(anchor, radius * 0.3, 1.4, color)
	TweenService:Create(ring, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
		Radius = radius * 1.15,
		InnerRadius = radius * 1.1,
		Transparency = 1,
	}):Play()
	task.delay(0.3, anchor.Destroy, anchor)
end

-- Éclats projetés en cloche.
function Impacts.shards(pos: Vector3, color: Color3, count: number, size: number, material: Enum.Material?)
	for _ = 1, count do
		local shard = Models.part(folder, Vector3.one * size, color, nil, material or Enum.Material.Neon)
		local start = pos + Vector3.new(0, 1.5, 0)
		shard.CFrame = CFrame.new(start) * CFrame.Angles(math.random() * 3, math.random() * 3, 0)
		local angle = math.random() * math.pi * 2
		local reach = 2 + math.random() * size * 6
		local goal = start + Vector3.new(math.cos(angle) * reach, math.random() * 4 - 1, math.sin(angle) * reach)
		fade(shard, 0.45, { CFrame = CFrame.new(goal) * CFrame.Angles(3, 2, 1), Size = Vector3.one * 0.1, Transparency = 0.6 })
	end
end

local function crack(pos: Vector3, radius: number)
	local model = Instance.new("Model")
	for i = 1, 6 do
		local angle = i * math.pi / 3 + math.random() * 0.6
		local length = radius * (0.35 + math.random() * 0.4)
		local direction = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local line = Models.part(model, Vector3.new(0.3, 0.05, length), Color3.fromRGB(25, 18, 30))
		local middle = pos + Vector3.new(0, 0.07, 0) + direction * length / 2
		line.CFrame = CFrame.lookAt(middle, middle + direction)
		TweenService:Create(line, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.5), { Transparency = 1 }):Play()
	end
	model.Parent = folder
	table.insert(cracks, model)
	if #cracks > MAX_CRACKS then
		(table.remove(cracks, 1) :: Model):Destroy()
	end
	task.delay(2, function()
		local index = table.find(cracks, model)
		if index then
			table.remove(cracks, index)
			model:Destroy()
		end
	end)
end

-- Un coup annoncé tombe.
function Impacts.land(pos: Vector3, radius: number, rock: boolean)
	wave(pos, radius, Color3.fromRGB(255, 190, 120))
	Particles.burst("dust", pos + Vector3.new(0, 0.5, 0), 4 + math.floor(radius / 2), nil, radius / 8)
	if radius >= 7 or rock then
		Impacts.shards(pos, ROCK, math.min(8, math.floor(radius / 2) + 2), 0.7, Enum.Material.Slate)
		crack(pos, radius)
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		local near = 1 - (root.Position - pos).Magnitude / (radius + 28)
		if near > 0 then
			Feel.shake(math.min(0.9, radius / 14) * near)
		end
	end
end

function Impacts.boom(pos: Vector3, radius: number)
	local ball = Models.part(folder, Vector3.one * radius * 0.5, Color3.fromRGB(255, 165, 50), "ball", Enum.Material.Neon)
	ball.CFrame = CFrame.new(pos + Vector3.new(0, 1, 0))
	ball.Transparency = 0.25
	fade(ball, 0.3, { Size = Vector3.one * radius * 1.8, Transparency = 1 })
	wave(pos, radius, Color3.fromRGB(255, 220, 150))
	Particles.burst("boom", pos + Vector3.new(0, 1.5, 0), nil, nil, radius / 8)
	Particles.burst("ember", pos + Vector3.new(0, 1, 0), 16)
	Particles.burst("smoke", pos + Vector3.new(0, 1, 0), 8, nil, radius / 7)
end

local function bolt(from: Vector3, to: Vector3, width: number, transparency: number, color: Color3)
	local length = (to - from).Magnitude
	if length > 0.1 then
		local part = Models.part(folder, Vector3.new(width, width, length), color, nil, Enum.Material.Neon)
		part.Transparency = transparency
		part.CFrame = CFrame.lookAt(from:Lerp(to, 0.5), to)
		fade(part, 0.25, { Transparency = 1, Size = Vector3.new(0.05, 0.05, length) })
	end
end

-- Foudre : segments brisés, cœur blanc et halo.
function Impacts.chain(points: { Vector3 })
	local up = Vector3.new(0, 2, 0)
	for index = 1, #points - 1 do
		local a, b = points[index] + up, points[index + 1] + up
		local from = a
		for step = 1, 4 do
			local to = a:Lerp(b, step / 4)
			if step < 4 then
				to += Vector3.new(math.random() * 2.4 - 1.2, math.random() * 2.4 - 1.2, math.random() * 2.4 - 1.2)
			end
			bolt(from, to, 0.25, 0, Color3.new(1, 1, 1))
			bolt(from, to, 0.9, 0.6, BOLT)
			from = to
		end
		Particles.burst("spark", b, 8, BOLT)
	end
end

-- Butin : les pièces jaillissent puis volent vers le joueur.
function Impacts.coins(pos: Vector3, count: number)
	for _ = 1, math.min(count, MAX_COINS - #coins) do
		local part = Models.part(folder, Vector3.new(0.12, 0.9, 0.9), GOLD, "disc")
		part.Reflectance = 0.15
		local angle = math.random() * math.pi * 2
		local speed = 6 + math.random() * 9
		part.CFrame = CFrame.new(pos)
		table.insert(coins, {
			part = part,
			velocity = Vector3.new(math.cos(angle) * speed, 20 + math.random() * 14, math.sin(angle) * speed),
			age = -math.random() * 0.15,
			floor = pos.Y - 1,
		})
	end
end

function Impacts.step()
	local now = os.clock()
	local dt = math.min(0.05, now - last)
	last = now
	if #coins == 0 then
		return
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	for index = #coins, 1, -1 do
		local coin = coins[index]
		coin.age += dt
		local position = coin.part.CFrame.Position
		local done = coin.age > 1.6
		if coin.age < 0.55 then
			coin.velocity -= Vector3.new(0, 80 * dt, 0)
			position += coin.velocity * dt
			if position.Y < coin.floor then
				position = Vector3.new(position.X, coin.floor, position.Z)
				coin.velocity *= Vector3.new(0.7, -0.5, 0.7)
			end
		elseif root and root:IsA("BasePart") then
			local toward = root.Position - position
			local step = (25 + (coin.age - 0.55) * 160) * dt
			if toward.Magnitude <= step + 1 then
				done = true
				Particles.burst("spark", root.Position, 3, GOLD, 0.6)
			else
				position += toward.Unit * step
			end
		else
			done = true
		end
		if done then
			coin.part:Destroy()
			table.remove(coins, index)
		else
			local spin = coin.age * 12
			coin.part.CFrame = CFrame.new(position) * CFrame.Angles(0, spin, 0.25)
			coin.part.Color = GOLD:Lerp(SHINE, math.max(0, math.sin(spin)) ^ 6) -- éclat à chaque tour
		end
	end
end

function Impacts.clear()
	for _, coin in coins do
		coin.part:Destroy()
	end
	table.clear(coins)
	for _, model in cracks do
		model:Destroy()
	end
	table.clear(cracks)
end

return Impacts
