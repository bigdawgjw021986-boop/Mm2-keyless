-- Add this section to your existing script (e.g., inside your VisualsTab or a new Combat Tab)

local CombatTab = Window:CreateTab("Combat", 4483362458)

local KillAuraEnabled = false
local KillAuraRange = 15 -- Studs range to trigger the kill

CombatTab:CreateToggle({
   Name = "Murderer Kill Aura (Auto-Kill)",
   CurrentValue = false,
   Flag = "KillAuraToggle",
   Callback = function(Value)
        KillAuraEnabled = Value
        if Value then
            Rayfield:Notify({Title = "Kill Aura", Content = "Kill Aura activated! Make sure you are holding your knife.", Duration = 3})
        else
            Rayfield:Notify({Title = "Kill Aura", Content = "Kill Aura deactivated.", Duration = 3})
        end
   end,
})

-- Kill Aura Loop
RunService.Stepped:Connect(function()
    if not KillAuraEnabled then return end
    
    -- Verify local player is actually the Murderer
    if getRole(LocalPlayer) ~= "Murderer" then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local knife = character:FindFirstChild("Knife") or LocalPlayer.Backpack:FindFirstChild("Knife")
    
    if not rootPart or not knife then return end
    
    -- If the knife is in backpack, equip it first
    if knife.Parent == LocalPlayer.Backpack then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid:EquipTool(knife)
        end
        return
    end
    
    -- Scan all players for nearby targets
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetChar = player.Character
            local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
            local targetHumanoid = targetChar:FindFirstChildOfClass("Humanoid")
            
            if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                local distance = (rootPart.Position - targetRoot.Position).Magnitude
                
                if distance <= KillAuraRange then
                    -- Trigger MM2 knife stab remote or touch interest if available
                    -- Safe fallback: activate the tool handle directly or fire attack
                    knife:Activate()
                    
                    -- Optional direct CFrame lunge for better reach
                    -- targetRoot.CFrame = rootPart.CFrame * CFrame.new(0, 0, -2)
                end
            end
        end
    end
end)
