--!strict
-- Visée (souris, doigt, manette, bouton tactile), surbrillance et déclenchement du tir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Motion = require(ReplicatedStorage.Shared.Motion)
local Signals = require(script.Parent.Parent:WaitForChild("Shared"):WaitForChild("Signals"))
local Me = require(script.Parent.Me)
local Targets = require(script.Parent.Targets)
local Ghosts = require(script.Parent.Ghosts)

local CONE = math.rad(2.5)
local CENTRE_CONE = math.rad(14)
local AUTO_RANGE = 0.75 -- le tir maintenu évite les cibles en limite de portée

local highlight = Instance.new("Highlight")
highlight.Name = "HopVisee"
highlight.FillTransparency = 0.8
highlight.DepthMode = Enum.HighlightDepthMode.Occluded

local lockGui = Instance.new("BillboardGui")
lockGui.Size = UDim2.fromOffset(36, 36)
lockGui.AlwaysOnTop = true
lockGui.Enabled = false
local lockLabel = Instance.new("TextLabel")
lockLabel.Size = UDim2.fromScale(1, 1)
lockLabel.BackgroundTransparency = 1
lockLabel.TextScaled = true
lockLabel.Text = "🔒"
lockLabel.Parent = lockGui

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include

local shownSpecies: string? = nil
local shownPossessable = false
local holding = false

local Aim = {}

local function originPoint(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root.Position + Vector3.new(0, 1.5, 0) else nil
end

-- Point d'interception : où sera la cible quand le fantôme l'atteindra.
local function intercept(target: Targets.Target, origin: Vector3, speed: number): Vector3
	local lead = target.center(0)
	for _ = 1, 3 do
		lead = target.center((lead - origin).Magnitude / speed)
	end
	return lead
end

-- Tir automatique sûr : proie assez proche, ni décor ni animal trop fort sur le trajet.
local function safe(prey: Targets.Target, point: Vector3): boolean
	local origin = originPoint()
	if not origin or not prey.possessable then
		return false
	end
	local kind, range, _, radius = Me.shot()
	local path = point - origin
	-- Depuis l'autel, un raté ne coûte rien : toute la portée est permise.
	if path.Magnitude > range * (if Me.species() then AUTO_RANGE else 1) then
		return false
	end
	if kind ~= "perce" then
		local hit = workspace:Raycast(origin, path, params)
		if hit and hit.Distance < path.Magnitude - prey.radius - radius then
			return false
		end
	end
	local free = true
	Targets.each(Players.LocalPlayer.UserId, function(target)
		if not target.possessable and Motion.segmentSphere(origin, point, target.center(0), target.radius + radius) then
			free = false
		end
	end)
	return free
end

-- Meilleure cible autour du rayon, avec son point d'interception. `auto` : seulement les tirs sûrs.
local function pick(ray: Ray, cone: number, auto: boolean?): (Targets.Target?, Vector3?)
	local origin = originPoint()
	if not origin then
		return nil, nil
	end
	local _, range, speed, radius = Me.shot()
	local direction = ray.Direction.Unit
	local best: Targets.Target? = nil
	local bestScore = math.huge
	Targets.each(Players.LocalPlayer.UserId, function(target)
		local center = target.center(0)
		local offset = center - ray.Origin
		local along = offset:Dot(direction)
		if along <= 0 or (center - origin).Magnitude > range + target.radius + radius then
			return
		end
		local miss = (offset - direction * along).Magnitude
		local allowed = target.radius + along * math.tan(cone)
		if miss > allowed then
			return
		end
		-- On préfère ce qui est bien centré, proche et possédable.
		local score = miss / allowed + along / 400 + (if target.possessable then 0 else 0.35)
		if score < bestScore and (not auto or safe(target, intercept(target, origin, speed))) then
			bestScore = score
			best = target
		end
	end)
	if not best then
		return nil, nil
	end
	local target: Targets.Target = best
	return target, intercept(target, origin, speed)
end

local function freePoint(ray: Ray): Vector3
	local origin = originPoint() or ray.Origin
	local direction = ray.Direction.Unit
	local hit = workspace:Raycast(ray.Origin, direction * 500, params)
	if hit then
		return hit.Position + Vector3.new(0, 1.5, 0)
	end
	return origin + direction * 100
end

local function shootAt(ray: Ray, cone: number)
	local _, point = pick(ray, cone)
	Ghosts.fire(point or freePoint(ray))
end

local function mouseRay(): Ray?
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local mouse = UserInputService:GetMouseLocation()
	return camera:ViewportPointToRay(mouse.X, mouse.Y)
end

local function centreRay(): Ray?
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local size = camera.ViewportSize
	return camera:ViewportPointToRay(size.X / 2, size.Y / 2)
end

local function shootCentre()
	local ray = centreRay()
	if not ray then
		return
	end
	local _, point = pick(ray, CENTRE_CONE)
	if not point then
		-- Sans cible : tout droit, à hauteur du fantôme.
		local origin = originPoint()
		local look = ray.Direction * Vector3.new(1, 0, 1)
		if origin and look.Magnitude > 0.01 then
			point = origin + look.Unit * 60
		end
	end
	if point then
		Ghosts.fire(point)
	end
end

function Aim.start()
	highlight.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	lockGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	task.spawn(function()
		params.FilterDescendantsInstances = { workspace:WaitForChild("Carte") }
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local ray = mouseRay()
			if ray then
				shootAt(ray, CONE)
			end
		elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
			shootCentre()
		end
	end)
	UserInputService.TouchTapInWorld:Connect(function(position, processed)
		local camera = workspace.CurrentCamera
		if not processed and camera then
			shootAt(camera:ViewportPointToRay(position.X, position.Y), math.rad(5))
		end
	end)
	Signals.FireButton.Event:Connect(function(down: boolean)
		holding = down
		if down then
			shootCentre()
		end
	end)
end

-- Modèle déjà surligné par la visée (un seul Highlight s'affiche par modèle).
function Aim.target(): Instance?
	return highlight.Adornee
end

function Aim.update()
	-- Bouton maintenu : on retire tout seul, mais seulement sur une proie possible (un raté finit la série).
	if holding then
		local ray = centreRay()
		if ray then
			local _, point = pick(ray, CENTRE_CONE, true)
			if point then
				Ghosts.fire(point)
			end
		end
	end
	local mouse = UserInputService.MouseEnabled and UserInputService:GetLastInputType().Name ~= "Touch" and not string.find(UserInputService:GetLastInputType().Name, "Gamepad")
	local ray = if mouse then mouseRay() else centreRay()
	local target: Targets.Target? = nil
	if ray then
		target = (pick(ray, if mouse then CONE else CENTRE_CONE))
	end
	local model = if target then target.model else nil
	if highlight.Adornee ~= model then
		highlight.Adornee = model
	end
	local possessable = if target then target.possessable else false
	if target then
		local color = if possessable then Color3.fromRGB(60, 255, 110) else Color3.fromRGB(255, 50, 60)
		highlight.FillColor = color
		highlight.OutlineColor = color
	end
	local primary = if model then model.PrimaryPart else nil
	lockGui.Enabled = target ~= nil and not possessable
	;(lockGui :: any).Adornee = primary
	if target then
		lockGui.StudsOffsetWorldSpace = Vector3.new(0, target.species.height + 1, 0)
	end
	local species = if target then target.species.id else nil
	if species ~= shownSpecies or possessable ~= shownPossessable then
		shownSpecies = species
		shownPossessable = possessable
		Signals.AimTarget:Fire(species, possessable)
	end
end

return Aim
