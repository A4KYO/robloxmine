--!strict
-- Interface hors série : tuiles Améliorer, Album et Ma base à gauche, chiffres en bas à gauche.

local TweenService = game:GetService("TweenService")

local Format = require(script.Parent.Format)
local Icon3D = require(script.Parent.Icon3D)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local MenuHud = {}

local TILE = 64
local LINE = 24
local GAP = 10

type Tile = { button: TextButton, label: TextLabel, icon: Icon3D.Icon }

local function tile(parent: Instance, text: string, top: Color3, bottom: Color3, y: number, model: string, emoji: string, action: () -> ()): Tile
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
	return { button = button, label = label, icon = icon }
end

function MenuHud.new(root: Frame, touch: boolean, onUpgrades: () -> (), onAlbum: () -> (), onBase: () -> ())
	-- Sous les boutons de Roblox (en haut à gauche).
	local buttons = Widgets.frame(root, UDim2.fromOffset(TILE, TILE * 3 + GAP * 2), UDim2.fromOffset(8, 62))
	tile(buttons, "Améliorer", Color3.fromRGB(255, 205, 55), Color3.fromRGB(255, 110, 20), 0, "icone_fleche", "⬆", onUpgrades)
	tile(buttons, "Album", Color3.fromRGB(95, 205, 255), Color3.fromRGB(30, 95, 235), TILE + GAP, "icone_album", "📖", onAlbum)
	local base = tile(buttons, "Ma base", Color3.fromRGB(150, 240, 110), Color3.fromRGB(30, 160, 80), (TILE + GAP) * 2, "manoir", "🏠", onBase)
	base.button.Visible = false
	-- Pastille : âmes à collecter.
	local badge = Widgets.frame(base.button, UDim2.fromOffset(52, 20), UDim2.fromOffset(TILE - 32, -9), Theme.red)
	Widgets.corner(badge, 10)
	Widgets.stroke(badge, Theme.stroke, 2.5)
	badge.ZIndex = 4
	badge.Visible = false
	local badgeText = Widgets.label(badge, { size = UDim2.new(1, -6, 1, -2), position = UDim2.fromOffset(3, 1), maxSize = 14, body = true })
	local badgeScale = Widgets.scale(badge)
	local wasInside = false

	-- Chiffres sans panneau ; sur tactile, au-dessus du joystick et à droite des tuiles.
	local stats = Widgets.frame(root, UDim2.fromOffset(if touch then 102 else 180, LINE * 3)) -- tactile : ne touche pas la cible au centre
	stats.AnchorPoint = Vector2.new(0, 1)
	local function place()
		local gui = root:FindFirstAncestorOfClass("ScreenGui")
		-- Hauteur dans le repère de la racine (voir Screen).
		local height = if gui then gui.AbsoluteSize.Y * root.Size.Y.Scale else 0
		local small = height <= 500
		stats.Position = UDim2.new(0, if touch then 94 else 8, 1, if not touch then -8 elseif small then -114 else -200)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	root:GetPropertyChangedSignal("Size"):Connect(place)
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
		-- `text` vide : pas de pastille.
		setBase = function(owned: boolean, inside: boolean, text: string)
			base.button.Visible = owned
			if inside ~= wasInside then
				wasInside = inside
				base.label.Text = if inside then "Autel" else "Ma base"
				base.icon.set(if inside then "fantome" else "manoir", if inside then "👻" else "🏠")
			end
			local shown = text ~= ""
			if shown and not badge.Visible then
				Widgets.pop(badgeScale, 1.6)
			end
			badge.Visible = shown
			badgeText.Text = text
		end,
		setVisible = function(visible: boolean)
			stats.Visible = visible
			buttons.Visible = visible
		end,
	}
end

return MenuHud
