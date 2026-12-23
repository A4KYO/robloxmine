--!strict
-- Lien entre ma base et l'interface : tuile « Ma base » / « Autel », pastille de réserve, deux indices.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Base = require(ReplicatedStorage.Config.Base)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(script.Parent.Format)

local BaseHud = {}

local WORTH_MINUTES = 5 -- la pastille apparaît après 5 minutes de production
local ANIMAL_HINT = "Ton animal est dans ta base : il gagne des âmes !"
local FULL_HINT = "Réserve pleine ! Marche sur la dalle dorée de ta base"

export type Menu = { setBase: (owned: boolean, inside: boolean, badge: string) -> () }

-- `free` : vrai quand un message ne serait caché par rien (ni série, ni panneau, ni bilan).
function BaseHud.new(player: Player, menu: Menu, toast: (string, string) -> (), free: () -> boolean)
	local inside = false
	local known: string? = nil -- animaux déjà vus ; nil avant la première lecture
	local given: { [string]: boolean } = {}
	local waiting: { string } = {}
	local askedAt = 0

	-- Un indice ne passe qu'une fois par session, dès que l'écran est libre.
	local function hint(text: string)
		if given[text] then
			return
		end
		given[text] = true
		table.insert(waiting, text)
		if #waiting > 1 then
			return
		end
		task.spawn(function()
			while waiting[1] do
				task.wait(0.5)
				if free() then
					toast("info", table.remove(waiting, 1) :: string)
					task.wait(4)
				end
			end
		end)
	end

	local function refresh()
		local owned = player:GetAttribute("BaseIndex") ~= nil
		local pot, rate = player:GetAttribute("BasePot"), player:GetAttribute("BaseRate")
		local amount = if type(pot) == "number" then pot else 0
		local flow = if type(rate) == "number" then rate else 0
		local worth = amount >= 1 and flow > 0 and amount >= flow * WORTH_MINUTES
		menu.setBase(owned, inside, if worth and not inside then `+{Format.number(amount)}` else "")
		if not owned then
			return
		end
		if flow > 0 and amount >= Base.capacity(flow) then
			hint(FULL_HINT)
		end
		local list = player:GetAttribute("BaseAnimals")
		if type(list) == "string" then
			if known and #list > #known then
				hint(ANIMAL_HINT)
			end
			known = list
		end
	end

	for _, name in { "BaseIndex", "BasePot", "BaseRate", "BaseAnimals" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	refresh()

	return {
		setInside = function(value: boolean)
			inside = value
			refresh()
		end,
		-- Même rythme que la limite du serveur.
		go = function()
			local now = os.clock()
			if now - askedAt >= 1 then
				askedAt = now
				Net.GoBase:FireServer(not inside)
			end
		end,
	}
end

return BaseHud
