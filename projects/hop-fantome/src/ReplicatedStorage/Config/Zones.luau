--!strict
-- Le monde : un long couloir plat (sol à Y = 0) qui avance vers +Z. Le manoir de départ est à Z < 0.

local rgb = Color3.fromRGB

export type Zone = {
	id: string,
	name: string,
	z0: number,
	z1: number,
	ground: Color3,
	herd: { [string]: number }, -- espèce -> nombre d'animaux présents
}

local HALF_WIDTH = 100
local LENGTH = 170

local List: { Zone } = {
	{ id = "prairie", name = "Prairie", z0 = 0, z1 = LENGTH, ground = rgb(120, 200, 90), herd = { souris = 5, lapin = 5, mouton = 2 } },
	{ id = "foret", name = "Forêt", z0 = LENGTH, z1 = LENGTH * 2, ground = rgb(70, 150, 80), herd = { lapin = 2, mouton = 4, renard = 4, sanglier = 1 } },
	{ id = "jungle", name = "Jungle", z0 = LENGTH * 2, z1 = LENGTH * 3, ground = rgb(40, 130, 90), herd = { renard = 2, singe = 5, sanglier = 4, ours = 1 } },
	{ id = "banquise", name = "Banquise", z0 = LENGTH * 3, z1 = LENGTH * 4, ground = rgb(215, 238, 255), herd = { sanglier = 1, singe = 1, pingouin = 6, ours = 4, girafe = 2, elephant = 1 } },
	{ id = "savane", name = "Savane", z0 = LENGTH * 4, z1 = LENGTH * 5, ground = rgb(230, 185, 95), herd = { ours = 1, pingouin = 1, girafe = 4, elephant = 4, aigle = 3 } },
	{ id = "volcan", name = "Volcan", z0 = LENGTH * 5, z1 = LENGTH * 6, ground = rgb(75, 60, 70), herd = { elephant = 2, girafe = 2, aigle = 5, dragon = 1 } },
}

return {
	List = List,
	HALF_WIDTH = HALF_WIDTH,
	LENGTH = LENGTH,
	-- Autel d'où part chaque série : les joueurs y sont replacés en regardant +Z.
	SPAWN = Vector3.new(0, 5, -28),
	MANOR_DEPTH = 80, -- le terrain du manoir va de Z = -80 à 0
}
