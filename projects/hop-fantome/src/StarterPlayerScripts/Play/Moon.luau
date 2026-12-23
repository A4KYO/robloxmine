--!strict
-- Ambiance de pleine lune, purement locale, annulée ensuite.

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local Sounds = require(script.Parent.Sounds)

local Moon = {}

local saved: { [string]: any }? = nil
local tint = Instance.new("ColorCorrectionEffect")
tint.Name = "HopPleineLune"

local INFO = TweenInfo.new(2)

local function apply()
	local on = workspace:GetAttribute("PleineLune") == true
	if on then
		if not saved then
			saved = { ClockTime = Lighting.ClockTime, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness }
		end
		tint.Parent = Lighting
		TweenService:Create(Lighting, INFO, {
			ClockTime = 24,
			Ambient = Color3.fromRGB(110, 100, 170),
			OutdoorAmbient = Color3.fromRGB(120, 130, 210),
			Brightness = 2,
		}):Play()
		TweenService:Create(tint, INFO, { TintColor = Color3.fromRGB(205, 205, 255), Saturation = 0.2, Contrast = 0.1 }):Play()
		Sounds.play("boum", 0.8)
	elseif saved then
		TweenService:Create(Lighting, INFO, saved):Play()
		TweenService:Create(tint, INFO, { TintColor = Color3.new(1, 1, 1), Saturation = 0, Contrast = 0 }):Play()
	end
end

function Moon.start()
	workspace:GetAttributeChangedSignal("PleineLune"):Connect(apply)
	apply()
end

return Moon
