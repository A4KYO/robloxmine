--!strict
-- Flash rouge et vignette de vie basse, plein écran (encoche comprise), sans bloquer les coups.

local Motion = require(script.Parent.Parent.Ui.Motion)

local Vignette = {}

local LOW = 0.35

export type Vignette = { flash: () -> (), low: (ratio: number) -> () }

function Vignette.new(playerGui: Instance): Vignette
	local gui = Instance.new("ScreenGui")
	gui.Name = "GouffreFlash"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 4

	local function veil(size: UDim2, position: UDim2): Frame
		local frame = Instance.new("Frame")
		frame.Size = size
		frame.Position = position
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Color3.fromRGB(255, 30, 30)
		frame.BackgroundTransparency = 1
		frame:SetAttribute("Traversant", true)
		frame.Parent = gui
		return frame
	end

	local full = veil(UDim2.fromScale(1, 1), UDim2.new())

	local edges: { Frame } = {}
	-- Quatre bords dégradés : opaques au bord de l'écran, invisibles vers le centre.
	local function edge(size: UDim2, position: UDim2, rotation: number)
		local frame = veil(size, position)
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = rotation
		gradient.Transparency = NumberSequence.new(0, 1)
		gradient.Parent = frame
		table.insert(edges, frame)
	end
	edge(UDim2.fromScale(1, 0.2), UDim2.new(), 90)
	edge(UDim2.fromScale(1, 0.2), UDim2.fromScale(0, 0.8), 270)
	edge(UDim2.fromScale(0.14, 1), UDim2.new(), 0)
	edge(UDim2.fromScale(0.14, 1), UDim2.fromScale(0.86, 0), 180)
	gui.Parent = playerGui

	return {
		flash = function()
			full.BackgroundTransparency = 0.6
			Motion.tween(full, 0.35, { BackgroundTransparency = 1 })
		end,
		-- Bords rouges sous 35 % de vie, qui battent.
		low = function(ratio: number)
			local alpha = 1
			if ratio > 0 and ratio < LOW then
				local beat = if Motion.reduced() then 0 else math.sin(os.clock() * 6) * 0.12
				alpha = math.clamp(0.35 + ratio + beat, 0, 0.85)
			end
			for _, frame in edges do
				frame.BackgroundTransparency = alpha
			end
		end,
	}
end

return Vignette
