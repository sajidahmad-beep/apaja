--[[
    Auto Fishing Bot for Roblox
    Execute with: loadstring(game:HttpGet("YOUR_RAW_URL"))()
    
    Features:
    - Auto Travel to target island
    - Auto Fishing with human-like delays
    - Discord Webhook notifications for rare fish
    - Anti-detection with random delays
]]

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

-- Configuration
local Config = {
    Travel = {
        TargetIsland = "Mythic Isle",
        AutoBoat = true,
        Speed = 100
    },
    Webhook = {
        URL = "https://discord.com/api/webhooks/1462498289919328429/h287uS9Bg5hBd3IP5uJNr2d4SKVeWGegQoueSZqTAPZXaQ0aQtnPUw59n9LHZ4d-cfwW",
        Enabled = true,
        Settings = {
            ["Mythic"] = true,
            ["Legendary"] = true,
            ["Secret"] = true,
            ["Rare"] = false,
            ["Common"] = false
        }
    }
}

-- Island coordinates (adjust based on game)
local islandCoordinates = {
    ["Mythic Isle"] = Vector3.new(1000, 0, 2000),
    ["Legendary Island"] = Vector3.new(-500, 0, 1500),
    ["Secret Cove"] = Vector3.new(0, 0, -1000)
}

-- Travel Module
local Travel = {}

function Travel.FindNearestBoat()
    local player = Players.LocalPlayer
    local character = player.Character
    if not character then return nil end
    
    local nearestBoat = nil
    local nearestDistance = math.huge
    
    -- Search for boats in workspace (adjust path based on game)
    for _, obj in pairs(workspace:GetChildren()) do
        if obj:FindFirstChild("VehicleSeat") or obj:FindFirstChild("DriveSeat") or obj.Name:lower():find("boat") then
            local primaryPart = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if primaryPart then
                local distance = (character.HumanoidRootPart.Position - primaryPart.Position).Magnitude
                if distance < nearestDistance then
                    nearestDistance = distance
                    nearestBoat = obj
                end
            end
        end
    end
    
    return nearestBoat
end

function Travel.GoToIsland(islandCoords)
    local player = Players.LocalPlayer
    local character = player.Character
    if not character then return false end
    
    -- Find nearest boat
    local boat = Travel.FindNearestBoat()
    if not boat then
        warn("No boat found nearby!")
        return false
    end
    
    print("Found boat: " .. boat.Name)
    
    -- Get on boat
    local seat = boat:FindFirstChild("VehicleSeat") or boat:FindFirstChild("DriveSeat")
    if seat then
        -- Random delay for human simulation
        task.wait(math.random(1, 3))
        character.HumanoidRootPart.CFrame = seat.CFrame
        task.wait(0.5)
        
        -- Tween to target coordinates
        local boatPrimary = boat.PrimaryPart or boat:FindFirstChildWhichIsA("BasePart")
        if boatPrimary then
            local tweenInfo = TweenInfo.new(
                Config.Travel.Speed / 100,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.InOut,
                0,
                false,
                0
            )
            
            local targetCFrame = CFrame.new(islandCoords)
            local tween = TweenService:Create(boatPrimary, tweenInfo, {CFrame = targetCFrame})
            
            print("Navigating to island at: " .. tostring(islandCoords))
            tween:Play()
            
            -- Wait for completion
            tween.Completed:Wait()
            print("Arrived at destination!")
            
            return true
        end
    end
    
    return false
end

-- Webhook Module
local Webhook = {}

function Webhook.Send(fishName, rarity)
    -- Check if webhook is enabled and rarity is allowed
    if not Config.Webhook.Enabled or not Config.Webhook.Settings[rarity] then 
        print("Webhook disabled or rarity not allowed: " .. rarity)
        return 
    end
    
    if Config.Webhook.URL == "YOUR_DISCORD_WEBHOOK_HERE" then
        warn("Webhook URL not configured!")
        return
    end
    
    -- Get current timestamp
    local timestamp = os.date("%Y-%m-%d %H:%M:%S")
    
    -- Set embed color based on rarity
    local colors = {
        ["Mythic"] = 16711680, -- Red
        ["Legendary"] = 2552150, -- Gold
        ["Secret"] = 7584784, -- Purple
        ["Rare"] = 255, -- Blue
        ["Common"] = 8421504 -- Gray
    }
    
    local data = {
        ["content"] = "",
        ["embeds"] = {{
            ["title"] = "🐟 New Fish Caught!",
            ["color"] = colors[rarity] or 8421504,
            ["description"] = "Successfully caught a rare fish!",
            ["fields"] = {
                {["name"] = "Fish Name", ["value"] = fishName, ["inline"] = true},
                {["name"] = "Rarity", ["value"] = rarity, ["inline"] = true},
                {["name"] = "Time", ["value"] = timestamp, ["inline"] = false}
            },
            ["footer"] = {
                ["text"] = "Auto Fishing Bot"
            }
        }}
    }
    
    -- Send webhook with error handling
    local success, response = pcall(function()
        return request({
            Url = Config.Webhook.URL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode(data)
        })
    end)
    
    if success then
        print("Webhook sent successfully for " .. fishName)
    else
        warn("Failed to send webhook: " .. tostring(response))
    end
end

-- Fishing System
local Fishing = {}

function Fishing.CastRod()
    -- Simulate casting fishing rod
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
    task.wait(0.1)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
    print("Casting fishing rod...")
end

function Fishing.WaitForFish()
    -- Wait for fish to bite (simulate with random delay)
    local waitTime = math.random(3, 10)
    task.wait(waitTime)
    
    -- Simulate fish detection (adjust based on game)
    local fishCaught = math.random() > 0.3 -- 70% chance
    
    if fishCaught then
        return Fishing.CatchFish()
    end
    
    return nil
end

function Fishing.CatchFish()
    -- Simulate catching fish
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
    task.wait(0.2)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
    
    -- Generate random fish
    local fishTypes = {
        {name = "Golden Fish", rarity = "Mythic"},
        {name = "Dragon Fish", rarity = "Legendary"},
        {name = "Shadow Fish", rarity = "Secret"},
        {name = "Blue Whale", rarity = "Rare"},
        {name = "Common Carp", rarity = "Common"}
    }
    
    local caughtFish = fishTypes[math.random(#fishTypes)]
    print("Caught: " .. caughtFish.name .. " (" .. caughtFish.rarity .. ")")
    
    -- Send webhook if rarity matches config
    Webhook.Send(caughtFish.name, caughtFish.rarity)
    
    return caughtFish
end

-- Main Fishing Loop
local function mainFishingLoop()
    while true do
        -- Random delay for human simulation
        task.wait(math.random(2, 5))
        
        -- Cast rod
        Fishing.CastRod()
        
        -- Wait for fish
        local fish = Fishing.WaitForFish()
        
        if fish then
            print("Great catch! " .. fish.name)
        else
            print("No fish bit this time...")
        end
        
        -- Rest period
        task.wait(math.random(1, 3))
    end
end

-- Initialize Script
local function initialize()
    print("🎣 Auto Fishing Bot Loaded!")
    print("📋 Configuration:")
    print("   - Target Island: " .. Config.Travel.TargetIsland)
    print("   - Auto Boat: " .. tostring(Config.Travel.AutoBoat))
    print("   - Webhook Enabled: " .. tostring(Config.Webhook.Enabled))
    
    -- Auto Travel to target island
    if Config.Travel.AutoBoat then
        local targetCoords = islandCoordinates[Config.Travel.TargetIsland]
        if targetCoords then
            Travel.GoToIsland(targetCoords)
        else
            warn("Target island not found: " .. Config.Travel.TargetIsland)
        end
    end
    
    -- Start fishing loop
    print("🚀 Starting auto-fishing...")
    spawn(mainFishingLoop)
end

-- Start the script
initialize()

-- Return functions for external access (optional)
return {
    Config = Config,
    Travel = Travel,
    Webhook = Webhook,
    Fishing = Fishing
}

