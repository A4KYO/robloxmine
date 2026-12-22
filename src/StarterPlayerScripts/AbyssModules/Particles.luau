--!strict
-- Petites gerbes de particules réutilisées (textures intégrées). Moins nombreuses sur téléphone.

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local QUALITY = if UserInputService.TouchEnabled then 0.5 else 1
local POOL = 4 -- points d'émission par effet

type Spec = {
	texture: string,
	count: number,
	color: Color3,
	life: { number },
	speed: { number },
	size: { number }, -- début, fin
	gravity: number,
	glow: number,
	spread: number,
}

local function spec(texture: string, count: number, color: Color3, life: { number }, speed: { number }, size: { number }, gravity: number, glow: number, spread: number?): Spec
	return { texture = texture, count = count, color = color, life = life, speed = speed, size = size, gravity = gravity, glow = glow, spread = spread or 180 }
end

local SPECS: { [string]: Spec } = {
	spark = spec("sparkles_main", 10, Color3.fromRGB(255, 230, 140), { 0.2, 0.35 }, { 14, 26 }, { 0.9, 0 }, -30, 1),
	crit = spec("sparkles_main", 24, Color3.fromRGB(255, 190, 40), { 0.3, 0.55 }, { 20, 36 }, { 1.8, 0 }, -30, 1),
	dust = spec("smoke_main", 6, Color3.fromRGB(190, 180, 170), { 0.4, 0.7 }, { 4, 9 }, { 1.2, 3 }, 1, 0, 80),
	smoke = spec("smoke_main", 10, Color3.fromRGB(120, 110, 140), { 0.5, 0.9 }, { 3, 8 }, { 2, 4.5 }, 4, 0),
	ember = spec("fire_main", 10, Color3.fromRGB(255, 140, 50), { 0.5, 1 }, { 6, 16 }, { 0.9, 0 }, -8, 1),
	fire = spec("fire_main", 4, Color3.fromRGB(255, 130, 30), { 0.35, 0.6 }, { 1, 5 }, { 7, 1 }, 6, 0.8),
	boom = spec("explosion01_core_main", 3, Color3.fromRGB(255, 170, 70), { 0.2, 0.35 }, { 0, 2 }, { 3, 8 }, 0, 0.8),
	coin = spec("sparkles_main", 14, Color3.fromRGB(255, 205, 50), { 0.5, 0.9 }, { 12, 22 }, { 1, 0.3 }, -45, 0.7, 45),
	heal = spec("sparkles_main", 14, Color3.fromRGB(110, 255, 140), { 0.6, 1 }, { 3, 7 }, { 0.8, 0 }, 6, 1, 40),
}

local Particles = {}

type Slot = { at: Attachment, emitter: ParticleEmitter }
local pools: { [string]: { Slot } } = {}
local nextSlot: { [string]: number } = {}
local holder: BasePart? = nil

local function host(): BasePart
	local part = holder
	if not part or not part.Parent then
		local created = Instance.new("Part")
		created.Name = "GouffreParticules"
		created.Anchored = true
		created.CanCollide = false
		created.CanQuery = false
		created.CanTouch = false
		created.Transparency = 1
		created.Size = Vector3.one
		created.Parent = Workspace
		holder = created
		table.clear(pools)
		return created
	end
	return part
end

local function create(effect: Spec): Slot
	local at = Instance.new("Attachment")
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Texture = `rbxasset://textures/particles/{effect.texture}.dds`
	emitter.Lifetime = NumberRange.new(effect.life[1], effect.life[2])
	emitter.Speed = NumberRange.new(effect.speed[1], effect.speed[2])
	emitter.SpreadAngle = Vector2.new(effect.spread, effect.spread)
	emitter.Acceleration = Vector3.new(0, effect.gravity, 0)
	emitter.LightEmission = effect.glow
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-120, 120)
	emitter.Transparency = NumberSequence.new(if effect.glow == 0 then 0.35 else 0, 1)
	emitter.Parent = at
	at.Parent = host()
	return { at = at, emitter = emitter }
end

-- Gerbe en un point ; `scale` agrandit les particules.
function Particles.burst(name: string, position: Vector3, count: number?, color: Color3?, scale: number?)
	local effect = SPECS[name]
	if not effect then
		return
	end
	host()
	local pool = pools[name]
	if not pool then
		pool = {}
		pools[name] = pool
	end
	local index = (nextSlot[name] or 0) % POOL + 1
	nextSlot[name] = index
	local slot = pool[index]
	if not slot then
		slot = create(effect)
		pool[index] = slot
	end
	local s = scale or 1
	slot.at.WorldPosition = position
	slot.emitter.Color = ColorSequence.new(color or effect.color)
	slot.emitter.Size = NumberSequence.new(effect.size[1] * s, effect.size[2] * s)
	slot.emitter:Emit(math.max(1, math.floor((count or effect.count) * QUALITY + 0.5)))
end

return Particles
