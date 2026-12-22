--!strict
-- Bonus social : nombre d'amis Roblox présents sur le serveur.

local Sessions = require(script.Parent.Sessions)

local Friends = {}

local function refreshOne(session: Sessions.Session)
	local count = 0
	for other in Sessions.all do
		if other ~= session.player then
			local ok, result = pcall(function()
				return session.player:IsFriendsWithAsync(other.UserId)
			end)
			if ok and result then
				count += 1
			end
		end
	end
	session.friends = count
end

-- Ne bloque jamais l'appelant.
function Friends.refresh()
	for _, session in table.clone(Sessions.all) do
		task.spawn(refreshOne, session)
	end
end

return Friends
