--!strict
-- GÉNÉRÉ par assets/gouffre/build_gouffre.py : ne pas modifier à la main.
-- Axes Roblox, studs, origine au sol au centre (stalactites : au plafond), façade vers -Z.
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

local AbyssModels: { [string]: Model } = {}

AbyssModels.blob = {
	bones = {
		body = { pivot = Vector3.new(0, 0.3, 0) },
		eyes = { pivot = Vector3.new(0, 2.45, -1.6), parent = "body" },
	},
	parts = {
		{ name = "blob__body__gelee", bone = "body", size = Vector3.new(4.755, 4.262, 4.42), offset = Vector3.new(-0.081, 2.126, 0.077), color = Color3.fromRGB(82, 222, 104), material = Enum.Material.SmoothPlastic },
		{ name = "blob__body__gelee_claire", bone = "body", size = Vector3.new(1.133, 1.167, 0.517), offset = Vector3.new(1.167, 2.329, -0.975), color = Color3.fromRGB(206, 255, 188), material = Enum.Material.SmoothPlastic },
		{ name = "blob__body__blanc", bone = "body", size = Vector3.new(0.88, 0.24, 0.27), offset = Vector3.new(0, 1.47, -1.791), color = Color3.fromRGB(255, 253, 246), material = Enum.Material.SmoothPlastic },
		{ name = "blob__body__bouche", bone = "body", size = Vector3.new(1.64, 0.88, 0.602), offset = Vector3.new(0, 1.27, -1.84), color = Color3.fromRGB(104, 24, 66), material = Enum.Material.SmoothPlastic },
		{ name = "blob__body__langue", bone = "body", size = Vector3.new(0.72, 0.331, 0.437), offset = Vector3.new(0, 1.03, -1.956), color = Color3.fromRGB(255, 104, 140), material = Enum.Material.SmoothPlastic },
		{ name = "blob__body__joue", bone = "body", size = Vector3.new(2.677, 0.292, 0.414), offset = Vector3.new(0, 1.55, -1.436), color = Color3.fromRGB(255, 140, 158), material = Enum.Material.SmoothPlastic },
		{ name = "blob__eyes__blanc", bone = "eyes", size = Vector3.new(2.201, 1.2, 0.567), offset = Vector3.new(0, 2.38, -1.483), color = Color3.fromRGB(255, 253, 246), material = Enum.Material.SmoothPlastic },
		{ name = "blob__eyes__noir", bone = "eyes", size = Vector3.new(1.775, 0.792, 0.3), offset = Vector3.new(0, 2.344, -1.664), color = Color3.fromRGB(30, 22, 48), material = Enum.Material.SmoothPlastic },
		{ name = "blob__eyes__reflet", bone = "eyes", size = Vector3.new(1.558, 0.498, 0.104), offset = Vector3.new(0.019, 2.376, -1.806), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
	},
}

AbyssModels.chauve = {
	bones = {
		body = { pivot = Vector3.new(0, 2.7, 0) },
		head = { pivot = Vector3.new(0, 3.15, 0), parent = "body" },
		wing_l = { pivot = Vector3.new(-0.85, 3.4, 0.15), parent = "body" },
		wing_r = { pivot = Vector3.new(0.85, 3.4, 0.15), parent = "body" },
	},
	parts = {
		{ name = "chauve__body__violet", bone = "body", size = Vector3.new(1.711, 1.75, 1.736), offset = Vector3.new(0.001, 2.316, 0.132), color = Color3.fromRGB(146, 82, 222), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__body__violet_clair", bone = "body", size = Vector3.new(1.218, 1.271, 0.652), offset = Vector3.new(0.001, 1.867, -0.486), color = Color3.fromRGB(198, 150, 255), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__head__blanc", bone = "head", size = Vector3.new(1.685, 1.5, 0.439), offset = Vector3.new(0, 3.25, -0.982), color = Color3.fromRGB(255, 253, 246), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__head__noir", bone = "head", size = Vector3.new(1.716, 1.147, 0.393), offset = Vector3.new(0, 3.809, -1.16), color = Color3.fromRGB(30, 22, 48), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__head__bouche", bone = "head", size = Vector3.new(1.16, 0.48, 0.452), offset = Vector3.new(0, 2.72, -0.845), color = Color3.fromRGB(104, 24, 66), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__head__reflet", bone = "head", size = Vector3.new(1.179, 0.377, 0.08), offset = Vector3.new(0.015, 3.557, -1.233), color = Color3.fromRGB(255, 255, 255), material = Enum.Material.Neon },
		{ name = "chauve__head__violet", bone = "head", size = Vector3.new(2.849, 3.195, 2.286), offset = Vector3.new(0.002, 3.802, -0.001), color = Color3.fromRGB(146, 82, 222), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__head__rose", bone = "head", size = Vector3.new(2.531, 2.682, 0.981), offset = Vector3.new(0, 3.868, -0.507), color = Color3.fromRGB(255, 134, 186), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__wing_l__violet", bone = "wing_l", size = Vector3.new(4.004, 3.059, 0.514), offset = Vector3.new(-2.483, 3.554, 0.15), color = Color3.fromRGB(146, 82, 222), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__wing_l__membrane", bone = "wing_l", size = Vector3.new(3.7, 2.47, 0.268), offset = Vector3.new(-2.6, 3.285, 0.354), color = Color3.fromRGB(236, 96, 190), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__wing_r__violet", bone = "wing_r", size = Vector3.new(4.004, 3.06, 0.514), offset = Vector3.new(2.483, 3.555, 0.15), color = Color3.fromRGB(146, 82, 222), material = Enum.Material.SmoothPlastic },
		{ name = "chauve__wing_r__membrane", bone = "wing_r", size = Vector3.new(3.7, 2.47, 0.268), offset = Vector3.new(2.6, 3.285, 0.354), color = Color3.fromRGB(236, 96, 190), material = Enum.Material.SmoothPlastic },
	},
}

AbyssModels.mage = {
	bones = {
		body = { pivot = Vector3.new(0, 1.6, 0) },
		head = { pivot = Vector3.new(0, 3.75, 0), parent = "body" },
		arm_l = { pivot = Vector3.new(-0.95, 3.15, 0), parent = "body" },
		arm_r = { pivot = Vector3.new(0.95, 3.15, 0), parent = "body" },
		orb = { pivot = Vector3.new(-2.45, 4, -0.8), parent = "body" },
	},
	parts = {
		{ name = "mage__body__robe", bone = "body", size = Vector3.new(4.332, 4.013, 4.18), offset = Vector3.new(0, 1.943, -0.114), color = Color3.fromRGB(62, 82, 214), material = Enum.Material.Fabric },
		{ name = "mage__body__or", bone = "body", size = Vector3.new(2.36, 3.342, 3.271), offset = Vector3.new(0, 2.027, -0.584), color = Color3.fromRGB(255, 198, 52), material = Enum.Material.Metal },
		{ name = "mage__head__robe", bone = "head", size = Vector3.new(4.1, 2.871, 4.04), offset = Vector3.new(0, 5.647, 0.743), color = Color3.fromRGB(62, 82, 214), material = Enum.Material.Fabric },
		{ name = "mage__head__or", bone = "head", size = Vector3.new(2.88, 1.78, 2.395), offset = Vector3.new(-0.24, 5.87, 0.098), color = Color3.fromRGB(255, 198, 52), material = Enum.Material.Metal },
		{ name = "mage__head__ombre", bone = "head", size = Vector3.new(1.95, 1.75, 1.75), offset = Vector3.new(0, 4.15, 0), color = Color3.fromRGB(24, 16, 46), material = Enum.Material.SmoothPlastic },
		{ name = "mage__head__lueur_yeux", bone = "head", size = Vector3.new(1.088, 0.512, 0.198), offset = Vector3.new(0, 4.3, -0.86), color = Color3.fromRGB(255, 222, 70), material = Enum.Material.Neon },
		{ name = "mage__head__barbe", bone = "head", size = Vector3.new(2.411, 2.994, 1.348), offset = Vector3.new(0, 3.36, -0.976), color = Color3.fromRGB(238, 240, 252), material = Enum.Material.SmoothPlastic },
		{ name = "mage__arm_l__robe", bone = "arm_l", size = Vector3.new(2.076, 1.521, 1.706), offset = Vector3.new(-1.643, 2.74, -0.464), color = Color3.fromRGB(62, 82, 214), material = Enum.Material.Fabric },
		{ name = "mage__arm_l__gant", bone = "arm_l", size = Vector3.new(0.597, 0.616, 0.654), offset = Vector3.new(-2.12, 2.845, -0.992), color = Color3.fromRGB(150, 110, 222), material = Enum.Material.SmoothPlastic },
		{ name = "mage__arm_r__robe", bone = "arm_r", size = Vector3.new(2.312, 1.532, 1.794), offset = Vector3.new(1.749, 2.718, -0.507), color = Color3.fromRGB(62, 82, 214), material = Enum.Material.Fabric },
		{ name = "mage__arm_r__gant", bone = "arm_r", size = Vector3.new(0.609, 0.607, 0.673), offset = Vector3.new(2.45, 2.782, -1.068), color = Color3.fromRGB(150, 110, 222), material = Enum.Material.SmoothPlastic },
		{ name = "mage__arm_r__bois", bone = "arm_r", size = Vector3.new(1.317, 5.366, 0.42), offset = Vector3.new(2.5, 3.169, -1.12), color = Color3.fromRGB(150, 88, 48), material = Enum.Material.Wood },
		{ name = "mage__arm_r__cristal", bone = "arm_r", size = Vector3.new(0.72, 1.27, 0.624), offset = Vector3.new(2.5, 5.465, -1.12), color = Color3.fromRGB(66, 232, 255), material = Enum.Material.Neon },
		{ name = "mage__orb__cristal", bone = "orb", size = Vector3.new(1.615, 1.342, 0.82), offset = Vector3.new(-2.543, 4, -0.8), color = Color3.fromRGB(66, 232, 255), material = Enum.Material.Neon },
	},
}

AbyssModels.golem = {
	bones = {
		body = { pivot = Vector3.new(0, 2.7, 0) },
		head = { pivot = Vector3.new(0, 6.25, -0.35), parent = "body" },
		arm_l = { pivot = Vector3.new(-2.85, 5.75, 0), parent = "body" },
		arm_r = { pivot = Vector3.new(2.85, 5.75, 0), parent = "body" },
		leg_l = { pivot = Vector3.new(-1.25, 2.55, 0), parent = "body" },
		leg_r = { pivot = Vector3.new(1.25, 2.55, 0), parent = "body" },
	},
	parts = {
		{ name = "golem__body__cristal", bone = "body", size = Vector3.new(4.444, 4.139, 3.428), offset = Vector3.new(-0.611, 6.254, -0.198), color = Color3.fromRGB(66, 232, 255), material = Enum.Material.Neon },
		{ name = "golem__body__pierre", bone = "body", size = Vector3.new(5.388, 5.153, 3.652), offset = Vector3.new(0.027, 4.792, 0.263), color = Color3.fromRGB(168, 156, 190), material = Enum.Material.Slate },
		{ name = "golem__body__pierre_sombre", bone = "body", size = Vector3.new(1.8, 1.8, 0.381), offset = Vector3.new(0, 5.05, -1.492), color = Color3.fromRGB(98, 84, 128), material = Enum.Material.Slate },
		{ name = "golem__body__mousse", bone = "body", size = Vector3.new(4.731, 1.408, 3.311), offset = Vector3.new(0.066, 6.584, -0.127), color = Color3.fromRGB(104, 196, 62), material = Enum.Material.Grass },
		{ name = "golem__head__cristal", bone = "head", size = Vector3.new(1.945, 0.587, 0.391), offset = Vector3.new(0, 7.472, -1.814), color = Color3.fromRGB(66, 232, 255), material = Enum.Material.Neon },
		{ name = "golem__head__pierre", bone = "head", size = Vector3.new(3.043, 2.227, 2.923), offset = Vector3.new(0.019, 7.35, -0.743), color = Color3.fromRGB(168, 156, 190), material = Enum.Material.Slate },
		{ name = "golem__head__mousse", bone = "head", size = Vector3.new(2.223, 0.706, 1.878), offset = Vector3.new(-0.38, 8.416, -0.43), color = Color3.fromRGB(104, 196, 62), material = Enum.Material.Grass },
		{ name = "golem__arm_l__pierre", bone = "arm_l", size = Vector3.new(3.192, 5.09, 2.576), offset = Vector3.new(-3.48, 4.552, 0.015), color = Color3.fromRGB(168, 156, 190), material = Enum.Material.Slate },
		{ name = "golem__arm_l__pierre_sombre", bone = "arm_l", size = Vector3.new(3.135, 4.933, 3.047), offset = Vector3.new(-3.99, 2.92, -0.458), color = Color3.fromRGB(98, 84, 128), material = Enum.Material.Slate },
		{ name = "golem__arm_r__pierre", bone = "arm_r", size = Vector3.new(3.367, 4.984, 2.655), offset = Vector3.new(3.467, 4.538, 0.029), color = Color3.fromRGB(168, 156, 190), material = Enum.Material.Slate },
		{ name = "golem__arm_r__pierre_sombre", bone = "arm_r", size = Vector3.new(3.193, 4.848, 3.042), offset = Vector3.new(4.031, 2.929, -0.452), color = Color3.fromRGB(98, 84, 128), material = Enum.Material.Slate },
		{ name = "golem__leg_l__pierre_sombre", bone = "leg_l", size = Vector3.new(2.35, 3.115, 2.776), offset = Vector3.new(-1.555, 1.585, -0.344), color = Color3.fromRGB(98, 84, 128), material = Enum.Material.Slate },
		{ name = "golem__leg_r__pierre_sombre", bone = "leg_r", size = Vector3.new(2.348, 3.156, 2.827), offset = Vector3.new(1.546, 1.598, -0.329), color = Color3.fromRGB(98, 84, 128), material = Enum.Material.Slate },
	},
}

AbyssModels.roi = {
	bones = {
		body = { pivot = Vector3.new(0, 5.13, 0) },
		head = { pivot = Vector3.new(0, 11.875, -0.665), parent = "body" },
		arm_l = { pivot = Vector3.new(-5.415, 10.925, 0), parent = "body" },
		arm_r = { pivot = Vector3.new(5.415, 10.925, 0), parent = "body" },
		leg_l = { pivot = Vector3.new(-2.375, 4.845, 0), parent = "body" },
		leg_r = { pivot = Vector3.new(2.375, 4.845, 0), parent = "body" },
	},
	parts = {
		{ name = "roi__body__or", bone = "body", size = Vector3.new(19.271, 11.32, 6.881), offset = Vector3.new(0, 10.743, -0.016), color = Color3.fromRGB(255, 198, 52), material = Enum.Material.Metal },
		{ name = "roi__body__pierre_royale", bone = "body", size = Vector3.new(10.142, 9.891, 6.903), offset = Vector3.new(-0.007, 9.013, 0.417), color = Color3.fromRGB(116, 100, 168), material = Enum.Material.Slate },
		{ name = "roi__body__cristal_royal", bone = "body", size = Vector3.new(15.077, 12.654, 10.157), offset = Vector3.new(0, 11.818, 1.323), color = Color3.fromRGB(255, 66, 196), material = Enum.Material.Neon },
		{ name = "roi__body__cape", bone = "body", size = Vector3.new(15.2, 11.78, 4.039), offset = Vector3.new(0, 6.745, 3.92), color = Color3.fromRGB(204, 38, 62), material = Enum.Material.Fabric },
		{ name = "roi__head__or", bone = "head", size = Vector3.new(6.368, 3.68, 5.823), offset = Vector3.new(0, 18.256, -1.42), color = Color3.fromRGB(255, 198, 52), material = Enum.Material.Metal },
		{ name = "roi__head__pierre_claire", bone = "head", size = Vector3.new(5.629, 4.158, 1.504), offset = Vector3.new(0.001, 12.187, -3.732), color = Color3.fromRGB(206, 200, 220), material = Enum.Material.Slate },
		{ name = "roi__head__pierre_royale", bone = "head", size = Vector3.new(5.711, 4.23, 5.668), offset = Vector3.new(-0.009, 14.615, -1.651), color = Color3.fromRGB(116, 100, 168), material = Enum.Material.Slate },
		{ name = "roi__head__cristal_royal", bone = "head", size = Vector3.new(6.416, 6.159, 5.681), offset = Vector3.new(0, 17.345, -1.472), color = Color3.fromRGB(255, 66, 196), material = Enum.Material.Neon },
		{ name = "roi__arm_l__or", bone = "arm_l", size = Vector3.new(5.315, 1.836, 5.434), offset = Vector3.new(-7.695, 4.845, -0.532), color = Color3.fromRGB(255, 198, 52), material = Enum.Material.Metal },
		{ name = "roi__arm_l__pierre_royale", bone = "arm_l", size = Vector3.new(7.335, 12.659, 6.081), offset = Vector3.new(-6.949, 7.239, -0.688), color = Color3.fromRGB(116, 100, 168), material = Enum.Material.Slate },
		{ name = "roi__arm_r__or", bone = "arm_r", size = Vector3.new(5.315, 1.836, 5.434), offset = Vector3.new(7.695, 4.845, -0.532), color = Color3.fromRGB(255, 198, 52), material = Enum.Material.Metal },
		{ name = "roi__arm_r__pierre_royale", bone = "arm_r", size = Vector3.new(7.148, 12.73, 6.117), offset = Vector3.new(7.043, 7.235, -0.708), color = Color3.fromRGB(116, 100, 168), material = Enum.Material.Slate },
		{ name = "roi__leg_l__pierre_sombre", bone = "leg_l", size = Vector3.new(4.503, 5.945, 5.451), offset = Vector3.new(-2.925, 3.016, -0.679), color = Color3.fromRGB(98, 84, 128), material = Enum.Material.Slate },
		{ name = "roi__leg_r__pierre_sombre", bone = "leg_r", size = Vector3.new(4.37, 5.969, 5.361), offset = Vector3.new(2.958, 3.021, -0.682), color = Color3.fromRGB(98, 84, 128), material = Enum.Material.Slate },
	},
}

AbyssModels.coffre = {
	bones = {
		body = { pivot = Vector3.new(0, 0.9, 0) },
		lid = { pivot = Vector3.new(0, 1.85, 1.3), parent = "body" },
	},
	parts = {
		{ name = "coffre__body__planche", bone = "body", size = Vector3.new(3.8, 1.33, 2.6), offset = Vector3.new(0, 0.95, 0), color = Color3.fromRGB(196, 112, 48), material = Enum.Material.Wood },
		{ name = "coffre__body__ferrure", bone = "body", size = Vector3.new(4.093, 1.91, 2.94), offset = Vector3.new(0, 0.945, -0.01), color = Color3.fromRGB(255, 194, 46), material = Enum.Material.Metal },
		{ name = "coffre__body__pieces", bone = "body", size = Vector3.new(3.1, 1.144, 1.939), offset = Vector3.new(0, 1.497, -0.005), color = Color3.fromRGB(255, 214, 40), material = Enum.Material.Metal },
		{ name = "coffre__body__gemme", bone = "body", size = Vector3.new(2.349, 0.756, 2.208), offset = Vector3.new(-0.09, 1.678, -0.446), color = Color3.fromRGB(255, 70, 140), material = Enum.Material.Neon },
		{ name = "coffre__lid__planche", bone = "lid", size = Vector3.new(4.04, 1.196, 2.6), offset = Vector3.new(0, 2.468, 0), color = Color3.fromRGB(196, 112, 48), material = Enum.Material.Wood },
		{ name = "coffre__lid__ferrure", bone = "lid", size = Vector3.new(4.18, 1.452, 2.88), offset = Vector3.new(0, 2.441, -0.03), color = Color3.fromRGB(255, 194, 46), material = Enum.Material.Metal },
	},
}

AbyssModels.grotte_paroi_a = {
	bones = {
		body = { pivot = Vector3.new(0, 15, 0) },
	},
	parts = {
		{ name = "grotte_paroi_a__body__mousse", bone = "body", size = Vector3.new(10.74, 9.462, 1.978), offset = Vector3.new(1.538, 19.439, -2.045), color = Color3.fromRGB(104, 196, 62), material = Enum.Material.Grass },
		{ name = "grotte_paroi_a__body__roche", bone = "body", size = Vector3.new(20.4, 29.647, 6.498), offset = Vector3.new(0, 14.823, -0.751), color = Color3.fromRGB(86, 96, 146), material = Enum.Material.Rock },
		{ name = "grotte_paroi_a__body__roche_sombre", bone = "body", size = Vector3.new(20.4, 30.005, 7.724), offset = Vector3.new(0, 14.997, 0.362), color = Color3.fromRGB(52, 56, 96), material = Enum.Material.Slate },
		{ name = "grotte_paroi_a__body__lueur", bone = "body", size = Vector3.new(12.856, 13.105, 3.325), offset = Vector3.new(0.09, 10.572, -3.623), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Neon },
	},
}

AbyssModels.grotte_paroi_b = {
	bones = {
		body = { pivot = Vector3.new(0, 15, 0) },
	},
	parts = {
		{ name = "grotte_paroi_b__body__mousse", bone = "body", size = Vector3.new(14.238, 13.942, 4.179), offset = Vector3.new(0.175, 17.03, -2.034), color = Color3.fromRGB(104, 196, 62), material = Enum.Material.Grass },
		{ name = "grotte_paroi_b__body__roche", bone = "body", size = Vector3.new(20.4, 29.877, 6.293), offset = Vector3.new(0, 14.938, -0.853), color = Color3.fromRGB(86, 96, 146), material = Enum.Material.Rock },
		{ name = "grotte_paroi_b__body__roche_sombre", bone = "body", size = Vector3.new(20.4, 30.023, 7.334), offset = Vector3.new(0, 14.989, 0.557), color = Color3.fromRGB(52, 56, 96), material = Enum.Material.Slate },
		{ name = "grotte_paroi_b__body__lueur", bone = "body", size = Vector3.new(11.314, 15.611, 3.343), offset = Vector3.new(-0.313, 12.819, -3.72), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Neon },
	},
}

AbyssModels.grotte_pilier = {
	bones = {
		body = { pivot = Vector3.new(0, 15, 0) },
	},
	parts = {
		{ name = "grotte_pilier__body__roche", bone = "body", size = Vector3.new(6.175, 30.003, 5.994), offset = Vector3.new(0.09, 14.998, -0.034), color = Color3.fromRGB(86, 96, 146), material = Enum.Material.Rock },
		{ name = "grotte_pilier__body__roche_sombre", bone = "body", size = Vector3.new(4.946, 17.015, 5.079), offset = Vector3.new(0.021, 14.829, -0.027), color = Color3.fromRGB(52, 56, 96), material = Enum.Material.Slate },
		{ name = "grotte_pilier__body__lueur", bone = "body", size = Vector3.new(5.198, 10.853, 4.91), offset = Vector3.new(0.634, 14.384, -0.433), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Neon },
	},
}

AbyssModels.grotte_stalactites = {
	bones = {
		body = { pivot = Vector3.new(0, 0, 0) },
	},
	parts = {
		{ name = "grotte_stalactites__body__roche", bone = "body", size = Vector3.new(10.54, 9.316, 6.82), offset = Vector3.new(-0.013, -4.658, 0.157), color = Color3.fromRGB(86, 96, 146), material = Enum.Material.Rock },
		{ name = "grotte_stalactites__body__lueur", bone = "body", size = Vector3.new(5.961, 3.175, 3.054), offset = Vector3.new(-0.519, -1.918, 0.278), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Neon },
	},
}

AbyssModels.grotte_champignons = {
	bones = {
		body = { pivot = Vector3.new(0, 1, 0) },
	},
	parts = {
		{ name = "grotte_champignons__body__roche_sombre", bone = "body", size = Vector3.new(6.587, 1.096, 4.499), offset = Vector3.new(0.015, 0.547, 0.016), color = Color3.fromRGB(52, 56, 96), material = Enum.Material.Slate },
		{ name = "grotte_champignons__body__lueur", bone = "body", size = Vector3.new(7.119, 4.978, 4.651), offset = Vector3.new(-0.09, 3.411, -0.138), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Neon },
		{ name = "grotte_champignons__body__pied", bone = "body", size = Vector3.new(6.754, 6.06, 3.717), offset = Vector3.new(-0.177, 2.929, -0.239), color = Color3.fromRGB(232, 224, 204), material = Enum.Material.SmoothPlastic },
	},
}

AbyssModels.grotte_cristaux = {
	bones = {
		body = { pivot = Vector3.new(0, 1, 0) },
	},
	parts = {
		{ name = "grotte_cristaux__body__roche", bone = "body", size = Vector3.new(7.355, 1.142, 5.206), offset = Vector3.new(-0.165, 0.414, 0.229), color = Color3.fromRGB(86, 96, 146), material = Enum.Material.Rock },
		{ name = "grotte_cristaux__body__roche_sombre", bone = "body", size = Vector3.new(6.616, 1.317, 4.958), offset = Vector3.new(0.035, 0.659, 0.062), color = Color3.fromRGB(52, 56, 96), material = Enum.Material.Slate },
		{ name = "grotte_cristaux__body__lueur", bone = "body", size = Vector3.new(8.082, 6.665, 5.914), offset = Vector3.new(0.167, 3.527, 0.291), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Neon },
	},
}

AbyssModels.grotte_rochers = {
	bones = {
		body = { pivot = Vector3.new(0, 1, 0) },
	},
	parts = {
		{ name = "grotte_rochers__body__mousse", bone = "body", size = Vector3.new(2.794, 0.827, 2.405), offset = Vector3.new(0.511, 3.44, 0.407), color = Color3.fromRGB(104, 196, 62), material = Enum.Material.Grass },
		{ name = "grotte_rochers__body__roche", bone = "body", size = Vector3.new(8.809, 3.923, 4.745), offset = Vector3.new(0.136, 1.961, 0.169), color = Color3.fromRGB(86, 96, 146), material = Enum.Material.Rock },
		{ name = "grotte_rochers__body__roche_sombre", bone = "body", size = Vector3.new(6.481, 1.467, 6.245), offset = Vector3.new(-0.986, 0.505, 0.032), color = Color3.fromRGB(52, 56, 96), material = Enum.Material.Slate },
	},
}

AbyssModels.grotte_torche = {
	bones = {
		body = { pivot = Vector3.new(0, 3, 0) },
	},
	parts = {
		{ name = "grotte_torche__body__bois", bone = "body", size = Vector3.new(0.759, 4.979, 0.711), offset = Vector3.new(-0.025, 2.691, 0), color = Color3.fromRGB(150, 88, 48), material = Enum.Material.Wood },
		{ name = "grotte_torche__body__roche_sombre", bone = "body", size = Vector3.new(2.917, 0.725, 2.86), offset = Vector3.new(-0.033, 0.362, 0.021), color = Color3.fromRGB(52, 56, 96), material = Enum.Material.Slate },
		{ name = "grotte_torche__body__metal_noir", bone = "body", size = Vector3.new(2.079, 5.004, 2.155), offset = Vector3.new(-0.089, 3.816, 0), color = Color3.fromRGB(66, 60, 82), material = Enum.Material.Metal },
		{ name = "grotte_torche__body__flamme", bone = "body", size = Vector3.new(1.891, 3.032, 1.323), offset = Vector3.new(-0.045, 6.88, 0), color = Color3.fromRGB(255, 112, 24), material = Enum.Material.Neon },
		{ name = "grotte_torche__body__flamme_coeur", bone = "body", size = Vector3.new(0.84, 1.75, 0.588), offset = Vector3.new(0, 6.625, -0.55), color = Color3.fromRGB(255, 222, 70), material = Enum.Material.Neon },
	},
}

AbyssModels.portail_arche = {
	bones = {
		body = { pivot = Vector3.new(0, 7, 0) },
	},
	parts = {
		{ name = "portail_arche__body__or", bone = "body", size = Vector3.new(2.74, 2.74, 0.381), offset = Vector3.new(0, 15.95, -1.85), color = Color3.fromRGB(255, 198, 52), material = Enum.Material.Metal },
		{ name = "portail_arche__body__mousse", bone = "body", size = Vector3.new(17.857, 8.294, 3.248), offset = Vector3.new(-0.081, 11.124, -0.308), color = Color3.fromRGB(104, 196, 62), material = Enum.Material.Grass },
		{ name = "portail_arche__body__roche", bone = "body", size = Vector3.new(19.191, 15.32, 3.47), offset = Vector3.new(0.014, 9.393, -0.019), color = Color3.fromRGB(86, 96, 146), material = Enum.Material.Rock },
		{ name = "portail_arche__body__roche_sombre", bone = "body", size = Vector3.new(20.449, 18.026, 4.667), offset = Vector3.new(-0.009, 8.996, -0.003), color = Color3.fromRGB(52, 56, 96), material = Enum.Material.Slate },
		{ name = "portail_arche__body__lueur", bone = "body", size = Vector3.new(21.481, 15.821, 1.8), offset = Vector3.new(0.535, 9.09, -1.623), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Neon },
	},
}

return AbyssModels
