--!strict
-- Manifeste des maillages (ReplicatedStorage.HopModeles). Généré par assets/sculta/couches/export.py : ne pas modifier.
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

local Models: { [string]: Model } = {
	souris = {
		bones = {
			body = { pivot = Vector3.new(0, 0.607, 0.18) },
			head = { pivot = Vector3.new(0, 0.822, -0.36), parent = "body" },
			tail = { pivot = Vector3.new(0, 0.589, 0.647), parent = "body" },
			legFL = { pivot = Vector3.new(-0.225, 0.517, -0.216) },
			legFR = { pivot = Vector3.new(0.225, 0.517, -0.216) },
			legBL = { pivot = Vector3.new(-0.27, 0.553, 0.395) },
			legBR = { pivot = Vector3.new(0.27, 0.553, 0.395) },
		},
		parts = {
			{ name = "souris__body__peint", bone = "body", size = Vector3.new(0.713, 0.888, 1.418), offset = Vector3.new(0, 0.706, 0.039), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "souris__head__peint", bone = "head", size = Vector3.new(1.584, 1.29, 1.172), offset = Vector3.new(0, 1.355, -0.749), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "souris__head__lueur", bone = "head", size = Vector3.new(0.597, 0.135, 0.238), offset = Vector3.new(0, 1.129, -0.942), color = Color3.fromRGB(228, 63, 157), material = Enum.Material.Neon },
			{ name = "souris__head__eclat", bone = "head", size = Vector3.new(0.432, 0.058, 0.099), offset = Vector3.new(0, 1.142, -0.97), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "souris__tail__peint", bone = "tail", size = Vector3.new(0.332, 1.309, 1.075), offset = Vector3.new(-0.028, 0.969, 0.903), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "souris__legFL__peint", bone = "legFL", size = Vector3.new(0.32, 0.705, 0.6), offset = Vector3.new(-0.204, 0.356, -0.309), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "souris__legFR__peint", bone = "legFR", size = Vector3.new(0.32, 0.705, 0.6), offset = Vector3.new(0.204, 0.356, -0.309), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "souris__legBL__peint", bone = "legBL", size = Vector3.new(0.327, 0.775, 0.784), offset = Vector3.new(-0.287, 0.387, 0.26), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "souris__legBR__peint", bone = "legBR", size = Vector3.new(0.327, 0.775, 0.784), offset = Vector3.new(0.287, 0.387, 0.26), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	lapin = {
		bones = {
			body = { pivot = Vector3.new(0, 0.659, 0.21) },
			head = { pivot = Vector3.new(0, 1.08, -0.357), parent = "body" },
			earL = { pivot = Vector3.new(-0.158, 1.626, -0.42), parent = "head" },
			earR = { pivot = Vector3.new(0.158, 1.626, -0.42), parent = "head" },
			legFL = { pivot = Vector3.new(-0.273, 0.659, -0.294) },
			legFR = { pivot = Vector3.new(0.273, 0.659, -0.294) },
			legBL = { pivot = Vector3.new(-0.336, 0.659, 0.42) },
			legBR = { pivot = Vector3.new(0.336, 0.659, 0.42) },
		},
		parts = {
			{ name = "lapin__body__peint", bone = "body", size = Vector3.new(0.902, 1.183, 1.964), offset = Vector3.new(0, 0.953, 0.254), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__head__peint", bone = "head", size = Vector3.new(0.914, 0.869, 1.25), offset = Vector3.new(0, 1.45, -0.745), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__head__lueur", bone = "head", size = Vector3.new(0.613, 0.146, 0.283), offset = Vector3.new(0, 1.494, -0.974), color = Color3.fromRGB(46, 163, 242), material = Enum.Material.Neon },
			{ name = "lapin__head__eclat", bone = "head", size = Vector3.new(0.447, 0.068, 0.111), offset = Vector3.new(0, 1.505, -1.008), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "lapin__earL__peint", bone = "earL", size = Vector3.new(0.478, 1.044, 1.019), offset = Vector3.new(-0.288, 2.078, 0.037), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__earR__peint", bone = "earR", size = Vector3.new(0.478, 1.044, 1.019), offset = Vector3.new(0.288, 2.078, 0.037), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__legFL__peint", bone = "legFL", size = Vector3.new(0.397, 0.907, 0.68), offset = Vector3.new(-0.275, 0.453, -0.389), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__legFR__peint", bone = "legFR", size = Vector3.new(0.397, 0.907, 0.68), offset = Vector3.new(0.275, 0.453, -0.389), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__legBL__peint", bone = "legBL", size = Vector3.new(0.466, 1.054, 1.109), offset = Vector3.new(-0.358, 0.535, 0.288), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__legBR__peint", bone = "legBR", size = Vector3.new(0.466, 1.054, 1.109), offset = Vector3.new(0.358, 0.535, 0.288), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	mouton = {
		bones = {
			body = { pivot = Vector3.new(0, 1.831, 0.293) },
			head = { pivot = Vector3.new(0, 2.417, -1.172), parent = "body" },
			legFL = { pivot = Vector3.new(-0.549, 1.318, -0.622) },
			legFR = { pivot = Vector3.new(0.549, 1.318, -0.622) },
			legBL = { pivot = Vector3.new(-0.586, 1.318, 1.062) },
			legBR = { pivot = Vector3.new(0.586, 1.318, 1.062) },
		},
		parts = {
			{ name = "mouton__body__peint", bone = "body", size = Vector3.new(2.346, 2.245, 3.845), offset = Vector3.new(0, 2.07, 0.261), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__head__peint", bone = "head", size = Vector3.new(2.856, 1.832, 2.587), offset = Vector3.new(0, 3.084, -1.52), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__head__lueur", bone = "head", size = Vector3.new(0.944, 0.233, 0.43), offset = Vector3.new(0, 2.916, -2.286), color = Color3.fromRGB(255, 156, 26), material = Enum.Material.Neon },
			{ name = "mouton__head__eclat", bone = "head", size = Vector3.new(0.682, 0.105, 0.172), offset = Vector3.new(0, 2.934, -2.333), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "mouton__legFL__peint", bone = "legFL", size = Vector3.new(0.964, 1.827, 1.043), offset = Vector3.new(-0.568, 0.913, -0.595), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__legFR__peint", bone = "legFR", size = Vector3.new(0.973, 1.827, 1.047), offset = Vector3.new(0.563, 0.913, -0.597), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__legBL__peint", bone = "legBL", size = Vector3.new(1.015, 1.932, 1.192), offset = Vector3.new(-0.604, 0.966, 1.134), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__legBR__peint", bone = "legBR", size = Vector3.new(1.015, 1.934, 1.192), offset = Vector3.new(0.604, 0.967, 1.134), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	renard = {
		bones = {
			body = { pivot = Vector3.new(0, 1.242, 0.308) },
			head = { pivot = Vector3.new(0, 1.92, -0.617), parent = "body" },
			tail = { pivot = Vector3.new(0, 1.303, 0.987), parent = "body" },
			legFL = { pivot = Vector3.new(-0.37, 1.087, -0.432) },
			legFR = { pivot = Vector3.new(0.37, 1.087, -0.432) },
			legBL = { pivot = Vector3.new(-0.401, 1.087, 0.74) },
			legBR = { pivot = Vector3.new(0.401, 1.087, 0.74) },
		},
		parts = {
			{ name = "renard__body__peint", bone = "body", size = Vector3.new(1.32, 1.817, 2.149), offset = Vector3.new(0, 1.503, 0.027), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "renard__head__peint", bone = "head", size = Vector3.new(2.243, 2.074, 1.773), offset = Vector3.new(0, 2.363, -1.213), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "renard__head__lueur", bone = "head", size = Vector3.new(1.114, 0.211, 0.18), offset = Vector3.new(0, 2.373, -1.611), color = Color3.fromRGB(253, 204, 61), material = Enum.Material.Neon },
			{ name = "renard__head__eclat", bone = "head", size = Vector3.new(0.919, 0.096, 0.077), offset = Vector3.new(0, 2.373, -1.647), color = Color3.fromRGB(253, 253, 245), material = Enum.Material.Neon },
			{ name = "renard__tail__peint", bone = "tail", size = Vector3.new(1.009, 2.145, 1.931), offset = Vector3.new(-0.188, 2.074, 1.662), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "renard__legFL__peint", bone = "legFL", size = Vector3.new(0.637, 1.477, 0.915), offset = Vector3.new(-0.366, 0.759, -0.601), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "renard__legFR__peint", bone = "legFR", size = Vector3.new(0.637, 1.477, 0.915), offset = Vector3.new(0.366, 0.759, -0.601), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "renard__legBL__peint", bone = "legBL", size = Vector3.new(0.726, 1.554, 0.88), offset = Vector3.new(-0.39, 0.777, 0.677), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "renard__legBR__peint", bone = "legBR", size = Vector3.new(0.726, 1.554, 0.88), offset = Vector3.new(0.39, 0.777, 0.677), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	singe = {
		bones = {
			body = { pivot = Vector3.new(0, 1.373, 0) },
			head = { pivot = Vector3.new(0, 2.126, 0), parent = "body" },
			tail = { pivot = Vector3.new(0, 0.997, 0.452), parent = "body" },
			armL = { pivot = Vector3.new(-0.678, 1.787, -0.038), parent = "body" },
			armR = { pivot = Vector3.new(0.678, 1.787, -0.038), parent = "body" },
			legFL = { pivot = Vector3.new(-0.376, 0.922, 0) },
			legFR = { pivot = Vector3.new(0.376, 0.922, 0) },
		},
		parts = {
			{ name = "singe__body__peint", bone = "body", size = Vector3.new(1.814, 2.042, 1.246), offset = Vector3.new(0, 1.632, 0.066), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "singe__head__peint", bone = "head", size = Vector3.new(2.51, 2.176, 1.865), offset = Vector3.new(0, 2.912, -0.101), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "singe__head__lueur", bone = "head", size = Vector3.new(0.944, 0.238, 0.2), offset = Vector3.new(0, 2.901, -0.906), color = Color3.fromRGB(53, 215, 149), material = Enum.Material.Neon },
			{ name = "singe__head__eclat", bone = "head", size = Vector3.new(0.742, 0.118, 0.111), offset = Vector3.new(0, 2.95, -0.922), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "singe__tail__peint", bone = "tail", size = Vector3.new(0.608, 1.845, 1.622), offset = Vector3.new(-0.139, 1.634, 1.036), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "singe__armL__peint", bone = "armL", size = Vector3.new(1.128, 2.025, 1.182), offset = Vector3.new(-0.793, 1.136, -0.252), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "singe__armR__peint", bone = "armR", size = Vector3.new(1.128, 2.025, 1.182), offset = Vector3.new(0.793, 1.136, -0.252), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "singe__legFL__peint", bone = "legFL", size = Vector3.new(0.675, 1.184, 1.089), offset = Vector3.new(-0.463, 0.592, -0.215), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "singe__legFR__peint", bone = "legFR", size = Vector3.new(0.668, 1.184, 1.089), offset = Vector3.new(0.46, 0.592, -0.215), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	sanglier = {
		bones = {
			body = { pivot = Vector3.new(0, 1.93, 0.193) },
			head = { pivot = Vector3.new(0, 2.239, -0.926), parent = "body" },
			tail = { pivot = Vector3.new(0, 2.239, 2.007), parent = "body" },
			legFL = { pivot = Vector3.new(-0.714, 1.312, -0.579) },
			legFR = { pivot = Vector3.new(0.714, 1.312, -0.579) },
			legBL = { pivot = Vector3.new(-0.656, 1.312, 1.39) },
			legBR = { pivot = Vector3.new(0.656, 1.312, 1.39) },
		},
		parts = {
			{ name = "sanglier__body__peint", bone = "body", size = Vector3.new(2.119, 3.031, 3.685), offset = Vector3.new(0, 2.484, 0.191), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__peint", bone = "head", size = Vector3.new(2.393, 2.329, 2.866), offset = Vector3.new(0, 2.541, -1.966), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__lueur", bone = "head", size = Vector3.new(1.166, 0.253, 0.439), offset = Vector3.new(0, 2.445, -2.431), color = Color3.fromRGB(239, 76, 19), material = Enum.Material.Neon },
			{ name = "sanglier__head__eclat", bone = "head", size = Vector3.new(0.9, 0.118, 0.178), offset = Vector3.new(0, 2.456, -2.485), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "sanglier__tail__peint", bone = "tail", size = Vector3.new(0.432, 1.257, 0.796), offset = Vector3.new(-0.068, 1.825, 2.162), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__legFL__peint", bone = "legFL", size = Vector3.new(0.933, 2.422, 1.233), offset = Vector3.new(-0.714, 1.211, -0.504), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__legFR__peint", bone = "legFR", size = Vector3.new(0.933, 2.422, 1.233), offset = Vector3.new(0.714, 1.211, -0.504), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__legBL__peint", bone = "legBL", size = Vector3.new(0.92, 2.231, 1.349), offset = Vector3.new(-0.675, 1.115, 1.352), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__legBR__peint", bone = "legBR", size = Vector3.new(0.92, 2.231, 1.342), offset = Vector3.new(0.675, 1.115, 1.354), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	pingouin = {
		bones = {
			body = { pivot = Vector3.new(0, 1.429, 0) },
			head = { pivot = Vector3.new(0, 2.521, 0), parent = "body" },
			wingL = { pivot = Vector3.new(-0.809, 2.318, 0), parent = "body" },
			wingR = { pivot = Vector3.new(0.809, 2.318, 0), parent = "body" },
			legFL = { pivot = Vector3.new(-0.445, 0.579, 0) },
			legFR = { pivot = Vector3.new(0.445, 0.579, 0) },
		},
		parts = {
			{ name = "pingouin__body__peint", bone = "body", size = Vector3.new(2.113, 2.749, 2.301), offset = Vector3.new(0, 1.553, 0.202), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__head__peint", bone = "head", size = Vector3.new(1.581, 1.868, 2.372), offset = Vector3.new(0, 3.066, -0.425), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__head__lueur", bone = "head", size = Vector3.new(1.047, 0.233, 0.358), offset = Vector3.new(0, 3.31, -0.737), color = Color3.fromRGB(255, 181, 46), material = Enum.Material.Neon },
			{ name = "pingouin__head__eclat", bone = "head", size = Vector3.new(0.921, 0.117, 0.142), offset = Vector3.new(0, 3.357, -0.736), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "pingouin__wingL__peint", bone = "wingL", size = Vector3.new(1.126, 1.962, 0.89), offset = Vector3.new(-1.106, 1.547, 0.046), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__wingR__peint", bone = "wingR", size = Vector3.new(1.126, 1.962, 0.89), offset = Vector3.new(1.106, 1.547, 0.046), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__legFL__peint", bone = "legFL", size = Vector3.new(1.043, 0.968, 1.454), offset = Vector3.new(-0.518, 0.484, -0.46), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__legFR__peint", bone = "legFR", size = Vector3.new(1.043, 0.968, 1.453), offset = Vector3.new(0.516, 0.484, -0.46), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	ours = {
		bones = {
			body = { pivot = Vector3.new(0, 3.308, 0.712) },
			head = { pivot = Vector3.new(0, 4.376, -1.638), parent = "body" },
			legFL = { pivot = Vector3.new(-1.638, 2.524, -1.353) },
			legFR = { pivot = Vector3.new(1.638, 2.524, -1.353) },
			legBL = { pivot = Vector3.new(-1.638, 2.524, 2.635) },
			legBR = { pivot = Vector3.new(1.638, 2.524, 2.635) },
		},
		parts = {
			{ name = "ours__body__peint", bone = "body", size = Vector3.new(4.749, 4.92, 8.052), offset = Vector3.new(0, 4.021, 0.54), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "ours__head__peint", bone = "head", size = Vector3.new(3.222, 2.979, 3.91), offset = Vector3.new(0, 5.51, -3.526), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "ours__head__lueur", bone = "head", size = Vector3.new(2.057, 0.4, 0.638), offset = Vector3.new(0, 5.6, -4.242), color = Color3.fromRGB(68, 192, 255), material = Enum.Material.Neon },
			{ name = "ours__head__eclat", bone = "head", size = Vector3.new(1.628, 0.226, 0.246), offset = Vector3.new(0, 5.675, -4.223), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "ours__legFL__peint", bone = "legFL", size = Vector3.new(2.123, 4.409, 2.987), offset = Vector3.new(-1.193, 2.224, -1.499), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "ours__legFR__peint", bone = "legFR", size = Vector3.new(2.123, 4.409, 2.987), offset = Vector3.new(1.193, 2.224, -1.499), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "ours__legBL__peint", bone = "legBL", size = Vector3.new(2.213, 4.518, 2.706), offset = Vector3.new(-1.11, 2.259, 2.135), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "ours__legBR__peint", bone = "legBR", size = Vector3.new(2.215, 4.518, 2.71), offset = Vector3.new(1.109, 2.259, 2.137), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	girafe = {
		bones = {
			body = { pivot = Vector3.new(0, 5.848, 0.835) },
			head = { pivot = Vector3.new(0, 6.544, -1.532), parent = "body" },
			tail = { pivot = Vector3.new(0, 6.544, 3.481), parent = "body" },
			legFL = { pivot = Vector3.new(-1.183, 5.152, -1.253) },
			legFR = { pivot = Vector3.new(1.183, 5.152, -1.253) },
			legBL = { pivot = Vector3.new(-1.183, 5.152, 2.924) },
			legBR = { pivot = Vector3.new(1.183, 5.152, 2.924) },
		},
		parts = {
			{ name = "girafe__body__peint", bone = "body", size = Vector3.new(4.361, 4.73, 7.29), offset = Vector3.new(0, 6.396, 0.718), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__head__peint", bone = "head", size = Vector3.new(5.608, 8.639, 6.211), offset = Vector3.new(0, 9.68, -2.753), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__head__lueur", bone = "head", size = Vector3.new(2.27, 0.654, 1.062), offset = Vector3.new(0, 11.98, -4.15), color = Color3.fromRGB(255, 165, 48), material = Enum.Material.Neon },
			{ name = "girafe__head__eclat", bone = "head", size = Vector3.new(2.019, 0.363, 0.443), offset = Vector3.new(0, 12.1, -4.128), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "girafe__tail__peint", bone = "tail", size = Vector3.new(0.852, 4.08, 1.91), offset = Vector3.new(0, 4.602, 3.726), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__legFL__peint", bone = "legFL", size = Vector3.new(2.172, 6.683, 1.887), offset = Vector3.new(-0.905, 3.342, -1.291), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__legFR__peint", bone = "legFR", size = Vector3.new(2.172, 6.683, 1.887), offset = Vector3.new(0.905, 3.342, -1.291), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__legBL__peint", bone = "legBL", size = Vector3.new(2.171, 6.683, 1.887), offset = Vector3.new(-0.904, 3.342, 2.886), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__legBR__peint", bone = "legBR", size = Vector3.new(2.171, 6.683, 1.887), offset = Vector3.new(0.904, 3.342, 2.886), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	elephant = {
		bones = {
			body = { pivot = Vector3.new(0, 5.351, 1.362) },
			head = { pivot = Vector3.new(0, 7.005, -1.751), parent = "body" },
			trunk = { pivot = Vector3.new(0, 6.421, -4.865), parent = "head" },
			tail = { pivot = Vector3.new(0, 6.421, 5.059), parent = "body" },
			legFL = { pivot = Vector3.new(-1.654, 4.086, -0.876) },
			legFR = { pivot = Vector3.new(1.654, 4.086, -0.876) },
			legBL = { pivot = Vector3.new(-1.703, 4.086, 3.697) },
			legBR = { pivot = Vector3.new(1.703, 4.086, 3.697) },
		},
		parts = {
			{ name = "elephant__body__peint", bone = "body", size = Vector3.new(5.593, 5.411, 8.219), offset = Vector3.new(0, 5.537, 1.367), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__head__peint", bone = "head", size = Vector3.new(9.72, 5.464, 7.365), offset = Vector3.new(0, 7.268, -4.419), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__head__lueur", bone = "head", size = Vector3.new(3.365, 0.631, 0.584), offset = Vector3.new(-0.033, 7.497, -5.3), color = Color3.fromRGB(253, 199, 64), material = Enum.Material.Neon },
			{ name = "elephant__head__eclat", bone = "head", size = Vector3.new(2.789, 0.299, 0.283), offset = Vector3.new(-0.037, 7.481, -5.409), color = Color3.fromRGB(253, 253, 245), material = Enum.Material.Neon },
			{ name = "elephant__trunk__peint", bone = "trunk", size = Vector3.new(2.156, 7.267, 4.465), offset = Vector3.new(0, 4.306, -5.875), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__tail__peint", bone = "tail", size = Vector3.new(0.718, 4.776, 1.832), offset = Vector3.new(0, 4.469, 5.218), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__legFL__peint", bone = "legFL", size = Vector3.new(2.576, 5.823, 2.745), offset = Vector3.new(-1.497, 2.912, -1.011), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__legFR__peint", bone = "legFR", size = Vector3.new(2.576, 5.823, 2.745), offset = Vector3.new(1.497, 2.912, -1.011), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__legBL__peint", bone = "legBL", size = Vector3.new(2.725, 5.934, 2.698), offset = Vector3.new(-1.511, 2.967, 3.535), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__legBR__peint", bone = "legBR", size = Vector3.new(2.725, 5.934, 2.698), offset = Vector3.new(1.511, 2.967, 3.535), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	aigle = {
		bones = {
			body = { pivot = Vector3.new(0, 2.116, 0.237) },
			head = { pivot = Vector3.new(0, 3.11, -0.568), parent = "body" },
			wingL = { pivot = Vector3.new(-0.615, 2.826, 0.142), parent = "body" },
			wingR = { pivot = Vector3.new(0.615, 2.826, 0.142), parent = "body" },
			tail = { pivot = Vector3.new(0, 1.88, 1.231), parent = "body" },
			legFL = { pivot = Vector3.new(-0.473, 1.406, 0.189) },
			legFR = { pivot = Vector3.new(0.473, 1.406, 0.189) },
		},
		parts = {
			{ name = "aigle__body__peint", bone = "body", size = Vector3.new(2.34, 2.708, 2.868), offset = Vector3.new(0, 2.48, 0.134), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__head__peint", bone = "head", size = Vector3.new(1.769, 2.802, 2.852), offset = Vector3.new(0, 3.599, -1.062), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__head__lueur", bone = "head", size = Vector3.new(1.418, 0.291, 0.229), offset = Vector3.new(0, 3.783, -1.896), color = Color3.fromRGB(88, 192, 249), material = Enum.Material.Neon },
			{ name = "aigle__head__eclat", bone = "head", size = Vector3.new(1.154, 0.135, 0.104), offset = Vector3.new(0, 3.768, -1.943), color = Color3.fromRGB(253, 253, 245), material = Enum.Material.Neon },
			{ name = "aigle__wingL__peint", bone = "wingL", size = Vector3.new(4.545, 3.222, 1.611), offset = Vector3.new(-2.418, 3.287, 0.566), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__wingR__peint", bone = "wingR", size = Vector3.new(4.545, 3.222, 1.611), offset = Vector3.new(2.418, 3.287, 0.566), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__tail__peint", bone = "tail", size = Vector3.new(2.434, 1.002, 2.77), offset = Vector3.new(-0.062, 1.797, 1.775), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__legFL__peint", bone = "legFL", size = Vector3.new(1.006, 2.17, 1.652), offset = Vector3.new(-0.531, 1.085, -0.118), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__legFR__peint", bone = "legFR", size = Vector3.new(1.006, 2.157, 1.652), offset = Vector3.new(0.529, 1.078, -0.118), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	dragon = {
		bones = {
			body = { pivot = Vector3.new(0, 3.766, 0.897) },
			head = { pivot = Vector3.new(0, 6.455, -2.152), parent = "body" },
			wingL = { pivot = Vector3.new(-1.076, 5.2, 0.538), parent = "body" },
			wingR = { pivot = Vector3.new(1.076, 5.2, 0.538), parent = "body" },
			tail = { pivot = Vector3.new(0, 3.586, 3.048), parent = "body" },
			legFL = { pivot = Vector3.new(-1.39, 3.228, -0.807) },
			legFR = { pivot = Vector3.new(1.39, 3.228, -0.807) },
			legBL = { pivot = Vector3.new(-1.435, 3.228, 2.6) },
			legBR = { pivot = Vector3.new(1.435, 3.228, 2.6) },
		},
		parts = {
			{ name = "dragon__body__peint", bone = "body", size = Vector3.new(4.04, 6.592, 7.472), offset = Vector3.new(0, 4.864, 0.445), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__body__lueur", bone = "body", size = Vector3.new(2.708, 4.602, 3.185), offset = Vector3.new(0, 4.197, -1.478), color = Color3.fromRGB(245, 130, 26), material = Enum.Material.Neon },
			{ name = "dragon__head__peint", bone = "head", size = Vector3.new(4.992, 6.323, 10.053), offset = Vector3.new(-0.01, 8.839, -1.985), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__head__lueur", bone = "head", size = Vector3.new(3.384, 1.661, 4.418), offset = Vector3.new(0.027, 7.24, -4.766), color = Color3.fromRGB(254, 161, 39), material = Enum.Material.Neon },
			{ name = "dragon__head__eclat", bone = "head", size = Vector3.new(2.978, 0.298, 0.29), offset = Vector3.new(0.029, 7.75, -5.19), color = Color3.fromRGB(253, 253, 245), material = Enum.Material.Neon },
			{ name = "dragon__wingL__peint", bone = "wingL", size = Vector3.new(8.931, 6.447, 5.012), offset = Vector3.new(-4.729, 6.78, 1.678), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__wingR__peint", bone = "wingR", size = Vector3.new(8.961, 6.447, 5.012), offset = Vector3.new(4.714, 6.78, 1.678), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__tail__peint", bone = "tail", size = Vector3.new(4.088, 3.854, 9.975), offset = Vector3.new(-0.754, 3.099, 6.071), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legFL__peint", bone = "legFL", size = Vector3.new(1.961, 4.652, 3.212), offset = Vector3.new(-1.223, 2.326, -1.455), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legFL__lueur", bone = "legFL", size = Vector3.new(0.451, 0.782, 1.318), offset = Vector3.new(-1.96, 2.585, -0.936), color = Color3.fromRGB(248, 138, 28), material = Enum.Material.Neon },
			{ name = "dragon__legFR__peint", bone = "legFR", size = Vector3.new(1.961, 4.652, 3.212), offset = Vector3.new(1.223, 2.326, -1.455), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legFR__lueur", bone = "legFR", size = Vector3.new(0.451, 0.782, 1.318), offset = Vector3.new(1.96, 2.585, -0.936), color = Color3.fromRGB(248, 138, 28), material = Enum.Material.Neon },
			{ name = "dragon__legBL__peint", bone = "legBL", size = Vector3.new(2.283, 4.825, 3.138), offset = Vector3.new(-1.275, 2.413, 2.094), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legBL__lueur", bone = "legBL", size = Vector3.new(0.603, 0.845, 1.548), offset = Vector3.new(-2.129, 2.862, 2.547), color = Color3.fromRGB(248, 138, 28), material = Enum.Material.Neon },
			{ name = "dragon__legBR__peint", bone = "legBR", size = Vector3.new(2.283, 4.825, 3.138), offset = Vector3.new(1.275, 2.413, 2.094), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legBR__lueur", bone = "legBR", size = Vector3.new(0.603, 0.845, 1.548), offset = Vector3.new(2.129, 2.862, 2.547), color = Color3.fromRGB(248, 138, 28), material = Enum.Material.Neon },
		},
	},
	fantome = {
		bones = {
			body = { pivot = Vector3.new(0, 0.826, 0) },
			armL = { pivot = Vector3.new(-0.259, 0.919, 0), parent = "body" },
			armR = { pivot = Vector3.new(0.259, 0.919, 0), parent = "body" },
		},
		parts = {
			{ name = "fantome__body__peint", bone = "body", size = Vector3.new(0.924, 2, 1.357), offset = Vector3.new(0, 1, 0.206), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "fantome__body__lueur", bone = "body", size = Vector3.new(0.594, 0.184, 0.091), offset = Vector3.new(0, 1.298, -0.431), color = Color3.fromRGB(134, 237, 250), material = Enum.Material.Neon },
			{ name = "fantome__body__eclat", bone = "body", size = Vector3.new(0.446, 0.083, 0.039), offset = Vector3.new(0, 1.291, -0.451), color = Color3.fromRGB(253, 253, 253), material = Enum.Material.Neon },
			{ name = "fantome__armL__peint", bone = "armL", size = Vector3.new(0.646, 0.446, 0.65), offset = Vector3.new(-0.443, 0.834, -0.206), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "fantome__armL__lueur", bone = "armL", size = Vector3.new(0.274, 0.121, 0.164), offset = Vector3.new(-0.619, 0.733, -0.557), color = Color3.fromRGB(127, 237, 249), material = Enum.Material.Neon },
			{ name = "fantome__armL__eclat", bone = "armL", size = Vector3.new(0.231, 0.043, 0.025), offset = Vector3.new(-0.619, 0.691, -0.634), color = Color3.fromRGB(230, 255, 255), material = Enum.Material.Neon },
			{ name = "fantome__armR__peint", bone = "armR", size = Vector3.new(0.646, 0.446, 0.65), offset = Vector3.new(0.443, 0.834, -0.206), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "fantome__armR__lueur", bone = "armR", size = Vector3.new(0.274, 0.121, 0.164), offset = Vector3.new(0.619, 0.733, -0.557), color = Color3.fromRGB(127, 237, 249), material = Enum.Material.Neon },
			{ name = "fantome__armR__eclat", bone = "armR", size = Vector3.new(0.231, 0.043, 0.025), offset = Vector3.new(0.619, 0.691, -0.634), color = Color3.fromRGB(230, 255, 255), material = Enum.Material.Neon },
		},
	},
	manoir = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "manoir__body__peint", bone = "body", size = Vector3.new(67.752, 40.55, 16.409), offset = Vector3.new(0, 20.275, -0.296), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "manoir__body__lueur", bone = "body", size = Vector3.new(64.082, 23.85, 3.342), offset = Vector3.new(0, 16.525, -5.941), color = Color3.fromRGB(255, 206, 110), material = Enum.Material.Neon },
		},
	},
	autel = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "autel__body__peint", bone = "body", size = Vector3.new(16, 0.55, 16.044), offset = Vector3.new(0, 0.275, 0), color = Color3.fromRGB(190, 184, 210), material = Enum.Material.SmoothPlastic },
			{ name = "autel__body__lueur", bone = "body", size = Vector3.new(9.42, 0.13, 9.42), offset = Vector3.new(0, 0.365, 0), color = Color3.fromRGB(125, 254, 224), material = Enum.Material.Neon },
			{ name = "autel__body__eclat", bone = "body", size = Vector3.new(2.9, 0.17, 2.9), offset = Vector3.new(0, 0.385, 0), color = Color3.fromRGB(236, 255, 250), material = Enum.Material.Neon },
		},
	},
	arche = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "arche__body__peint", bone = "body", size = Vector3.new(63.7, 30.896, 3.7), offset = Vector3.new(0, 15.448, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "arche__body__lueur", bone = "body", size = Vector3.new(62.724, 14.724, 2.332), offset = Vector3.new(0.001, 24.112, -0.646), color = Color3.fromRGB(216, 173, 108), material = Enum.Material.Neon },
		},
	},
	lampadaire = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "lampadaire__body__peint", bone = "body", size = Vector3.new(3.394, 11.935, 3.394), offset = Vector3.new(0, 5.968, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lampadaire__body__lueur", bone = "body", size = Vector3.new(1.925, 1.95, 1.925), offset = Vector3.new(0, 8.975, 0), color = Color3.fromRGB(255, 210, 118), material = Enum.Material.Neon },
		},
	},
	cloture = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "cloture__body__peint", bone = "body", size = Vector3.new(17, 6.43, 1.56), offset = Vector3.new(0, 3.215, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "cloture__body__lueur", bone = "body", size = Vector3.new(16.27, 0.9, 0.83), offset = Vector3.new(0, 5.45, 0), color = Color3.fromRGB(255, 208, 114), material = Enum.Material.Neon },
		},
	},
	tombe = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "tombe__body__peint", bone = "body", size = Vector3.new(5.305, 5.527, 3.682), offset = Vector3.new(-0.006, 2.737, -1.111), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "tombe__body__lueur", bone = "body", size = Vector3.new(1.456, 1.56, 0.15), offset = Vector3.new(-0.002, 3.75, -0.525), color = Color3.fromRGB(84, 237, 206), material = Enum.Material.Neon },
		},
	},
	citrouille = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "citrouille__body__peint", bone = "body", size = Vector3.new(5.845, 4.837, 5.19), offset = Vector3.new(0.029, 2.418, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "citrouille__body__lueur", bone = "body", size = Vector3.new(3.878, 2.515, 1.823), offset = Vector3.new(0, 1.52, -1.665), color = Color3.fromRGB(255, 175, 53), material = Enum.Material.Neon },
		},
	},
	arbre_prairie = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "arbre_prairie__body__peint", bone = "body", size = Vector3.new(7.168, 12.113, 6.688), offset = Vector3.new(-0.02, 6.014, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	arbre_foret = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "arbre_foret__body__peint", bone = "body", size = Vector3.new(6.929, 15.3, 6.929), offset = Vector3.new(0, 7.65, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	arbre_jungle = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "arbre_jungle__body__peint", bone = "body", size = Vector3.new(10.656, 17.229, 10.656), offset = Vector3.new(0, 8.331, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	glace = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "glace__body__peint", bone = "body", size = Vector3.new(7.313, 9.602, 5.938), offset = Vector3.new(-0.02, 4.763, 0.287), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	rocher_savane = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "rocher_savane__body__peint", bone = "body", size = Vector3.new(7.28, 8.204, 5.147), offset = Vector3.new(-0.418, 4.068, -0.06), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	pic_volcan = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "pic_volcan__body__peint", bone = "body", size = Vector3.new(7.241, 9.85, 6.093), offset = Vector3.new(0.019, 4.925, 0.253), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "pic_volcan__body__lueur", bone = "body", size = Vector3.new(1.72, 8.36, 2.958), offset = Vector3.new(0, 6.68, -0.519), color = Color3.fromRGB(255, 171, 64), material = Enum.Material.Neon },
		},
	},
	colline_a = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "colline_a__body__sol", bone = "body", size = Vector3.new(43.8, 25.4, 34), offset = Vector3.new(0.1, 12.7, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	colline_b = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "colline_b__body__sol", bone = "body", size = Vector3.new(43.789, 24.9, 34), offset = Vector3.new(0.106, 12.45, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	fleurs = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "fleurs__body__peint", bone = "body", size = Vector3.new(3.403, 2.132, 2.354), offset = Vector3.new(0.019, 1.066, 0.071), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	herbe = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "herbe__body__peint", bone = "body", size = Vector3.new(2.453, 1.693, 2.623), offset = Vector3.new(-0.092, 0.826, -0.106), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	champignons = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "champignons__body__peint", bone = "body", size = Vector3.new(4.622, 3.02, 2.872), offset = Vector3.new(0.095, 1.51, 0.142), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	buisson = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "buisson__body__peint", bone = "body", size = Vector3.new(5.77, 3.02, 3.322), offset = Vector3.new(-0.025, 1.51, 0.059), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	neige_tas = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "neige_tas__body__peint", bone = "body", size = Vector3.new(7.081, 1.91, 3.94), offset = Vector3.new(-0.083, 0.955, -0.32), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	igloo = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "igloo__body__peint", bone = "body", size = Vector3.new(9.042, 4.8, 10.949), offset = Vector3.new(0.023, 2.4, -0.925), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	squelette_cotes = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "squelette_cotes__body__peint", bone = "body", size = Vector3.new(12.129, 4.447, 6.201), offset = Vector3.new(0.544, 2.181, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	cactus = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "cactus__body__peint", bone = "body", size = Vector3.new(5.702, 8.45, 2.48), offset = Vector3.new(0.125, 4.225, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	lave_flaque = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "lave_flaque__body__peint", bone = "body", size = Vector3.new(11.219, 0.76, 8.076), offset = Vector3.new(-0.076, 0.38, -0.179), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "lave_flaque__body__lueur", bone = "body", size = Vector3.new(9.517, 0.52, 6.5), offset = Vector3.new(0, 0.36, -0.228), color = Color3.fromRGB(251, 147, 48), material = Enum.Material.Neon },
		},
	},
	rocher_fume = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "rocher_fume__body__peint", bone = "body", size = Vector3.new(5.907, 7.89, 5.416), offset = Vector3.new(-0.096, 3.945, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "rocher_fume__body__lueur", bone = "body", size = Vector3.new(1.843, 3.48, 3.816), offset = Vector3.new(-0.029, 2.04, -0.972), color = Color3.fromRGB(255, 150, 38), material = Enum.Material.Neon },
		},
	},
	volcan = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "volcan__body__peint", bone = "body", size = Vector3.new(145.578, 105.8, 114.073), offset = Vector3.new(0.505, 52.9, -0.193), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
			{ name = "volcan__body__lueur", bone = "body", size = Vector3.new(72.234, 75.913, 59.783), offset = Vector3.new(-0.108, 46.99, -19.012), color = Color3.fromRGB(254, 169, 57), material = Enum.Material.Neon },
		},
	},
	nuage = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "nuage__body__peint", bone = "body", size = Vector3.new(30.3, 9.7, 9.6), offset = Vector3.new(-0.05, 4.95, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	dalle = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "dalle__body__sol", bone = "body", size = Vector3.new(100, 0.25, 85), offset = Vector3.new(0, 0.105, 0), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_album = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_album__body__icone_violet", bone = "body", size = Vector3.new(1.84, 2, 0.66), offset = Vector3.new(0, 1, 0.01), color = Color3.fromRGB(150, 92, 236), material = Enum.Material.SmoothPlastic },
			{ name = "icone_album__body__icone_violet_sombre", bone = "body", size = Vector3.new(0.3, 1.96, 0.66), offset = Vector3.new(0.79, 1, -0.02), color = Color3.fromRGB(84, 44, 150), material = Enum.Material.SmoothPlastic },
			{ name = "icone_album__body__icone_blanc", bone = "body", size = Vector3.new(1.64, 1.78, 0.62), offset = Vector3.new(-0.02, 0.99, -0.13), color = Color3.fromRGB(250, 248, 255), material = Enum.Material.SmoothPlastic },
			{ name = "icone_album__body__icone_sombre", bone = "body", size = Vector3.new(0.521, 0.27, 0.152), offset = Vector3.new(-0.02, 1.24, -0.44), color = Color3.fromRGB(44, 26, 76), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_cadenas = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_cadenas__body__icone_or", bone = "body", size = Vector3.new(1.76, 1.28, 0.6), offset = Vector3.new(0, 0.64, 0), color = Color3.fromRGB(255, 200, 50), material = Enum.Material.SmoothPlastic },
			{ name = "icone_cadenas__body__icone_acier", bone = "body", size = Vector3.new(1.382, 0.995, 0.36), offset = Vector3.new(0, 1.497, 0), color = Color3.fromRGB(170, 178, 205), material = Enum.Material.SmoothPlastic },
			{ name = "icone_cadenas__body__icone_sombre", bone = "body", size = Vector3.new(0.431, 0.666, 0.19), offset = Vector3.new(0, 0.653, -0.295), color = Color3.fromRGB(44, 26, 76), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_cible = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_cible__body__icone_rouge", bone = "body", size = Vector3.new(2, 2, 0.5), offset = Vector3.new(0, 1, 0.05), color = Color3.fromRGB(240, 60, 92), material = Enum.Material.SmoothPlastic },
			{ name = "icone_cible__body__icone_blanc", bone = "body", size = Vector3.new(1.52, 1.52, 0.34), offset = Vector3.new(0, 1, -0.13), color = Color3.fromRGB(250, 248, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_coeur = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_coeur__body__icone_rouge", bone = "body", size = Vector3.new(2.136, 1.857, 0.6), offset = Vector3.new(0, 0.932, 0), color = Color3.fromRGB(240, 60, 92), material = Enum.Material.SmoothPlastic },
			{ name = "icone_coeur__body__icone_blanc", bone = "body", size = Vector3.new(0.362, 0.302, 0.14), offset = Vector3.new(0.55, 1.4, -0.3), color = Color3.fromRGB(250, 248, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_couronne = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_couronne__body__icone_or", bone = "body", size = Vector3.new(2.161, 1.64, 0.42), offset = Vector3.new(0, 1.2, 0.01), color = Color3.fromRGB(255, 200, 50), material = Enum.Material.SmoothPlastic },
			{ name = "icone_couronne__body__icone_or_sombre", bone = "body", size = Vector3.new(1.9, 0.44, 0.6), offset = Vector3.new(0, 0.24, 0), color = Color3.fromRGB(214, 138, 20), material = Enum.Material.SmoothPlastic },
			{ name = "icone_couronne__body__icone_rouge", bone = "body", size = Vector3.new(0.571, 0.69, 0.342), offset = Vector3.new(0, 0.82, -0.23), color = Color3.fromRGB(240, 60, 92), material = Enum.Material.SmoothPlastic },
			{ name = "icone_couronne__body__icone_cristal", bone = "body", size = Vector3.new(1.538, 0.506, 0.251), offset = Vector3.new(0, 0.24, -0.31), color = Color3.fromRGB(120, 225, 255), material = Enum.Material.SmoothPlastic },
			{ name = "icone_couronne__body__icone_vert", bone = "body", size = Vector3.new(0.418, 0.506, 0.251), offset = Vector3.new(0, 0.24, -0.31), color = Color3.fromRGB(74, 200, 90), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_cristal = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_cristal__body__icone_cristal", bone = "body", size = Vector3.new(1.902, 1.909, 0.56), offset = Vector3.new(0, 0.956, 0.02), color = Color3.fromRGB(120, 225, 255), material = Enum.Material.SmoothPlastic },
			{ name = "icone_cristal__body__icone_cristal_clair", bone = "body", size = Vector3.new(1.58, 1.52, 0.15), offset = Vector3.new(-0.03, 1.01, -0.275), color = Color3.fromRGB(205, 246, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_eclair = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_eclair__body__icone_or", bone = "body", size = Vector3.new(1.412, 2.02, 0.6), offset = Vector3.new(0.002, 1.03, 0), color = Color3.fromRGB(255, 200, 50), material = Enum.Material.SmoothPlastic },
			{ name = "icone_eclair__body__icone_blanc", bone = "body", size = Vector3.new(0.44, 0.87, 0.11), offset = Vector3.new(0.225, 1.43, -0.3), color = Color3.fromRGB(250, 248, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_etoile = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_etoile__body__icone_or", bone = "body", size = Vector3.new(1.766, 1.698, 0.6), offset = Vector3.new(0, 0.849, 0), color = Color3.fromRGB(255, 200, 50), material = Enum.Material.SmoothPlastic },
			{ name = "icone_etoile__body__icone_blanc", bone = "body", size = Vector3.new(0.211, 0.316, 0.14), offset = Vector3.new(0.2, 1.24, -0.3), color = Color3.fromRGB(250, 248, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_fleche = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_fleche__body__icone_menthe", bone = "body", size = Vector3.new(1.806, 2.004, 0.6), offset = Vector3.new(0, 1.002, 0), color = Color3.fromRGB(80, 235, 175), material = Enum.Material.SmoothPlastic },
			{ name = "icone_fleche__body__icone_blanc", bone = "body", size = Vector3.new(0.345, 0.345, 0.14), offset = Vector3.new(0.4, 1.36, -0.3), color = Color3.fromRGB(250, 248, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_lune = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_lune__body__icone_or", bone = "body", size = Vector3.new(1.804, 1.927, 0.601), offset = Vector3.new(0.049, 0.99, 0), color = Color3.fromRGB(255, 200, 50), material = Enum.Material.SmoothPlastic },
			{ name = "icone_lune__body__icone_blanc", bone = "body", size = Vector3.new(0.217, 0.334, 0.14), offset = Vector3.new(0.66, 1.38, -0.3), color = Color3.fromRGB(250, 248, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_sablier = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_sablier__body__icone_or", bone = "body", size = Vector3.new(1.66, 2, 0.68), offset = Vector3.new(0, 1, 0), color = Color3.fromRGB(255, 200, 50), material = Enum.Material.SmoothPlastic },
			{ name = "icone_sablier__body__icone_cristal_clair", bone = "body", size = Vector3.new(1.12, 1.2, 0.601), offset = Vector3.new(0, 1.16, 0), color = Color3.fromRGB(205, 246, 255), material = Enum.Material.SmoothPlastic },
			{ name = "icone_sablier__body__icone_sable", bone = "body", size = Vector3.new(1.12, 1.22, 0.601), offset = Vector3.new(0, 0.85, 0), color = Color3.fromRGB(255, 218, 130), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_trefle = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_trefle__body__icone_vert", bone = "body", size = Vector3.new(1.959, 2.105, 0.44), offset = Vector3.new(0, 1.067, 0), color = Color3.fromRGB(74, 200, 90), material = Enum.Material.SmoothPlastic },
			{ name = "icone_trefle__body__icone_menthe", bone = "body", size = Vector3.new(1.047, 1.047, 0.18), offset = Vector3.new(0, 1.14, -0.19), color = Color3.fromRGB(80, 235, 175), material = Enum.Material.SmoothPlastic },
		},
	},
	icone_trophee = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "icone_trophee__body__icone_or", bone = "body", size = Vector3.new(2.136, 1.72, 0.814), offset = Vector3.new(0, 1.14, 0), color = Color3.fromRGB(255, 200, 50), material = Enum.Material.SmoothPlastic },
			{ name = "icone_trophee__body__icone_or_sombre", bone = "body", size = Vector3.new(1.2, 0.36, 0.6), offset = Vector3.new(0, 0.18, 0), color = Color3.fromRGB(214, 138, 20), material = Enum.Material.SmoothPlastic },
			{ name = "icone_trophee__body__icone_blanc", bone = "body", size = Vector3.new(0.64, 0.609, 0.18), offset = Vector3.new(0, 1.448, -0.37), color = Color3.fromRGB(250, 248, 255), material = Enum.Material.SmoothPlastic },
		},
	},
}

return Models
