--!strict
-- Icône 3D : un maillage du jeu dans un ViewportFrame, ou l'emoji si le maillage est absent.
-- Rien n'est recalculé par image : on ne reconstruit que si le modèle change.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animals = require(ReplicatedStorage.Config.Animals)
local MeshModels = require(ReplicatedStorage.Shared.MeshModels)
local Framing = require(script.Parent.Framing)
local Theme = require(script.Parent.Theme)

local Icon3D = {}

export type Props = {
	size: UDim2,
	position: UDim2?,
	anchor: Vector2?,
	emoji: string,
	zoom: number?,
	tint: string?, -- "dore" ou "cristal"
	silhouette: boolean?,
	unknown: string?, -- texte de repli en mode silhouette
}

export type Icon = {
	instance: Frame,
	set: (model: string, emoji: string?) -> (),
	setSilhouette: (boolean) -> (),
	setTint: (string?) -> (),
	setVisible: (boolean) -> (),
	isMesh: () -> boolean,
	fade: (info: TweenInfo?) -> (), -- sans info : revient opaque
}

local FOV = 25
local SILHOUETTE = Color3.fromRGB(22, 10, 44)
-- Mêmes teintes que Play/AnimalModel.
local TINTS: { [string]: { color: Color3, keep: number } } = {
	dore = { color = Color3.fromRGB(255, 205, 45), keep = 0.12 },
	cristal = { color = Color3.fromRGB(120, 235, 255), keep = 0.15 },
}
local HEAD = { head = true, earL = true, earR = true, trunk = true }

type Piece = { part: MeshPart, color: Color3, material: Enum.Material }

-- Assemble le modèle et cadre la caméra (tête et épaules pour les animaux).
local function build(viewport: ViewportFrame, camera: Camera, name: string, zoom: number): { Piece }
	local pieces: { Piece } = {}
	local data = MeshModels.model(name)
	if not data then
		return pieces
	end
	local animal = Animals.ById[name] ~= nil
	local all: { Vector3 } = {}
	local head: { Vector3 } = {}
	for _, spec in data.parts do
		local part = MeshModels.clone(spec, Vector3.one)
		if part then
			part.Anchored = true
			part.CFrame = MeshModels.placement(spec, Vector3.one)
			part.Parent = viewport
			table.insert(pieces, { part = part, color = spec.color, material = spec.material })
			Framing.corners(spec.offset, spec.size, all)
			if animal and HEAD[spec.bone] then
				if name == "girafe" and spec.bone == "head" then
					-- La tête de la girafe comprend le cou : on ne cadre que le haut.
					Framing.corners(spec.offset + Vector3.new(0, spec.size.Y * 0.22, 0), spec.size * Vector3.new(1, 0.55, 1), head)
				else
					Framing.corners(spec.offset, spec.size, head)
				end
			end
		end
	end
	local flat = string.sub(name, 1, 6) == "icone_"
	local yaw, pitch = if flat then 8 else 28, if flat then 6 else 12
	local target, distance = Framing.fit(if #head > 0 then head else all, yaw, pitch, FOV)
	local _, _, forward = Framing.basis(yaw, pitch)
	camera.CFrame = CFrame.lookAt(target - forward * (distance * 1.06 / zoom), target)
	return pieces
end

function Icon3D.new(parent: Instance, model: string, props: Props): Icon
	local holder = Instance.new("Frame")
	holder.Name = "Icone"
	holder.BackgroundTransparency = 1
	holder.Size = props.size
	holder.Position = props.position or UDim2.new()
	holder.AnchorPoint = props.anchor or Vector2.zero
	holder.Parent = parent

	local viewport: ViewportFrame? = nil
	local camera: Camera? = nil
	local label: TextLabel? = nil
	local pieces: { Piece } = {}
	local current = ""
	local emoji = props.emoji
	local tint = props.tint
	local silhouette = props.silhouette == true
	local mesh = false

	local function paint()
		if label then
			label.Text = if silhouette and props.unknown then props.unknown else emoji
			label.TextTransparency = if silhouette and not props.unknown then 0.5 else 0
		end
		local shade = if tint then TINTS[tint] else nil
		for _, piece in pieces do
			local part = piece.part
			local eye = MeshModels.isEye(part.Name)
			if silhouette then
				part.Color = SILHOUETTE
				part.Material = Enum.Material.SmoothPlastic
			elseif shade and not eye then
				part.Color = shade.color:Lerp(piece.color, shade.keep)
				part.Material = Enum.Material.SmoothPlastic
			else
				part.Color = piece.color
				part.Material = piece.material
			end
		end
	end

	local function set(name: string, fallback: string?)
		if fallback then
			emoji = fallback
		end
		if name ~= current then
			current = name
			for _, piece in pieces do
				piece.part:Destroy()
			end
			table.clear(pieces)
			mesh = MeshModels.has(name)
			if mesh then
				local view = viewport
				local eye = camera
				if not view or not eye then
					view = Instance.new("ViewportFrame")
					view.BackgroundTransparency = 1
					view.Size = UDim2.fromScale(1, 1)
					view.Ambient = Color3.fromRGB(165, 155, 190)
					view.LightColor = Color3.fromRGB(255, 248, 235)
					view.LightDirection = Vector3.new(0.35, -0.7, 0.65)
					eye = Instance.new("Camera")
					eye.FieldOfView = FOV
					eye.Parent = view
					view.CurrentCamera = eye
					view.Parent = holder
					viewport, camera = view, eye
				end
				pieces = build(view :: ViewportFrame, eye :: Camera, name, props.zoom or 1)
			elseif not label then
				local text = Instance.new("TextLabel")
				text.BackgroundTransparency = 1
				text.Size = UDim2.fromScale(1, 1)
				text.FontFace = Theme.face
				text.TextColor3 = Theme.text
				text.TextScaled = true
				text.Parent = holder
				label = text
			end
			if viewport then
				viewport.Visible = mesh
			end
			if label then
				label.Visible = not mesh
			end
		end
		paint()
	end
	set(model)

	return {
		instance = holder,
		set = set,
		setSilhouette = function(value: boolean)
			if value ~= silhouette then
				silhouette = value
				paint()
			end
		end,
		setTint = function(value: string?)
			if value ~= tint then
				tint = value
				paint()
			end
		end,
		setVisible = function(value: boolean)
			holder.Visible = value
		end,
		isMesh = function()
			return mesh
		end,
		fade = function(info: TweenInfo?)
			if info then
				if viewport then
					TweenService:Create(viewport, info, { ImageTransparency = 1 }):Play()
				end
				if label then
					TweenService:Create(label, info, { TextTransparency = 1 }):Play()
				end
			else
				if viewport then
					TweenService:Create(viewport, TweenInfo.new(0), { ImageTransparency = 0 }):Play()
				end
				if label then
					TweenService:Create(label, TweenInfo.new(0), { TextTransparency = 0 }):Play()
				end
			end
		end,
	}
end

return Icon3D
