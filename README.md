# 🚤 JJ's Wave Riders - Roblox Game

A boat survival game where you dodge waves, collect items, and get better boats!

## 🎮 How to Set Up in Roblox Studio

### Step 1: Create the Folders
In your game, create these folders:
- `workspace/Waves` (folder for wave parts)
- `workspace/Items` (folder for collectibles)
- `ReplicatedStorage/Boats` (folder for boat models)

### Step 2: Add the Scripts
1. Open **ServerScriptService**
2. Create a new **ModuleScript** called `BoatSystem` - paste the BoatSystem.lua code
3. Create a new **ModuleScript** called `WaveSystem` - paste the WaveSystem.lua code
4. Create a new **Script** called `GameManager` - paste the GameManager.lua code

### Step 3: Create Boat Models
In `ReplicatedStorage/Boats`, create these models:
- `Raft` - Your starter boat
- `Speedboat` - Faster!
- `Yacht` - Even faster!
- `RocketBoat` - Super fast!
- `BrainrotCruiser` - THE FASTEST!

Each boat needs:
- A **PrimaryPart** (the main part)
- A **VehicleSeat** (where player sits)
- Make the whole thing a **Model**

### Step 4: Build Your World
- Create a water terrain or big blue part for the ocean
- Set up a spawn area at position (0, 5, 0)
- The game spawns items from Z=100 to Z=2000

## 🌊 How Waves Work
- Waves spawn far away (Z=1000) and move toward spawn (Z=0)
- They have **green safe zones** - gaps where you won't die
- Touch a blue wave = DEATH! Back to start!
- Waves spawn every 2 seconds (you can change this)

## 💰 Items & Progression

| Item | Color | Value | Spawns After |
|------|-------|-------|--------------|
| Coin | Gold | 1 | Start |
| Gem | Cyan | 10 | 300 studs |
| Diamond | Purple | 50 | 600 studs |
| Brainrot Crystal | Pink | 200 | 1000 studs |

## 🚤 Boats

| Boat | Speed | Price |
|------|-------|-------|
| Raft | 20 | Free |
| Speedboat | 40 | 100 |
| Yacht | 60 | 500 |
| Rocket Boat | 100 | 2000 |
| Brainrot Cruiser | 150 | 10000 |

## 🔧 Things to Customize

In `WaveSystem.lua`:
```lua
local WAVE_SPEED = 50        -- Make waves faster/slower
local WAVE_SPAWN_RATE = 2    -- Seconds between waves
local SAFE_ZONE_CHANCE = 0.3 -- 30% chance for safe gaps
```

In `BoatSystem.lua`:
- Add more boats to the `BoatStats` table
- Change prices and speeds

## 🎯 Next Steps to Add

1. **Shop GUI** - UI to buy/equip boats
2. **Distance Counter** - Show how far player traveled
3. **Leaderboard** - Track highest distance
4. **Brainrot Enemies** - NPCs that chase you?
5. **Power-ups** - Shield, speed boost, etc.
6. **Boss Waves** - Extra big waves with tiny safe zones!

## 🐛 Troubleshooting

**Boat won't spawn?**
- Make sure boat models are in `ReplicatedStorage/Boats`
- Make sure they have a PrimaryPart set

**Waves not moving?**
- Check that `workspace/Waves` folder exists
- Make sure WaveSystem is being required in GameManager

**Items not spawning?**
- Check `workspace/Items` folder exists
- GameManager creates items on start

## Questions?
Ask JJ's AI assistant for help! 🤖

Good luck and have fun! 🌊🚤💨
