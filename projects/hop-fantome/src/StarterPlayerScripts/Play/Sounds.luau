--!strict
-- Sons livrés avec Roblox uniquement. Un son introuvable reste simplement muet.

local SoundService = game:GetService("SoundService")

type Spec = { file: string, volume: number, speed: number }

local SPECS: { [string]: Spec } = {
	tir = { file = "swoosh.wav", volume = 0.6, speed = 1.25 },
	touche = { file = "electronicpingshort.wav", volume = 0.6, speed = 1 },
	entree = { file = "snap.mp3", volume = 0.7, speed = 0.9 },
	rate = { file = "splat.wav", volume = 0.5, speed = 0.8 },
	tropfort = { file = "uuhhh.mp3", volume = 0.6, speed = 1.4 },
	echange = { file = "swoosh.wav", volume = 0.8, speed = 0.7 },
	aile = { file = "swoosh.wav", volume = 0.25, speed = 1.8 },
	boum = { file = "bass.wav", volume = 0.7, speed = 0.7 },
	rebond = { file = "button.wav", volume = 0.5, speed = 1.5 },
}

local cache: { [string]: Sound } = {}

local Sounds = {}

function Sounds.play(name: string, pitch: number?)
	local spec = SPECS[name]
	if not spec then
		return
	end
	local sound = cache[name]
	if not sound then
		sound = Instance.new("Sound")
		sound.Name = "Hop_" .. name
		sound.SoundId = "rbxasset://sounds/" .. spec.file
		sound.Volume = spec.volume
		sound.Parent = SoundService
		cache[name] = sound
	end
	sound.PlaybackSpeed = spec.speed * (pitch or 1) * (0.95 + math.random() * 0.1)
	pcall(function()
		sound.TimePosition = 0
		sound:Play()
	end)
end

return Sounds
