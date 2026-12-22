-- Poses des monstres : valeurs finies dans tous les états, et retour au repos.
do
	local KINDS = { "blob", "chauve", "mage", "golem", "roi", "coffre" }

	local function input(changes)
		local i = { time = 1.3, move = 0, stride = 0, turn = 0, windup = -1, strike = 9, hurt = 9, spawn = 9, death = -1, slam = true }
		for key, value in changes or {} do
			i[key] = value
		end
		return i
	end

	local function values(pose)
		local list = { pose.pivot, pose.squash, pose.grow, pose.fade }
		local names = {}
		for name in pose.bones do
			table.insert(names, name)
		end
		table.sort(names)
		local offsets = { pose.root }
		for _, name in names do
			table.insert(offsets, pose.bones[name])
		end
		for _, o in offsets do
			for _, key in { "x", "y", "z", "rx", "ry", "rz", "k", "h" } do
				table.insert(list, o[key])
			end
		end
		return list
	end

	local function finite(pose, label)
		for _, v in values(pose) do
			assert(v == v and math.abs(v) < 50, "valeur invalide : " .. label)
		end
		assert(pose.squash > 0 and pose.grow > 0 and pose.fade >= 0 and pose.fade <= 1, "échelle invalide : " .. label)
	end

	for _, kind in KINDS do
		local pose = Poses.new()
		local states = {
			attente = {},
			marche = { move = 1, stride = 2.2, turn = 1 },
			preparation = { windup = 0.9 },
			rugissement = { windup = 1, slam = false },
			coup = { strike = 0.05 },
			blessure = { hurt = 0.05 },
			apparition = { spawn = 0 },
		}
		for name, changes in states do
			for step = 0, 40 do
				changes.time = step * 0.173
				finite(Poses.compute(kind, input(changes), pose), kind .. " " .. name)
			end
		end
		for step = 0, 20 do
			local death = Poses.duration(kind) * step / 20
			finite(Poses.compute(kind, input({ death = death }), pose), kind .. " mort")
		end
		assert(pose.fade == 1, "le mort doit avoir disparu : " .. kind)
		-- Une fois les évènements passés, on retrouve exactement la pose d'attente.
		local rest = values(Poses.compute(kind, input(), Poses.new()))
		local after = values(Poses.compute(kind, input({ strike = 2, hurt = 1, spawn = 2 }), pose))
		for index, v in rest do
			assert(math.abs(v - after[index]) < 1e-9, "pas de retour au repos : " .. kind)
		end
		assert(pose.grow == 1 and pose.fade == 0 and math.abs(pose.squash - 1) < 0.1, "attente déformée : " .. kind)
	end
	print("poses ok")
end
