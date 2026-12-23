--!strict
-- Cycle d'une série : possession, cœurs, cagnotte, échange, fin et retour à l'autel.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Bases = require(script.Parent.Bases)
local Bodies = require(script.Parent.Bodies)
local Economy = require(script.Parent.Economy)
local Herd = require(script.Parent.Herd)
local Chain = require(script.Parent.Logic.Chain)
local Gain = require(script.Parent.Logic.Gain)
local Sessions = require(script.Parent.Sessions)

local Runs = {}

export type Reason = "rate" | "temps" | "chute" | "sacre"

local FALL_Y = -30

local function publish(session: Sessions.Session)
	local player = session.player
	local run = session.run
	player:SetAttribute("Body", if run then run.species else "")
	player:SetAttribute("Variant", if run then run.variant else "normal")
	player:SetAttribute("Chain", if run then run.chain else 0)
	player:SetAttribute("BodyEndsAt", if run then run.endsAt else 0)
	player:SetAttribute("BodyTime", if run then run.bodyTime else 0)
	player:SetAttribute("Hearts", if run then run.hearts else session.profile.upgrades.coeur or 0)
	player:SetAttribute("Pot", if run then run.pot else 0)
	player:SetAttribute("InRun", run ~= nil)
end
Runs.publish = publish

local function inhabit(session: Sessions.Session, run: Sessions.Run, species: string, variant: Types.VariantId)
	run.species = species
	run.variant = variant
	local repeats = run.seen[species] or 0
	run.seen[species] = repeats + 1
	run.reign = species == "dragon"
	run.bodyTime = Balance.Formulas.bodyTime(species, run.chain, session.profile.upgrades.duree or 0, repeats, session.profile.crowns)
	run.endsAt = workspace:GetServerTimeNow() + run.bodyTime
end

local function newRun(session: Sessions.Session): Sessions.Run
	return {
		species = "",
		variant = "normal",
		chain = 0,
		endsAt = 0,
		bodyTime = 0,
		hearts = session.profile.upgrades.coeur or 0,
		pot = 0,
		list = {},
		seen = {},
		reign = false,
		swapped = {},
		newEntries = 0,
	}
end

-- Ajoute un animal à la cagnotte et à l'album. Renvoie le gain.
local function collect(session: Sessions.Session, run: Sessions.Run, animal: Herd.Animal, repeated: boolean): number
	local species, variant = animal.species, animal.state.variant
	local gain = Gain.possession({
		value = species.value,
		variant = variant,
		chain = run.chain,
		repeated = repeated,
		albumBonus = Gain.albumBonus(session.profile.album),
		crownBonus = Balance.Formulas.crownBonus(session.profile.crowns),
	})
	run.pot += gain
	local key = species.id .. ":" .. variant
	if not session.profile.album[key] then
		run.newEntries += 1
	end
	session.profile.album[key] = (session.profile.album[key] or 0) + 1
	return gain
end

-- Règne du dragon : dévore tous les animaux autour de l'impact, sans changer de corps.
function Runs.devour(session: Sessions.Session, target: Herd.Animal): (number, number)
	local run = session.run :: Sessions.Run
	local now = workspace:GetServerTimeNow()
	local center = Herd.position(target, now)
	local caught = { target }
	for _, animal in Herd.all() do
		if animal ~= target and (Herd.position(animal, now) - center).Magnitude <= Balance.Values.DEVOUR_RADIUS then
			table.insert(caught, animal)
		end
	end
	local gain = 0
	for _, animal in caught do
		gain += collect(session, run, animal, true)
		Herd.take(animal.state.id)
	end
	publish(session)
	Economy.push(session)
	return gain, #caught
end

-- Entre dans un animal sauvage. Renvoie le gain ajouté et le maillon.
function Runs.possess(session: Sessions.Session, animal: Herd.Animal, fromSpecies: string?): (number, number)
	local run = session.run or newRun(session)
	session.run = run
	local species, variant = animal.species, animal.state.variant
	local position = Herd.position(animal, workspace:GetServerTimeNow())
	Herd.take(animal.state.id)

	run.chain += 1
	local gain = collect(session, run, animal, run.seen[species.id] ~= nil)
	table.insert(run.list, { species = species.id, variant = variant })

	inhabit(session, run, species.id, variant)
	Bodies.apply(session.player, species.id)
	Bodies.teleport(session.player, position)
	publish(session)
	Economy.push(session)

	if fromSpecies == "elephant" or species.id == "elephant" then
		Herd.freeze(position, Balance.Values.STUN_RADIUS, Balance.Values.STUN_TIME)
	elseif run.chain >= Balance.Values.SCARE_FROM_CHAIN then
		Herd.scare(position)
	end
	if run.reign then
		Net.Notice:FireAllClients("rare", `{session.player.DisplayName} devient le DRAGON !`)
	end
	if variant ~= "normal" then
		local info = Balance.VariantById[variant]
		Net.Notice:FireAllClients("rare", `{session.player.DisplayName} possède un animal rare : {species.name} {info.name} !`)
	end
	return gain, run.chain
end

-- Échange de corps et de positions avec un autre joueur en série.
function Runs.swap(shooter: Sessions.Session, target: Sessions.Session): (number, number)
	local mine, theirs = shooter.run, target.run
	local myFeet, theirFeet = Bodies.feet(shooter.player), Bodies.feet(target.player)
	assert(mine and theirs and myFeet and theirFeet, "échange impossible")
	local mySpecies, myVariant = mine.species, mine.variant
	local theirSpecies, theirVariant = theirs.species, theirs.variant

	mine.swapped[target.player.UserId] = true
	mine.chain += 1
	local gain = Gain.swap(mine.chain)
	mine.pot += gain
	table.insert(mine.list, { species = theirSpecies, variant = theirVariant })
	inhabit(shooter, mine, theirSpecies, theirVariant)
	inhabit(target, theirs, mySpecies, myVariant)

	Bodies.apply(shooter.player, theirSpecies)
	Bodies.apply(target.player, mySpecies)
	Bodies.teleport(shooter.player, theirFeet)
	Bodies.teleport(target.player, myFeet)
	publish(shooter)
	publish(target)
	Net.Notice:FireClient(shooter.player, "bien", `Échange avec {target.player.DisplayName} ! Une seule fois par série.`)
	local animal = Animals.ById[mySpecies]
	Net.Notice:FireClient(target.player, "alerte", `{shooter.player.DisplayName} a échangé vos corps : te voilà {animal.name} !`)
	return gain, mine.chain
end

local function goHome(session: Sessions.Session)
	session.returning = false
	if session.player.Parent == nil or session.run then
		return
	end
	publish(session)
	Bodies.apply(session.player, nil)
	Bodies.toAltar(session.player)
end

-- Termine la série : la cagnotte est toujours versée en entier.
function Runs.finish(session: Sessions.Session, reason: Reason)
	local run = session.run
	if not run then
		return
	end
	session.run = nil
	session.returning = true
	local profile = session.profile
	if reason == "sacre" then
		run.pot = math.floor(run.pot * Balance.Values.CROWN_POT)
		profile.crowns += 1
		for _, other in Players:GetPlayers() do
			if other ~= session.player then -- lui le voit sur sa carte de fin
				Net.Notice:FireClient(other, "rare", `{session.player.DisplayName} gagne une couronne !`)
			end
		end
	end
	local record = run.chain > profile.bestChain
	profile.souls += run.pot
	profile.bestChain = math.max(profile.bestChain, run.chain)
	profile.runs += 1
	Bases.refresh(session) -- les nouveaux animaux s'installent

	local player = session.player
	player:SetAttribute("InRun", false)
	player:SetAttribute("BodyEndsAt", 0)
	if player.Parent ~= nil then
		local summary: Types.RunSummary = {
			chain = run.chain,
			record = record,
			souls = run.pot,
			species = run.list,
			newEntries = run.newEntries,
			reason = reason,
		}
		Net.RunEnd:FireClient(player, summary)
		Economy.push(session)
		task.delay(Balance.Values.RESTART_DELAY, goHome, session)
	end
end

-- Un tir n'a rien possédé.
function Runs.miss(session: Sessions.Session)
	local run = session.run
	if not run or run.reign then
		return -- le dragon peut rater
	end
	local outcome = Chain.onMiss(run.hearts, workspace:GetServerTimeNow() >= run.endsAt)
	if outcome == "coeur" then
		run.hearts -= 1
		publish(session)
		Net.Notice:FireClient(session.player, "alerte", "Raté ! Seconde chance utilisée.")
	else
		Runs.finish(session, outcome)
	end
end

-- Minuteur des corps et chutes. Un tir en vol est résolu avant l'expiration.
function Runs.step()
	local now = workspace:GetServerTimeNow()
	for player, session in Sessions.all() do
		local _, _, root = Bodies.parts(player)
		if root and root.Position.Y < FALL_Y then
			if session.run then
				Runs.finish(session, "chute")
			end
			Bodies.toAltar(player)
		elseif session.run and not session.flying and now >= session.run.endsAt then
			Runs.finish(session, if session.run.reign then "sacre" else "temps")
		end
	end
end

return Runs
