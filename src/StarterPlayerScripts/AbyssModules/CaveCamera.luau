--!strict
-- Garde la caméra dans la grotte (sinon on voit le vide derrière les parois) et prend du recul face au boss.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)

local player = Players.LocalPlayer

local LIMIT = Abyss.Radius - 2
local TOP = 27 -- sous le plafond
local BOSS_ZOOM = 27
local STEEPEST = math.rad(-66) -- plus plongeant, le personnage se cache lui-même
local STEP = "GouffreCamera"

local CaveCamera = {}

local center: Vector3? = nil
local savedZoom: { min: number, distance: number }? = nil
local raw: CFrame? = nil -- caméra de Roblox avant correction
local written = CFrame.identity
local usual = 13 -- distance choisie par le joueur, hors boss

-- Recule de `eye` vers `focus` jusqu'à rentrer dans le cylindre de la salle.
function CaveCamera.clamp(focus: Vector3, eye: Vector3, middle: Vector3): Vector3
	local from = (focus - middle) * Vector3.new(1, 0, 1)
	local ray = eye - focus
	local flat = ray * Vector3.new(1, 0, 1)
	local t = 1
	-- Dos à la paroi, le joueur dépasse lui-même la limite.
	local limit = math.max(LIMIT, from.Magnitude + 0.4)
	local a, b, c = flat:Dot(flat), 2 * from:Dot(flat), from:Dot(from) - limit * limit
	if a > 1e-4 then
		t = math.min(t, (-b + math.sqrt(b * b - 4 * a * c)) / (2 * a))
	end
	local top = middle.Y + TOP
	if eye.Y > top and focus.Y < top then
		t = math.min(t, (top - focus.Y) / ray.Y)
	end
	return focus + ray * t
end

-- Le script de Roblox repart de l'orientation de la caméra : on lui rend la sienne avant son calcul.
local function before()
	local camera = Workspace.CurrentCamera
	if raw and camera and camera.CFrame == written then
		camera.CFrame = raw
	end
	raw = nil
end

local function step()
	local camera = Workspace.CurrentCamera
	local middle = center
	if not middle or not camera or camera.CameraType == Enum.CameraType.Scriptable then
		return
	end
	local focus = camera.Focus.Position
	if (focus - middle).Magnitude > 80 then
		return -- pas encore téléporté
	end
	-- Invisicam efface les murs proches : derrière, c'est le vide.
	for _, wall in CollectionService:GetTagged("GouffreParoi") do
		if wall:IsA("BasePart") and wall.LocalTransparencyModifier > 0 then
			wall.LocalTransparencyModifier = 0
		end
	end
	local eye = camera.CFrame.Position
	if not savedZoom then
		usual = (eye - focus).Magnitude
	end
	local inside = CaveCamera.clamp(focus, eye, middle)
	local lost = (inside - eye).Magnitude
	if lost > 0.05 then
		-- La distance perdue contre la paroi est reprise en hauteur : on voit le combat de haut.
		local height = math.min(inside.Y + lost * 0.8, middle.Y + TOP)
		raw = camera.CFrame
		local position = Vector3.new(inside.X, height, inside.Z)
		local pitch = math.asin(math.clamp((focus - position).Unit.Y, -1, 1))
		local _, yaw = raw:ToOrientation()
		camera.CFrame = CFrame.new(position) * CFrame.fromOrientation(math.max(pitch, STEEPEST), yaw, 0)
		written = camera.CFrame
	end
end

function CaveCamera.enter(middle: Vector3, boss: boolean)
	if not center then
		RunService:BindToRenderStep(STEP .. "Avant", Enum.RenderPriority.Camera.Value - 1, before)
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, step)
	end
	center = middle
	if boss and not savedZoom then
		-- Mesurée à l'image précédente : la téléportation fausse celle du moment.
		savedZoom = { min = player.CameraMinZoomDistance, distance = usual }
		player.CameraMinZoomDistance = math.min(BOSS_ZOOM, player.CameraMaxZoomDistance)
	elseif not boss then
		CaveCamera.unzoom()
	end
end

function CaveCamera.unzoom()
	local saved = savedZoom
	if not saved then
		return
	end
	savedZoom = nil
	player.CameraMinZoomDistance = saved.min
	-- Un maximum bref ramène la caméra à la distance choisie par le joueur.
	local maximum = player.CameraMaxZoomDistance
	player.CameraMaxZoomDistance = math.clamp(saved.distance, math.max(saved.min, 8), maximum)
	task.delay(1, function()
		player.CameraMaxZoomDistance = maximum
	end)
end

function CaveCamera.leave()
	if center then
		center = nil
		RunService:UnbindFromRenderStep(STEP)
		RunService:UnbindFromRenderStep(STEP .. "Avant")
		before()
	end
	CaveCamera.unzoom()
end

return CaveCamera
