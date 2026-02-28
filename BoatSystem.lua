-- BoatSystem.lua
-- Handles boat spawning, stats, and upgrades
-- Put this in ServerScriptService

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Boat stats table (add more boats as you want!)
local BoatStats = {
	["Raft"] = {
		Speed = 20,
		Price = 0,  -- Starter boat, free
		Model = "Raft"  -- Name of model in ReplicatedStorage.Boats
	},
	["Speedboat"] = {
		Speed = 40,
		Price = 100,
		Model = "Speedboat"
	},
	["Yacht"] = {
		Speed = 60,
		Price = 500,
		Model = "Yacht"
	},
	["Rocket Boat"] = {
		Speed = 100,
		Price = 2000,
		Model = "RocketBoat"
	},
	["Brainrot Cruiser"] = {
		Speed = 150,
		Price = 10000,
		Model = "BrainrotCruiser"
	}
}

local BoatSystem = {}

-- Store player's current boat and owned boats
local PlayerData = {}

function BoatSystem.InitPlayer(player)
	PlayerData[player] = {
		CurrentBoat = "Raft",
		OwnedBoats = {"Raft"},
		Coins = 0
	}
end

function BoatSystem.SpawnBoat(player, spawnLocation)
	local data = PlayerData[player]
	if not data then return end
	
	-- Remove old boat if exists
	local oldBoat = workspace:FindFirstChild(player.Name .. "_Boat")
	if oldBoat then
		oldBoat:Destroy()
	end
	
	-- Get boat model
	local boatName = data.CurrentBoat
	local stats = BoatStats[boatName]
	local boatModel = ReplicatedStorage:WaitForChild("Boats"):FindFirstChild(stats.Model):Clone()
	
	-- Setup boat
	boatModel.Name = player.Name .. "_Boat"
	boatModel:SetPrimaryPartCFrame(spawnLocation)
	boatModel.Parent = workspace
	
	-- Store speed in boat for other scripts to read
	local speedValue = Instance.new("NumberValue")
	speedValue.Name = "Speed"
	speedValue.Value = stats.Speed
	speedValue.Parent = boatModel
	
	-- Make player sit in boat
	local seat = boatModel:FindFirstChild("VehicleSeat") or boatModel:FindFirstChildOfClass("VehicleSeat")
	if seat and player.Character then
		seat:Sit(player.Character:FindFirstChild("Humanoid"))
	end
	
	return boatModel
end

function BoatSystem.GetBoatSpeed(player)
	local data = PlayerData[player]
	if data then
		return BoatStats[data.CurrentBoat].Speed
	end
	return 20  -- Default speed
end

function BoatSystem.BuyBoat(player, boatName)
	local data = PlayerData[player]
	local stats = BoatStats[boatName]
	
	if not stats then
		return false, "Boat doesn't exist!"
	end
	
	-- Check if already owned
	if table.find(data.OwnedBoats, boatName) then
		return false, "You already own this boat!"
	end
	
	-- Check if enough coins
	if data.Coins < stats.Price then
		return false, "Not enough coins! Need " .. stats.Price
	end
	
	-- Buy it!
	data.Coins = data.Coins - stats.Price
	table.insert(data.OwnedBoats, boatName)
	
	return true, "Bought " .. boatName .. "!"
end

function BoatSystem.EquipBoat(player, boatName)
	local data = PlayerData[player]
	
	if table.find(data.OwnedBoats, boatName) then
		data.CurrentBoat = boatName
		return true
	end
	return false
end

function BoatSystem.AddCoins(player, amount)
	local data = PlayerData[player]
	if data then
		data.Coins = data.Coins + amount
	end
end

function BoatSystem.GetCoins(player)
	local data = PlayerData[player]
	return data and data.Coins or 0
end

function BoatSystem.GetPlayerData(player)
	return PlayerData[player]
end

-- Clean up when player leaves
function BoatSystem.CleanupPlayer(player)
	PlayerData[player] = nil
	local boat = workspace:FindFirstChild(player.Name .. "_Boat")
	if boat then boat:Destroy() end
end

return BoatSystem
