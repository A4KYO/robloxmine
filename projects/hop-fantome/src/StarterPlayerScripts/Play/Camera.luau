--!strict
-- Recul selon la taille du corps, coups de zoom, secousses. Le script de caméra par défaut reste maître.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Config.Balance)
local Me = require(script.Parent.Me)

local function scaleNow(): number
	local variant = Players.LocalPlayer:GetAttribute("Variant")
	local info = if type(variant) == "string" then Balance.VariantById[variant] else nil
	return if info then info.scale else 1
end

local BASE_FOV = 70
local FLY_TIME = 0.25
local ZOOM_TIME = 0.45

local player = Players.LocalPlayer
local kickAmount = 0
local kicking = false
local shake = 0
local offsetY = 0
local zoomTime = ZOOM_TIME
local zoomFrom, zoomTo = 12, 12
local flyTime = FLY_TIME
local flyFrom = CFrame.identity
-- Dernières images : si le serveur a déjà téléporté le personnage, on repart d'avant le saut.
local history: { CFrame } = table.create(8, CFrame.identity)
local frame = 0
local FACE_TIME = 0.5
local faceTime = 0 -- après une téléportation : regarder dans la bonne direction
local faceDirection = Vector3.zAxis

local Camera = {}

local function setZoom(min: number, max: number)
	-- L'ordre évite de demander un minimum plus grand que le maximum.
	player.CameraMaxZoomDistance = math.max(max, player.CameraMinZoomDistance)
	player.CameraMinZoomDistance = min
	player.CameraMaxZoomDistance = max
end

local function retarget()
	local species = Me.species()
	local height = if species then species.height * scaleNow() else 5
	local camera = workspace.CurrentCamera
	zoomFrom = if camera then math.clamp((camera.CFrame.Position - camera.Focus.Position).Magnitude, 6, 60) else 12
	zoomTo = math.clamp(11 + height * 1.7, 14, 48)
	zoomTime = 0
end

function Camera.kick(amount: number)
	kickAmount = math.max(kickAmount, amount)
end

function Camera.shakeAt(position: Vector3, weight: number)
	local camera = workspace.CurrentCamera
	if camera then
		local near = 1 - math.clamp((camera.Focus.Position - position).Magnitude / 70, 0, 1)
		shake = math.max(shake, near * weight)
	end
end

-- Vol rapide vers le nouveau corps : à appeler avant que le personnage soit suivi.
function Camera.fly()
	local camera = workspace.CurrentCamera
	if camera then
		flyFrom = if frame >= #history then history[frame % #history + 1] else camera.CFrame
		flyTime = 0
		Camera.kick(16)
	end
end

-- Tourne la caméra vers une direction horizontale (retour à l'autel, arrivée dans la base).
function Camera.face(direction: Vector3)
	faceDirection = direction
	faceTime = FACE_TIME
end

function Camera.start()
	player:GetAttributeChangedSignal("Body"):Connect(function()
		if player:GetAttribute("Body") == "" then
			Camera.face(Vector3.zAxis) -- la prairie, pas le manoir
		else
			faceTime = 0
		end
		task.defer(retarget)
	end)
	player:GetAttributeChangedSignal("Variant"):Connect(function()
		task.defer(retarget)
	end)
	retarget()
end

function Camera.update(dt: number)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	if zoomTime < ZOOM_TIME then
		zoomTime += dt
		local a = math.clamp(zoomTime / ZOOM_TIME, 0, 1)
		local distance = zoomFrom + (zoomTo - zoomFrom) * (1 - (1 - a) ^ 2)
		if a < 1 then
			setZoom(distance, distance)
		else
			setZoom(math.max(6, zoomTo * 0.5), zoomTo * 1.8)
		end
	end
	if faceTime > 0 then
		-- Tenu un court instant : au tactile, la caméra de Roblox se retourne vers le personnage téléporté.
		faceTime -= dt
		flyTime = FLY_TIME
		local focus = camera.Focus.Position
		local distance = math.max(6, (camera.CFrame.Position - focus).Magnitude)
		camera.CFrame = CFrame.lookAt(focus - (faceDirection - Vector3.yAxis * 0.3).Unit * distance, focus)
	end
	if flyTime < FLY_TIME then
		flyTime += dt
		local a = math.clamp(flyTime / FLY_TIME, 0, 1)
		camera.CFrame = flyFrom:Lerp(camera.CFrame, a * a * (3 - 2 * a))
	end
	frame += 1
	history[(frame - 1) % #history + 1] = camera.CFrame
	if kickAmount > 0.05 then
		kickAmount *= math.exp(-dt * 7)
		camera.FieldOfView = BASE_FOV + kickAmount
		kicking = true
	elseif kicking then
		kicking = false
		camera.FieldOfView = BASE_FOV
	end
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid then
		local species = Me.species()
		local wanted = if species then math.max(0, species.height * scaleNow() - 5) * 0.75 else 0
		offsetY += (wanted - offsetY) * math.min(1, dt * 8)
		shake = math.max(0, shake - dt * 2.5)
		local jitter = Vector3.zero
		if shake > 0 then
			jitter = Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * shake * 2
		end
		humanoid.CameraOffset = Vector3.new(0, offsetY, 0) + jitter
	end
end

return Camera
