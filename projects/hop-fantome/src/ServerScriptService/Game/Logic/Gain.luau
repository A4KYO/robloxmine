--!strict
-- Calcul pur des âmes gagnées et du bonus d'album.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Balance = require(ReplicatedStorage.Config.Balance)

local Gain = {}

export type Input = {
	value: number,
	variant: string,
	chain: number, -- maillon obtenu par cette possession
	repeated: boolean, -- espèce déjà dans la série
	albumBonus: number,
	fromDragon: boolean,
}

local function whole(amount: number): number
	return math.max(1, math.floor(amount + 0.5))
end

function Gain.albumBonus(album: { [string]: number }): number
	local filled = 0
	for _ in album do
		filled += 1
	end
	return 1 + Balance.Values.ALBUM_BONUS * filled
end

function Gain.possession(input: Input): number
	local variant = Balance.VariantById[input.variant]
	local amount = input.value * (if variant then variant.multiplier else 1)
	amount *= Balance.Formulas.chainMultiplier(input.chain)
	if input.repeated then
		amount *= Balance.Values.REPEAT_FACTOR
	end
	amount *= input.albumBonus
	if input.fromDragon then
		amount *= 2
	end
	return whole(amount)
end

function Gain.swap(chain: number): number
	return whole(Balance.Values.SWAP_GAIN * chain)
end

return Gain
