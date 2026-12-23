--!strict
-- Garde la caméra dans la grotte (sinon on voit le vide derrière les parois) et prend du recul face au boss.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)

local player = Players.LocalPlayer

local LIMIT = Abyss.Radius - 2
local TOP = 27 -- sous le plafond
local BOSS_ZOOM = 24
local STEP = "GouffreCamera"

local CaveCamera = {}

local center: Vector3? = nil
local savedZoom: number? = nil

-- Recule de `eye` vers `focus` jusqu'à rentrer dans le cylindre de la salle.
function CaveCamera.clamp(focus: Vector3, eye: Vector3, middle: Vector3): Vector3
	local from = (focus - middle) * Vector3.new(1, 0, 1)
	local ray = eye - focus
	local flat = ray * Vector3.new(1, 0, 1)
	local t = 1
	local a, b, c = flat:Dot(flat), 2 * from:Dot(flat), from:Dot(from) - LIMIT * LIMIT
	if a > 1e-4 and c < 0 then
		t = math.min(t, (-b + math.sqrt(b * b - 4 * a * c)) / (2 * a))
	end
	local top = middle.Y + TOP
	if eye.Y > top and focus.Y < top then
		t = math.min(t, (top - focus.Y) / ray.Y)
	end
	return focus + ray * t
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
	local eye = camera.CFrame.Position
	local inside = CaveCamera.clamp(focus, eye, middle)
	if (inside - eye).Magnitude > 0.05 then
		camera.CFrame = camera.CFrame.Rotation + inside
	end
end

function CaveCamera.enter(middle: Vector3, boss: boolean)
	if not center then
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, step)
	end
	center = middle
	if boss and not savedZoom then
		savedZoom = player.CameraMinZoomDistance
		player.CameraMinZoomDistance = math.min(BOSS_ZOOM, player.CameraMaxZoomDistance)
	elseif not boss then
		CaveCamera.unzoom()
	end
end

function CaveCamera.unzoom()
	if savedZoom then
		player.CameraMinZoomDistance = savedZoom
		savedZoom = nil
	end
end

function CaveCamera.leave()
	if center then
		center = nil
		RunService:UnbindFromRenderStep(STEP)
	end
	CaveCamera.unzoom()
end

return CaveCamera
