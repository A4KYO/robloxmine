--!strict
-- Interface hors série : tuiles Améliorer et Album à gauche, chiffres en bas à gauche.

local TweenService = game:GetService("TweenService")

local Format = require(script.Parent.Format)
local Icon3D = require(script.Parent.Icon3D)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local MenuHud = {}

local TILE = 64
local LINE = 24

local function tile(parent: Instance, text: string, top: Color3, bottom: Color3, y: number, model: string, emoji: string, action: () -> ())
	local button = Instance.new("TextButton")
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundColor3 = bottom:Lerp(Color3.new(0, 0, 0), 0.4)
	button.Position = UDim2.fromOffset(0, y)
	button.Size = UDim2.fromOffset(TILE, TILE)
	button.Parent = parent
	Widgets.corner(button, 14)
	Widgets.stroke(button, Theme.stroke, 4)
	local face = Widgets.frame(button, UDim2.new(1, 0, 1, -6), nil, top)
	Widgets.gradient(face, top, bottom)
	Widgets.studs(face, 3, 3)
	-- L'icône déborde de la tuile.
	local icon = Icon3D.new(button, model, { size = UDim2.fromOffset(TILE + 6, TILE + 2), position = UDim2.fromOffset(-3, -10), emoji = emoji })
	icon.instance.ZIndex = 2
	local label = Widgets.label(button, { text = text, size = UDim2.new(1, 14, 0, 20), position = UDim2.new(0, -7, 1, -15), maxSize = 15 })
	label.TextWrapped = false
	label.ZIndex = 3
	local scale = Widgets.scale(button)
	local function grow(value: number)
		TweenService:Create(scale, TweenInfo.new(0.1), { Scale = value }):Play()
	end
	button.MouseEnter:Connect(function()
		grow(1.07)
	end)
	button.MouseLeave:Connect(function()
		grow(1)
	end)
	button.Activated:Connect(function()
		Widgets.pop(scale, 0.88)
		action()
	end)
end

function MenuHud.new(root: Frame, touch: boolean, onUpgrades: () -> (), onAlbum: () -> ())
	-- Sous les boutons de Roblox (en haut à gauche).
	local buttons = Widgets.frame(root, UDim2.fromOffset(TILE, TILE * 2 + 10), UDim2.fromOffset(8, 62))
	tile(buttons, "Améliorer", Color3.fromRGB(255, 205, 55), Color3.fromRGB(255, 110, 20), 0, "icone_fleche", "⬆", onUpgrades)
	tile(buttons, "Album", Color3.fromRGB(95, 205, 255), Color3.fromRGB(30, 95, 235), TILE + 10, "icone_album", "📖", onAlbum)

	-- Chiffres sans panneau ; sur tactile, au-dessus du joystick.
	local stats = Widgets.frame(root, UDim2.fromOffset(180, LINE * 3))
	stats.AnchorPoint = Vector2.new(0, 1)
	local function place()
		local gui = root:FindFirstAncestorOfClass("ScreenGui")
		local small = gui ~= nil and math.min(gui.AbsoluteSize.X, gui.AbsoluteSize.Y) <= 500
		stats.Position = UDim2.new(0, 8, 1, if not touch then -8 elseif small then -114 else -200)
	end
	local gui = root:FindFirstAncestorOfClass("ScreenGui")
	if gui then
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	end
	place()

	local function line(index: number, model: string, emoji: string, color: Color3): (Frame, TextLabel, UIScale)
		local row = Widgets.frame(stats, UDim2.new(1, 0, 0, LINE), UDim2.fromOffset(0, (index - 1) * LINE))
		Icon3D.new(row, model, { size = UDim2.fromOffset(28, 28), position = UDim2.fromOffset(0, -2), emoji = emoji })
		local label = Widgets.label(row, { size = UDim2.new(1, -32, 1, 0), position = UDim2.fromOffset(32, 0), maxSize = 22, alignX = Enum.TextXAlignment.Left })
		Widgets.tint(label, color)
		return row, label, Widgets.scale(label)
	end
	local crownRow, crownLabel = line(1, "icone_couronne", "👑", Theme.gold)
	local _, record = line(2, "icone_trophee", "🏆", Theme.orange)
	local _, souls, soulsScale = line(3, "fantome", "👻", Theme.cyan)
	souls.Text = "…"
	crownRow.Visible = false
	local lastTotal: number? = nil

	return {
		setStats = function(total: number, best: number, crowns: number)
			souls.Text = `{Format.number(total)} âmes`
			record.Text = `Record : {best}`
			crownRow.Visible = crowns > 0
			crownLabel.Text = tostring(crowns)
			if lastTotal and total > lastTotal then
				Widgets.pop(soulsScale, 1.25)
			end
			lastTotal = total
		end,
		setVisible = function(visible: boolean)
			stats.Visible = visible
			buttons.Visible = visible
		end,
	}
end

return MenuHud
