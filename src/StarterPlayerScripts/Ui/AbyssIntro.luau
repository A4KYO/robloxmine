--!strict
-- Entrée du boss : court plan qui le cadre en entier, puis la caméra revient au joueur, tournée
-- vers lui. Un clic ou un déplacement l'interrompt. Rien n'est envoyé au serveur.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Motion = require(script.Parent.Motion)

local AbyssIntro = {}

-- Le serveur n'autorise aucune attaque pendant 2 s après l'arrivée (Floors, graceUntil) :
-- on rend la main bien avant.
local DURATION = 1.4
local FILL = 0.55 -- part de la hauteur d'écran occupée par le boss

local MOVES: { [Enum.KeyCode]: boolean } = {}
for _, key in { "W", "A", "S", "D", "Z", "Q", "Up", "Down", "Left", "Right", "Space", "LeftShift" } do
	MOVES[(Enum.KeyCode :: any)[key]] = true
end

export type AbyssIntro = { play: (runId: string) -> (), stop: () -> () }

local function find(runId: string): Instance?
	local root = ReplicatedStorage:FindFirstChild("AbyssMonsters")
	local folder = root and root:FindFirstChild(runId)
	if folder then
		for _, config in folder:GetChildren() do
			if config:GetAttribute("Kind") == "roi" and typeof(config:GetAttribute("Pos")) == "Vector3" then
				return config
			end
		end
	end
	return nil
end

local function interrupts(input: InputObject): boolean
	local kind = input.UserInputType
	if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2 or kind == Enum.UserInputType.Touch then
		return true
	elseif kind == Enum.UserInputType.Keyboard then
		return MOVES[input.KeyCode] == true
	elseif string.find(kind.Name, "Gamepad") then
		-- Les sticks au repos envoient de petites valeurs.
		return input.KeyCode ~= Enum.KeyCode.Thumbstick1 and input.KeyCode ~= Enum.KeyCode.Thumbstick2 or input.Position.Magnitude > 0.25
	end
	return false
end

-- `toggle(true)` masque les encarts pendant le plan.
function AbyssIntro.new(toggle: (on: boolean) -> ()): AbyssIntro
	local player = Players.LocalPlayer
	local links: { RBXScriptConnection } = {}
	local restore: (() -> ())? = nil

	local function stop()
		for _, link in links do
			link:Disconnect()
		end
		table.clear(links)
		local back = restore
		restore = nil
		if back then
			back()
		end
	end

	local function play(runId: string)
		stop()
		local camera = Workspace.CurrentCamera
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if Motion.reduced() or not camera or not character or not humanoid or humanoid.Health <= 0 then
			return
		end

		local elapsed = 0
		local boss: Instance? = nil
		local hidden: { BasePart } = {}
		local focus = Vector3.zero -- position lissée du boss
		local away = Vector3.zAxis -- les joueurs arrivent toujours de ce côté

		local function begin(config: Instance)
			boss = config
			focus = config:GetAttribute("Pos") :: Vector3
			local kind, subject = camera.CameraType, camera.CameraSubject
			restore = function()
				local current = player.Character
				local living = current and current:FindFirstChildOfClass("Humanoid")
				local root = current and current:FindFirstChild("HumanoidRootPart")
				camera.CameraSubject = if subject and subject.Parent then subject else living
				if root and root:IsA("BasePart") then
					local forward = (focus - root.Position) * Vector3.new(1, 0, 1)
					if forward.Magnitude > 1 then
						local eye = root.Position - forward.Unit * 16 + Vector3.new(0, 8, 0)
						camera.CFrame = CFrame.lookAt(eye, root.Position + Vector3.new(0, 1.5, 0))
					end
				end
				camera.CameraType = kind
				for _, item in hidden do
					item.LocalTransparencyModifier = 0
				end
				table.clear(hidden)
				toggle(false)
			end
			camera.CameraType = Enum.CameraType.Scriptable
			-- Les piliers entre la caméra et le boss s'effacent le temps du plan.
			for _, item in CollectionService:GetTagged("GouffrePilier") do
				if not item:IsA("BasePart") then
					continue
				end
				local gap = item.Position - focus
				if gap.Z > -4 and gap.Z < 45 and math.abs(gap.X) < 17 then
					item.LocalTransparencyModifier = 1
					table.insert(hidden, item)
				end
			end
			toggle(true)
		end

		-- Le boss avance déjà : la caméra recule avec lui pour le garder entier.
		local function frame(dt: number)
			local config = boss :: Instance
			local position = config:GetAttribute("Pos")
			if typeof(position) == "Vector3" then
				focus = focus:Lerp(position, 1 - math.exp(-14 * dt))
			end
			local size = Abyss.Monsters.roi.size
			local height, width = size * 1.4, size * 1.55 -- gabarit réel, plus grand que la collision
			local tangent = math.tan(math.rad(camera.FieldOfView) / 2)
			local view = camera.ViewportSize
			local aspect = view.X / math.max(1, view.Y)
			local distance = math.max(height, width / aspect) / (2 * tangent * FILL) + size * 0.4
			local center = focus + Vector3.new(0, height * 0.5, 0)
			local eye = center + away * distance + Vector3.new(0, 3, 0)
			-- Le regard vise un peu plus bas : le boss monte et dégage son nom.
			camera.CFrame = CFrame.lookAt(eye, center - Vector3.new(0, 1.5, 0))
		end

		local function step(dt: number)
			elapsed += dt
			if elapsed >= DURATION or humanoid.Health <= 0 or humanoid.MoveDirection.Magnitude > 0.1 then
				stop()
				return
			end
			if not boss then
				-- Ses données peuvent arriver juste après l'annonce.
				local found = find(runId)
				if not found then
					return
				end
				begin(found)
			end
			frame(dt)
		end

		table.insert(links, RunService.RenderStepped:Connect(function(dt: number)
			local ok, message = pcall(step, dt)
			if not ok then
				stop()
				warn(`[Gouffre] entrée du boss : {message}`)
			end
		end))
		table.insert(links, UserInputService.InputBegan:Connect(function(input)
			if interrupts(input) then
				stop()
			end
		end))
		table.insert(links, UserInputService.InputChanged:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.Thumbstick1 and input.Position.Magnitude > 0.25 then
				stop()
			end
		end))
		table.insert(links, humanoid.Died:Connect(stop))
		table.insert(links, player.CharacterRemoving:Connect(stop))
	end

	return { play = play, stop = stop }
end

return AbyssIntro
