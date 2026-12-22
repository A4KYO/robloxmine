--!strict
-- Boucles permanentes du serveur.

local Friends = require(script.Parent.Friends)
local Meteor = require(script.Parent.Meteor)
local Pads = require(script.Parent.Pads)
local Sessions = require(script.Parent.Sessions)
local StateSync = require(script.Parent.StateSync)
local Runs = require(script.Parent.Abyss.Runs)
local Rules = require(script.Parent.Logic.EconomyRules)

local AUTOSAVE_INTERVAL = 120

local Loops = {}

local function every(seconds: number, action: () -> ())
	task.spawn(function()
		while true do
			task.wait(seconds)
			action()
		end
	end)
end

local function report(message: any)
	warn("[Gouffre] " .. tostring(message) .. "\n" .. debug.traceback())
end

function Loops.start(sellPad: BasePart, save: (Sessions.Session, boolean) -> ())
	-- Contacts : 10 fois par seconde.
	every(0.1, function()
		Pads.step(sellPad)
	end)
	-- Gouffre et météorite : une erreur n'arrête pas la boucle.
	every(0.1, function()
		xpcall(Runs.step, report)
		xpcall(Meteor.step, report)
	end)
	-- Revenu passif et envoi d'état : 4 fois par seconde.
	local last = os.clock()
	every(0.25, function()
		local now = os.clock()
		local elapsed = now - last
		last = now
		for _, session in Sessions.all do
			Rules.accumulate(session.profile, session.friends, elapsed)
			StateSync.push(session)
		end
	end)
	every(60, Friends.refresh)
	every(AUTOSAVE_INTERVAL, function()
		for _, session in table.clone(Sessions.all) do
			task.spawn(save, session, false)
		end
	end)
end

return Loops
