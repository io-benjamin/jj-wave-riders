-- GameManager.lua
-- Main game controller - ties everything together
-- Put this in ServerScriptService

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Import our systems
local BoatSystem = require(script.Parent.BoatSystem)
local WaveSystem = require(script.Parent.WaveSystem)

-- Game settings
local SPAWN_POSITION = CFrame.new(0, 5, 0)  -- Where players start
local ITEM_SPAWN_DISTANCE = 100  -- How far apart items spawn
local MAX_DISTANCE = 2000  -- How far the game world extends

-- Create RemoteEvents for client-server communication
local function SetupRemotes()
	local remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	remotes.Parent = ReplicatedStorage
	
	local buyBoat = Instance.new("RemoteEvent")
	buyBoat.Name = "BuyBoat"
	buyBoat.Parent = remotes
	
	local equipBoat = Instance.new("RemoteEvent")
	equipBoat.Name = "EquipBoat"
	equipBoat.Parent = remotes
	
	local getPlayerData = Instance.new("RemoteFunction")
	getPlayerData.Name = "GetPlayerData"
	getPlayerData.Parent = remotes
	
	local collectItem = Instance.new("RemoteEvent")
	collectItem.Name = "CollectItem"
	collectItem.Parent = remotes
	
	return remotes
end

-- Spawn collectible items in the world
local function SpawnItems()
	local itemsFolder = Instance.new("Folder")
	itemsFolder.Name = "Items"
	itemsFolder.Parent = workspace
	
	-- Spawn items at increasing distances (better items = further)
	local itemTypes = {
		{name = "Coin", color = Color3.fromRGB(255, 200, 0), value = 1, minDist = 0},
		{name = "Gem", color = Color3.fromRGB(0, 200, 255), value = 10, minDist = 300},
		{name = "Diamond", color = Color3.fromRGB(200, 0, 255), value = 50, minDist = 600},
		{name = "Brainrot Crystal", color = Color3.fromRGB(255, 0, 100), value = 200, minDist = 1000},
	}
	
	for z = 100, MAX_DISTANCE, ITEM_SPAWN_DISTANCE do
		-- Spawn multiple items at each distance
		for i = 1, math.random(3, 6) do
			local x = math.random(-200, 200)
			
			-- Pick item type based on distance
			local possibleItems = {}
			for _, itemType in pairs(itemTypes) do
				if z >= itemType.minDist then
					table.insert(possibleItems, itemType)
				end
			end
			
			local itemType = possibleItems[math.random(1, #possibleItems)]
			
			local item = Instance.new("Part")
			item.Name = itemType.name
			item.Size = Vector3.new(5, 5, 5)
			item.Shape = Enum.PartType.Ball
			item.Position = Vector3.new(x, 10, z)
			item.Anchored = true
			item.CanCollide = false
			item.Color = itemType.color
			item.Material = Enum.Material.Neon
			item.Parent = itemsFolder
			
			-- Store value
			item:SetAttribute("Value", itemType.value)
			
			-- Spin animation
			spawn(function()
				while item and item.Parent do
					item.CFrame = item.CFrame * CFrame.Angles(0, math.rad(2), 0)
					wait(0.03)
				end
			end)
			
			-- Collection on touch
			item.Touched:Connect(function(hit)
				local player = Players:GetPlayerFromCharacter(hit.Parent)
				if player then
					local value = item:GetAttribute("Value")
					BoatSystem.AddCoins(player, value)
					
					-- Visual feedback
					local clone = item:Clone()
					clone.Parent = workspace
					clone.Anchored = true
					
					spawn(function()
						for i = 1, 10 do
							clone.Position = clone.Position + Vector3.new(0, 2, 0)
							clone.Transparency = i / 10
							wait(0.05)
						end
						clone:Destroy()
					end)
					
					item:Destroy()
					
					-- Respawn item after delay
					wait(30)
					local newItem = item:Clone()
					newItem.Parent = itemsFolder
				end
			end)
		end
	end
end

-- Handle player joining
local function OnPlayerJoin(player)
	BoatSystem.InitPlayer(player)
	
	player.CharacterAdded:Connect(function(character)
		-- Wait for character to load
		wait(1)
		
		-- Spawn their boat
		BoatSystem.SpawnBoat(player, SPAWN_POSITION)
	end)
end

-- Handle player leaving
local function OnPlayerLeave(player)
	BoatSystem.CleanupPlayer(player)
end

-- Setup remote event handlers
local function SetupRemoteHandlers(remotes)
	remotes.BuyBoat.OnServerEvent:Connect(function(player, boatName)
		local success, message = BoatSystem.BuyBoat(player, boatName)
		-- You could fire back a response to show UI feedback
	end)
	
	remotes.EquipBoat.OnServerEvent:Connect(function(player, boatName)
		BoatSystem.EquipBoat(player, boatName)
		-- Respawn with new boat
		if player.Character then
			BoatSystem.SpawnBoat(player, player.Character:GetPrimaryPartCFrame())
		end
	end)
	
	remotes.GetPlayerData.OnServerInvoke = function(player)
		return BoatSystem.GetPlayerData(player)
	end
end

-- INITIALIZE GAME
local function Init()
	print("🚤 Wave Riders - Initializing...")
	
	-- Setup systems
	local remotes = SetupRemotes()
	SetupRemoteHandlers(remotes)
	SpawnItems()
	WaveSystem.StartSpawning()
	
	-- Connect player events
	Players.PlayerAdded:Connect(OnPlayerJoin)
	Players.PlayerRemoving:Connect(OnPlayerLeave)
	
	-- Handle players already in game (for studio testing)
	for _, player in pairs(Players:GetPlayers()) do
		OnPlayerJoin(player)
	end
	
	print("🌊 Wave Riders - Ready! Let's gooo!")
end

Init()
