--!strict
-- Cercles de danger annoncés et projectiles : anneau net au rayon exact, remplissage, pulsation finale.

local Workspace = game:GetService("Workspace")

local Models = require(script.Parent.Models)
local Particles = require(script.Parent.Particles)

local RED = Color3.fromRGB(255, 45, 45)
local FLAT = CFrame.Angles(0, 0, math.pi / 2)
local LYING = CFrame.Angles(math.pi / 2, 0, 0) -- axe des adornements vers le haut
local ROCK = Color3.fromRGB(125, 115, 135)
local MAGIC = Color3.fromRGB(230, 90, 255)

type Warning = {
	outer: BasePart,
	inner: BasePart,
	ring: CylinderHandleAdornment,
	ball: BasePart?,
	light: PointLight?,
	pos: Vector3,
	from: Vector3?,
	radius: number,
	start: number,
	lands: number,
	owner: string?,
	arc: boolean,
	smoke: number, -- prochaine bouffée derrière un rocher
}

local Danger = {}

local warnings: { Warning } = {}

local function disc(parent: Instance, pos: Vector3, diameter: number, height: number, transparency: number, color: Color3): BasePart
	local part = Models.part(parent, Vector3.new(0.12, diameter, diameter), color, "disc", Enum.Material.Neon)
	part.Transparency = transparency
	part.CFrame = CFrame.new(pos + Vector3.new(0, height, 0)) * FLAT
	return part
end

-- Anneau plat (aussi utilisé pour les ondes de choc).
function Danger.ring(adornee: BasePart, radius: number, width: number, color: Color3): CylinderHandleAdornment
	local ring = Instance.new("CylinderHandleAdornment")
	ring.Adornee = adornee
	ring.CFrame = adornee.CFrame:Inverse() * CFrame.new(adornee.CFrame.Position + Vector3.new(0, 0.12, 0)) * LYING
	ring.Height = 0.12
	ring.Radius = radius
	ring.InnerRadius = math.max(0, radius - width)
	ring.Color3 = color
	ring.Parent = adornee
	return ring
end

-- Traînée lumineuse derrière un tir de mage.
local function trail(ball: BasePart, color: Color3)
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.new(0, 0.8, 0), Vector3.new(0, -0.8, 0)
	top.Parent, bottom.Parent = ball, ball
	local line = Instance.new("Trail")
	line.Attachment0, line.Attachment1 = top, bottom
	line.Lifetime = 0.3
	line.LightEmission = 1
	line.FaceCamera = true
	line.Color = ColorSequence.new(color)
	line.Transparency = NumberSequence.new(0.1, 1)
	line.WidthScale = NumberSequence.new(1, 0)
	line.Parent = ball
end

function Danger.add(folder: Instance, pos: Vector3, radius: number, start: number, lands: number, from: Vector3?, color: Color3?, owner: string?)
	local ball: BasePart? = nil
	local light: PointLight? = nil
	local arc = false
	if from then
		-- Venu du plafond : un rocher. Sinon, le tir d'un mage.
		local rock = (from - pos).Unit.Y > 0.99
		arc = not rock
		local made = if rock
			then Models.part(folder, Vector3.one * 5, ROCK, "ball", Enum.Material.Slate)
			else Models.part(folder, Vector3.one * 1.8, color or MAGIC, "ball", Enum.Material.Neon)
		made.CFrame = CFrame.new(from)
		if not rock then
			trail(made, color or MAGIC)
			local lamp = Instance.new("PointLight")
			lamp.Color = color or MAGIC
			lamp.Range = 10
			lamp.Brightness = 0.5
			lamp.Parent = made
			light = lamp
		end
		ball = made
	end
	local outer = disc(folder, pos, radius * 2, 0.08, 0.76, color or RED)
	table.insert(warnings, {
		outer = outer,
		inner = disc(folder, pos, 0.1, 0.14, 0.5, color or RED),
		ring = Danger.ring(outer, radius, 0.4, color or RED),
		ball = ball,
		light = light,
		pos = pos,
		from = from,
		radius = radius,
		start = start,
		lands = lands,
		owner = owner,
		arc = arc,
		smoke = 0,
	})
end

local function destroy(warning: Warning)
	warning.outer:Destroy() -- l'anneau est son enfant
	warning.inner:Destroy()
	if warning.ball then
		warning.ball:Destroy()
	end
end

-- Y a-t-il un cercle en cours lancé par ce monstre ?
function Danger.owns(owner: string): boolean
	for _, warning in warnings do
		if warning.owner == owner then
			return true
		end
	end
	return false
end

function Danger.cancel(owner: string)
	for index = #warnings, 1, -1 do
		if warnings[index].owner == owner then
			destroy(warnings[index])
			table.remove(warnings, index)
		end
	end
end

-- `landed` est appelé quand un coup tombe.
function Danger.step(landed: (Vector3, number, boolean) -> ())
	local now = Workspace:GetServerTimeNow()
	for index = #warnings, 1, -1 do
		local warning = warnings[index]
		local t = math.clamp((now - warning.start) / math.max(0.05, warning.lands - warning.start), 0, 1)
		local diameter = math.max(0.1, warning.radius * 2 * t)
		warning.inner.Size = Vector3.new(0.12, diameter, diameter)
		-- Dernier quart : le cercle clignote et l'anneau s'épaissit vers l'intérieur.
		local pulse = if t > 0.72 then math.abs(math.sin(now * 22)) else 0
		warning.outer.Transparency = 0.76 - 0.22 * pulse
		warning.ring.InnerRadius = math.max(0, warning.radius - 0.4 - 0.5 * pulse)
		local ball, from = warning.ball, warning.from
		if ball and from then
			local height = if warning.arc then 48 * t * (1 - t) else 0
			local position = from:Lerp(warning.pos, t) + Vector3.new(0, height, 0)
			ball.CFrame = CFrame.new(position) * CFrame.Angles(now * 4, now * 3, 0)
			if not warning.arc and now >= warning.smoke then
				warning.smoke = now + 0.12
				Particles.burst("dust", position, 2, ROCK, 1.2)
			end
		end
		if now >= warning.lands then
			destroy(warning)
			table.remove(warnings, index)
			landed(warning.pos, warning.radius, from ~= nil and not warning.arc)
		end
	end
end

function Danger.clear()
	for _, warning in warnings do
		destroy(warning)
	end
	table.clear(warnings)
end

return Danger
