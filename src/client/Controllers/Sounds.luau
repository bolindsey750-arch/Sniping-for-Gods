--!nonstrict
local SoundService = game:GetService("SoundService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Cfg = require(Shared.Config.Sounds)
local State = require(script.Parent.State)
local Sounds = {}
local pools = {}
local group: SoundGroup

local function playOne(id, volume, pitch)
	local pool = pools[id]
	if not pool then
		pool = { i = 0 }
		for n = 1, 4 do
			local s = Instance.new("Sound")
			s.SoundId = id
			s.SoundGroup = group
			s.Parent = group
			pool[n] = s
		end
		pools[id] = pool
	end
	pool.i = pool.i % 4 + 1
	local s = pool[pool.i]
	s.Volume, s.PlaybackSpeed = volume, pitch
	s:Play()
end
function Sounds.play(name: string, pitch: number?, volume: number?)
	if State.data and not State.data.settings.sfx then return end
	local d = Cfg[name]
	if d then playOne(d[1], d[2] * (volume or 1), d[3] * (pitch or 1)) end
end
function Sounds.shot(sniper: string, volume: number?)
	if State.data and not State.data.settings.sfx then return end
	local d = Cfg.shots[sniper] or Cfg.shots.wooden
	local v = volume or 1
	local wobble = 0.96 + math.random() * 0.08
	playOne(d[1], d[2] * v, d[3] * wobble)
	if d[4] then playOne(d[4], d[5] * v, d[6] * wobble) end
end
Sounds.hasMusic = #Cfg.music > 0
function Sounds.start()
	group = Instance.new("SoundGroup")
	group.Name = "Effects"
	group.Parent = SoundService
	if not Sounds.hasMusic then return end
	local music = Instance.new("Sound")
	music.Name = "Music"
	music.Volume = 0.25
	music.Parent = SoundService
	local i = 0
	local function nextTrack()
		i = i % #Cfg.music + 1
		music.SoundId = Cfg.music[i]
		music:Play()
	end
	music.Ended:Connect(nextTrack)
	State.on("settings", function() music.Volume = if State.data.settings.music then 0.25 else 0 end)
	nextTrack()
end
return Sounds
