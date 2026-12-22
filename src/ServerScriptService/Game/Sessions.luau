--!strict
-- Registre des joueurs prêts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Islands = require(script.Parent.Islands)
local SaveData = require(script.Parent.Logic.SaveData)

export type Session = {
	player: Player,
	profile: SaveData.Profile,
	island: Islands.Island,
	friends: number,
	saveEnabled: boolean,
	saving: boolean,
	nextHit: number,
	nextAction: number,
	nextWarning: number,
	lastState: string,
}

local Sessions = {}

Sessions.all = {} :: { [Player]: Session }

function Sessions.get(player: Player): Session?
	return Sessions.all[player]
end

function Sessions.notice(session: Session, kind: Types.NoticeKind, text: string)
	Net.Notice:FireClient(session.player, kind, text)
end

-- Avertissement répétable (sac plein, mauvaise pioche) limité à un toutes les 3 s.
function Sessions.warn(session: Session, text: string)
	local now = os.clock()
	if now >= session.nextWarning then
		session.nextWarning = now + 3
		Sessions.notice(session, "error", text)
	end
end

return Sessions
