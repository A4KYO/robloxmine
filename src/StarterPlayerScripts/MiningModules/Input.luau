--!strict
-- Intention de miner : souris (maintenir), tactile (toucher ou maintenir sans glisser), manette (R2).

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local HOLD_DELAY = 0.18
local DRAG_LIMIT = 14 -- au-delà, avant validation : c'est la caméra
local HOLD_DRIFT = 45

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui

export type Intent = { mode: "mouse" | "touch" | "gamepad", x: number, y: number }

local Input = {}

local mouseHeld = false
local gamepadHeld = false
local touch: InputObject? = nil
local touchStart = Vector2.zero
local touchTime = 0
local tapQueued: Vector2? = nil

local function position(input: InputObject): Vector2
	return Vector2.new(input.Position.X, input.Position.Y)
end

-- Vrai si le point est sur un élément d'interface visible ou sur le joystick tactile.
local function overUi(x: number, y: number): boolean
	for _, object in playerGui:GetGuiObjectsAtPosition(x, y) do
		if object.Name == "DynamicThumbstickFrame" or object.Name == "ThumbstickFrame" then
			return true
		end
		-- Annonces et flashs : visibles mais on frappe à travers.
		if object:GetAttribute("Traversant") or object:FindFirstAncestorOfClass("BillboardGui") then
			continue
		end
		if object:FindFirstAncestor("TouchGui") then
			if object:IsA("GuiButton") then
				return true
			end
		elseif object:IsA("GuiButton") or object.BackgroundTransparency < 0.95 then
			return true
		end
	end
	return false
end

UserInputService.InputBegan:Connect(function(input, processed)
	if input.KeyCode == Enum.KeyCode.ButtonR2 then
		gamepadHeld = true
		return
	end
	if processed or overUi(input.Position.X, input.Position.Y) then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		mouseHeld = true
	elseif input.UserInputType == Enum.UserInputType.Touch and not touch then
		touch = input
		touchStart = position(input)
		touchTime = os.clock()
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == touch then
		local limit = if os.clock() - touchTime < HOLD_DELAY then DRAG_LIMIT else HOLD_DRIFT
		if (position(input) - touchStart).Magnitude > limit then
			touch = nil
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.ButtonR2 then
		gamepadHeld = false
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
		mouseHeld = false
	elseif input == touch then
		if os.clock() - touchTime < HOLD_DELAY and (position(input) - touchStart).Magnitude <= DRAG_LIMIT then
			tapQueued = touchStart
		end
		touch = nil
	end
end)

UserInputService.WindowFocusReleased:Connect(function()
	mouseHeld, gamepadHeld, touch = false, false, nil
end)

-- Intention de coup pour cette image, ou nil.
function Input.intent(): Intent?
	if gamepadHeld then
		return { mode = "gamepad", x = 0, y = 0 }
	end
	if mouseHeld then
		local mouse = UserInputService:GetMouseLocation()
		local inset = game:GetService("GuiService"):GetGuiInset()
		return { mode = "mouse", x = mouse.X - inset.X, y = mouse.Y - inset.Y }
	end
	if touch and os.clock() - touchTime >= HOLD_DELAY then
		return { mode = "touch", x = touchStart.X, y = touchStart.Y }
	end
	if tapQueued then
		return { mode = "touch", x = tapQueued.X, y = tapQueued.Y }
	end
	return nil
end

function Input.consumeTap()
	tapQueued = nil
end

-- Position du curseur pour la surbrillance au survol (PC), sinon nil.
function Input.hover(): Vector2?
	if not UserInputService.MouseEnabled or UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 then
		return nil
	end
	local mouse = UserInputService:GetMouseLocation()
	local inset = game:GetService("GuiService"):GetGuiInset()
	return Vector2.new(mouse.X - inset.X, mouse.Y - inset.Y)
end

return Input
