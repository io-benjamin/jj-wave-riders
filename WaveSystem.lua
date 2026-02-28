-- WaveSystem.lua
-- Generates waves that move toward players
-- Put this in ServerScriptService

local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local WaveSystem = {}

-- Settings (adjust these!)
local WAVE_SPEED = 50  -- How fast waves move
local WAVE_SPAWN_RATE = 2  -- Seconds between waves
local WAVE_WIDTH = 500  -- How wide waves are
local WAVE_HEIGHT = 30  -- How tall waves are
local WAVE_START_Z = 1000  -- Where waves spawn (far away)
local WAVE_END_Z = -100  -- Where waves despawn (behind start)
local SAFE_ZONE_CHANCE = 0.3  -- 30% chance for safe zone gap

-- Create a wave part
function WaveSystem.CreateWave()
	local wave = Instance.new("Part")
	wave.Name = "Wave"
	wave.Size = Vector3.new(WAVE_WIDTH, WAVE_HEIGHT, 10)
	wave.Position = Vector3.new(0, WAVE_HEIGHT/2, WAVE_START_Z)
	wave.Anchored = true
	wave.CanCollide = false  -- We'll use Touched event instead
	wave.Transparency = 0.3
	wave.Color = Color3.fromRGB(0, 100, 200)  -- Blue wave
	wave.Material = Enum.Material.Glass
	wave.Parent = workspace.Waves  -- Make sure you have a "Waves" folder in workspace!
	
	-- Add deadly tag
	wave:SetAttribute("Deadly", true)
	
	-- Create safe zone gaps randomly
	local safeZones = {}
	local numSafeZones = math.random(1, 3)  -- 1-3 safe zones per wave
	
	for i = 1, numSafeZones do
		if math.random() < SAFE_ZONE_CHANCE then
			local gapSize = math.random(30, 60)  -- Size of safe zone
			local gapPosition = math.random(-WAVE_WIDTH/2 + gapSize, WAVE_WIDTH/2 - gapSize)
			
			local safeZone = Instance.new("Part")
			safeZone.Name = "SafeZone"
			safeZone.Size = Vector3.new(gapSize, WAVE_HEIGHT + 10, 15)
			safeZone.Position = Vector3.new(gapPosition, WAVE_HEIGHT/2, WAVE_START_Z)
			safeZone.Anchored = true
			safeZone.CanCollide = false
			safeZone.Transparency = 0.8
			safeZone.Color = Color3.fromRGB(0, 255, 100)  -- Green = safe!
			safeZone.Material = Enum.Material.Neon
			safeZone.Parent = wave
			
			table.insert(safeZones, safeZone)
		end
	end
	
	-- Handle touching the wave (death!)
	wave.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid = character:FindFirstChild("Humanoid")
		
		if humanoid then
			-- Check if player is in a safe zone
			local playerPos = character:GetPrimaryPartCFrame().Position
			local inSafeZone = false
			
			for _, zone in pairs(safeZones) do
				local zonePos = zone.Position
				local zoneSize = zone.Size
				
				-- Simple box check
				if math.abs(playerPos.X - zonePos.X) < zoneSize.X/2 and
				   math.abs(playerPos.Z - zonePos.Z) < zoneSize.Z/2 then
					inSafeZone = true
					break
				end
			end
			
			if not inSafeZone then
				-- WIPEOUT! 🌊
				humanoid.Health = 0
			end
		end
	end)
	
	return wave
end

-- Move all waves
function WaveSystem.UpdateWaves(deltaTime)
	local wavesFolder = workspace:FindFirstChild("Waves")
	if not wavesFolder then return end
	
	for _, wave in pairs(wavesFolder:GetChildren()) do
		if wave:IsA("Part") then
			-- Move wave toward players (negative Z direction)
			local newPos = wave.Position - Vector3.new(0, 0, WAVE_SPEED * deltaTime)
			wave.Position = newPos
			
			-- Move safe zones too
			for _, child in pairs(wave:GetChildren()) do
				if child:IsA("Part") then
					child.Position = child.Position - Vector3.new(0, 0, WAVE_SPEED * deltaTime)
				end
			end
			
			-- Destroy wave if past end point
			if wave.Position.Z < WAVE_END_Z then
				wave:Destroy()
			end
		end
	end
end

-- Start the wave spawner
function WaveSystem.StartSpawning()
	-- Create waves folder if doesn't exist
	if not workspace:FindFirstChild("Waves") then
		local folder = Instance.new("Folder")
		folder.Name = "Waves"
		folder.Parent = workspace
	end
	
	-- Spawn waves periodically
	spawn(function()
		while true do
			WaveSystem.CreateWave()
			wait(WAVE_SPAWN_RATE)
		end
	end)
	
	-- Update wave positions every frame
	RunService.Heartbeat:Connect(function(deltaTime)
		WaveSystem.UpdateWaves(deltaTime)
	end)
end

return WaveSystem
