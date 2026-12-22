--!strict
-- GÉNÉRÉ par ~/work/blend/build.py : ne pas modifier à la main.
-- Axes Roblox (Y en haut), conversion Blender (x, y, z) -> (x, z, -y). offset = centre de la
-- boîte englobante par rapport à l'origine du modèle (centre de la base). La façade des modèles
-- regarde +Z : les tourner de 180° pour une origine dont la façade est -Z (bâtiments actuels).

export type Part = {
	name: string,
	size: Vector3,
	offset: Vector3,
	color: Color3,
	material: Enum.Material,
	anim: ("Spin" | "Bob")?,
}

local Models: { [string]: { Part } } = {}

Models.b01 = {
	{ name = "b01__01_wood", size = Vector3.new(9.44, 8.054, 9.045), offset = Vector3.new(-0.011, 4.607, 0.006), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "b01__02_wood_dark", size = Vector3.new(9.891, 7.9, 10.4), offset = Vector3.new(0, 3.95, 0), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "b01__03_iron", size = Vector3.new(5.16, 8.2, 2.699), offset = Vector3.new(0, 4.7, 0), color = Color3.fromRGB(168, 178, 196), material = Enum.Material.Metal },
	{ name = "b01__04_brass", size = Vector3.new(3.6, 0.55, 3.544), offset = Vector3.new(0, 8.925, 0), color = Color3.fromRGB(245, 186, 62), material = Enum.Material.Metal },
	{ name = "b01__05_rock", size = Vector3.new(3.18, 1.239, 3.349), offset = Vector3.new(3.527, 0.62, 3.308), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "b01__06_neon_cyan", size = Vector3.new(2.833, 1.653, 1.468), offset = Vector3.new(3.574, 1.484, 3.506), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon },
	{ name = "b01__07_red__spin", size = Vector3.new(6.66, 0.975, 6.623), offset = Vector3.new(0, 9.688, 0), color = Color3.fromRGB(232, 62, 68), material = Enum.Material.SmoothPlastic, anim = "Spin" },
}

Models.b02 = {
	{ name = "b02__01_wood", size = Vector3.new(8.643, 0.484, 10.745), offset = Vector3.new(-0.003, 0.242, 0.035), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "b02__02_wood_dark", size = Vector3.new(11.055, 0.7, 11.777), offset = Vector3.new(-0.022, 0.35, 0), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "b02__03_plank", size = Vector3.new(11.15, 0.88, 11.875), offset = Vector3.new(-0.025, 0.44, 0), color = Color3.fromRGB(233, 184, 112), material = Enum.Material.WoodPlanks },
	{ name = "b02__04_stone", size = Vector3.new(11.724, 0.775, 7.2), offset = Vector3.new(0.011, 0.388, -0.202), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "b02__05_leaf", size = Vector3.new(11.858, 0.793, 8.922), offset = Vector3.new(0, 0.397, -0.179), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
}

Models.b03 = {
	{ name = "b03__01_iron", size = Vector3.new(2.095, 2.5, 2.095), offset = Vector3.new(4.6, 1.4, 0), color = Color3.fromRGB(168, 178, 196), material = Enum.Material.Metal },
	{ name = "b03__02_iron_dark", size = Vector3.new(7.6, 9.757, 5.4), offset = Vector3.new(-0.4, 4.921, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "b03__03_brass", size = Vector3.new(8.011, 6.927, 5.8), offset = Vector3.new(0.985, 4.298, 0), color = Color3.fromRGB(245, 186, 62), material = Enum.Material.Metal },
	{ name = "b03__04_copper", size = Vector3.new(6.8, 4.485, 4.6), offset = Vector3.new(-0.6, 4, 0), color = Color3.fromRGB(222, 116, 60), material = Enum.Material.Metal },
	{ name = "b03__05_rock", size = Vector3.new(2.043, 0.872, 5.09), offset = Vector3.new(4.098, 0.436, 0.437), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "b03__06_glow_orange", size = Vector3.new(5.91, 1.936, 3.42), offset = Vector3.new(0.645, 3.793, 0.91), color = Color3.fromRGB(255, 128, 36), material = Enum.Material.Neon },
	{ name = "b03__07_red__bob", size = Vector3.new(1.807, 2.75, 1.9), offset = Vector3.new(0.8, 7.675, 0), color = Color3.fromRGB(232, 62, 68), material = Enum.Material.SmoothPlastic, anim = "Bob" },
}

Models.b04 = {
	{ name = "b04__01_wood", size = Vector3.new(7.893, 5.099, 6.875), offset = Vector3.new(0.002, 3.292, 0.01), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "b04__02_wood_dark", size = Vector3.new(9.047, 8.322, 8.008), offset = Vector3.new(0, 4.961, 0), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "b04__03_plank", size = Vector3.new(7.3, 6.7, 0.7), offset = Vector3.new(0, 4.2, 3.65), color = Color3.fromRGB(233, 184, 112), material = Enum.Material.WoodPlanks },
	{ name = "b04__04_red", size = Vector3.new(8.18, 3.312, 8.08), offset = Vector3.new(0, 8.269, 0), color = Color3.fromRGB(232, 62, 68), material = Enum.Material.SmoothPlastic },
	{ name = "b04__05_red_dark", size = Vector3.new(10.705, 4.65, 8.5), offset = Vector3.new(0, 7.95, 0), color = Color3.fromRGB(172, 38, 62), material = Enum.Material.Slate },
	{ name = "b04__06_stone", size = Vector3.new(8.705, 11.625, 8.976), offset = Vector3.new(0.008, 5.812, 0.539), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "b04__07_glow", size = Vector3.new(8.28, 2.1, 4.069), offset = Vector3.new(0, 3.375, 1.934), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
}

Models.b05 = {
	{ name = "b05__01_iron", size = Vector3.new(6.671, 12.111, 5.861), offset = Vector3.new(0.001, 6.895, 0.872), color = Color3.fromRGB(168, 178, 196), material = Enum.Material.Metal },
	{ name = "b05__02_iron_dark", size = Vector3.new(9.239, 1.9, 9.239), offset = Vector3.new(0, 0.95, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "b05__03_yellow", size = Vector3.new(7.021, 0.45, 7.021), offset = Vector3.new(0, 1.025, 0), color = Color3.fromRGB(255, 200, 36), material = Enum.Material.SmoothPlastic },
	{ name = "b05__04_blue", size = Vector3.new(3.511, 7.8, 6.608), offset = Vector3.new(0, 4.6, 1.549), color = Color3.fromRGB(42, 140, 240), material = Enum.Material.SmoothPlastic },
	{ name = "b05__05_glow", size = Vector3.new(2.948, 3.1, 3.1), offset = Vector3.new(0, 10.6, 0), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
	{ name = "b05__06_neon_blue", size = Vector3.new(4.06, 12.199, 6.998), offset = Vector3.new(0, 7.451, 1.469), color = Color3.fromRGB(60, 190, 255), material = Enum.Material.Neon },
	{ name = "b05__07_yellow__spin", size = Vector3.new(6.961, 1.2, 6.958), offset = Vector3.new(-0.001, 2.15, -0.01), color = Color3.fromRGB(255, 200, 36), material = Enum.Material.SmoothPlastic, anim = "Spin" },
}

Models.b06 = {
	{ name = "b06__01_iron_dark", size = Vector3.new(7.505, 12.663, 2.059), offset = Vector3.new(0, 7.631, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "b06__02_brass", size = Vector3.new(3.819, 9.146, 1.198), offset = Vector3.new(-0.005, 9.002, 0), color = Color3.fromRGB(245, 186, 62), material = Enum.Material.Metal },
	{ name = "b06__03_stone", size = Vector3.new(3.696, 1.4, 3.696), offset = Vector3.new(0, 0.7, 0), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "b06__04_leaf", size = Vector3.new(4.518, 0.881, 3.336), offset = Vector3.new(0.069, 0.441, 0.048), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
	{ name = "b06__05_pink", size = Vector3.new(1.064, 0.342, 1.033), offset = Vector3.new(-1.5, 0.891, -1.47), color = Color3.fromRGB(255, 112, 170), material = Enum.Material.SmoothPlastic },
	{ name = "b06__06_glow", size = Vector3.new(7.211, 12.086, 2.443), offset = Vector3.new(0, 6.834, -0.393), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
}

Models.b07 = {
	{ name = "b07__01_wood", size = Vector3.new(7.589, 2.4, 4.577), offset = Vector3.new(0, 3.55, 0), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "b07__02_wood_dark", size = Vector3.new(10.911, 0.438, 6.089), offset = Vector3.new(-0.004, 0.219, 0.004), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "b07__03_iron", size = Vector3.new(8.45, 3.591, 5.35), offset = Vector3.new(0, 3.23, 0), color = Color3.fromRGB(168, 178, 196), material = Enum.Material.Metal },
	{ name = "b07__04_iron_dark", size = Vector3.new(11.4, 2.659, 4.75), offset = Vector3.new(0, 1.68, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "b07__05_rock", size = Vector3.new(10.636, 5.476, 9.222), offset = Vector3.new(-0.101, 2.738, 0.079), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "b07__06_neon_cyan", size = Vector3.new(8.898, 6.051, 6.12), offset = Vector3.new(-0.596, 3.716, 1.282), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon },
	{ name = "b07__07_neon_purple", size = Vector3.new(3.816, 2.778, 3.516), offset = Vector3.new(0.851, 6.137, 0.038), color = Color3.fromRGB(196, 96, 255), material = Enum.Material.Neon },
}

Models.b08 = {
	{ name = "b08__01_wood", size = Vector3.new(11.395, 3.528, 10.051), offset = Vector3.new(0.002, 1.764, 0.024), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "b08__02_wood_dark", size = Vector3.new(11.418, 1.291, 10.018), offset = Vector3.new(0, 3.722, 0), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "b08__03_plank", size = Vector3.new(10.363, 2.008, 9.32), offset = Vector3.new(0, 1.949, 0.05), color = Color3.fromRGB(233, 184, 112), material = Enum.Material.WoodPlanks },
	{ name = "b08__04_white", size = Vector3.new(4.962, 0.692, 8.773), offset = Vector3.new(-0.73, 1.027, 0.063), color = Color3.fromRGB(255, 246, 230), material = Enum.Material.SmoothPlastic },
	{ name = "b08__05_leaf", size = Vector3.new(10.656, 1.54, 9.594), offset = Vector3.new(-0.153, 0.77, 0.015), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
	{ name = "b08__06_pink", size = Vector3.new(1.634, 0.36, 8.326), offset = Vector3.new(0.028, 1.033, 0.244), color = Color3.fromRGB(255, 112, 170), material = Enum.Material.SmoothPlastic },
	{ name = "b08__07_glow", size = Vector3.new(4.094, 0.619, 7.925), offset = Vector3.new(-0.73, 1.062, 0.031), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
}

Models.b09 = {
	{ name = "b09__01_iron_dark", size = Vector3.new(9.744, 6.28, 7.7), offset = Vector3.new(0.003, 3.14, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "b09__02_steel", size = Vector3.new(10.092, 6.158, 8.1), offset = Vector3.new(0, 3.321, 0), color = Color3.fromRGB(220, 228, 240), material = Enum.Material.Metal },
	{ name = "b09__03_blue", size = Vector3.new(5.447, 3.6, 4.474), offset = Vector3.new(0, 3.8, 0), color = Color3.fromRGB(42, 140, 240), material = Enum.Material.SmoothPlastic },
	{ name = "b09__04_blue_dark", size = Vector3.new(9.807, 5.7, 4.8), offset = Vector3.new(0, 3.95, 0), color = Color3.fromRGB(34, 82, 178), material = Enum.Material.Metal },
	{ name = "b09__05_neon_cyan", size = Vector3.new(2.4, 1.341, 0.456), offset = Vector3.new(0, 3.75, 2.46), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon },
	{ name = "b09__06_steel__bob", size = Vector3.new(9.016, 3.4, 1.7), offset = Vector3.new(0, 6.7, 0), color = Color3.fromRGB(220, 228, 240), material = Enum.Material.Metal, anim = "Bob" },
	{ name = "b09__07_yellow__bob", size = Vector3.new(10.092, 3.1, 3), offset = Vector3.new(0, 8.75, 0), color = Color3.fromRGB(255, 200, 36), material = Enum.Material.SmoothPlastic, anim = "Bob" },
}

Models.b10 = {
	{ name = "b10__01_gold", size = Vector3.new(11.092, 4.615, 11.068), offset = Vector3.new(0, 4.483, 0), color = Color3.fromRGB(255, 205, 55), material = Enum.Material.Metal },
	{ name = "b10__02_stone", size = Vector3.new(11.398, 0.5, 11.398), offset = Vector3.new(0, 0.25, 0), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "b10__03_stone_light", size = Vector3.new(11.301, 7.2, 11.301), offset = Vector3.new(0, 4, 0), color = Color3.fromRGB(235, 232, 245), material = Enum.Material.Marble },
	{ name = "b10__04_water", size = Vector3.new(9.563, 4.1, 9.563), offset = Vector3.new(0, 3.4, 0), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Glass },
	{ name = "b10__05_water_light", size = Vector3.new(9.164, 4.018, 8.047), offset = Vector3.new(-0.013, 3.678, -0.007), color = Color3.fromRGB(180, 240, 255), material = Enum.Material.Neon },
	{ name = "b10__06_neon_cyan__bob", size = Vector3.new(2.646, 2.85, 2.994), offset = Vector3.new(0.375, 9.375, 0), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon, anim = "Bob" },
}

Models.b11 = {
	{ name = "b11__01_wood", size = Vector3.new(6, 0.6, 6), offset = Vector3.new(0, 19.2, 0), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "b11__02_iron_dark", size = Vector3.new(11.089, 21.6, 11.089), offset = Vector3.new(0, 10.8, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "b11__03_red", size = Vector3.new(9.73, 25.089, 9.73), offset = Vector3.new(0, 13.356, 0), color = Color3.fromRGB(232, 62, 68), material = Enum.Material.SmoothPlastic },
	{ name = "b11__04_white", size = Vector3.new(8.349, 19.564, 8.349), offset = Vector3.new(0, 15.118, 0), color = Color3.fromRGB(255, 246, 230), material = Enum.Material.SmoothPlastic },
	{ name = "b11__05_yellow", size = Vector3.new(5.8, 0.28, 5.8), offset = Vector3.new(0, 20.8, 0), color = Color3.fromRGB(255, 200, 36), material = Enum.Material.SmoothPlastic },
	{ name = "b11__06_steel__bob", size = Vector3.new(2.589, 11.3, 2.589), offset = Vector3.new(0, 6.65, 0), color = Color3.fromRGB(220, 228, 240), material = Enum.Material.Metal, anim = "Bob" },
	{ name = "b11__07_yellow__spin", size = Vector3.new(4.96, 0.7, 4.96), offset = Vector3.new(0, 22.6, 0), color = Color3.fromRGB(255, 200, 36), material = Enum.Material.SmoothPlastic, anim = "Spin" },
}

Models.b12 = {
	{ name = "b12__01_wood_dark", size = Vector3.new(10.53, 6.3, 5.745), offset = Vector3.new(0, 5.45, 0), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "b12__02_plank", size = Vector3.new(11.9, 1.541, 3.843), offset = Vector3.new(0, 2.096, 0.004), color = Color3.fromRGB(233, 184, 112), material = Enum.Material.WoodPlanks },
	{ name = "b12__03_stone", size = Vector3.new(11.165, 2.6, 10.75), offset = Vector3.new(0, 1.3, -0.007), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "b12__04_rope", size = Vector3.new(9.771, 6.738, 4.845), offset = Vector3.new(0.004, 5.123, -0.006), color = Color3.fromRGB(214, 166, 104), material = Enum.Material.Fabric },
	{ name = "b12__05_glow", size = Vector3.new(10.419, 3.789, 5.719), offset = Vector3.new(0, 7.656, 0), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
	{ name = "b12__06_water", size = Vector3.new(4.2, 0.35, 9.6), offset = Vector3.new(0, 0.18, 0), color = Color3.fromRGB(70, 200, 255), material = Enum.Material.Glass },
}

Models.b13 = {
	{ name = "b13__01_iron_dark", size = Vector3.new(11.794, 10.724, 11), offset = Vector3.new(-0.097, 5.362, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "b13__02_steel", size = Vector3.new(9.589, 9.425, 9.35), offset = Vector3.new(0.544, 8.087, 0.025), color = Color3.fromRGB(220, 228, 240), material = Enum.Material.Metal },
	{ name = "b13__03_purple", size = Vector3.new(10.939, 10.39, 9.492), offset = Vector3.new(0.081, 5.895, 0.014), color = Color3.fromRGB(156, 86, 232), material = Enum.Material.SmoothPlastic },
	{ name = "b13__04_purple_dark", size = Vector3.new(10.647, 7.4, 6.784), offset = Vector3.new(-0.037, 4.4, -1.192), color = Color3.fromRGB(100, 52, 170), material = Enum.Material.SmoothPlastic },
	{ name = "b13__05_glow", size = Vector3.new(7.96, 5.901, 8.667), offset = Vector3.new(0.37, 4.399, 0.734), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
	{ name = "b13__06_neon_cyan", size = Vector3.new(2.221, 2.626, 2.116), offset = Vector3.new(4.566, 1.875, 4.28), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon },
	{ name = "b13__07_neon_cyan__spin", size = Vector3.new(2.338, 4.2, 2.7), offset = Vector3.new(1.3, 11.4, -0.2), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon, anim = "Spin" },
}

Models.b14 = {
	{ name = "b14__01_wood", size = Vector3.new(1.9, 2.904, 0.9), offset = Vector3.new(0, 3.302, 3.12), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "b14__02_iron_dark", size = Vector3.new(7.051, 22.5, 7.051), offset = Vector3.new(0, 13.05, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "b14__03_red", size = Vector3.new(5.892, 18.4, 5.892), offset = Vector3.new(0, 14.1, 0), color = Color3.fromRGB(232, 62, 68), material = Enum.Material.SmoothPlastic },
	{ name = "b14__04_white", size = Vector3.new(6.375, 14.05, 6.375), offset = Vector3.new(0, 8.825, 0), color = Color3.fromRGB(255, 246, 230), material = Enum.Material.SmoothPlastic },
	{ name = "b14__05_rock", size = Vector3.new(11.163, 2.089, 10.542), offset = Vector3.new(0.058, 1.044, -0.096), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "b14__06_glow", size = Vector3.new(1.663, 19.35, 3.807), offset = Vector3.new(0, 15.325, 1.072), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
	{ name = "b14__07_glow__spin", size = Vector3.new(8.2, 0.797, 0.92), offset = Vector3.new(0, 18.3, 0), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon, anim = "Spin" },
}

Models.crystal_quartz = {
	{ name = "crystal_quartz__01_rock", size = Vector3.new(4.173, 0.805, 4.241), offset = Vector3.new(0.002, 0.403, 0.022), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "crystal_quartz__02_rock_dark", size = Vector3.new(4.238, 0.945, 4.021), offset = Vector3.new(0.009, 0.473, 0.042), color = Color3.fromRGB(88, 68, 108), material = Enum.Material.Rock },
	{ name = "crystal_quartz__03_quartz", size = Vector3.new(4.099, 5.42, 1.885), offset = Vector3.new(-0.018, 3.09, -0.263), color = Color3.fromRGB(184, 212, 255), material = Enum.Material.Glass },
	{ name = "crystal_quartz__04_quartz_hi", size = Vector3.new(2.534, 2.604, 1.374), offset = Vector3.new(0.335, 1.671, 1.25), color = Color3.fromRGB(236, 246, 255), material = Enum.Material.Glass },
}

Models.crystal_amethyste = {
	{ name = "crystal_amethyste__01_rock", size = Vector3.new(3.904, 0.854, 4.16), offset = Vector3.new(0.027, 0.427, 0.004), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "crystal_amethyste__02_rock_dark", size = Vector3.new(4.233, 0.91, 4.161), offset = Vector3.new(-0.15, 0.455, -0.082), color = Color3.fromRGB(88, 68, 108), material = Enum.Material.Rock },
	{ name = "crystal_amethyste__03_amethyste", size = Vector3.new(3.966, 3.998, 3.925), offset = Vector3.new(-0.309, 2.301, -0.289), color = Color3.fromRGB(160, 74, 240), material = Enum.Material.Glass },
	{ name = "crystal_amethyste__04_amethyste_hi", size = Vector3.new(3.642, 2.346, 3.565), offset = Vector3.new(0.207, 1.464, 0.169), color = Color3.fromRGB(214, 140, 255), material = Enum.Material.Neon },
}

Models.crystal_saphir = {
	{ name = "crystal_saphir__01_rock", size = Vector3.new(3.996, 0.76, 3.939), offset = Vector3.new(0.019, 0.38, 0.015), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "crystal_saphir__02_rock_dark", size = Vector3.new(4.256, 0.981, 4.406), offset = Vector3.new(0.007, 0.491, -0.02), color = Color3.fromRGB(88, 68, 108), material = Enum.Material.Rock },
	{ name = "crystal_saphir__03_saphir", size = Vector3.new(3.351, 5.624, 1.685), offset = Vector3.new(0.845, 3.131, -0.345), color = Color3.fromRGB(34, 92, 245), material = Enum.Material.Glass },
	{ name = "crystal_saphir__04_saphir_hi", size = Vector3.new(3.641, 3.666, 1.833), offset = Vector3.new(-0.488, 2.18, 0.667), color = Color3.fromRGB(84, 176, 255), material = Enum.Material.Neon },
}

Models.crystal_emeraude = {
	{ name = "crystal_emeraude__01_rock", size = Vector3.new(4.149, 0.803, 4.051), offset = Vector3.new(-0.019, 0.402, 0.073), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "crystal_emeraude__02_rock_dark", size = Vector3.new(4.356, 0.996, 4.313), offset = Vector3.new(-0.121, 0.498, -0.049), color = Color3.fromRGB(88, 68, 108), material = Enum.Material.Rock },
	{ name = "crystal_emeraude__03_emeraude", size = Vector3.new(4.179, 4.762, 2.936), offset = Vector3.new(0.34, 2.594, 0.371), color = Color3.fromRGB(18, 176, 96), material = Enum.Material.Glass },
	{ name = "crystal_emeraude__04_emeraude_hi", size = Vector3.new(2.824, 2.545, 2.08), offset = Vector3.new(-1.02, 1.471, 1.125), color = Color3.fromRGB(70, 245, 140), material = Enum.Material.Neon },
}

Models.crystal_stellaire = {
	{ name = "crystal_stellaire__01_rock", size = Vector3.new(3.931, 0.744, 4.011), offset = Vector3.new(0.014, 0.372, -0.041), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "crystal_stellaire__02_rock_dark", size = Vector3.new(4.42, 0.924, 4.08), offset = Vector3.new(0.002, 0.462, -0.049), color = Color3.fromRGB(88, 68, 108), material = Enum.Material.Rock },
	{ name = "crystal_stellaire__03_stellaire", size = Vector3.new(3.785, 2.16, 3.978), offset = Vector3.new(0.09, 1.525, -0.059), color = Color3.fromRGB(255, 170, 30), material = Enum.Material.Glass },
	{ name = "crystal_stellaire__04_stellaire__bob", size = Vector3.new(1.146, 1.146, 1.9), offset = Vector3.new(0, 3.9, 0), color = Color3.fromRGB(255, 170, 30), material = Enum.Material.Glass, anim = "Bob" },
	{ name = "crystal_stellaire__05_stellaire_hi__bob", size = Vector3.new(4.1, 4.1, 0.742), offset = Vector3.new(0, 3.9, 0), color = Color3.fromRGB(255, 214, 52), material = Enum.Material.Neon, anim = "Bob" },
}

Models.pickaxe = {
	{ name = "pickaxe__01_wood", size = Vector3.new(0.27, 0.29, 2.9), offset = Vector3.new(0, 0.01, -1), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "pickaxe__02_iron", size = Vector3.new(0.24, 2.756, 0.858), offset = Vector3.new(0, 0, -2.3), color = Color3.fromRGB(168, 178, 196), material = Enum.Material.Metal },
	{ name = "pickaxe__03_iron_dark", size = Vector3.new(0.42, 0.5, 0.62), offset = Vector3.new(0, 0, -2.47), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "pickaxe__04_brass", size = Vector3.new(0.388, 0.4, 3.71), offset = Vector3.new(0, 0, -1.225), color = Color3.fromRGB(245, 186, 62), material = Enum.Material.Metal },
	{ name = "pickaxe__05_leather", size = Vector3.new(0.42, 0.364, 2.518), offset = Vector3.new(0, 0, -1.009), color = Color3.fromRGB(150, 60, 52), material = Enum.Material.Fabric },
	{ name = "pickaxe__06_neon_cyan", size = Vector3.new(0.72, 0.267, 0.308), offset = Vector3.new(0, 0, -2.47), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon },
}

Models.island = {
	{ name = "island__01_rock", size = Vector3.new(88.729, 13.786, 81.181), offset = Vector3.new(0.102, -10.787, -0.096), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "island__02_rock_dark", size = Vector3.new(61.312, 17.16, 51.357), offset = Vector3.new(-1.372, -17.42, -0.079), color = Color3.fromRGB(88, 68, 108), material = Enum.Material.Rock },
	{ name = "island__03_dirt", size = Vector3.new(93.686, 11.644, 85.654), offset = Vector3.new(0.033, -7.022, 0.005), color = Color3.fromRGB(192, 122, 74), material = Enum.Material.Slate },
	{ name = "island__04_grass", size = Vector3.new(92, 1.4, 84), offset = Vector3.new(0, -0.7, 0), color = Color3.fromRGB(112, 208, 72), material = Enum.Material.Grass },
	{ name = "island__05_grass_dark", size = Vector3.new(95.483, 4.675, 87.411), offset = Vector3.new(0.005, -2.358, 0.001), color = Color3.fromRGB(70, 168, 64), material = Enum.Material.Grass },
}

Models.mine_island = {
	{ name = "mine_island__01_stone", size = Vector3.new(131.091, 4.668, 131.185), offset = Vector3.new(-0.057, -2.354, -0.113), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "mine_island__02_rock", size = Vector3.new(122.413, 21.238, 122.04), offset = Vector3.new(0.04, -15.221, 0.076), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "mine_island__03_rock_dark", size = Vector3.new(76.075, 25.08, 76.493), offset = Vector3.new(-0.001, -25.46, -0.12), color = Color3.fromRGB(88, 68, 108), material = Enum.Material.Rock },
	{ name = "mine_island__04_dirt", size = Vector3.new(128.551, 10.604, 129.499), offset = Vector3.new(0.04, -6.502, -0.055), color = Color3.fromRGB(192, 122, 74), material = Enum.Material.Slate },
	{ name = "mine_island__05_mine_top", size = Vector3.new(128, 1.4, 128), offset = Vector3.new(0, -0.7, 0), color = Color3.fromRGB(158, 146, 178), material = Enum.Material.Slate },
	{ name = "mine_island__06_neon_cyan", size = Vector3.new(129.205, 8.754, 131.217), offset = Vector3.new(-0.631, -10.621, -1.376), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon },
	{ name = "mine_island__07_neon_purple", size = Vector3.new(128.63, 8.83, 130.129), offset = Vector3.new(0.343, -10.615, 0.304), color = Color3.fromRGB(196, 96, 255), material = Enum.Material.Neon },
}

Models.bridge = {
	{ name = "bridge__01_wood", size = Vector3.new(10.2, 4.375, 27.908), offset = Vector3.new(0, 1.638, 0.018), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "bridge__02_wood_dark", size = Vector3.new(9.997, 5.3, 28), offset = Vector3.new(0, 0.85, 0), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "bridge__03_plank", size = Vector3.new(9.5, 0.55, 23.679), offset = Vector3.new(0, -0.275, 0), color = Color3.fromRGB(233, 184, 112), material = Enum.Material.WoodPlanks },
	{ name = "bridge__04_rope", size = Vector3.new(9.574, 2.088, 26.839), offset = Vector3.new(0, 2.392, 0), color = Color3.fromRGB(214, 166, 104), material = Enum.Material.Fabric },
}

Models.tree_round = {
	{ name = "tree_round__01_wood", size = Vector3.new(3.077, 5.281, 3.193), offset = Vector3.new(0.099, 2.64, 0), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "tree_round__02_leaf", size = Vector3.new(7.114, 5.405, 6.166), offset = Vector3.new(-0.509, 7.332, -0.264), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
	{ name = "tree_round__03_leaf_light", size = Vector3.new(5.759, 6.106, 4.357), offset = Vector3.new(1.26, 7.906, 0.77), color = Color3.fromRGB(150, 222, 70), material = Enum.Material.Grass },
}

Models.tree_pine = {
	{ name = "tree_pine__01_wood_dark", size = Vector3.new(1.521, 2.4, 1.56), offset = Vector3.new(-0.04, 1.2, 0), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "tree_pine__02_leaf", size = Vector3.new(7.138, 6.9, 6.764), offset = Vector3.new(0, 7.15, 0), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
	{ name = "tree_pine__03_pine", size = Vector3.new(8.699, 7, 8.243), offset = Vector3.new(0, 5.3, 0), color = Color3.fromRGB(34, 142, 100), material = Enum.Material.Grass },
}

Models.rock_a = {
	{ name = "rock_a__01_stone", size = Vector3.new(2.247, 1.891, 2.436), offset = Vector3.new(2.178, 0.946, 0.736), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "rock_a__02_rock", size = Vector3.new(4.456, 3.081, 4.346), offset = Vector3.new(-0.145, 1.541, 0.177), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "rock_a__03_rock_dark", size = Vector3.new(1.627, 1.366, 2.043), offset = Vector3.new(-2.138, 0.683, 1.098), color = Color3.fromRGB(88, 68, 108), material = Enum.Material.Rock },
	{ name = "rock_a__04_grass", size = Vector3.new(3.116, 0.858, 2.953), offset = Vector3.new(-0.182, 3.005, -0.116), color = Color3.fromRGB(112, 208, 72), material = Enum.Material.Grass },
	{ name = "rock_a__05_leaf", size = Vector3.new(4.963, 0.97, 4.143), offset = Vector3.new(0.75, 0.485, 0.867), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
}

Models.rock_b = {
	{ name = "rock_b__01_stone", size = Vector3.new(4.876, 3.542, 4.478), offset = Vector3.new(0.101, 1.771, -0.084), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "rock_b__02_rock", size = Vector3.new(3.926, 1.537, 3.681), offset = Vector3.new(0.364, 1.99, -0.08), color = Color3.fromRGB(146, 112, 142), material = Enum.Material.Rock },
	{ name = "rock_b__03_leaf", size = Vector3.new(1.064, 0.97, 3.722), offset = Vector3.new(-2.29, 0.485, -0.136), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
	{ name = "rock_b__04_neon_purple", size = Vector3.new(1.296, 1.776, 1.633), offset = Vector3.new(2.531, 0.888, 1.195), color = Color3.fromRGB(196, 96, 255), material = Enum.Material.Neon },
}

Models.bush = {
	{ name = "bush__01_red", size = Vector3.new(4.376, 2.17, 1.757), offset = Vector3.new(0.1, 1.775, 1.1), color = Color3.fromRGB(232, 62, 68), material = Enum.Material.SmoothPlastic },
	{ name = "bush__02_grass_dark", size = Vector3.new(5.093, 1.789, 2.275), offset = Vector3.new(0.033, 0.895, 0), color = Color3.fromRGB(70, 168, 64), material = Enum.Material.Grass },
	{ name = "bush__03_leaf", size = Vector3.new(3.218, 2.487, 3.304), offset = Vector3.new(0.04, 1.243, 0.157), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
}

Models.flower_patch = {
	{ name = "flower_patch__01_red", size = Vector3.new(3.583, 0.774, 2.547), offset = Vector3.new(0.3, 1.104, -0.466), color = Color3.fromRGB(232, 62, 68), material = Enum.Material.SmoothPlastic },
	{ name = "flower_patch__02_white", size = Vector3.new(1.183, 0.374, 1.147), offset = Vector3.new(0.1, 1.604, -0.866), color = Color3.fromRGB(255, 246, 230), material = Enum.Material.SmoothPlastic },
	{ name = "flower_patch__03_leaf", size = Vector3.new(5.153, 1.508, 3.304), offset = Vector3.new(0.079, 0.754, 0.395), color = Color3.fromRGB(76, 190, 82), material = Enum.Material.Grass },
	{ name = "flower_patch__04_pink", size = Vector3.new(1.183, 0.374, 1.147), offset = Vector3.new(-1.6, 1.204, 0.634), color = Color3.fromRGB(255, 112, 170), material = Enum.Material.SmoothPlastic },
	{ name = "flower_patch__05_glow", size = Vector3.new(3.368, 1, 2.055), offset = Vector3.new(-0.05, 1.29, -0.3), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
}

Models.lantern_arch = {
	{ name = "lantern_arch__01_wood", size = Vector3.new(19.6, 10.25, 1.888), offset = Vector3.new(0, 9.725, 0), color = Color3.fromRGB(184, 116, 62), material = Enum.Material.Wood },
	{ name = "lantern_arch__02_wood_dark", size = Vector3.new(19.6, 5.347, 2.1), offset = Vector3.new(0, 12.676, 0), color = Color3.fromRGB(118, 70, 40), material = Enum.Material.Wood },
	{ name = "lantern_arch__03_iron_dark", size = Vector3.new(22.305, 7.25, 2.05), offset = Vector3.new(0, 8.6, 0), color = Color3.fromRGB(64, 66, 88), material = Enum.Material.Metal },
	{ name = "lantern_arch__04_stone", size = Vector3.new(19.214, 4.722, 2.614), offset = Vector3.new(0, 2.361, 0), color = Color3.fromRGB(170, 164, 190), material = Enum.Material.Slate },
	{ name = "lantern_arch__05_glow", size = Vector3.new(22.011, 7.441, 1.6), offset = Vector3.new(0, 12.029, 0), color = Color3.fromRGB(255, 214, 80), material = Enum.Material.Neon },
	{ name = "lantern_arch__06_neon_cyan", size = Vector3.new(3.727, 2, 0.78), offset = Vector3.new(0, 14.35, 1.12), color = Color3.fromRGB(60, 235, 230), material = Enum.Material.Neon },
}

return Models
