--!strict
-- Pleine lune périodique : attributs de workspace et animaux rares.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Balance = require(ReplicatedStorage.Config.Balance)
local Net = require(ReplicatedStorage.Shared.Net)
local Herd = require(script.Parent.Herd)

local Moon = {}

local RARE_MINIMUM = 3
local active = false

function Moon.isActive(): boolean
	return active
end

local function set(on: boolean, duration: number)
	active = on
	workspace:SetAttribute("PleineLune", on)
	workspace:SetAttribute("PleineLuneChange", workspace:GetServerTimeNow() + duration)
	Lighting.ClockTime = if on then 0 else 15.5
end

function Moon.start()
	local calm = Balance.Values.MOON_EVERY - Balance.Values.MOON_DURATION
	set(false, Balance.Values.MOON_EVERY)
	task.spawn(function()
		task.wait(Balance.Values.MOON_EVERY)
		while true do
			set(true, Balance.Values.MOON_DURATION)
			Herd.ensureRare(RARE_MINIMUM)
			Net.Notice:FireAllClients("rare", "Pleine lune ! Les animaux rares sortent !")
			task.wait(Balance.Values.MOON_DURATION)
			set(false, calm)
			task.wait(calm)
		end
	end)
end

return Moon
