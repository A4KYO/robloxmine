--!strict
-- Plans des 12 animaux. Unités : 1 = hauteur de l'espèce. Pieds à Y = 0, museau vers -Z.
-- Couleurs : c = principale, a = accent, k = noir, w = blanc, d = principale foncée.
-- Formes : e = ellipsoïde, b = bloc, c = cylindre (axe X), w = coin.

export type Piece = {
	group: string,
	shape: string,
	size: Vector3,
	pos: Vector3,
	color: string,
	rot: Vector3, -- degrés
}
export type Plan = {
	style: string, -- "hop" | "trot" | "waddle" | "fly"
	pieces: { Piece },
	pivots: { [string]: Vector3 },
}

local V = Vector3.new

local function p(group: string, shape: string, size: Vector3, pos: Vector3, color: string, rot: Vector3?): Piece
	return { group = group, shape = shape, size = size, pos = pos, color = color, rot = rot or Vector3.zero }
end

-- Ajoute la pièce et son reflet ; les groupes finissant par "L" ont un jumeau "R".
local function mirror(list: { Piece }, piece: Piece)
	table.insert(list, piece)
	local group = piece.group
	if string.sub(group, -1) == "L" then
		group = string.sub(group, 1, -2) .. "R"
	end
	table.insert(list, p(group, piece.shape, piece.size, piece.pos * V(-1, 1, 1), piece.color, piece.rot * V(1, -1, -1)))
end

-- Gros yeux de dessin animé, sur la tête.
local function eyes(list: { Piece }, x: number, y: number, z: number, size: number)
	mirror(list, p("head", "e", V(size, size * 1.2, size * 0.7), V(-x, y, z), "w"))
	mirror(list, p("head", "e", V(size * 0.55, size * 0.65, size * 0.4), V(-x, y, z - size * 0.33), "k"))
end

local function legs(list: { Piece }, x: number, front: number, back: number, height: number, width: number, color: string)
	mirror(list, p("legFL", "b", V(width, height, width), V(-x, height / 2, front), color))
	mirror(list, p("legBL", "b", V(width, height, width), V(-x, height / 2, back), color))
end

local Specs: { [string]: Plan } = {}

local function plan(id: string, style: string, pivots: { [string]: Vector3 }, build: ({ Piece }) -> ())
	local pieces: { Piece } = {}
	build(pieces)
	Specs[id] = { style = style, pieces = pieces, pivots = pivots }
end

local function add(list: { Piece }, ...: Piece)
	for _, piece in { ... } do
		table.insert(list, piece)
	end
end

plan("souris", "trot", { head = V(0, 0.45, -0.25), tail = V(0, 0.3, 0.5) }, function(l)
	add(l, p("body", "e", V(0.75, 0.65, 1.1), V(0, 0.42, 0.1), "c"))
	add(l, p("head", "e", V(0.7, 0.6, 0.65), V(0, 0.55, -0.5), "c"))
	mirror(l, p("head", "e", V(0.48, 0.48, 0.12), V(-0.3, 0.95, -0.35), "c"))
	mirror(l, p("head", "e", V(0.3, 0.3, 0.08), V(-0.3, 0.95, -0.41), "a"))
	eyes(l, 0.16, 0.65, -0.77, 0.2)
	add(l, p("head", "e", V(0.16, 0.14, 0.14), V(0, 0.48, -0.85), "a"))
	add(l, p("tail", "c", V(0.8, 0.09, 0.09), V(0, 0.32, 0.95), "a", V(0, 90, 0)))
	legs(l, 0.24, -0.2, 0.4, 0.18, 0.18, "a")
end)

plan("lapin", "hop", { head = V(0, 0.45, -0.15), earL = V(-0.13, 0.68, -0.2), earR = V(0.13, 0.68, -0.2) }, function(l)
	add(l, p("body", "e", V(0.6, 0.55, 0.75), V(0, 0.34, 0.12), "c"))
	add(l, p("head", "e", V(0.52, 0.45, 0.46), V(0, 0.55, -0.25), "c"))
	mirror(l, p("earL", "e", V(0.15, 0.5, 0.1), V(-0.14, 0.95, -0.17), "c", V(8, 0, 8)))
	mirror(l, p("earL", "e", V(0.08, 0.38, 0.05), V(-0.14, 0.95, -0.22), "a", V(8, 0, 8)))
	eyes(l, 0.13, 0.61, -0.45, 0.15)
	add(l, p("head", "e", V(0.1, 0.08, 0.08), V(0, 0.5, -0.49), "a"))
	add(l, p("tail", "e", V(0.24, 0.24, 0.24), V(0, 0.4, 0.55), "w"))
	legs(l, 0.2, -0.15, 0.3, 0.14, 0.2, "c")
end)

plan("mouton", "trot", { head = V(0, 0.65, -0.35) }, function(l)
	add(l, p("body", "e", V(0.72, 0.62, 0.95), V(0, 0.58, 0.08), "c"))
	for _, at in { V(0.22, 0.8, -0.15), V(-0.22, 0.78, 0.2), V(0.18, 0.72, 0.42), V(0, 0.86, 0.12), V(-0.28, 0.55, -0.1), V(0.28, 0.52, 0.22) } do
		add(l, p("body", "e", V(0.38, 0.36, 0.38), at, "c"))
	end
	add(l, p("head", "e", V(0.36, 0.38, 0.38), V(0, 0.72, -0.48), "a"))
	add(l, p("head", "e", V(0.34, 0.22, 0.3), V(0, 0.92, -0.45), "c"))
	mirror(l, p("head", "e", V(0.24, 0.1, 0.12), V(-0.24, 0.75, -0.42), "a", V(0, 0, 25)))
	eyes(l, 0.09, 0.77, -0.65, 0.12)
	legs(l, 0.2, -0.2, 0.34, 0.34, 0.14, "a")
end)

plan("renard", "trot", { head = V(0, 0.6, -0.3), tail = V(0, 0.5, 0.45) }, function(l)
	add(l, p("body", "e", V(0.5, 0.48, 1), V(0, 0.48, 0.1), "c"))
	add(l, p("head", "e", V(0.56, 0.44, 0.42), V(0, 0.72, -0.42), "c"))
	add(l, p("head", "e", V(0.22, 0.18, 0.4), V(0, 0.65, -0.7), "a"))
	add(l, p("head", "e", V(0.09, 0.09, 0.09), V(0, 0.68, -0.9), "k"))
	mirror(l, p("head", "w", V(0.08, 0.3, 0.18), V(-0.19, 1.0, -0.38), "c"))
	eyes(l, 0.13, 0.78, -0.6, 0.13)
	add(l, p("tail", "e", V(0.34, 0.34, 0.7), V(0, 0.62, 0.8), "c", V(-25, 0, 0)))
	add(l, p("tail", "e", V(0.26, 0.26, 0.34), V(0, 0.8, 1.17), "w", V(-25, 0, 0)))
	legs(l, 0.17, -0.22, 0.4, 0.3, 0.13, "d")
end)

plan("singe", "hop", { head = V(0, 0.65, 0), tail = V(0, 0.35, 0.2), armL = V(-0.3, 0.6, 0), armR = V(0.3, 0.6, 0) }, function(l)
	add(l, p("body", "e", V(0.5, 0.52, 0.4), V(0, 0.45, 0), "c"))
	add(l, p("body", "e", V(0.34, 0.36, 0.12), V(0, 0.43, -0.18), "a"))
	add(l, p("head", "e", V(0.55, 0.48, 0.45), V(0, 0.82, -0.02), "c"))
	add(l, p("head", "e", V(0.4, 0.34, 0.16), V(0, 0.78, -0.21), "a"))
	mirror(l, p("head", "e", V(0.24, 0.26, 0.1), V(-0.33, 0.84, 0), "a"))
	eyes(l, 0.1, 0.86, -0.29, 0.13)
	mirror(l, p("armL", "b", V(0.14, 0.52, 0.14), V(-0.36, 0.38, -0.05), "c", V(0, 0, -12)))
	mirror(l, p("legFL", "b", V(0.17, 0.24, 0.2), V(-0.16, 0.12, 0), "d"))
	add(l, p("tail", "c", V(0.5, 0.09, 0.09), V(0, 0.4, 0.4), "c", V(0, 90, 0)))
	add(l, p("tail", "c", V(0.35, 0.09, 0.09), V(0, 0.56, 0.62), "c", V(0, 0, 90)))
end)

plan("sanglier", "trot", { head = V(0, 0.55, -0.3), tail = V(0, 0.65, 0.55) }, function(l)
	add(l, p("body", "e", V(0.8, 0.75, 1.15), V(0, 0.55, 0.1), "c"))
	add(l, p("body", "w", V(0.12, 0.2, 0.6), V(0, 0.95, 0.05), "d"))
	add(l, p("head", "e", V(0.62, 0.55, 0.55), V(0, 0.55, -0.55), "c"))
	add(l, p("head", "c", V(0.2, 0.3, 0.3), V(0, 0.45, -0.88), "d", V(0, 90, 0)))
	mirror(l, p("head", "b", V(0.08, 0.32, 0.08), V(-0.23, 0.45, -0.82), "a", V(-25, 0, 25)))
	mirror(l, p("head", "w", V(0.08, 0.24, 0.16), V(-0.24, 0.88, -0.45), "d"))
	eyes(l, 0.14, 0.68, -0.8, 0.13)
	add(l, p("tail", "b", V(0.06, 0.25, 0.06), V(0, 0.7, 0.68), "d", V(50, 0, 0)))
	legs(l, 0.25, -0.25, 0.45, 0.28, 0.18, "d")
end)

plan("pingouin", "waddle", { head = V(0, 0.68, 0), wingL = V(-0.32, 0.65, 0), wingR = V(0.32, 0.65, 0) }, function(l)
	add(l, p("body", "e", V(0.66, 0.75, 0.58), V(0, 0.45, 0), "c"))
	add(l, p("body", "e", V(0.48, 0.6, 0.2), V(0, 0.42, -0.23), "w"))
	add(l, p("head", "e", V(0.54, 0.45, 0.48), V(0, 0.82, 0), "c"))
	eyes(l, 0.12, 0.87, -0.22, 0.15)
	add(l, p("head", "e", V(0.2, 0.11, 0.28), V(0, 0.74, -0.3), "a"))
	mirror(l, p("wingL", "e", V(0.12, 0.5, 0.26), V(-0.37, 0.44, 0), "c", V(0, 0, -15)))
	mirror(l, p("legFL", "e", V(0.24, 0.1, 0.36), V(-0.17, 0.05, -0.1), "a"))
end)

plan("ours", "trot", { head = V(0, 0.65, -0.35) }, function(l)
	add(l, p("body", "e", V(0.78, 0.68, 1.1), V(0, 0.55, 0.15), "c"))
	add(l, p("head", "e", V(0.55, 0.5, 0.48), V(0, 0.75, -0.48), "c"))
	add(l, p("head", "e", V(0.28, 0.22, 0.26), V(0, 0.68, -0.73), "c"))
	add(l, p("head", "e", V(0.13, 0.1, 0.08), V(0, 0.73, -0.87), "a"))
	mirror(l, p("head", "e", V(0.19, 0.19, 0.1), V(-0.2, 1.0, -0.42), "c"))
	eyes(l, 0.12, 0.82, -0.71, 0.11)
	add(l, p("tail", "e", V(0.18, 0.18, 0.18), V(0, 0.65, 0.72), "c"))
	legs(l, 0.25, -0.22, 0.45, 0.36, 0.26, "c")
end)

plan("girafe", "trot", { head = V(0, 0.48, -0.2), tail = V(0, 0.48, 0.3) }, function(l)
	add(l, p("body", "e", V(0.3, 0.24, 0.55), V(0, 0.43, 0.07), "c"))
	add(l, p("head", "b", V(0.12, 0.46, 0.12), V(0, 0.66, -0.23), "c", V(-15, 0, 0)))
	add(l, p("head", "e", V(0.2, 0.15, 0.27), V(0, 0.9, -0.34), "c"))
	mirror(l, p("head", "b", V(0.025, 0.09, 0.025), V(-0.05, 0.99, -0.3), "a"))
	eyes(l, 0.055, 0.93, -0.44, 0.06)
	mirror(l, p("head", "e", V(0.1, 0.045, 0.05), V(-0.13, 0.94, -0.29), "c"))
	mirror(l, p("body", "e", V(0.03, 0.12, 0.14), V(-0.145, 0.45, -0.02), "a"))
	add(l, p("body", "e", V(0.14, 0.03, 0.16), V(0, 0.55, 0.14), "a"))
	add(l, p("head", "e", V(0.135, 0.1, 0.135), V(0, 0.62, -0.22), "a"))
	add(l, p("tail", "b", V(0.035, 0.2, 0.035), V(0, 0.4, 0.37), "a", V(-25, 0, 0)))
	legs(l, 0.1, -0.1, 0.24, 0.36, 0.075, "c")
end)

plan("elephant", "trot", { head = V(0, 0.65, -0.3), trunk = V(0, 0.62, -0.72), tail = V(0, 0.7, 0.6) }, function(l)
	add(l, p("body", "e", V(0.85, 0.7, 1.05), V(0, 0.62, 0.15), "c"))
	add(l, p("head", "e", V(0.62, 0.6, 0.55), V(0, 0.73, -0.47), "c"))
	mirror(l, p("head", "e", V(0.5, 0.62, 0.1), V(-0.5, 0.75, -0.35), "c", V(0, 20, 0)))
	eyes(l, 0.14, 0.84, -0.72, 0.13)
	mirror(l, p("head", "b", V(0.07, 0.07, 0.34), V(-0.17, 0.52, -0.82), "a", V(20, 0, 0)))
	add(l, p("trunk", "e", V(0.2, 0.34, 0.2), V(0, 0.52, -0.78), "c", V(25, 0, 0)))
	add(l, p("trunk", "e", V(0.15, 0.32, 0.15), V(0, 0.29, -0.86), "c"))
	add(l, p("trunk", "e", V(0.14, 0.12, 0.26), V(0, 0.15, -0.94), "c", V(-20, 0, 0)))
	add(l, p("tail", "b", V(0.05, 0.32, 0.05), V(0, 0.56, 0.7), "d", V(-20, 0, 0)))
	legs(l, 0.27, -0.2, 0.45, 0.38, 0.24, "c")
end)

plan("aigle", "fly", { head = V(0, 0.65, -0.2), wingL = V(-0.22, 0.6, 0), wingR = V(0.22, 0.6, 0) }, function(l)
	add(l, p("body", "e", V(0.55, 0.55, 0.9), V(0, 0.5, 0.05), "c"))
	add(l, p("head", "e", V(0.46, 0.44, 0.44), V(0, 0.8, -0.38), "a"))
	add(l, p("head", "e", V(0.18, 0.15, 0.3), V(0, 0.75, -0.66), "#ffb428"))
	add(l, p("head", "w", V(0.13, 0.15, 0.14), V(0, 0.65, -0.73), "#ffb428", V(0, 0, 180)))
	eyes(l, 0.11, 0.87, -0.55, 0.13)
	mirror(l, p("wingL", "b", V(0.75, 0.09, 0.55), V(-0.6, 0.62, 0.05), "c"))
	mirror(l, p("wingL", "b", V(0.6, 0.07, 0.4), V(-1.22, 0.62, 0.15), "d", V(0, -15, 0)))
	add(l, p("tail", "b", V(0.45, 0.07, 0.45), V(0, 0.45, 0.65), "a", V(-10, 0, 0)))
	mirror(l, p("legFL", "b", V(0.11, 0.25, 0.11), V(-0.15, 0.13, 0), "#ffb428"))
end)

plan("dragon", "fly", { head = V(0, 0.6, -0.3), wingL = V(-0.2, 0.68, 0), wingR = V(0.2, 0.68, 0), tail = V(0, 0.4, 0.4) }, function(l)
	add(l, p("body", "e", V(0.55, 0.55, 0.85), V(0, 0.45, 0.05), "c"))
	add(l, p("body", "e", V(0.4, 0.4, 0.5), V(0, 0.38, -0.2), "a"))
	add(l, p("head", "b", V(0.2, 0.34, 0.2), V(0, 0.65, -0.34), "c", V(-30, 0, 0)))
	add(l, p("head", "e", V(0.42, 0.34, 0.42), V(0, 0.83, -0.5), "c"))
	add(l, p("head", "e", V(0.28, 0.18, 0.3), V(0, 0.76, -0.74), "c"))
	mirror(l, p("head", "w", V(0.07, 0.24, 0.2), V(-0.13, 1.02, -0.4), "a"))
	eyes(l, 0.11, 0.91, -0.66, 0.12)
	mirror(l, p("wingL", "b", V(0.65, 0.05, 0.5), V(-0.55, 0.75, 0.05), "d", V(0, 0, -12)))
	mirror(l, p("wingL", "w", V(0.04, 0.55, 0.45), V(-1.1, 0.82, 0.15), "a", V(0, 0, 90)))
	add(l, p("tail", "e", V(0.24, 0.24, 0.6), V(0, 0.36, 0.65), "c"))
	add(l, p("tail", "e", V(0.14, 0.14, 0.5), V(0, 0.3, 1.05), "c"))
	add(l, p("tail", "w", V(0.06, 0.22, 0.24), V(0, 0.36, 1.35), "a"))
	legs(l, 0.2, -0.15, 0.3, 0.24, 0.17, "d")
end)

return Specs
