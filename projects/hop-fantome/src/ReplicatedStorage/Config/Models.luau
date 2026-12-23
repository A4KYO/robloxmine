--!strict
-- Manifeste des maillages (ReplicatedStorage.HopModeles). Fichier de remplacement :
-- assets/blender/export.py l'écrasera. Table vide = formes simples partout.
-- Axes Roblox, studs, origine au sol au centre, façade vers -Z.
-- offset = centre de la boîte englobante ; pivot = articulation ; même repère.

export type Bone = { pivot: Vector3, parent: string? }
export type Part = {
	name: string,
	bone: string,
	size: Vector3,
	offset: Vector3,
	color: Color3,
	material: Enum.Material,
}
export type Model = { bones: { [string]: Bone }, parts: { Part } }

local Models: { [string]: Model } = {}

return Models
