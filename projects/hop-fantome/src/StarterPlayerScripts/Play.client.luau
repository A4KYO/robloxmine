--!strict
-- Point d'entrée du jeu côté client. Le dossier s'appelle aussi « Play » : on le cherche par classe.

local parent = script.Parent :: Instance

local function findFolder(): Instance
	while true do
		for _, child in parent:GetChildren() do
			if child.Name == "Play" and child:IsA("Folder") then
				return child
			end
		end
		parent.ChildAdded:Wait()
	end
end

local main = findFolder():WaitForChild("Main") :: ModuleScript
local start = (require :: any)(main) :: () -> ()
start()
