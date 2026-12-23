--!strict
-- DataStore : nouvelles tentatives, UpdateAsync, verrou de session avec expiration.
-- Ne jamais écrire si le chargement n'a pas réussi (géré par l'appelant via le statut).

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local STORE_NAME = "HopFantome_v1"
local KEY_PREFIX = "HopFantome_v1_"
local ATTEMPTS = 4
local LOCK_EXPIRY = 300 -- plus long que deux sauvegardes automatiques
local LOCK_RETRIES = 5
local LOCK_WAIT = 7

export type Status = "ok" | "unavailable" | "failed" | "locked"

local Persistence = {}

local serverId = HttpService:GenerateGUID(false)
local store: DataStore? = nil
local warned = false

local function warnOnce(message: string)
	if not warned then
		warned = true
		warn("[Hop Fantôme] Sauvegarde indisponible : " .. message)
	end
end

if game.PlaceId ~= 0 and game.GameId ~= 0 then
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		warnOnce(tostring(result))
	end
end

-- Erreurs de configuration : inutile de réessayer.
local function isPermanent(message: string): boolean
	return string.find(message, "403") ~= nil
		or string.find(message, "publish") ~= nil
		or string.find(message, "API access") ~= nil
end

local function update(userId: number, transform: (unknown) -> any): boolean
	local target = store
	if not target then
		return false
	end
	local key = KEY_PREFIX .. userId
	for attempt = 1, ATTEMPTS do
		local ok, message = pcall(function()
			target:UpdateAsync(key, function(old)
				return transform(old), { userId }
			end)
		end)
		if ok then
			return true
		end
		if isPermanent(tostring(message)) then
			warnOnce(tostring(message))
			store = nil
			return false
		end
		if attempt < ATTEMPTS then
			task.wait(2 ^ (attempt - 1))
		else
			warn(`[Hop Fantôme] Échec DataStore pour {userId} : {message}`)
		end
	end
	return false
end

local function lockedElsewhere(record: { [string]: any }): boolean
	local lock = record.Lock
	return type(lock) == "table" and lock.Id ~= serverId and os.time() - (tonumber(lock.Time) or 0) < LOCK_EXPIRY
end

-- Charge et pose le verrou. `abandoned` interrompt l'attente si le joueur est parti.
function Persistence.load(userId: number, abandoned: () -> boolean): (Status, unknown)
	if not store then
		return "unavailable", nil
	end
	for try = 1, LOCK_RETRIES do
		local locked, corrupt = false, false
		local data: unknown = nil
		local ok = update(userId, function(old)
			locked, corrupt = false, false
			if old ~= nil and type(old) ~= "table" then
				corrupt = true
				return nil
			end
			local record: { [string]: any } = if old then old :: { [string]: any } else {}
			if lockedElsewhere(record) then
				locked = true
				return nil
			end
			record.Lock = { Id = serverId, Time = os.time() }
			data = record
			return record
		end)
		if not ok or corrupt then
			return if store then "failed" else "unavailable", nil
		end
		if not locked then
			return "ok", data
		end
		if try < LOCK_RETRIES then
			task.wait(LOCK_WAIT)
		end
		if abandoned() then
			break
		end
	end
	return "locked", nil
end

-- `release` rend le verrou (départ du joueur).
function Persistence.save(userId: number, data: { [string]: any }, release: boolean): boolean
	local lost = false
	local ok = update(userId, function(old)
		lost = false
		if type(old) == "table" then
			local lock = (old :: { [string]: any }).Lock
			if type(lock) == "table" and lock.Id ~= serverId then
				lost = true -- un autre serveur a repris la session
				return nil
			end
		end
		local record = table.clone(data)
		if not release then
			record.Lock = { Id = serverId, Time = os.time() }
		end
		return record
	end)
	return ok and not lost
end

return Persistence
