--!strict
-- Emojis des espèces et couleurs des variantes.

local rgb = Color3.fromRGB

local species: { [string]: string } = {
	souris = "🐭", lapin = "🐰", mouton = "🐑", renard = "🦊", singe = "🐵", sanglier = "🐗",
	pingouin = "🐧", ours = "🐻", girafe = "🦒", elephant = "🐘", aigle = "🦅", dragon = "🐉",
}

local variants: { [string]: Color3 } = {
	normal = rgb(245, 242, 255),
	dore = rgb(255, 210, 72),
	geant = rgb(255, 150, 70),
	cristal = rgb(120, 225, 255),
}

local marks: { [string]: string } = { normal = "", dore = "★", geant = "⬆", cristal = "💎" }

return { species = species, variants = variants, marks = marks }
