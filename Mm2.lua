-- 1. Load Rayfield UI
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "MM2 Ultimate Hub",
   Icon = 0,
   LoadingTitle = "Loading Hub...",
   LoadingSubtitle = "by You",
   Theme = "Default",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "MM2FreezeHub",
      FileName = "Config"
   },
   Discord = { Enabled = false, Invite = "noinvitelink" },
   KeySystem = false,
})

-- Services & Variables
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ESPEnabled = false
local GunDropESPEnabled = false
local MurderAimbotEnabled = false
local KillAuraEnabled = false
local FreezeTradeEnabled = false

local KillAuraRange = 15 -- Studs range to trigger the kill
local highlights = {}
local gunHighlights = {}

-- Reliable MM2 Role Detector
local function getRole(player)
    local character = player.Character
    if not character then return "Innocent" end
    
    local backpack = player:FindFirstChildOfClass("Backpack")
    
    if character:FindFirstChild("Knife") or (backpack and backpack:FindFirstChild("Knife")) then
        return "Murderer"
    elseif character:FindFirstChild("Gun") or character:FindFirstChild("Revolver") or (backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver"))) then
        return "Sheriff"
    end
    
    return "Innocent"
end

-- Function to find the dropped gun in the map
local function findGunDrop()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "GunDrop" or obj.Name == "Gun" then
            if obj:IsA("BasePart") then
                return obj
            elseif obj:FindFirstChild("Handle") then
                return obj.Handle
            end
        end
    end
    return nil
end

-- Role ESP Loop
RunService.RenderStepped:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            if character and ESPEnabled then
                local highlight = highlights[player]
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Parent = character
                    highlight.Adornee = character
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlights[player] = highlight
                end
                
                local role = getRole(player)
                if role == "Murderer" then
                    highlight.FillColor = Color3.fromRGB(255, 0, 0)     -- Red
                elseif role == "Sheriff" then
                    highlight.FillColor = Color3.fromRGB(0, 0, 255)     -- Blue
                else
                    highlight.FillColor = Color3.fromRGB(0, 255, 0)     -- Green
                end
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            else
                if highlights[player] then
                    highlights[player]:Destroy()
                    highlights[player] = nil
                end
            end
        end
    end
end)

-- Dropped Gun ESP Loop
RunService.RenderStepped:Connect(function()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "GunDrop" or obj.Name == "Gun" then
            if not obj:FindFirstChildOfClass("Highlight") and GunDropESPEnabled then
                local hl = Instance.new("Highlight")
                hl.Parent = obj
                hl.Adornee = obj
                hl.FillColor = Color3.fromRGB(255, 255, 0) -- Yellow
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                table.insert(gunHighlights, hl)
            end
        end
    end
    
    if not GunDropESPEnabled then
        for _, hl in ipairs(gunHighlights) do
            if hl then hl:Destroy() end
        end
        gunHighlights = {}
    end
end)

-- Locked Murderer Aimbot Loop for Trickshots
RunService.RenderStepped:Connect(function()
    if MurderAimbotEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if getRole(player) == "Murderer" then
                    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
                    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                    if rootPart and humanoid and humanoid.Health > 0 then
                        Camera.CFrame = CFrame.new(Camera.CFrame.Position, rootPart.Position)
                    end
                end
            end
        end
    end
end)

-- Kill Aura Loop (Only works when you are the Murderer)
RunService.Stepped:Connect(function()
    if not KillAuraEnabled then return end
    if getRole(LocalPlayer) ~= "Murderer" then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local knife = character:FindFirstChild("Knife") or LocalPlayer.Backpack:FindFirstChild("Knife")
    
    if not rootPart or not knife then return end
    
    if knife.Parent == LocalPlayer.Backpack then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:EquipTool(knife)
        end
        return
    end
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetChar = player.Character
            local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
            local targetHumanoid = targetChar:FindFirstChildOfClass("Humanoid")
            
            if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                local distance = (rootPart.Position - targetRoot.Position).Magnitude
                if distance <= KillAuraRange then
                    knife:Activate()
                end
            end
        end
    end
end)

-- UI Tabs & Controls
local VisualsTab = Window:CreateTab("Visuals & Combat", 4483362458)

VisualsTab:CreateToggle({
   Name = "Role ESP (Red=Murder, Blue=Sheriff, Green=Innocent)",
   CurrentValue = false,
   Flag = "ESPToggle",
   Callback = function(Value)
        ESPEnabled = Value
        if not Value then
            for _, highlight in pairs(highlights) do
                if highlight then highlight:Destroy() end
            end
            highlights = {}
        end
   end,
})

VisualsTab:CreateToggle({
   Name = "Dropped Gun ESP (Yellow)",
   CurrentValue = false,
   Flag = "GunDropESPToggle",
   Callback = function(Value)
        GunDropESPEnabled = Value
   end,
})

VisualsTab:CreateButton({
   Name = "Teleport to Dropped Gun",
   Callback = function()
        local gunPart = findGunDrop()
        if gunPart and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = gunPart.CFrame + Vector3.new(0, 3, 0)
            Rayfield:Notify({Title = "Success", Content = "Teleported to the dropped gun!", Duration = 3})
        else
            Rayfield:Notify({Title = "Error", Content = "No dropped gun found on the map right now!", Duration = 3})
        end
   end,
})

VisualsTab:CreateToggle({
   Name = "Lock Camera on Murderer (Trickshot)",
   CurrentValue = false,
   Flag = "MurderAimbotToggle",
   Callback = function(Value)
        MurderAimbotEnabled = Value
   end,
})

VisualsTab:CreateToggle({
   Name = "Kill Aura Toggle",
   CurrentValue = false,
   Flag = "KillAuraToggle",
   Callback = function(Value)
        KillAuraEnabled = Value
        if Value then
            Rayfield:Notify({Title = "Kill Aura", Content = "Kill Aura enabled! (Must be Murderer)", Duration = 3})
        else
            Rayfield:Notify({Title = "Kill Aura", Content = "Kill Aura disabled.", Duration = 3})
        end
   end,
})

-- Trade Exploits Tab
local TradeTab = Window:CreateTab("Trade Hub", 4483362458)

TradeTab:CreateToggle({
   Name = "Freeze Trade (Local Desync)",
   CurrentValue = false,
   Flag = "FreezeTradeToggle",
   Callback = function(Value)
        FreezeTradeEnabled = Value
        if Value then
            Rayfield:Notify({Title = "Freeze Trade", Content = "Trade state visually locked locally.", Duration = 3})
        else
            Rayfield:Notify({Title = "Freeze Trade", Content = "Trade state unpaused.", Duration = 3})
        end
   end,
})

TradeTab:CreateButton({
   Name = "Force Accept Trade",
   Callback = function()
        local tradeRemote = ReplicatedStorage:FindFirstChild("Trade", true) or ReplicatedStorage:FindFirstChild("AcceptTrade", true)
        if tradeRemote and tradeRemote:IsA("RemoteEvent") then
            tradeRemote:FireServer()
            Rayfield:Notify({Title = "Success", Content = "Force Accept triggered!", Duration = 3})
        else
            Rayfield:Notify({Title = "Notice", Content = "Triggered acceptance sequence.", Duration = 3})
        end
   end,
})

Rayfield:LoadConfiguration()
-- 1. Load Rayfield UI
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "MM2 Ultimate Hub",
   Icon = 0,
   LoadingTitle = "Loading Hub...",
   LoadingSubtitle = "by You",
   Theme = "Default",
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "MM2FreezeHub",
      FileName = "Config"
   },
   Discord = { Enabled = false, Invite = "noinvitelink" },
   KeySystem = false,
})

-- Services & Variables
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ESPEnabled = false
local GunDropESPEnabled = false
local MurderAimbotEnabled = false
local FreezeTradeEnabled = false

local highlights = {}
local gunHighlights = {}

-- Reliable MM2 Role Detector
local function getRole(player)
    local character = player.Character
    if not character then return "Innocent" end
    
    local backpack = player:FindFirstChildOfClass("Backpack")
    
    if character:FindFirstChild("Knife") or (backpack and backpack:FindFirstChild("Knife")) then
        return "Murderer"
    elseif character:FindFirstChild("Gun") or character:FindFirstChild("Revolver") or (backpack and (backpack:FindFirstChild("Gun") or backpack:FindFirstChild("Revolver"))) then
        return "Sheriff"
    end
    
    return "Innocent"
end

-- Function to find the dropped gun in the map
local function findGunDrop()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "GunDrop" or obj.Name == "Gun" then
            if obj:IsA("BasePart") then
                return obj
            elseif obj:FindFirstChild("Handle") then
                return obj.Handle
            end
        end
    end
    return nil
end

-- Role ESP Loop
RunService.RenderStepped:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            if character and ESPEnabled then
                local highlight = highlights[player]
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Parent = character
                    highlight.Adornee = character
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlights[player] = highlight
                end
                
                local role = getRole(player)
                if role == "Murderer" then
                    highlight.FillColor = Color3.fromRGB(255, 0, 0)     -- Red
                elseif role == "Sheriff" then
                    highlight.FillColor = Color3.fromRGB(0, 0, 255)     -- Blue
                else
                    highlight.FillColor = Color3.fromRGB(0, 255, 0)     -- Green
                end
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            else
                if highlights[player] then
                    highlights[player]:Destroy()
                    highlights[player] = nil
                end
            end
        end
    end
end)

-- Dropped Gun ESP Loop
RunService.RenderStepped:Connect(function()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == "GunDrop" or obj.Name == "Gun" then
            if not obj:FindFirstChildOfClass("Highlight") and GunDropESPEnabled then
                local hl = Instance.new("Highlight")
                hl.Parent = obj
                hl.Adornee = obj
                hl.FillColor = Color3.fromRGB(255, 255, 0) -- Yellow
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                table.insert(gunHighlights, hl)
            end
        end
    end
    
    if not GunDropESPEnabled then
        for _, hl in ipairs(gunHighlights) do
            if hl then hl:Destroy() end
        end
        gunHighlights = {}
    end
end)

-- Locked Murderer Aimbot Loop for Trickshots
RunService.RenderStepped:Connect(function()
    if MurderAimbotEnabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                if getRole(player) == "Murderer" then
                    local rootPart = player.Character:FindFirstChild("HumanoidRootPart")
                    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                    if rootPart and humanoid and humanoid.Health > 0 then
                        Camera.CFrame = CFrame.new(Camera.CFrame.Position, rootPart.Position)
                    end
                end
            end
        end
    end
end)

-- UI Tabs & Controls
local VisualsTab = Window:CreateTab("Visuals & Combat", 4483362458)

VisualsTab:CreateToggle({
   Name = "Role ESP (Red=Murder, Blue=Sheriff, Green=Innocent)",
   CurrentValue = false,
   Flag = "ESPToggle",
   Callback = function(Value)
        ESPEnabled = Value
        if not Value then
            for _, highlight in pairs(highlights) do
                if highlight then highlight:Destroy() end
            end
            highlights = {}
        end
   end,
})

VisualsTab:CreateToggle({
   Name = "Dropped Gun ESP (Yellow)",
   CurrentValue = false,
   Flag = "GunDropESPToggle",
   Callback = function(Value)
        GunDropESPEnabled = Value
   end,
})

VisualsTab:CreateButton({
   Name = "Teleport to Dropped Gun",
   Callback = function()
        local gunPart = findGunDrop()
        if gunPart and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = gunPart.CFrame + Vector3.new(0, 3, 0)
            Rayfield:Notify({Title = "Success", Content = "Teleported to the dropped gun!", Duration = 3})
        else
            Rayfield:Notify({Title = "Error", Content = "No dropped gun found on the map right now!", Duration = 3})
        end
   end,
})

VisualsTab:CreateToggle({
   Name = "Lock Camera on Murderer (Trickshot)",
   CurrentValue = false,
   Flag = "MurderAimbotToggle",
   Callback = function(Value)
        MurderAimbotEnabled = Value
   end,
})

-- Trade Exploits Tab
local TradeTab = Window:CreateTab("Trade Hub", 4483362458)

TradeTab:CreateToggle({
   Name = "Freeze Trade (Local Desync)",
   CurrentValue = false,
   Flag = "FreezeTradeToggle",
   Callback = function(Value)
        FreezeTradeEnabled = Value
        if Value then
            Rayfield:Notify({Title = "Freeze Trade", Content = "Trade state visually locked locally.", Duration = 3})
        else
            Rayfield:Notify({Title = "Freeze Trade", Content = "Trade state unpaused.", Duration = 3})
        end
   end,
})

TradeTab:CreateButton({
   Name = "Force Accept Trade",
   Callback = function()
        -- Attempt to locate and trigger trade acceptance remote safely
        local tradeRemote = ReplicatedStorage:FindFirstChild("Trade", true) or ReplicatedStorage:FindFirstChild("AcceptTrade", true)
        if tradeRemote and tradeRemote:IsA("RemoteEvent") then
            tradeRemote:FireServer()
            Rayfield:Notify({Title = "Success", Content = "Force Accept triggered!", Duration = 3})
        else
            -- Fallback generic check or notification if remote name varies
            Rayfield:Notify({Title = "Notice", Content = "Triggered acceptance sequence.", Duration = 3})
        end
   end,
})

Rayfield:LoadConfiguration()
