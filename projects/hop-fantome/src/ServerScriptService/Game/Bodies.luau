--!strict
-- Le personnage Roblox sert de corps : propriétés, téléportations et contrôle de cohérence.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animals = require(ReplicatedStorage.Config.Animals)
local Zones = require(ReplicatedStorage.Config.Zones)

local Bodies = {}

local HUMAN_SPEED, HUMAN_JUMP = 20, 50
local GRACE = 1.2 -- après une téléportation du serveur
local CHECK_EVERY = 0.25

type Track = { character: Model, position: Vector3, budget: number, graceUntil: number }
local tracks: { [Player]: Track } = {}
local elapsed = 0

function Bodies.parts(player: Player): (Model?, Humanoid?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return nil, nil, nil
	end
	return character, humanoid, root
end

-- Hauteur du centre de la racine au-dessus des pieds.
local function rootHeight(humanoid: Humanoid, root: BasePart): number
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		return 3
	end
	return humanoid.HipHeight + root.Size.Y / 2
end

function Bodies.feet(player: Player): Vector3?
	local _, humanoid, root = Bodies.parts(player)
	if not humanoid or not root then
		return nil
	end
	return root.Position - Vector3.new(0, rootHeight(humanoid, root), 0)
end

-- `speciesId` nil : fantôme humain. HipHeight n'est jamais modifié.
function Bodies.apply(player: Player, speciesId: string?)
	local _, humanoid = Bodies.parts(player)
	if not humanoid then
		return
	end
	local species = if speciesId then Animals.ById[speciesId] else nil
	humanoid.UseJumpPower = true
	humanoid.WalkSpeed = if species then species.walkSpeed else HUMAN_SPEED
	humanoid.JumpPower = if species then species.jumpPower else HUMAN_JUMP
end

local function move(player: Player, target: CFrame)
	local character, _, root = Bodies.parts(player)
	if not character or not root then
		return
	end
	root.AssemblyLinearVelocity = Vector3.zero
	character:PivotTo(target)
	tracks[player] = { character = character, position = target.Position, budget = 0, graceUntil = os.clock() + GRACE }
end

-- Place les pieds du joueur sur `feet` (au sol, ou en altitude pour les volants).
function Bodies.teleport(player: Player, feet: Vector3, look: Vector3?)
	local _, humanoid, root = Bodies.parts(player)
	if not humanoid or not root then
		return
	end
	local x = math.clamp(feet.X, -Zones.HALF_WIDTH + 3, Zones.HALF_WIDTH - 3)
	local z = math.clamp(feet.Z, -Zones.MANOR_DEPTH + 3, Zones.List[#Zones.List].z1 - 3)
	local position = Vector3.new(x, math.max(feet.Y, 0) + rootHeight(humanoid, root) + 0.2, z)
	local facing = look or root.CFrame.LookVector
	local flat = Vector3.new(facing.X, 0, facing.Z)
	if flat.Magnitude < 0.01 then
		flat = Vector3.zAxis
	end
	move(player, CFrame.lookAt(position, position + flat.Unit))
end

function Bodies.toAltar(player: Player)
	move(player, CFrame.lookAt(Zones.SPAWN, Zones.SPAWN + Vector3.zAxis))
end

-- Contrôle tolérant : le client gère sa physique, on refuse seulement les bonds absurdes.
function Bodies.step(dt: number, players: { Player })
	elapsed += dt
	if elapsed < CHECK_EVERY then
		return
	end
	local span = elapsed
	elapsed = 0
	local now = os.clock()
	for _, player in players do
		local character, humanoid, root = Bodies.parts(player)
		if not character or not humanoid or not root then
			tracks[player] = nil
			continue
		end
		local track = tracks[player]
		if not track or track.character ~= character or now < track.graceUntil then
			local grace = if track and track.character == character then track.graceUntil else now + GRACE
			tracks[player] = { character = character, position = root.Position, budget = 0, graceUntil = grace }
			continue
		end
		local speed = math.max(humanoid.WalkSpeed, HUMAN_SPEED)
		track.budget = math.min(track.budget + speed * 1.6 * span, speed * 3)
		local offset = root.Position - track.position
		local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
		if flat > track.budget + 20 or offset.Y > 80 then
			move(player, root.CFrame.Rotation + track.position)
		else
			track.budget = math.max(0, track.budget - flat)
			track.position = root.Position
		end
	end
end

function Bodies.forget(player: Player)
	tracks[player] = nil
end

return Bodies
