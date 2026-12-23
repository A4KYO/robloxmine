--!strict
-- Petits effets visuels tirés d'une réserve : aucune création pendant l'action.

local Effects = {}

local POOL = 90
local HIDDEN = CFrame.new(0, -500, 0)

type Particle = {
	part: Part,
	busy: boolean,
	age: number,
	life: number,
	origin: Vector3,
	velocity: Vector3,
	from: number,
	to: number,
	spin: number, -- tours autour de l'axe vertical (tourbillon)
	radius: number,
}

local pool: { Particle } = {}
local cursor = 0

local function newParticle(folder: Folder): Particle
	local part = Instance.new("Part")
	part.Shape = Enum.PartType.Ball
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.CFrame = HIDDEN
	part.Parent = folder
	return { part = part, busy = false, age = 0, life = 1, origin = Vector3.zero, velocity = Vector3.zero, from = 1, to = 1, spin = 0, radius = 0 }
end

function Effects.start()
	local folder = Instance.new("Folder")
	folder.Name = "HopEffets"
	folder.Parent = workspace
	for _ = 1, POOL do
		table.insert(pool, newParticle(folder))
	end
end

local function spawn(position: Vector3, color: Color3, velocity: Vector3, from: number, to: number, life: number, spin: number?, radius: number?)
	if #pool == 0 then
		return
	end
	cursor = cursor % #pool + 1
	local p = pool[cursor]
	p.busy = true
	p.age = 0
	p.life = life
	p.origin = position
	p.velocity = velocity
	p.from = from
	p.to = to
	p.spin = spin or 0
	p.radius = radius or 0
	p.part.Color = color
	p.part.Size = Vector3.one * from
	p.part.CFrame = CFrame.new(position)
	p.part.Transparency = 0.15
end

function Effects.flash(position: Vector3, color: Color3, size: number)
	spawn(position, color, Vector3.zero, size * 0.3, size, 0.25)
end

-- Nuage de boules qui s'écartent (apparition, disparition, tir raté).
function Effects.puff(position: Vector3, color: Color3, size: number)
	for i = 1, 8 do
		local angle = i / 8 * math.pi * 2
		local velocity = Vector3.new(math.cos(angle), 0.4 + math.random() * 0.8, math.sin(angle)) * size * 3
		spawn(position, color, velocity, size * 0.55, 0.1, 0.4)
	end
end

function Effects.swirl(position: Vector3, color: Color3, radius: number)
	for i = 1, 14 do
		spawn(position + Vector3.new(0, i * 0.25 - 1, 0), color, Vector3.new(0, 7, 0), 1.1, 0.1, 0.55, 1.6 + i / 14, radius * (0.6 + i / 28))
	end
end

function Effects.trail(position: Vector3, size: number)
	spawn(position, Color3.fromRGB(200, 230, 255), Vector3.zero, size * 0.7, 0.1, 0.22)
end

function Effects.update(dt: number)
	for _, p in pool do
		if p.busy then
			p.age += dt
			local a = p.age / p.life
			if a >= 1 then
				p.busy = false
				p.part.Transparency = 1
				p.part.CFrame = HIDDEN
			else
				local position = p.origin + p.velocity * p.age
				if p.spin ~= 0 then
					local angle = p.spin * a * math.pi * 2 + p.spin * 9
					position += Vector3.new(math.cos(angle), 0, math.sin(angle)) * p.radius * (1 - a)
				end
				p.part.Size = Vector3.one * math.max(0.05, p.from + (p.to - p.from) * a)
				p.part.CFrame = CFrame.new(position)
				p.part.Transparency = 0.15 + 0.85 * a * a
			end
		end
	end
end

return Effects
