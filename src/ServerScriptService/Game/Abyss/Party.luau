--!strict
-- Un joueur en expédition : vie (tenue par le serveur), déplacements, entrée et sortie.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(script.Parent.Parent.Logic.AbyssRules)
local Core = require(script.Parent.Core)

local Party = {}

local tokens: { [Player]: number } = {} -- invalide les téléportations devenues périmées

function Party.teleport(player: Player, target: CFrame)
	local token = (tokens[player] or 0) + 1
	tokens[player] = token
	task.spawn(function()
		pcall(function()
			player:RequestStreamAroundAsync(target.Position)
		end)
		local character = player.Character
		if tokens[player] == token and player.Parent and character then
			character:PivotTo(target)
		end
	end)
end

function Party.forget(player: Player)
	tokens[player] = nil
end

local function humanoidOf(character: Model?): Humanoid?
	return character and character:FindFirstChildOfClass("Humanoid")
end

-- Vivant, avec le même personnage qu'à l'entrée.
function Party.alive(member: Core.Member): boolean
	local humanoid = humanoidOf(member.character)
	return member.player.Character == member.character and humanoid ~= nil and humanoid.Health > 0
end

function Party.maxHealth(member: Core.Member): number
	return Rules.maxHealth(member.perks, member.session.profile.relics)
end

-- Réécrit la vie à chaque fois : la régénération de Roblox n'a aucun effet au Gouffre.
function Party.apply(member: Core.Member)
	local humanoid = humanoidOf(member.character)
	if humanoid and humanoid.Health > 0 then
		humanoid.MaxHealth = Party.maxHealth(member)
		humanoid.Health = member.hp
		local vitesse = Rules.level(member.perks, "vitesse")
		humanoid.WalkSpeed = Rules.walkSpeed(member.session.profile.relics, vitesse)
	end
end

function Party.heal(member: Core.Member, amount: number)
	member.hp = math.min(Party.maxHealth(member), member.hp + amount)
	Party.apply(member)
end

-- Renvoie vrai si le joueur tombe. La mort réelle est faite par l'appelant.
function Party.hurt(run: Core.Run, member: Core.Member, amount: number): boolean
	local now = Core.now()
	if now < member.safeUntil then
		return false
	end
	member.safeUntil = now + Abyss.HurtPause
	local blocked = member.shield > 0
	if blocked then
		member.shield -= 1
		amount = 0
	end
	if amount >= member.hp then
		if member.phoenix or not Rules.has(member.session.profile.relics, "phenix") then
			return true
		end
		member.phoenix = true
		member.hp = math.floor(Party.maxHealth(member) / 2)
	else
		member.hp -= amount
	end
	Party.apply(member)
	Net.AbyssFx:FireClient(member.player, "Hurt", { amount = amount, blocked = blocked })
	return false
end

-- Remet le joueur dans son état normal. `target` : où le renvoyer.
function Party.release(member: Core.Member, target: CFrame?)
	local player = member.player
	player:SetAttribute("InAbyss", false)
	player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
	tokens[player] = (tokens[player] or 0) + 1
	local humanoid = humanoidOf(member.character)
	if humanoid and humanoid.Health > 0 and player.Character == member.character then
		humanoid.MaxHealth = 100
		humanoid.Health = 100
		humanoid.WalkSpeed = Rules.walkSpeed(member.session.profile.relics, 0)
		if target then
			Party.teleport(player, target)
		end
	end
end

return Party
