--!strict
-- La fenêtre de chat, même transparente, avale les clics : on la replie, et on la coupe au Gouffre.

local StarterGui = game:GetService("StarterGui")

local ChatWindow = {}

-- L'icône de chat en haut de l'écran la rouvre.
function ChatWindow.fold()
	task.spawn(function()
		for _ = 1, 20 do
			if pcall(StarterGui.SetCore, StarterGui, "ChatActive", false) then
				return
			end
			task.wait(0.25) -- l'interface de Roblox n'est pas encore prête
		end
	end)
end

function ChatWindow.setEnabled(enabled: boolean)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, enabled)
	if enabled then
		ChatWindow.fold()
	end
end

return ChatWindow
