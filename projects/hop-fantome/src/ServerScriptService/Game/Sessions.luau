--!strict
-- Registre des joueurs présents : profil chargé et série en cours.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Types = require(ReplicatedStorage.Shared.Types)
local SaveData = require(script.Parent.SaveData)

local Sessions = {}

export type Run = {
	species: string,
	variant: Types.VariantId,
	chain: number,
	endsAt: number,
	bodyTime: number,
	hearts: number,
	pot: number,
	list: { { species: string, variant: Types.VariantId } },
	seen: { [string]: number }, -- possessions par espèce
	reign: boolean, -- règne du dragon en cours
	swapped: { [number]: boolean },
	newEntries: number,
}

export type Session = {
	player: Player,
	profile: SaveData.Profile,
	loaded: boolean,
	canSave: boolean, -- faux tant que le chargement n'a pas réussi
	saving: boolean,
	closing: boolean,
	run: Run?,
	returning: boolean, -- série finie, retour à l'autel en attente
	flying: boolean, -- un tir est en vol
	lastFiredAt: number,
	lastCooldown: number, -- recharge du corps qui a tiré en dernier
}

local sessions: { [Player]: Session } = {}

function Sessions.create(player: Player): Session
	local session: Session = {
		player = player,
		profile = SaveData.sanitize(nil),
		loaded = false,
		canSave = false,
		saving = false,
		closing = false,
		run = nil,
		returning = false,
		flying = false,
		lastFiredAt = 0,
		lastCooldown = 0,
	}
	sessions[player] = session
	return session
end

function Sessions.get(player: Player): Session?
	return sessions[player]
end

function Sessions.all(): { [Player]: Session }
	return sessions
end

function Sessions.remove(player: Player)
	sessions[player] = nil
end

return Sessions
