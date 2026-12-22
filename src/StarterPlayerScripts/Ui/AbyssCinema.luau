--!strict
-- Volet d'étage et bandes de cinéma du boss. Le centre de l'écran reste toujours dégagé,
-- rien ne bloque les coups, et l'affichage de la vie passe au-dessus.

local Motion = require(script.Parent.Motion)

local AbyssCinema = {}

export type AbyssCinema = { floor: () -> (), boss: () -> () }

function AbyssCinema.new(playerGui: Instance): AbyssCinema
	local gui = Instance.new("ScreenGui")
	gui.Name = "GouffreCinema"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5 -- sous le HUD (6)

	local function band(top: boolean): Frame
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0, if top then 0 else 1)
		frame.Position = UDim2.fromScale(0, if top then 0 else 1)
		frame.Size = UDim2.fromScale(1, 0)
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = Color3.fromRGB(6, 6, 18)
		frame.Visible = false
		frame:SetAttribute("Traversant", true)
		frame.Parent = gui
		return frame
	end
	local bands = { band(true), band(false) }
	gui.Parent = playerGui

	local shown = 0
	local function play(height: number, transparency: number, close: number, hold: number, open: number)
		shown += 1
		local mine = shown
		if Motion.reduced() then
			return
		end
		for _, frame in bands do
			frame.Visible = true
			frame.BackgroundTransparency = transparency
			frame.Size = UDim2.fromScale(1, 0)
			Motion.tween(frame, close, { Size = UDim2.fromScale(1, height) }, Enum.EasingStyle.Quint)
		end
		task.delay(close + hold, function()
			if mine ~= shown then
				return
			end
			for _, frame in bands do
				Motion.tween(frame, open, { Size = UDim2.fromScale(1, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
			task.delay(open, function()
				if mine == shown then
					for _, frame in bands do
						frame.Visible = false
					end
				end
			end)
		end)
	end

	return {
		floor = function()
			play(0.3, 0.2, 0.14, 0.36, 0.25) -- 0,75 s en tout
		end,
		boss = function()
			play(0.11, 0, 0.25, 1.2, 0.3)
		end,
	}
end

return AbyssCinema
