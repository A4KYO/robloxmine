--!strict
-- Manifeste des maillages (ReplicatedStorage.HopModeles). Généré par assets/sculta/build.py : ne pas modifier.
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
	aigle = {
		bones = {
			body = { pivot = Vector3.new(0, 2.195, 0.246) },
			head = { pivot = Vector3.new(0, 3.128, -0.688), parent = "body" },
			wingL = { pivot = Vector3.new(-0.934, 2.833, 0.197), parent = "body" },
			wingR = { pivot = Vector3.new(0.934, 2.833, 0.197), parent = "body" },
			tail = { pivot = Vector3.new(0, 1.752, 1.474), parent = "body" },
			legFL = { pivot = Vector3.new(-0.639, 1.212, 0.098) },
			legFR = { pivot = Vector3.new(0.639, 1.212, 0.098) },
		},
		parts = {
			{ name = "aigle__body__aigle_brun", bone = "body", size = Vector3.new(2.245, 2.775, 3.053), offset = Vector3.new(0, 2.244, 0.334), color = Color3.fromRGB(118, 70, 38), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__head__aigle_blanc", bone = "head", size = Vector3.new(1.867, 2.142, 1.961), offset = Vector3.new(-0.004, 3.912, -0.828), color = Color3.fromRGB(252, 250, 242), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__head__aigle_jaune", bone = "head", size = Vector3.new(0.786, 0.95, 1.471), offset = Vector3.new(0, 3.65, -1.866), color = Color3.fromRGB(255, 184, 24), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__head__aigle_sombre", bone = "head", size = Vector3.new(1.725, 0.334, 0.517), offset = Vector3.new(0, 4.319, -1.754), color = Color3.fromRGB(66, 40, 30), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__head__oeil_blanc", bone = "head", size = Vector3.new(1.398, 0.629, 0.398), offset = Vector3.new(0, 4.023, -1.695), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__head__oeil_noir", bone = "head", size = Vector3.new(1.231, 0.428, 0.211), offset = Vector3.new(0, 4.01, -1.826), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__head__reflet", bone = "head", size = Vector3.new(1.166, 0.305, 0.146), offset = Vector3.new(-0.018, 4.036, -1.887), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "aigle__wingL__aigle_sombre", bone = "wingL", size = Vector3.new(4.07, 2.822, 1.34), offset = Vector3.new(-2.843, 3.589, 0.512), color = Color3.fromRGB(66, 40, 30), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__wingL__aigle_brun", bone = "wingL", size = Vector3.new(3.37, 1.847, 0.893), offset = Vector3.new(-2.006, 3.39, 0.071), color = Color3.fromRGB(118, 70, 38), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__wingR__aigle_sombre", bone = "wingR", size = Vector3.new(4.07, 2.822, 1.34), offset = Vector3.new(2.843, 3.589, 0.512), color = Color3.fromRGB(66, 40, 30), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__wingR__aigle_brun", bone = "wingR", size = Vector3.new(3.37, 1.847, 0.893), offset = Vector3.new(2.006, 3.39, 0.071), color = Color3.fromRGB(118, 70, 38), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__tail__aigle_blanc", bone = "tail", size = Vector3.new(2.365, 0.613, 1.888), offset = Vector3.new(0.001, 1.643, 2), color = Color3.fromRGB(252, 250, 242), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__legFL__aigle_jaune", bone = "legFL", size = Vector3.new(0.896, 1.541, 1.188), offset = Vector3.new(-0.643, 0.771, -0.22), color = Color3.fromRGB(255, 184, 24), material = Enum.Material.SmoothPlastic },
			{ name = "aigle__legFR__aigle_jaune", bone = "legFR", size = Vector3.new(0.89, 1.539, 1.175), offset = Vector3.new(0.635, 0.771, -0.222), color = Color3.fromRGB(255, 184, 24), material = Enum.Material.SmoothPlastic },
		},
	},
	dragon = {
		bones = {
			body = { pivot = Vector3.new(0, 4.875, 0.594) },
			head = { pivot = Vector3.new(0, 6.657, -1.663), parent = "body" },
			wingL = { pivot = Vector3.new(-1.782, 7.014, 0.95), parent = "body" },
			wingR = { pivot = Vector3.new(1.782, 7.014, 0.95), parent = "body" },
			tail = { pivot = Vector3.new(0, 4.044, 3.326), parent = "body" },
			legFL = { pivot = Vector3.new(-2.02, 3.093, -1.188) },
			legFR = { pivot = Vector3.new(2.02, 3.093, -1.188) },
			legBL = { pivot = Vector3.new(-2.02, 3.093, 2.614) },
			legBR = { pivot = Vector3.new(2.02, 3.093, 2.614) },
		},
		parts = {
			{ name = "dragon__body__dragon_violet", bone = "body", size = Vector3.new(5.327, 7.306, 7.117), offset = Vector3.new(0, 5.635, 0.221), color = Color3.fromRGB(146, 50, 206), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__body__dragon_aile", bone = "body", size = Vector3.new(3.098, 5.34, 6.6), offset = Vector3.new(0, 5.425, 0.297), color = Color3.fromRGB(236, 84, 168), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__head__dragon_violet", bone = "head", size = Vector3.new(4.625, 3.668, 4.853), offset = Vector3.new(0, 9.271, -3.089), color = Color3.fromRGB(146, 50, 206), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__head__dragon_orange", bone = "head", size = Vector3.new(9.116, 4.359, 1.923), offset = Vector3.new(0.007, 9.821, -1.842), color = Color3.fromRGB(255, 158, 32), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__head__oeil_blanc", bone = "head", size = Vector3.new(3.482, 2.642, 1.656), offset = Vector3.new(0, 9.316, -4.802), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__head__oeil_noir", bone = "head", size = Vector3.new(3.061, 2.1, 1.113), offset = Vector3.new(0, 9.288, -5.069), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__head__reflet", bone = "head", size = Vector3.new(2.89, 0.784, 0.335), offset = Vector3.new(-0.045, 9.837, -4.911), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "dragon__wingL__dragon_aile", bone = "wingL", size = Vector3.new(3.921, 4.305, 2.262), offset = Vector3.new(-2.527, 7.316, 1.673), color = Color3.fromRGB(236, 84, 168), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__wingR__dragon_aile", bone = "wingR", size = Vector3.new(3.921, 4.305, 2.262), offset = Vector3.new(2.527, 7.316, 1.673), color = Color3.fromRGB(236, 84, 168), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__tail__dragon_violet", bone = "tail", size = Vector3.new(7.34, 4.937, 7.482), offset = Vector3.new(-2.246, 3.103, 5.185), color = Color3.fromRGB(146, 50, 206), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legFL__dragon_violet", bone = "legFL", size = Vector3.new(2.116, 4.645, 2.69), offset = Vector3.new(-2.003, 2.322, -1.845), color = Color3.fromRGB(146, 50, 206), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legFR__dragon_violet", bone = "legFR", size = Vector3.new(2.116, 4.645, 2.69), offset = Vector3.new(2.003, 2.322, -1.845), color = Color3.fromRGB(146, 50, 206), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legBL__dragon_violet", bone = "legBL", size = Vector3.new(2.481, 4.66, 3.43), offset = Vector3.new(-1.886, 2.379, 1.809), color = Color3.fromRGB(146, 50, 206), material = Enum.Material.SmoothPlastic },
			{ name = "dragon__legBR__dragon_violet", bone = "legBR", size = Vector3.new(2.455, 4.66, 3.43), offset = Vector3.new(1.873, 2.379, 1.809), color = Color3.fromRGB(146, 50, 206), material = Enum.Material.SmoothPlastic },
		},
	},
	elephant = {
		bones = {
			body = { pivot = Vector3.new(0, 5.078, 1.324) },
			head = { pivot = Vector3.new(0, 6.402, -1.891), parent = "body" },
			trunk = { pivot = Vector3.new(0, 5.456, -4.822), parent = "head" },
			tail = { pivot = Vector3.new(0, 6.118, 5.484), parent = "body" },
			legFL = { pivot = Vector3.new(-2.175, 3.754, -1.324) },
			legFR = { pivot = Vector3.new(2.175, 3.754, -1.324) },
			legBL = { pivot = Vector3.new(-2.175, 3.754, 3.971) },
			legBR = { pivot = Vector3.new(2.175, 3.754, 3.971) },
		},
		parts = {
			{ name = "elephant__body__elephant_gris", bone = "body", size = Vector3.new(6.566, 6.055, 8.336), offset = Vector3.new(0, 5.572, 1.615), color = Color3.fromRGB(138, 156, 190), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__head__elephant_gris", bone = "head", size = Vector3.new(11.415, 5.47, 4.469), offset = Vector3.new(0.004, 7.265, -3.489), color = Color3.fromRGB(138, 156, 190), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__head__elephant_rose", bone = "head", size = Vector3.new(10.296, 3.309, 2.922), offset = Vector3.new(-0.003, 7.063, -3.684), color = Color3.fromRGB(240, 160, 186), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__head__ivoire", bone = "head", size = Vector3.new(3.953, 1.912, 3.247), offset = Vector3.new(0, 5.037, -5.815), color = Color3.fromRGB(255, 244, 208), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__head__oeil_blanc", bone = "head", size = Vector3.new(3.59, 1.418, 0.793), offset = Vector3.new(0, 7.3, -5.22), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__head__oeil_noir", bone = "head", size = Vector3.new(3.7, 1.765, 1.321), offset = Vector3.new(0, 7.672, -5.035), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__head__reflet", bone = "head", size = Vector3.new(3.024, 0.671, 0.257), offset = Vector3.new(-0.04, 7.327, -5.628), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "elephant__trunk__elephant_gris", bone = "trunk", size = Vector3.new(2.175, 6.221, 5.078), offset = Vector3.new(0, 4.075, -5.913), color = Color3.fromRGB(138, 156, 190), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__tail__elephant_gris", bone = "tail", size = Vector3.new(0.935, 3.803, 1.787), offset = Vector3.new(0, 4.463, 6.02), color = Color3.fromRGB(138, 156, 190), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__legFL__elephant_gris", bone = "legFL", size = Vector3.new(2.632, 5.573, 2.476), offset = Vector3.new(-2.068, 2.786, -1.383), color = Color3.fromRGB(138, 156, 190), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__legFR__elephant_gris", bone = "legFR", size = Vector3.new(2.624, 5.573, 2.482), offset = Vector3.new(2.064, 2.786, -1.38), color = Color3.fromRGB(138, 156, 190), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__legBL__elephant_gris", bone = "legBL", size = Vector3.new(2.66, 5.573, 2.37), offset = Vector3.new(-2.082, 2.786, 3.971), color = Color3.fromRGB(138, 156, 190), material = Enum.Material.SmoothPlastic },
			{ name = "elephant__legBR__elephant_gris", bone = "legBR", size = Vector3.new(2.66, 5.573, 2.364), offset = Vector3.new(2.082, 2.786, 3.974), color = Color3.fromRGB(138, 156, 190), material = Enum.Material.SmoothPlastic },
		},
	},
	fantome = {
		bones = {
			body = { pivot = Vector3.new(0, 0.775, 0) },
			armL = { pivot = Vector3.new(-0.501, 0.793, -0.036), parent = "body" },
			armR = { pivot = Vector3.new(0.501, 0.793, -0.036), parent = "body" },
		},
		parts = {
			{ name = "fantome__body__fantome_corps", bone = "body", size = Vector3.new(1.327, 2, 1.49), offset = Vector3.new(0, 1, 0), color = Color3.fromRGB(222, 240, 255), material = Enum.Material.SmoothPlastic },
			{ name = "fantome__body__fantome_joue", bone = "body", size = Vector3.new(1, 0.255, 0.281), offset = Vector3.new(0, 0.82, -0.537), color = Color3.fromRGB(255, 150, 180), material = Enum.Material.SmoothPlastic },
			{ name = "fantome__body__oeil_blanc", bone = "body", size = Vector3.new(0.779, 0.415, 0.208), offset = Vector3.new(0, 1.15, -0.582), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "fantome__body__oeil_noir", bone = "body", size = Vector3.new(0.676, 0.589, 0.187), offset = Vector3.new(0, 0.989, -0.613), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "fantome__body__reflet", bone = "body", size = Vector3.new(0.63, 0.19, 0.067), offset = Vector3.new(-0.01, 1.157, -0.689), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "fantome__armL__fantome_corps", bone = "armL", size = Vector3.new(0.654, 0.384, 0.436), offset = Vector3.new(-0.714, 0.821, -0.104), color = Color3.fromRGB(222, 240, 255), material = Enum.Material.SmoothPlastic },
			{ name = "fantome__armR__fantome_corps", bone = "armR", size = Vector3.new(0.654, 0.384, 0.436), offset = Vector3.new(0.714, 0.821, -0.104), color = Color3.fromRGB(222, 240, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	girafe = {
		bones = {
			body = { pivot = Vector3.new(0, 5.477, 0.783) },
			head = { pivot = Vector3.new(0, 6.391, -1.436), parent = "body" },
			tail = { pivot = Vector3.new(0, 5.999, 3.524), parent = "body" },
			legFL = { pivot = Vector3.new(-1.24, 4.824, -1.175) },
			legFR = { pivot = Vector3.new(1.24, 4.824, -1.175) },
			legBL = { pivot = Vector3.new(-1.24, 4.824, 2.741) },
			legBR = { pivot = Vector3.new(1.24, 4.824, 2.741) },
		},
		parts = {
			{ name = "girafe__body__girafe_jaune", bone = "body", size = Vector3.new(4.407, 4.161, 6.504), offset = Vector3.new(0, 5.864, 0.647), color = Color3.fromRGB(255, 200, 72), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__body__girafe_brun", bone = "body", size = Vector3.new(4.557, 3.12, 4.724), offset = Vector3.new(0.001, 6.342, 0.888), color = Color3.fromRGB(160, 84, 34), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__head__girafe_jaune", bone = "head", size = Vector3.new(6.919, 9.02, 6.001), offset = Vector3.new(0.009, 8.917, -2.449), color = Color3.fromRGB(255, 200, 72), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__head__girafe_brun", bone = "head", size = Vector3.new(5.637, 7.896, 4.036), offset = Vector3.new(0, 10.052, -1.636), color = Color3.fromRGB(160, 84, 34), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__head__girafe_museau", bone = "head", size = Vector3.new(2.219, 1.37, 1.781), offset = Vector3.new(0, 10.567, -5.156), color = Color3.fromRGB(255, 232, 176), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__head__oeil_blanc", bone = "head", size = Vector3.new(2.796, 1.41, 0.811), offset = Vector3.new(0, 11.69, -4.438), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__head__oeil_noir", bone = "head", size = Vector3.new(3.487, 2.827, 1.627), offset = Vector3.new(0, 11.484, -5.303), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__head__reflet", bone = "head", size = Vector3.new(2.324, 0.663, 0.298), offset = Vector3.new(-0.037, 11.716, -4.829), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "girafe__tail__girafe_brun", bone = "tail", size = Vector3.new(0.844, 3.893, 1.844), offset = Vector3.new(0, 4.312, 4.056), color = Color3.fromRGB(160, 84, 34), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__legFL__girafe_jaune", bone = "legFL", size = Vector3.new(1.76, 6.316, 1.67), offset = Vector3.new(-1.116, 3.158, -1.185), color = Color3.fromRGB(255, 200, 72), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__legFR__girafe_jaune", bone = "legFR", size = Vector3.new(1.774, 6.316, 1.67), offset = Vector3.new(1.122, 3.158, -1.185), color = Color3.fromRGB(255, 200, 72), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__legBL__girafe_jaune", bone = "legBL", size = Vector3.new(1.76, 6.316, 1.67), offset = Vector3.new(-1.116, 3.158, 2.73), color = Color3.fromRGB(255, 200, 72), material = Enum.Material.SmoothPlastic },
			{ name = "girafe__legBR__girafe_jaune", bone = "legBR", size = Vector3.new(1.774, 6.316, 1.67), offset = Vector3.new(1.122, 3.158, 2.73), color = Color3.fromRGB(255, 200, 72), material = Enum.Material.SmoothPlastic },
		},
	},
	lapin = {
		bones = {
			body = { pivot = Vector3.new(0, 0.568, 0.197) },
			head = { pivot = Vector3.new(0, 0.864, -0.172), parent = "body" },
			earL = { pivot = Vector3.new(-0.246, 1.454, -0.246), parent = "head" },
			earR = { pivot = Vector3.new(0.246, 1.454, -0.246), parent = "head" },
			legFL = { pivot = Vector3.new(-0.344, 0.396, -0.246) },
			legFR = { pivot = Vector3.new(0.344, 0.396, -0.246) },
			legBL = { pivot = Vector3.new(-0.344, 0.396, 0.492) },
			legBR = { pivot = Vector3.new(0.344, 0.396, 0.492) },
		},
		parts = {
			{ name = "lapin__body__lapin_creme", bone = "body", size = Vector3.new(1.128, 0.958, 1.506), offset = Vector3.new(0, 0.656, 0.289), color = Color3.fromRGB(248, 236, 218), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__head__lapin_creme", bone = "head", size = Vector3.new(1.085, 0.916, 0.89), offset = Vector3.new(0.001, 1.238, -0.351), color = Color3.fromRGB(248, 236, 218), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__head__lapin_rose", bone = "head", size = Vector3.new(0.979, 0.148, 0.297), offset = Vector3.new(-0.002, 1.109, -0.717), color = Color3.fromRGB(255, 148, 176), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__head__oeil_blanc", bone = "head", size = Vector3.new(0.768, 0.61, 0.194), offset = Vector3.new(0, 1.159, -0.713), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__head__oeil_noir", bone = "head", size = Vector3.new(0.672, 0.428, 0.111), offset = Vector3.new(0, 1.184, -0.787), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__head__reflet", bone = "head", size = Vector3.new(0.629, 0.17, 0.063), offset = Vector3.new(-0.01, 1.288, -0.813), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "lapin__earL__lapin_creme", bone = "earL", size = Vector3.new(0.523, 1.358, 0.25), offset = Vector3.new(-0.372, 1.921, -0.204), color = Color3.fromRGB(248, 236, 218), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__earR__lapin_creme", bone = "earR", size = Vector3.new(0.75, 1.107, 0.239), offset = Vector3.new(0.489, 1.8, -0.24), color = Color3.fromRGB(248, 236, 218), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__earL__lapin_rose", bone = "earL", size = Vector3.new(0.235, 0.604, 0.072), offset = Vector3.new(-0.38, 2.001, -0.307), color = Color3.fromRGB(255, 148, 176), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__earR__lapin_rose", bone = "earR", size = Vector3.new(0.234, 0.492, 0.063), offset = Vector3.new(0.395, 1.943, -0.346), color = Color3.fromRGB(255, 148, 176), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__legFL__lapin_creme", bone = "legFL", size = Vector3.new(0.399, 0.829, 0.589), offset = Vector3.new(-0.257, 0.414, -0.33), color = Color3.fromRGB(248, 236, 218), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__legFR__lapin_creme", bone = "legFR", size = Vector3.new(0.399, 0.829, 0.589), offset = Vector3.new(0.257, 0.414, -0.33), color = Color3.fromRGB(248, 236, 218), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__legBL__lapin_creme", bone = "legBL", size = Vector3.new(0.481, 0.648, 1.039), offset = Vector3.new(-0.395, 0.34, 0.116), color = Color3.fromRGB(248, 236, 218), material = Enum.Material.SmoothPlastic },
			{ name = "lapin__legBR__lapin_creme", bone = "legBR", size = Vector3.new(0.481, 0.648, 1.039), offset = Vector3.new(0.395, 0.34, 0.116), color = Color3.fromRGB(248, 236, 218), material = Enum.Material.SmoothPlastic },
		},
	},
	mouton = {
		bones = {
			body = { pivot = Vector3.new(0, 2.014, 0.318) },
			head = { pivot = Vector3.new(0, 2.571, -1.194), parent = "body" },
			legFL = { pivot = Vector3.new(-0.756, 1.456, -0.756) },
			legFR = { pivot = Vector3.new(0.756, 1.456, -0.756) },
			legBL = { pivot = Vector3.new(-0.756, 1.456, 1.234) },
			legBR = { pivot = Vector3.new(0.756, 1.456, 1.234) },
		},
		parts = {
			{ name = "mouton__body__laine", bone = "body", size = Vector3.new(3.074, 2.768, 4.166), offset = Vector3.new(0.006, 2.293, 0.463), color = Color3.fromRGB(255, 252, 244), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__head__mouton_peau", bone = "head", size = Vector3.new(2.87, 1.47, 1.601), offset = Vector3.new(0.004, 2.765, -1.644), color = Color3.fromRGB(72, 62, 84), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__head__laine", bone = "head", size = Vector3.new(1.322, 0.826, 1.008), offset = Vector3.new(0, 3.587, -1.59), color = Color3.fromRGB(255, 252, 244), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__head__mouton_rose", bone = "head", size = Vector3.new(0.35, 0.39, 0.191), offset = Vector3.new(0, 2.404, -2.388), color = Color3.fromRGB(255, 140, 165), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__head__oeil_blanc", bone = "head", size = Vector3.new(1.032, 0.498, 0.281), offset = Vector3.new(0, 2.909, -2.197), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__head__oeil_noir", bone = "head", size = Vector3.new(0.888, 0.796, 0.264), offset = Vector3.new(0, 2.67, -2.357), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__head__reflet", bone = "head", size = Vector3.new(0.824, 0.236, 0.089), offset = Vector3.new(-0.014, 2.919, -2.343), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "mouton__legFL__mouton_peau", bone = "legFL", size = Vector3.new(0.617, 1.944, 0.59), offset = Vector3.new(-0.719, 0.972, -0.793), color = Color3.fromRGB(72, 62, 84), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__legFR__mouton_peau", bone = "legFR", size = Vector3.new(0.617, 1.944, 0.59), offset = Vector3.new(0.719, 0.972, -0.793), color = Color3.fromRGB(72, 62, 84), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__legBL__mouton_peau", bone = "legBL", size = Vector3.new(0.62, 1.944, 0.59), offset = Vector3.new(-0.718, 0.972, 1.198), color = Color3.fromRGB(72, 62, 84), material = Enum.Material.SmoothPlastic },
			{ name = "mouton__legBR__mouton_peau", bone = "legBR", size = Vector3.new(0.62, 1.944, 0.59), offset = Vector3.new(0.718, 0.972, 1.198), color = Color3.fromRGB(72, 62, 84), material = Enum.Material.SmoothPlastic },
		},
	},
	ours = {
		bones = {
			body = { pivot = Vector3.new(0, 3.136, 0.668) },
			head = { pivot = Vector3.new(0, 4.138, -1.537), parent = "body" },
			legFL = { pivot = Vector3.new(-1.537, 2.401, -1.269) },
			legFR = { pivot = Vector3.new(1.537, 2.401, -1.269) },
			legBL = { pivot = Vector3.new(-1.537, 2.401, 2.472) },
			legBR = { pivot = Vector3.new(1.537, 2.401, 2.472) },
		},
		parts = {
			{ name = "ours__body__ours_blanc", bone = "body", size = Vector3.new(4.116, 3.93, 6.198), offset = Vector3.new(0, 3.576, 1.044), color = Color3.fromRGB(236, 242, 252), material = Enum.Material.SmoothPlastic },
			{ name = "ours__body__ours_echarpe", bone = "body", size = Vector3.new(3.755, 3.854, 2.896), offset = Vector3.new(0, 3.192, -1.787), color = Color3.fromRGB(232, 62, 74), material = Enum.Material.SmoothPlastic },
			{ name = "ours__head__ours_blanc", bone = "head", size = Vector3.new(3.699, 3.368, 3.279), offset = Vector3.new(-0.005, 5.316, -2.486), color = Color3.fromRGB(236, 242, 252), material = Enum.Material.SmoothPlastic },
			{ name = "ours__head__ours_gris", bone = "head", size = Vector3.new(3.193, 2.007, 2.42), offset = Vector3.new(0, 5.743, -3.12), color = Color3.fromRGB(64, 72, 98), material = Enum.Material.SmoothPlastic },
			{ name = "ours__head__oeil_blanc", bone = "head", size = Vector3.new(2.091, 0.768, 0.44), offset = Vector3.new(0, 5.508, -3.32), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "ours__head__oeil_noir", bone = "head", size = Vector3.new(1.873, 1.413, 0.827), offset = Vector3.new(0, 5.047, -3.775), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "ours__head__reflet", bone = "head", size = Vector3.new(1.777, 0.366, 0.142), offset = Vector3.new(-0.022, 5.523, -3.547), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "ours__legFL__ours_blanc", bone = "legFL", size = Vector3.new(1.958, 3.931, 2.355), offset = Vector3.new(-1.281, 1.966, -1.512), color = Color3.fromRGB(236, 242, 252), material = Enum.Material.SmoothPlastic },
			{ name = "ours__legFR__ours_blanc", bone = "legFR", size = Vector3.new(1.958, 3.931, 2.355), offset = Vector3.new(1.281, 1.966, -1.512), color = Color3.fromRGB(236, 242, 252), material = Enum.Material.SmoothPlastic },
			{ name = "ours__legBL__ours_blanc", bone = "legBL", size = Vector3.new(1.958, 3.931, 2.355), offset = Vector3.new(-1.281, 1.966, 2.296), color = Color3.fromRGB(236, 242, 252), material = Enum.Material.SmoothPlastic },
			{ name = "ours__legBR__ours_blanc", bone = "legBR", size = Vector3.new(1.958, 3.931, 2.355), offset = Vector3.new(1.281, 1.966, 2.296), color = Color3.fromRGB(236, 242, 252), material = Enum.Material.SmoothPlastic },
		},
	},
	pingouin = {
		bones = {
			body = { pivot = Vector3.new(0, 1.349, 0) },
			head = { pivot = Vector3.new(0, 2.381, 0), parent = "body" },
			wingL = { pivot = Vector3.new(-0.994, 2.19, 0), parent = "body" },
			wingR = { pivot = Vector3.new(0.994, 2.19, 0), parent = "body" },
			legFL = { pivot = Vector3.new(-0.535, 0.546, 0) },
			legFR = { pivot = Vector3.new(0.535, 0.546, 0) },
		},
		parts = {
			{ name = "pingouin__body__pingouin_bleu", bone = "body", size = Vector3.new(2.343, 2.571, 2.536), offset = Vector3.new(0, 1.572, 0.222), color = Color3.fromRGB(40, 52, 94), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__body__pingouin_blanc", bone = "body", size = Vector3.new(1.502, 1.66, 0.583), offset = Vector3.new(0, 1.44, -0.788), color = Color3.fromRGB(250, 250, 255), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__head__pingouin_bleu", bone = "head", size = Vector3.new(1.933, 2.178, 1.753), offset = Vector3.new(0, 2.911, -0.024), color = Color3.fromRGB(40, 52, 94), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__head__pingouin_blanc", bone = "head", size = Vector3.new(1.381, 1.051, 0.515), offset = Vector3.new(0, 2.878, -0.678), color = Color3.fromRGB(250, 250, 255), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__head__pingouin_orange", bone = "head", size = Vector3.new(0.642, 0.437, 1.155), offset = Vector3.new(0, 2.629, -0.983), color = Color3.fromRGB(255, 162, 30), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__head__oeil_blanc", bone = "head", size = Vector3.new(1.209, 0.573, 0.314), offset = Vector3.new(0, 3.061, -0.818), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__head__oeil_noir", bone = "head", size = Vector3.new(1.048, 0.39, 0.157), offset = Vector3.new(0, 3.05, -0.928), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__head__reflet", bone = "head", size = Vector3.new(0.977, 0.27, 0.099), offset = Vector3.new(-0.016, 3.072, -0.981), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "pingouin__wingL__pingouin_bleu", bone = "wingL", size = Vector3.new(1.287, 1.568, 0.364), offset = Vector3.new(-1.231, 1.694, -0.021), color = Color3.fromRGB(40, 52, 94), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__wingR__pingouin_bleu", bone = "wingR", size = Vector3.new(1.287, 1.568, 0.364), offset = Vector3.new(1.231, 1.694, -0.021), color = Color3.fromRGB(40, 52, 94), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__legFL__pingouin_orange", bone = "legFL", size = Vector3.new(0.691, 0.9, 1.181), offset = Vector3.new(-0.575, 0.45, -0.392), color = Color3.fromRGB(255, 162, 30), material = Enum.Material.SmoothPlastic },
			{ name = "pingouin__legFR__pingouin_orange", bone = "legFR", size = Vector3.new(0.689, 0.899, 1.189), offset = Vector3.new(0.571, 0.45, -0.395), color = Color3.fromRGB(255, 162, 30), material = Enum.Material.SmoothPlastic },
		},
	},
	renard = {
		bones = {
			body = { pivot = Vector3.new(0, 1.348, 0.336) },
			head = { pivot = Vector3.new(0, 1.818, -0.739), parent = "body" },
			tail = { pivot = Vector3.new(0, 1.482, 1.412), parent = "body" },
			legFL = { pivot = Vector3.new(-0.471, 1.012, -0.471) },
			legFR = { pivot = Vector3.new(0.471, 1.012, -0.471) },
			legBL = { pivot = Vector3.new(-0.471, 1.012, 1.143) },
			legBR = { pivot = Vector3.new(0.471, 1.012, 1.143) },
		},
		parts = {
			{ name = "renard__body__renard_roux", bone = "body", size = Vector3.new(1.201, 1.585, 2.627), offset = Vector3.new(0, 1.624, 0.111), color = Color3.fromRGB(245, 118, 30), material = Enum.Material.SmoothPlastic },
			{ name = "renard__body__renard_blanc", bone = "body", size = Vector3.new(0.853, 1.028, 0.744), offset = Vector3.new(0, 1.339, -0.682), color = Color3.fromRGB(255, 244, 228), material = Enum.Material.SmoothPlastic },
			{ name = "renard__head__renard_roux", bone = "head", size = Vector3.new(2.04, 1.65, 1.527), offset = Vector3.new(0.009, 2.513, -1.258), color = Color3.fromRGB(245, 118, 30), material = Enum.Material.SmoothPlastic },
			{ name = "renard__head__renard_blanc", bone = "head", size = Vector3.new(1.99, 1.436, 1.191), offset = Vector3.new(-0.001, 2.379, -1.436), color = Color3.fromRGB(255, 244, 228), material = Enum.Material.SmoothPlastic },
			{ name = "renard__head__renard_brun", bone = "head", size = Vector3.new(1.699, 0.783, 0.642), offset = Vector3.new(0, 2.992, -1.176), color = Color3.fromRGB(86, 46, 48), material = Enum.Material.SmoothPlastic },
			{ name = "renard__head__oeil_blanc", bone = "head", size = Vector3.new(1.002, 0.42, 0.245), offset = Vector3.new(0, 2.416, -1.499), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "renard__head__oeil_noir", bone = "head", size = Vector3.new(0.886, 0.636, 0.597), offset = Vector3.new(0, 2.233, -1.818), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "renard__head__reflet", bone = "head", size = Vector3.new(0.837, 0.201, 0.084), offset = Vector3.new(-0.012, 2.425, -1.623), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "renard__tail__renard_roux", bone = "tail", size = Vector3.new(1.124, 1.549, 1.718), offset = Vector3.new(-0.185, 1.918, 1.882), color = Color3.fromRGB(245, 118, 30), material = Enum.Material.SmoothPlastic },
			{ name = "renard__tail__renard_blanc", bone = "tail", size = Vector3.new(0.709, 0.708, 0.707), offset = Vector3.new(-0.294, 3.046, 2.278), color = Color3.fromRGB(255, 244, 228), material = Enum.Material.SmoothPlastic },
			{ name = "renard__legFL__renard_brun", bone = "legFL", size = Vector3.new(0.482, 1.333, 0.565), offset = Vector3.new(-0.409, 0.667, -0.561), color = Color3.fromRGB(86, 46, 48), material = Enum.Material.SmoothPlastic },
			{ name = "renard__legFR__renard_brun", bone = "legFR", size = Vector3.new(0.482, 1.333, 0.565), offset = Vector3.new(0.409, 0.667, -0.561), color = Color3.fromRGB(86, 46, 48), material = Enum.Material.SmoothPlastic },
			{ name = "renard__legBL__renard_brun", bone = "legBL", size = Vector3.new(0.482, 1.333, 0.565), offset = Vector3.new(-0.409, 0.667, 1.086), color = Color3.fromRGB(86, 46, 48), material = Enum.Material.SmoothPlastic },
			{ name = "renard__legBR__renard_brun", bone = "legBR", size = Vector3.new(0.482, 1.333, 0.565), offset = Vector3.new(0.409, 0.667, 1.086), color = Color3.fromRGB(86, 46, 48), material = Enum.Material.SmoothPlastic },
		},
	},
	sanglier = {
		bones = {
			body = { pivot = Vector3.new(0, 1.823, 0.32) },
			head = { pivot = Vector3.new(0, 2.023, -0.92), parent = "body" },
			tail = { pivot = Vector3.new(0, 2.303, 2.201), parent = "body" },
			legFL = { pivot = Vector3.new(-0.84, 1.223, -0.76) },
			legFR = { pivot = Vector3.new(0.84, 1.223, -0.76) },
			legBL = { pivot = Vector3.new(-0.84, 1.223, 1.521) },
			legBR = { pivot = Vector3.new(0.84, 1.223, 1.521) },
		},
		parts = {
			{ name = "sanglier__body__sanglier_brun", bone = "body", size = Vector3.new(2.375, 2.411, 3.636), offset = Vector3.new(0, 2.112, 0.521), color = Color3.fromRGB(128, 82, 66), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__body__sanglier_sombre", bone = "body", size = Vector3.new(0.56, 1.976, 2.89), offset = Vector3.new(0, 3.012, 0.567), color = Color3.fromRGB(66, 44, 48), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__sanglier_brun", bone = "head", size = Vector3.new(2.762, 2.261, 2.146), offset = Vector3.new(0.018, 2.354, -1.68), color = Color3.fromRGB(128, 82, 66), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__sanglier_groin", bone = "head", size = Vector3.new(2.376, 2.118, 1.633), offset = Vector3.new(0, 2.304, -2.049), color = Color3.fromRGB(232, 138, 128), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__sanglier_sombre", bone = "head", size = Vector3.new(1.552, 1.349, 1.027), offset = Vector3.new(0, 2.294, -2.41), color = Color3.fromRGB(66, 44, 48), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__ivoire", bone = "head", size = Vector3.new(1.981, 0.892, 0.841), offset = Vector3.new(0, 1.773, -2.262), color = Color3.fromRGB(255, 244, 208), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__oeil_blanc", bone = "head", size = Vector3.new(1.281, 0.46, 0.287), offset = Vector3.new(0, 2.512, -2.073), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__oeil_noir", bone = "head", size = Vector3.new(1.146, 1.424, 0.642), offset = Vector3.new(0, 1.947, -2.418), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__head__reflet", bone = "head", size = Vector3.new(1.088, 0.224, 0.098), offset = Vector3.new(-0.014, 2.521, -2.218), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "sanglier__tail__sanglier_sombre", bone = "tail", size = Vector3.new(0.275, 0.771, 0.844), offset = Vector3.new(0, 2.133, 2.397), color = Color3.fromRGB(66, 44, 48), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__legFL__sanglier_sombre", bone = "legFL", size = Vector3.new(0.789, 1.876, 0.749), offset = Vector3.new(-0.73, 0.938, -0.76), color = Color3.fromRGB(66, 44, 48), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__legFR__sanglier_sombre", bone = "legFR", size = Vector3.new(0.789, 1.876, 0.749), offset = Vector3.new(0.73, 0.938, -0.76), color = Color3.fromRGB(66, 44, 48), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__legBL__sanglier_sombre", bone = "legBL", size = Vector3.new(0.789, 1.876, 0.749), offset = Vector3.new(-0.73, 0.938, 1.521), color = Color3.fromRGB(66, 44, 48), material = Enum.Material.SmoothPlastic },
			{ name = "sanglier__legBR__sanglier_sombre", bone = "legBR", size = Vector3.new(0.789, 1.876, 0.749), offset = Vector3.new(0.73, 0.938, 1.521), color = Color3.fromRGB(66, 44, 48), material = Enum.Material.SmoothPlastic },
		},
	},
	singe = {
		bones = {
			body = { pivot = Vector3.new(0, 1.429, 0) },
			head = { pivot = Vector3.new(0, 2.196, 0), parent = "body" },
			tail = { pivot = Vector3.new(0, 1.045, 0.537), parent = "body" },
			armL = { pivot = Vector3.new(-0.691, 1.851, -0.038), parent = "body" },
			armR = { pivot = Vector3.new(0.691, 1.851, -0.038), parent = "body" },
			legFL = { pivot = Vector3.new(-0.46, 0.892, 0) },
			legFR = { pivot = Vector3.new(0.46, 0.892, 0) },
		},
		parts = {
			{ name = "singe__body__singe_brun", bone = "body", size = Vector3.new(1.48, 1.869, 1.302), offset = Vector3.new(0, 1.505, 0.018), color = Color3.fromRGB(138, 82, 46), material = Enum.Material.SmoothPlastic },
			{ name = "singe__body__singe_beige", bone = "body", size = Vector3.new(0.86, 1.007, 0.444), offset = Vector3.new(0, 1.355, -0.452), color = Color3.fromRGB(248, 206, 160), material = Enum.Material.SmoothPlastic },
			{ name = "singe__head__singe_brun", bone = "head", size = Vector3.new(2.71, 1.951, 1.522), offset = Vector3.new(0.003, 3.024, -0.038), color = Color3.fromRGB(138, 82, 46), material = Enum.Material.SmoothPlastic },
			{ name = "singe__head__singe_beige", bone = "head", size = Vector3.new(2.536, 1.252, 0.988), offset = Vector3.new(0.004, 2.805, -0.482), color = Color3.fromRGB(248, 206, 160), material = Enum.Material.SmoothPlastic },
			{ name = "singe__head__oeil_blanc", bone = "head", size = Vector3.new(1.011, 0.898, 0.365), offset = Vector3.new(0, 2.898, -0.842), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "singe__head__oeil_noir", bone = "head", size = Vector3.new(0.853, 0.907, 0.27), offset = Vector3.new(0, 2.796, -0.866), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "singe__head__reflet", bone = "head", size = Vector3.new(0.782, 0.25, 0.08), offset = Vector3.new(-0.015, 3.088, -0.946), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "singe__armL__singe_brun", bone = "armL", size = Vector3.new(1.114, 1.703, 0.746), offset = Vector3.new(-0.814, 1.27, -0.169), color = Color3.fromRGB(138, 82, 46), material = Enum.Material.SmoothPlastic },
			{ name = "singe__armR__singe_brun", bone = "armR", size = Vector3.new(1.114, 1.703, 0.746), offset = Vector3.new(0.814, 1.27, -0.169), color = Color3.fromRGB(138, 82, 46), material = Enum.Material.SmoothPlastic },
			{ name = "singe__armL__singe_beige", bone = "armL", size = Vector3.new(0.524, 0.581, 0.405), offset = Vector3.new(-1.176, 0.42, -0.423), color = Color3.fromRGB(248, 206, 160), material = Enum.Material.SmoothPlastic },
			{ name = "singe__armR__singe_beige", bone = "armR", size = Vector3.new(0.524, 0.581, 0.405), offset = Vector3.new(1.176, 0.42, -0.423), color = Color3.fromRGB(248, 206, 160), material = Enum.Material.SmoothPlastic },
			{ name = "singe__legFL__singe_brun", bone = "legFL", size = Vector3.new(0.774, 1.398, 1.079), offset = Vector3.new(-0.438, 0.699, -0.227), color = Color3.fromRGB(138, 82, 46), material = Enum.Material.SmoothPlastic },
			{ name = "singe__legFR__singe_brun", bone = "legFR", size = Vector3.new(0.774, 1.398, 1.08), offset = Vector3.new(0.438, 0.699, -0.227), color = Color3.fromRGB(138, 82, 46), material = Enum.Material.SmoothPlastic },
			{ name = "singe__tail__singe_brun", bone = "tail", size = Vector3.new(0.384, 1.681, 1.708), offset = Vector3.new(0, 1.446, 1.094), color = Color3.fromRGB(138, 82, 46), material = Enum.Material.SmoothPlastic },
		},
	},
	souris = {
		bones = {
			body = { pivot = Vector3.new(0, 0.596, 0.193) },
			head = { pivot = Vector3.new(0, 0.827, -0.232), parent = "body" },
			tail = { pivot = Vector3.new(0, 0.48, 0.811), parent = "body" },
			legFL = { pivot = Vector3.new(-0.367, 0.383, -0.193) },
			legFR = { pivot = Vector3.new(0.367, 0.383, -0.193) },
			legBL = { pivot = Vector3.new(-0.367, 0.383, 0.579) },
			legBR = { pivot = Vector3.new(0.367, 0.383, 0.579) },
		},
		parts = {
			{ name = "souris__body__souris_gris", bone = "body", size = Vector3.new(0.998, 0.92, 1.331), offset = Vector3.new(0, 0.632, 0.201), color = Color3.fromRGB(158, 160, 190), material = Enum.Material.SmoothPlastic },
			{ name = "souris__body__souris_ventre", bone = "body", size = Vector3.new(0.603, 0.443, 0.576), offset = Vector3.new(0, 0.412, -0.172), color = Color3.fromRGB(232, 230, 244), material = Enum.Material.SmoothPlastic },
			{ name = "souris__head__souris_gris", bone = "head", size = Vector3.new(1.883, 1.401, 1.112), offset = Vector3.new(0.002, 1.299, -0.54), color = Color3.fromRGB(158, 160, 190), material = Enum.Material.SmoothPlastic },
			{ name = "souris__head__souris_rose", bone = "head", size = Vector3.new(1.634, 0.966, 0.903), offset = Vector3.new(0, 1.364, -0.701), color = Color3.fromRGB(255, 150, 176), material = Enum.Material.SmoothPlastic },
			{ name = "souris__head__oeil_blanc", bone = "head", size = Vector3.new(0.785, 0.676, 0.278), offset = Vector3.new(0, 1.025, -0.905), color = Color3.fromRGB(255, 253, 248), material = Enum.Material.SmoothPlastic },
			{ name = "souris__head__oeil_noir", bone = "head", size = Vector3.new(1.402, 0.52, 0.217), offset = Vector3.new(0, 1.035, -0.996), color = Color3.fromRGB(28, 20, 46), material = Enum.Material.SmoothPlastic },
			{ name = "souris__head__reflet", bone = "head", size = Vector3.new(0.639, 0.177, 0.067), offset = Vector3.new(-0.01, 1.182, -0.974), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
			{ name = "souris__tail__souris_rose", bone = "tail", size = Vector3.new(0.68, 0.754, 0.899), offset = Vector3.new(-0.234, 0.559, 1.003), color = Color3.fromRGB(255, 150, 176), material = Enum.Material.SmoothPlastic },
			{ name = "souris__legFL__souris_rose", bone = "legFL", size = Vector3.new(0.378, 0.673, 0.346), offset = Vector3.new(-0.304, 0.336, -0.248), color = Color3.fromRGB(255, 150, 176), material = Enum.Material.SmoothPlastic },
			{ name = "souris__legFR__souris_rose", bone = "legFR", size = Vector3.new(0.378, 0.673, 0.346), offset = Vector3.new(0.304, 0.336, -0.248), color = Color3.fromRGB(255, 150, 176), material = Enum.Material.SmoothPlastic },
			{ name = "souris__legBL__souris_rose", bone = "legBL", size = Vector3.new(0.378, 0.673, 0.346), offset = Vector3.new(-0.304, 0.336, 0.524), color = Color3.fromRGB(255, 150, 176), material = Enum.Material.SmoothPlastic },
			{ name = "souris__legBR__souris_rose", bone = "legBR", size = Vector3.new(0.378, 0.673, 0.346), offset = Vector3.new(0.304, 0.336, 0.524), color = Color3.fromRGB(255, 150, 176), material = Enum.Material.SmoothPlastic },
		},
	},
	arbre_foret = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "arbre_foret__body__d_tronc", bone = "body", size = Vector3.new(3.551, 6.336, 2.976), offset = Vector3.new(-0.023, 3.168, -0.366), color = Color3.fromRGB(146, 98, 66), material = Enum.Material.Wood },
			{ name = "arbre_foret__body__d_sapin", bone = "body", size = Vector3.new(7.614, 8.615, 7.725), offset = Vector3.new(0.115, 8.207, 0), color = Color3.fromRGB(38, 126, 92), material = Enum.Material.Grass },
			{ name = "arbre_foret__body__d_sapin_clair", bone = "body", size = Vector3.new(6.379, 9.181, 6.472), offset = Vector3.new(0.096, 10.991, 0), color = Color3.fromRGB(74, 172, 112), material = Enum.Material.Grass },
			{ name = "arbre_foret__body__d_lueur", bone = "body", size = Vector3.new(0.55, 0.562, 0.55), offset = Vector3.new(-1.02, 15.281, 0), color = Color3.fromRGB(255, 202, 84), material = Enum.Material.Neon },
			{ name = "arbre_foret__body__d_noir", bone = "body", size = Vector3.new(1.047, 1.014, 0.258), offset = Vector3.new(0, 2.174, -0.94), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "arbre_foret__body__d_blanc", bone = "body", size = Vector3.new(0.78, 0.151, 0.127), offset = Vector3.new(0.06, 2.519, -1.096), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	arbre_jungle = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "arbre_jungle__body__d_tronc", bone = "body", size = Vector3.new(3.095, 14.382, 2.321), offset = Vector3.new(-0.697, 6.956, 0), color = Color3.fromRGB(146, 98, 66), material = Enum.Material.Wood },
			{ name = "arbre_jungle__body__d_feuille", bone = "body", size = Vector3.new(11.145, 2.542, 11.145), offset = Vector3.new(0, 14.504, 0), color = Color3.fromRGB(112, 204, 82), material = Enum.Material.Grass },
			{ name = "arbre_jungle__body__d_palme", bone = "body", size = Vector3.new(10.597, 15.583, 10.597), offset = Vector3.new(0, 7.79, 0), color = Color3.fromRGB(30, 168, 108), material = Enum.Material.Grass },
			{ name = "arbre_jungle__body__d_feuille_claire", bone = "body", size = Vector3.new(4.723, 2.464, 4.723), offset = Vector3.new(0, 15.651, 0), color = Color3.fromRGB(176, 236, 104), material = Enum.Material.Grass },
			{ name = "arbre_jungle__body__d_bois_fonce", bone = "body", size = Vector3.new(2.675, 1.488, 2.639), offset = Vector3.new(-0.012, 13.145, 0.075), color = Color3.fromRGB(86, 52, 58), material = Enum.Material.Wood },
			{ name = "arbre_jungle__body__d_liane", bone = "body", size = Vector3.new(8.227, 14.929, 1.434), offset = Vector3.new(-0.147, 7.62, -1.138), color = Color3.fromRGB(134, 190, 60), material = Enum.Material.Grass },
		},
	},
	arbre_prairie = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "arbre_prairie__body__d_tronc", bone = "body", size = Vector3.new(3.757, 8.112, 3.621), offset = Vector3.new(-0.174, 4.056, -0.355), color = Color3.fromRGB(146, 98, 66), material = Enum.Material.Wood },
			{ name = "arbre_prairie__body__d_feuille", bone = "body", size = Vector3.new(7.14, 4.78, 6.017), offset = Vector3.new(-0.011, 8.003, 0.137), color = Color3.fromRGB(112, 204, 82), material = Enum.Material.Grass },
			{ name = "arbre_prairie__body__d_feuille_claire", bone = "body", size = Vector3.new(4.994, 3.193, 3.954), offset = Vector3.new(-0.008, 10.496, -0.1), color = Color3.fromRGB(176, 236, 104), material = Enum.Material.Grass },
			{ name = "arbre_prairie__body__d_rouge", bone = "body", size = Vector3.new(6.102, 4.325, 2.437), offset = Vector3.new(-0.325, 8.697, -2.064), color = Color3.fromRGB(232, 62, 74), material = Enum.Material.SmoothPlastic },
			{ name = "arbre_prairie__body__d_noir", bone = "body", size = Vector3.new(1.231, 1.203, 0.302), offset = Vector3.new(0, 2.933, -0.981), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "arbre_prairie__body__d_blanc", bone = "body", size = Vector3.new(0.927, 0.178, 0.15), offset = Vector3.new(0.072, 3.34, -1.16), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	arche = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "arche__body__d_bois", bone = "body", size = Vector3.new(61.059, 11.67, 1.9), offset = Vector3.new(-0.222, 25.835, 0), color = Color3.fromRGB(132, 82, 66), material = Enum.Material.Wood },
			{ name = "arche__body__d_bois_fonce", bone = "body", size = Vector3.new(62.676, 27.512, 2.816), offset = Vector3.new(0, 14.949, 0), color = Color3.fromRGB(86, 52, 58), material = Enum.Material.Wood },
			{ name = "arche__body__d_pierre_fonce", bone = "body", size = Vector3.new(63.748, 2.53, 3.887), offset = Vector3.new(-0.013, 1.265, -0.02), color = Color3.fromRGB(112, 102, 150), material = Enum.Material.Slate },
			{ name = "arche__body__d_pierre", bone = "body", size = Vector3.new(63.2, 0.7, 3.2), offset = Vector3.new(0, 2.5, 0), color = Color3.fromRGB(170, 164, 202), material = Enum.Material.Slate },
			{ name = "arche__body__d_metal", bone = "body", size = Vector3.new(63.57, 23.478, 3.57), offset = Vector3.new(0, 16.461, 0), color = Color3.fromRGB(66, 56, 92), material = Enum.Material.Metal },
			{ name = "arche__body__d_liane", bone = "body", size = Vector3.new(61.816, 20.274, 1.006), offset = Vector3.new(0, 17.074, -1.196), color = Color3.fromRGB(134, 190, 60), material = Enum.Material.Grass },
			{ name = "arche__body__d_orange", bone = "body", size = Vector3.new(63.716, 2.541, 3.779), offset = Vector3.new(0, 29.47, 0), color = Color3.fromRGB(255, 134, 30), material = Enum.Material.SmoothPlastic },
			{ name = "arche__body__d_lueur", bone = "body", size = Vector3.new(62.355, 1.812, 1.436), offset = Vector3.new(0, 29.232, -1.254), color = Color3.fromRGB(255, 202, 84), material = Enum.Material.Neon },
			{ name = "arche__body__d_blanc", bone = "body", size = Vector3.new(4.082, 4.567, 3.278), offset = Vector3.new(-0.04, 28.933, 0.076), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
			{ name = "arche__body__d_noir", bone = "body", size = Vector3.new(1.704, 1.478, 0.382), offset = Vector3.new(-0.002, 29.311, -1.264), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "arche__body__d_rose", bone = "body", size = Vector3.new(2.565, 0.352, 0.283), offset = Vector3.new(-0.009, 28.981, -1.175), color = Color3.fromRGB(255, 128, 176), material = Enum.Material.SmoothPlastic },
			{ name = "arche__body__d_toit_clair", bone = "body", size = Vector3.new(17.694, 2.231, 1.3), offset = Vector3.new(0, 28.716, 0), color = Color3.fromRGB(124, 80, 178), material = Enum.Material.SmoothPlastic },
			{ name = "arche__body__d_toit", bone = "body", size = Vector3.new(22.4, 1.55, 0.3), offset = Vector3.new(0, 28.625, 0), color = Color3.fromRGB(70, 44, 112), material = Enum.Material.SmoothPlastic },
		},
	},
	autel = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "autel__body__d_pierre_fonce", bone = "body", size = Vector3.new(16, 0.26, 16), offset = Vector3.new(0, 0.13, 0), color = Color3.fromRGB(112, 102, 150), material = Enum.Material.Slate },
			{ name = "autel__body__d_pierre", bone = "body", size = Vector3.new(14.9, 0.3, 15.184), offset = Vector3.new(0, 0.25, 0), color = Color3.fromRGB(170, 164, 202), material = Enum.Material.Slate },
			{ name = "autel__body__d_toit", bone = "body", size = Vector3.new(10.8, 0.31, 10.8), offset = Vector3.new(0, 0.205, 0), color = Color3.fromRGB(70, 44, 112), material = Enum.Material.SmoothPlastic },
			{ name = "autel__body__d_menthe", bone = "body", size = Vector3.new(10.22, 0.38, 10.22), offset = Vector3.new(0, 0.36, 0), color = Color3.fromRGB(126, 255, 214), material = Enum.Material.Neon },
			{ name = "autel__body__d_noir", bone = "body", size = Vector3.new(2.048, 0.16, 1.879), offset = Vector3.new(0, 0.479, 0.24), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
		},
	},
	buisson = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "buisson__body__d_feuille", bone = "body", size = Vector3.new(5.513, 2.686, 3.412), offset = Vector3.new(-0.026, 1.343, 0.281), color = Color3.fromRGB(112, 204, 82), material = Enum.Material.Grass },
			{ name = "buisson__body__d_feuille_claire", bone = "body", size = Vector3.new(2.433, 0.917, 1.68), offset = Vector3.new(0.081, 2.559, -0.257), color = Color3.fromRGB(176, 236, 104), material = Enum.Material.Grass },
			{ name = "buisson__body__d_rose", bone = "body", size = Vector3.new(4.545, 1.567, 0.998), offset = Vector3.new(-0.156, 1.352, -1.155), color = Color3.fromRGB(255, 128, 176), material = Enum.Material.SmoothPlastic },
		},
	},
	cactus = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "cactus__body__d_cactus", bone = "body", size = Vector3.new(5.849, 7.864, 2.24), offset = Vector3.new(0.096, 3.932, 0), color = Color3.fromRGB(76, 178, 104), material = Enum.Material.SmoothPlastic },
			{ name = "cactus__body__d_rose", bone = "body", size = Vector3.new(3.973, 3.607, 1.678), offset = Vector3.new(1.077, 6.387, -0.181), color = Color3.fromRGB(255, 128, 176), material = Enum.Material.SmoothPlastic },
			{ name = "cactus__body__d_jaune", bone = "body", size = Vector3.new(2.834, 2.034, 0.45), offset = Vector3.new(1.192, 7.401, 0), color = Color3.fromRGB(255, 222, 70), material = Enum.Material.SmoothPlastic },
			{ name = "cactus__body__d_noir", bone = "body", size = Vector3.new(1.219, 1.089, 0.313), offset = Vector3.new(0, 5.026, -1.073), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "cactus__body__d_blanc", bone = "body", size = Vector3.new(0.975, 0.136, 0.107), offset = Vector3.new(0.069, 5.44, -1.19), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
			{ name = "cactus__body__d_os", bone = "body", size = Vector3.new(2.676, 3.281, 1.021), offset = Vector3.new(0, 2.44, -0.868), color = Color3.fromRGB(248, 236, 208), material = Enum.Material.SmoothPlastic },
			{ name = "cactus__body__d_roche_claire", bone = "body", size = Vector3.new(1.272, 0.755, 1.123), offset = Vector3.new(-1.481, 0.378, -0.797), color = Color3.fromRGB(236, 176, 108), material = Enum.Material.Sandstone },
			{ name = "cactus__body__d_roche", bone = "body", size = Vector3.new(0.922, 0.56, 0.922), offset = Vector3.new(1.298, 0.28, -0.886), color = Color3.fromRGB(208, 138, 86), material = Enum.Material.Sandstone },
		},
	},
	champignons = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "champignons__body__d_os", bone = "body", size = Vector3.new(3.521, 2.314, 1.486), offset = Vector3.new(0.053, 1.157, -0.039), color = Color3.fromRGB(248, 236, 208), material = Enum.Material.SmoothPlastic },
			{ name = "champignons__body__d_rouge", bone = "body", size = Vector3.new(4.56, 2.255, 2.716), offset = Vector3.new(0.074, 1.77, 0.134), color = Color3.fromRGB(232, 62, 74), material = Enum.Material.SmoothPlastic },
			{ name = "champignons__body__d_blanc", bone = "body", size = Vector3.new(4.414, 1.89, 2.255), offset = Vector3.new(0.069, 2.018, 0.06), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
			{ name = "champignons__body__d_noir", bone = "body", size = Vector3.new(0.656, 0.298, 0.179), offset = Vector3.new(0, 0.947, -0.2), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
		},
	},
	citrouille = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "citrouille__body__d_orange", bone = "body", size = Vector3.new(5.132, 3.474, 5.152), offset = Vector3.new(0, 1.737, 0), color = Color3.fromRGB(255, 134, 30), material = Enum.Material.SmoothPlastic },
			{ name = "citrouille__body__d_lueur", bone = "body", size = Vector3.new(3.224, 2.262, 1.024), offset = Vector3.new(0, 1.521, -2.167), color = Color3.fromRGB(255, 202, 84), material = Enum.Material.Neon },
			{ name = "citrouille__body__d_bois", bone = "body", size = Vector3.new(1.449, 1.721, 0.84), offset = Vector3.new(-0.304, 3.888, 0.022), color = Color3.fromRGB(132, 82, 66), material = Enum.Material.Wood },
			{ name = "citrouille__body__d_feuille", bone = "body", size = Vector3.new(6.453, 0.412, 1.803), offset = Vector3.new(0.068, 0.17, -0.721), color = Color3.fromRGB(112, 204, 82), material = Enum.Material.Grass },
			{ name = "citrouille__body__d_liane", bone = "body", size = Vector3.new(1.556, 0.718, 0.281), offset = Vector3.new(0.352, 3.518, -0.011), color = Color3.fromRGB(134, 190, 60), material = Enum.Material.Grass },
		},
	},
	cloture = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "cloture__body__d_metal", bone = "body", size = Vector3.new(16.179, 5.19, 0.42), offset = Vector3.new(0, 2.574, 0), color = Color3.fromRGB(66, 56, 92), material = Enum.Material.Metal },
			{ name = "cloture__body__d_toit_clair", bone = "body", size = Vector3.new(12.82, 1.9, 0.779), offset = Vector3.new(-0.16, 5.2, 0), color = Color3.fromRGB(124, 80, 178), material = Enum.Material.SmoothPlastic },
			{ name = "cloture__body__d_pierre_fonce", bone = "body", size = Vector3.new(17.05, 5.275, 1.55), offset = Vector3.new(0, 2.638, 0), color = Color3.fromRGB(112, 102, 150), material = Enum.Material.Slate },
			{ name = "cloture__body__d_pierre", bone = "body", size = Vector3.new(16.6, 4.4, 1.1), offset = Vector3.new(0, 2.7, 0), color = Color3.fromRGB(170, 164, 202), material = Enum.Material.Slate },
			{ name = "cloture__body__d_orange", bone = "body", size = Vector3.new(16.787, 0.882, 1.308), offset = Vector3.new(0, 5.661, 0), color = Color3.fromRGB(255, 134, 30), material = Enum.Material.SmoothPlastic },
			{ name = "cloture__body__d_bois", bone = "body", size = Vector3.new(15.868, 0.437, 0.213), offset = Vector3.new(-0.077, 6.207, 0.006), color = Color3.fromRGB(132, 82, 66), material = Enum.Material.Wood },
		},
	},
	colline_a = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "colline_a__body__sol_clair", bone = "body", size = Vector3.new(39.68, 19.188, 34), offset = Vector3.new(-1.84, 15.844, 0), color = Color3.fromRGB(150, 222, 100), material = Enum.Material.Grass },
			{ name = "colline_a__body__sol", bone = "body", size = Vector3.new(44.12, 23.23, 34), offset = Vector3.new(-0.06, 11.615, 0), color = Color3.fromRGB(92, 150, 92), material = Enum.Material.SmoothPlastic },
		},
	},
	colline_b = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "colline_b__body__sol_clair", bone = "body", size = Vector3.new(39.9, 18.69, 34), offset = Vector3.new(-1.95, 15.595, 0), color = Color3.fromRGB(150, 222, 100), material = Enum.Material.Grass },
			{ name = "colline_b__body__sol", bone = "body", size = Vector3.new(44.35, 23.14, 34), offset = Vector3.new(-0.175, 11.57, 0), color = Color3.fromRGB(92, 150, 92), material = Enum.Material.SmoothPlastic },
		},
	},
	fleurs = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "fleurs__body__d_feuille", bone = "body", size = Vector3.new(3.309, 1.721, 2.208), offset = Vector3.new(0.003, 0.861, 0.235), color = Color3.fromRGB(112, 204, 82), material = Enum.Material.Grass },
			{ name = "fleurs__body__d_rose", bone = "body", size = Vector3.new(2.059, 0.818, 2.094), offset = Vector3.new(0.382, 1.535, 0.348), color = Color3.fromRGB(255, 128, 176), material = Enum.Material.SmoothPlastic },
			{ name = "fleurs__body__d_jaune", bone = "body", size = Vector3.new(3.004, 1.063, 2.38), offset = Vector3.new(0.242, 1.458, 0.203), color = Color3.fromRGB(255, 222, 70), material = Enum.Material.SmoothPlastic },
			{ name = "fleurs__body__d_blanc", bone = "body", size = Vector3.new(1.285, 0.426, 1.259), offset = Vector3.new(-1.069, 1.288, -0.574), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
			{ name = "fleurs__body__d_orange", bone = "body", size = Vector3.new(2.1, 0.709, 1.572), offset = Vector3.new(0.25, 1.443, 0.172), color = Color3.fromRGB(255, 134, 30), material = Enum.Material.SmoothPlastic },
		},
	},
	glace = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "glace__body__d_glace", bone = "body", size = Vector3.new(4.982, 9.664, 4.313), offset = Vector3.new(-1.211, 4.832, -0.495), color = Color3.fromRGB(132, 208, 255), material = Enum.Material.Ice },
			{ name = "glace__body__d_glace_claire", bone = "body", size = Vector3.new(5.957, 5.449, 4.637), offset = Vector3.new(0.662, 2.725, 0.055), color = Color3.fromRGB(204, 240, 255), material = Enum.Material.Ice },
			{ name = "glace__body__d_neige", bone = "body", size = Vector3.new(6.495, 1.389, 5.541), offset = Vector3.new(-0.003, 0.695, 0.119), color = Color3.fromRGB(244, 250, 255), material = Enum.Material.Snow },
		},
	},
	herbe = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "herbe__body__d_feuille", bone = "body", size = Vector3.new(2.315, 1.771, 2.951), offset = Vector3.new(-0.155, 0.886, 0.07), color = Color3.fromRGB(112, 204, 82), material = Enum.Material.Grass },
			{ name = "herbe__body__d_feuille_claire", bone = "body", size = Vector3.new(2.028, 1.653, 2.042), offset = Vector3.new(0.452, 0.827, 0.159), color = Color3.fromRGB(176, 236, 104), material = Enum.Material.Grass },
		},
	},
	igloo = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "igloo__body__d_neige", bone = "body", size = Vector3.new(8.502, 4.8, 10.577), offset = Vector3.new(0.113, 2.4, -0.811), color = Color3.fromRGB(244, 250, 255), material = Enum.Material.Snow },
			{ name = "igloo__body__d_glace_claire", bone = "body", size = Vector3.new(9.007, 4.082, 10.937), offset = Vector3.new(-0.036, 2.041, -0.932), color = Color3.fromRGB(204, 240, 255), material = Enum.Material.Ice },
			{ name = "igloo__body__d_glace", bone = "body", size = Vector3.new(8.1, 4.02, 8.1), offset = Vector3.new(0, 2.01, 0), color = Color3.fromRGB(132, 208, 255), material = Enum.Material.Ice },
			{ name = "igloo__body__d_noir", bone = "body", size = Vector3.new(3.5, 1.95, 0.3), offset = Vector3.new(0, 0.975, -4.55), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "igloo__body__d_lueur", bone = "body", size = Vector3.new(1.413, 0.549, 0.236), offset = Vector3.new(0, 1.009, -4.75), color = Color3.fromRGB(255, 202, 84), material = Enum.Material.Neon },
		},
	},
	lampadaire = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "lampadaire__body__d_metal", bone = "body", size = Vector3.new(2.964, 9.972, 2.535), offset = Vector3.new(0, 4.986, 0), color = Color3.fromRGB(66, 56, 92), material = Enum.Material.Metal },
			{ name = "lampadaire__body__d_lueur", bone = "body", size = Vector3.new(2.4, 1.7, 2.4), offset = Vector3.new(0, 9.1, 0), color = Color3.fromRGB(255, 202, 84), material = Enum.Material.Neon },
			{ name = "lampadaire__body__d_toit", bone = "body", size = Vector3.new(3.44, 2.124, 3.564), offset = Vector3.new(0, 10.882, 0), color = Color3.fromRGB(70, 44, 112), material = Enum.Material.SmoothPlastic },
			{ name = "lampadaire__body__d_or", bone = "body", size = Vector3.new(1.59, 7.61, 1.111), offset = Vector3.new(-0.275, 8.035, 0), color = Color3.fromRGB(255, 198, 56), material = Enum.Material.Metal },
		},
	},
	lave_flaque = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "lave_flaque__body__d_basalte", bone = "body", size = Vector3.new(11.184, 0.24, 7.8), offset = Vector3.new(0, 0.12, -0.273), color = Color3.fromRGB(72, 56, 80), material = Enum.Material.Basalt },
			{ name = "lave_flaque__body__d_lave", bone = "body", size = Vector3.new(9.506, 0.21, 6.4), offset = Vector3.new(0, 0.205, -0.224), color = Color3.fromRGB(255, 108, 24), material = Enum.Material.Neon },
			{ name = "lave_flaque__body__d_lave_coeur", bone = "body", size = Vector3.new(6.475, 0.54, 3.795), offset = Vector3.new(0.112, 0.28, 0.251), color = Color3.fromRGB(255, 204, 50), material = Enum.Material.Neon },
			{ name = "lave_flaque__body__d_basalte_clair", bone = "body", size = Vector3.new(10.574, 0.766, 8.454), offset = Vector3.new(0.085, 0.383, -0.018), color = Color3.fromRGB(112, 86, 112), material = Enum.Material.Basalt },
		},
	},
	manoir = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "manoir__body__d_pierre_fonce", bone = "body", size = Vector3.new(68.4, 2.5, 15.6), offset = Vector3.new(0, 1.25, -0.1), color = Color3.fromRGB(112, 102, 150), material = Enum.Material.Slate },
			{ name = "manoir__body__d_mur", bone = "body", size = Vector3.new(68, 29.7, 14.49), offset = Vector3.new(0, 16.45, 0.145), color = Color3.fromRGB(132, 108, 190), material = Enum.Material.SmoothPlastic },
			{ name = "manoir__body__d_mur_fonce", bone = "body", size = Vector3.new(66.593, 30.33, 14.75), offset = Vector3.new(0, 16.961, 0.325), color = Color3.fromRGB(92, 72, 142), material = Enum.Material.SmoothPlastic },
			{ name = "manoir__body__d_toit", bone = "body", size = Vector3.new(68.036, 29.103, 16.4), offset = Vector3.new(-0.5, 26.051, -0.3), color = Color3.fromRGB(70, 44, 112), material = Enum.Material.SmoothPlastic },
			{ name = "manoir__body__d_toit_clair", bone = "body", size = Vector3.new(64.55, 22.197, 12.054), offset = Vector3.new(-0.5, 22.226, -2.109), color = Color3.fromRGB(124, 80, 178), material = Enum.Material.SmoothPlastic },
			{ name = "manoir__body__d_lueur", bone = "body", size = Vector3.new(64.832, 35.016, 6.249), offset = Vector3.new(-0.5, 21.908, -4.026), color = Color3.fromRGB(255, 202, 84), material = Enum.Material.Neon },
			{ name = "manoir__body__d_bois_fonce", bone = "body", size = Vector3.new(60.35, 28.05, 3.38), offset = Vector3.new(0.025, 15.825, -5.59), color = Color3.fromRGB(86, 52, 58), material = Enum.Material.Wood },
			{ name = "manoir__body__d_pierre", bone = "body", size = Vector3.new(60.85, 32.799, 12), offset = Vector3.new(0.025, 16.4, -2), color = Color3.fromRGB(170, 164, 202), material = Enum.Material.Slate },
			{ name = "manoir__body__d_bois", bone = "body", size = Vector3.new(14.451, 12.081, 1.32), offset = Vector3.new(0, 6.915, -7), color = Color3.fromRGB(132, 82, 66), material = Enum.Material.Wood },
			{ name = "manoir__body__d_porte", bone = "body", size = Vector3.new(7.8, 9.984, 0.85), offset = Vector3.new(0, 6.592, -5.025), color = Color3.fromRGB(168, 74, 92), material = Enum.Material.Wood },
			{ name = "manoir__body__d_metal", bone = "body", size = Vector3.new(12.7, 6.425, 1.9), offset = Vector3.new(0, 6.338, -5), color = Color3.fromRGB(66, 56, 92), material = Enum.Material.Metal },
			{ name = "manoir__body__d_or", bone = "body", size = Vector3.new(4.225, 2.037, 1.48), offset = Vector3.new(-1.062, 5.6, -6.14), color = Color3.fromRGB(255, 198, 56), material = Enum.Material.Metal },
			{ name = "manoir__body__d_noir", bone = "body", size = Vector3.new(10.674, 21.573, 1.124), offset = Vector3.new(-4.822, 17.819, -6.218), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "manoir__body__d_blanc", bone = "body", size = Vector3.new(12.18, 11.923, 3.028), offset = Vector3.new(-4.879, 11.862, -5.336), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
			{ name = "manoir__body__d_rose", bone = "body", size = Vector3.new(11.233, 9.244, 1.068), offset = Vector3.new(-4.831, 11.795, -6.165), color = Color3.fromRGB(255, 128, 176), material = Enum.Material.SmoothPlastic },
		},
	},
	neige_tas = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "neige_tas__body__d_neige", bone = "body", size = Vector3.new(6.756, 1.888, 3.888), offset = Vector3.new(-0.002, 0.943, -0.165), color = Color3.fromRGB(244, 250, 255), material = Enum.Material.Snow },
			{ name = "neige_tas__body__d_glace_claire", bone = "body", size = Vector3.new(1.4, 0.765, 1.495), offset = Vector3.new(-3.049, 0.382, -0.749), color = Color3.fromRGB(204, 240, 255), material = Enum.Material.Ice },
			{ name = "neige_tas__body__d_noir", bone = "body", size = Vector3.new(1.206, 0.441, 0.281), offset = Vector3.new(0, 1.153, -1.66), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "neige_tas__body__d_blanc", bone = "body", size = Vector3.new(0.954, 0.118, 0.086), offset = Vector3.new(0.07, 1.251, -1.8), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
			{ name = "neige_tas__body__d_orange", bone = "body", size = Vector3.new(0.42, 0.42, 0.9), offset = Vector3.new(0, 0.8, -2), color = Color3.fromRGB(255, 134, 30), material = Enum.Material.SmoothPlastic },
		},
	},
	nuage = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "nuage__body__d_nuage", bone = "body", size = Vector3.new(30.376, 9.873, 10.428), offset = Vector3.new(0.037, 4.936, -0.151), color = Color3.fromRGB(250, 246, 255), material = Enum.Material.SmoothPlastic },
		},
	},
	pic_volcan = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "pic_volcan__body__d_basalte", bone = "body", size = Vector3.new(5.487, 8.95, 4.005), offset = Vector3.new(-0.703, 4.475, -0.097), color = Color3.fromRGB(72, 56, 80), material = Enum.Material.Basalt },
			{ name = "pic_volcan__body__d_basalte_clair", bone = "body", size = Vector3.new(6.103, 4.79, 5.967), offset = Vector3.new(0.563, 2.395, 0.292), color = Color3.fromRGB(112, 86, 112), material = Enum.Material.Basalt },
			{ name = "pic_volcan__body__d_lave", bone = "body", size = Vector3.new(5.58, 10.87, 4.695), offset = Vector3.new(0, 5.435, 0), color = Color3.fromRGB(255, 108, 24), material = Enum.Material.Neon },
			{ name = "pic_volcan__body__d_lave_coeur", bone = "body", size = Vector3.new(1.1, 0.8, 1.072), offset = Vector3.new(0, 9.1, 0), color = Color3.fromRGB(255, 204, 50), material = Enum.Material.Neon },
		},
	},
	rocher_fume = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "rocher_fume__body__d_basalte", bone = "body", size = Vector3.new(5.724, 3.2, 5.762), offset = Vector3.new(0, 1.6, 0), color = Color3.fromRGB(72, 56, 80), material = Enum.Material.Basalt },
			{ name = "rocher_fume__body__d_lave", bone = "body", size = Vector3.new(1.7, 2.5, 3.533), offset = Vector3.new(0, 1.95, -0.938), color = Color3.fromRGB(255, 108, 24), material = Enum.Material.Neon },
			{ name = "rocher_fume__body__d_basalte_clair", bone = "body", size = Vector3.new(6.171, 1.583, 2.044), offset = Vector3.new(-0.049, 0.791, -0.89), color = Color3.fromRGB(112, 86, 112), material = Enum.Material.Basalt },
			{ name = "rocher_fume__body__d_fumee", bone = "body", size = Vector3.new(3.486, 4.962, 2.229), offset = Vector3.new(-0.23, 5.686, 0.001), color = Color3.fromRGB(176, 164, 190), material = Enum.Material.SmoothPlastic },
		},
	},
	rocher_savane = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "rocher_savane__body__d_roche", bone = "body", size = Vector3.new(6.711, 3.599, 5.358), offset = Vector3.new(-0.31, 1.8, -0.002), color = Color3.fromRGB(208, 138, 86), material = Enum.Material.Sandstone },
			{ name = "rocher_savane__body__d_roche_claire", bone = "body", size = Vector3.new(5.734, 5.091, 4.088), offset = Vector3.new(0.458, 2.545, -0.103), color = Color3.fromRGB(236, 176, 108), material = Enum.Material.Sandstone },
			{ name = "rocher_savane__body__d_bois_fonce", bone = "body", size = Vector3.new(2.526, 3.222, 0.656), offset = Vector3.new(-0.187, 5.668, 0.317), color = Color3.fromRGB(86, 52, 58), material = Enum.Material.Wood },
			{ name = "rocher_savane__body__d_sec", bone = "body", size = Vector3.new(6.977, 8.138, 4.9), offset = Vector3.new(-0.418, 3.995, -0.462), color = Color3.fromRGB(198, 190, 72), material = Enum.Material.Grass },
		},
	},
	squelette_cotes = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "squelette_cotes__body__d_os", bone = "body", size = Vector3.new(12.378, 4.195, 5.87), offset = Vector3.new(0.626, 2.11, 0), color = Color3.fromRGB(248, 236, 208), material = Enum.Material.SmoothPlastic },
			{ name = "squelette_cotes__body__d_noir", bone = "body", size = Vector3.new(1.977, 1.36, 0.505), offset = Vector3.new(4.6, 1.76, -1.297), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "squelette_cotes__body__d_blanc", bone = "body", size = Vector3.new(1.502, 2.127, 0.499), offset = Vector3.new(4.721, 1.263, -1.32), color = Color3.fromRGB(244, 247, 255), material = Enum.Material.SmoothPlastic },
			{ name = "squelette_cotes__body__d_rose", bone = "body", size = Vector3.new(2.49, 0.299, 0.266), offset = Vector3.new(4.596, 1.15, -1.13), color = Color3.fromRGB(255, 128, 176), material = Enum.Material.SmoothPlastic },
		},
	},
	tombe = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "tombe__body__d_pierre", bone = "body", size = Vector3.new(3.9, 4.978, 1.2), offset = Vector3.new(0, 2.689, 0.05), color = Color3.fromRGB(170, 164, 202), material = Enum.Material.Slate },
			{ name = "tombe__body__d_pierre_fonce", bone = "body", size = Vector3.new(2.9, 3.8, 0.31), offset = Vector3.new(0, 2.8, -0.505), color = Color3.fromRGB(112, 102, 150), material = Enum.Material.Slate },
			{ name = "tombe__body__d_noir", bone = "body", size = Vector3.new(2.147, 1.321, 0.319), offset = Vector3.new(0, 2.833, -0.709), color = Color3.fromRGB(34, 24, 54), material = Enum.Material.SmoothPlastic },
			{ name = "tombe__body__d_rose", bone = "body", size = Vector3.new(2.459, 0.314, 0.177), offset = Vector3.new(0, 2.653, -0.66), color = Color3.fromRGB(255, 128, 176), material = Enum.Material.SmoothPlastic },
			{ name = "tombe__body__d_feuille", bone = "body", size = Vector3.new(5.18, 5.502, 2.775), offset = Vector3.new(-0.014, 2.751, -0.662), color = Color3.fromRGB(112, 204, 82), material = Enum.Material.Grass },
			{ name = "tombe__body__d_bois_fonce", bone = "body", size = Vector3.new(3.474, 0.684, 2.746), offset = Vector3.new(0.024, 0.342, -1.594), color = Color3.fromRGB(86, 52, 58), material = Enum.Material.Wood },
		},
	},
	volcan = {
		bones = {
			body = { pivot = Vector3.new(0, 0, 0) },
		},
		parts = {
			{ name = "volcan__body__d_basalte", bone = "body", size = Vector3.new(149.41, 82.5, 114.13), offset = Vector3.new(0.225, 41.25, 0.295), color = Color3.fromRGB(72, 56, 80), material = Enum.Material.Basalt },
			{ name = "volcan__body__d_lave", bone = "body", size = Vector3.new(90.643, 83.627, 66.422), offset = Vector3.new(-11.579, 43.073, -22.331), color = Color3.fromRGB(255, 108, 24), material = Enum.Material.Neon },
			{ name = "volcan__body__d_lave_coeur", bone = "body", size = Vector3.new(80.885, 71.682, 54.393), offset = Vector3.new(-10.038, 46.384, -20.687), color = Color3.fromRGB(255, 204, 50), material = Enum.Material.Neon },
			{ name = "volcan__body__d_basalte_clair", bone = "body", size = Vector3.new(139.37, 25, 77.222), offset = Vector3.new(1.955, 12.5, -18.193), color = Color3.fromRGB(112, 86, 112), material = Enum.Material.Basalt },
			{ name = "volcan__body__d_fumee", bone = "body", size = Vector3.new(27.785, 26.469, 16.064), offset = Vector3.new(1.019, 92.561, -1.312), color = Color3.fromRGB(176, 164, 190), material = Enum.Material.SmoothPlastic },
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
