--!strict
-- Palette vive : bordures presque noires, violet fantôme, couleurs saturées.

local rgb = Color3.fromRGB
local MONTSERRAT = "rbxasset://fonts/families/Montserrat.json"

return {
	panel = rgb(44, 28, 84),
	card = rgb(76, 52, 130),
	stroke = rgb(14, 10, 22),
	text = rgb(255, 255, 255),
	muted = rgb(214, 204, 244),
	mint = rgb(100, 255, 190),
	mintDark = rgb(30, 190, 100),
	gold = rgb(255, 208, 50),
	orange = rgb(255, 140, 30),
	cyan = rgb(80, 220, 255),
	blue = rgb(45, 135, 255),
	red = rgb(240, 52, 62),
	violet = rgb(160, 90, 250),
	disabled = rgb(112, 104, 134),
	-- Une couleur par rang (échelle et album).
	tiers = { rgb(150, 160, 185), rgb(80, 200, 80), rgb(45, 150, 255), rgb(150, 90, 250), rgb(255, 140, 30), rgb(240, 60, 90), rgb(255, 200, 30) },
	face = Font.new(MONTSERRAT, Enum.FontWeight.Heavy),
	bodyFace = Font.new(MONTSERRAT, Enum.FontWeight.Bold),
}
