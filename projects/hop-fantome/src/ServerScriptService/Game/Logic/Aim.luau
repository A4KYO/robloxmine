--!strict
-- Validation pure d'une demande de tir venue du client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Balance = require(ReplicatedStorage.Config.Balance)

local Aim = {}

local COOLDOWN_SLACK = 0.1

export type Request = { origin: Vector3, direction: Vector3, firedAt: number }
export type Context = { now: number, rootPosition: Vector3, lastFiredAt: number, cooldown: number }

local function finite(n: number): boolean
	return n == n and math.abs(n) < 1e7
end

local function finiteVector(v: Vector3): boolean
	return finite(v.X) and finite(v.Y) and finite(v.Z)
end

function Aim.check(origin: unknown, direction: unknown, firedAt: unknown, context: Context): Request?
	if typeof(origin) ~= "Vector3" or typeof(direction) ~= "Vector3" or type(firedAt) ~= "number" then
		return nil
	end
	local from, aim, at = origin :: Vector3, direction :: Vector3, firedAt :: number
	if not finiteVector(from) or not finiteVector(aim) or at ~= at or math.abs(at) == math.huge then
		return nil
	end
	if math.abs(aim.Magnitude - 1) > 0.05 then
		return nil
	end
	if (from - context.rootPosition).Magnitude > Balance.Values.MAX_ORIGIN_DRIFT then
		return nil
	end
	at = math.clamp(at, context.now - Balance.Values.MAX_REWIND, context.now)
	if at - context.lastFiredAt < context.cooldown - COOLDOWN_SLACK then
		return nil
	end
	return { origin = from, direction = aim.Unit, firedAt = at }
end

return Aim
