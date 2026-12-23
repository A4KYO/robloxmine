--!strict
-- Liens entre le jeu et l'interface, côté client.

local function signal(name: string): BindableEvent
	local event = Instance.new("BindableEvent")
	event.Name = name
	return event
end

return {
	-- (species: string?, possessable: boolean) animal visé, nil si aucun
	AimTarget = signal("AimTarget"),
	-- (cooldown: number) un tir vient de partir
	Fired = signal("Fired"),
	-- (down: boolean) bouton de tir tactile
	FireButton = signal("FireButton"),
}
