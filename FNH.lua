if getgenv().FVNH_Loaded then
    if game.CoreGui:FindFirstChild("Rayfield") then
        game.CoreGui.Rayfield:Destroy()
    end
end
getgenv().FVNH_Loaded = true

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local selectedTheme = "Default"

local Window = Rayfield:CreateWindow({
   Name = "Five Nights:Hunted - Script By Andy_hz",
   Icon = 0,
   LoadingTitle = "Five Nights:Hunted",
   LoadingSubtitle = "Clean Edition",
   Theme = selectedTheme,
   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false,
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "SaverFVNH",
      FileName = "Ult_Clean"
   },
   KeySystem = false,
})

Rayfield:Notify({
   Title = "Cheat Loaded",
   Content = "Script Active",
   Duration = 4,
   Image = "rewind",
})

local InfoTab = Window:CreateTab("Info")
local PlayerTab = Window:CreateTab("Player")
local EspTab = Window:CreateTab("Esp")
local SettingsTab = Window:CreateTab("Settings")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer
local infoGameName = MarketplaceService:GetProductInfo(game.GameId)

local ActiveNoclip = false
local ActiveSpeedBoost = false
local AutoEscape = false
local EscapeDelay = 0.05
local ActiveDistanceEsp = false
local ComputerProgress = false
local EspPlayers, EspComputer, EspBallPit = false, false, false
local ValueSpeed = 16

local SurvivorStreak = 0
local LastRole = "None"

local AutoEscapeToggleUI 
local ParagraphInfoServer = InfoTab:CreateParagraph({Title = "Info", Content = "Loading..."})
local ParagraphTracker = InfoTab:CreateParagraph({Title = "Monster Probability Tracker", Content = "Play a round to start tracking..."})

local function UpdateTracker()
    local chance = "Low"
    if SurvivorStreak >= 3 then chance = "Medium" end
    if SurvivorStreak >= 6 then chance = "High" end
    if SurvivorStreak >= 9 then chance = "Very High" end
    
    local content = string.format(
        "👤 Survivor Streak: %d games\n👹 Monster Chance: %s\n(Updates when role is assigned)",
        SurvivorStreak,
        chance
    )
    ParagraphTracker:Set({Title = "Monster Probability Tracker", Content = content})
end

LocalPlayer:GetAttributeChangedSignal("Role"):Connect(function()
    local newRole = LocalPlayer:GetAttribute("Role")
    if newRole and newRole ~= LastRole then
        LastRole = newRole
        if newRole == "Survivor" then
            SurvivorStreak = SurvivorStreak + 1
            Rayfield:Notify({Title = "Tracker", Content = "Survivor Streak: " .. tostring(SurvivorStreak), Duration = 3, Image = "user"})
        elseif newRole == "Monster" then
            SurvivorStreak = 0
            Rayfield:Notify({Title = "Tracker", Content = "You are the Monster! Streak Reset.", Duration = 3, Image = "skull"})
        end
        UpdateTracker()
    end
end)

local NoclipConnection
local function ToggleNoclip(state)
    ActiveNoclip = state
    if ActiveNoclip then
        NoclipConnection = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide == true then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if NoclipConnection then NoclipConnection:Disconnect() end
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CanCollide = true
        end
    end
end

local function CreateEsp(Char, DefaultColor, Text, Parent, number, Type)
    if not Char then return end
    if Char:FindFirstChild("ESP_Highlight") then return end 

    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.Adornee = Char
    highlight.FillColor = DefaultColor
    highlight.FillTransparency = 0.7 
    highlight.OutlineColor = DefaultColor
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = Char

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Billboard"
    billboard.Size = UDim2.new(0, 50, 0, 25)
    billboard.AlwaysOnTop = true
    billboard.StudsOffset = Vector3.new(0, number or 0, 0)
    billboard.Adornee = Parent
    billboard.Parent = Parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = Text
    label.TextColor3 = DefaultColor
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard

    task.spawn(function()
        while highlight and highlight.Parent and billboard and billboard.Parent do
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and Parent then
                local dist = (workspace.CurrentCamera.CFrame.Position - Parent.Position).Magnitude
                local extraText = ""
                local currentColor = DefaultColor

                if Type == "Computer" then
                    local isCompleted = Char:GetAttribute("Completed")
                    local progress = Char:GetAttribute("Progress") or 0
                    local maxProgress = 150
                    
                    if ComputerProgress then
                        local percent = math.clamp((progress / maxProgress) * 100, 0, 100)
                        extraText = " (" .. math.floor(percent) .. "%)"
                    end

                    if isCompleted == true then 
                        currentColor = Color3.fromRGB(0, 255, 0)
                        label.Text = "DONE"
                    else
                        currentColor = Color3.fromRGB(255, 165, 0)
                    end
                end

                if Type == "Player" then
                    local player = Players:GetPlayerFromCharacter(Char)
                    if player then
                        local role = player:GetAttribute("Role")
                        if role == "Monster" then
                            currentColor = Color3.fromRGB(255, 0, 0) 
                            label.Text = player.Name .. " [KILLER]"
                        elseif role == "Survivor" then
                            currentColor = Color3.fromRGB(0, 255, 0) 
                            label.Text = player.Name
                        else
                            currentColor = Color3.fromRGB(200, 200, 200)
                            label.Text = player.Name
                        end
                    end
                end
                
                highlight.FillColor = currentColor
                highlight.OutlineColor = currentColor
                label.TextColor3 = currentColor

                if ActiveDistanceEsp then
                    extraText = extraText .. " [" .. math.floor(dist) .. "m]"
                end
                
                if Type ~= "Computer" then 
                     label.Text = label.Text .. extraText
                else
                     if label.Text ~= "DONE" then
                        label.Text = Text .. extraText
                     end
                end
            end
            task.wait(0.5)
        end
    end)
end

local function RemoveEsp(Char)
    if Char then
        if Char:FindFirstChild("ESP_Highlight") then Char["ESP_Highlight"]:Destroy() end
        for _, v in pairs(Char:GetDescendants()) do
            if v.Name == "ESP_Billboard" then v:Destroy() end
        end
    end
end

AutoEscapeToggleUI = PlayerTab:CreateToggle({
   Name = "Auto Escape",
   CurrentValue = false,
   Flag = "AutoEscape",
   Callback = function(Value)
        AutoEscape = Value
        if AutoEscape then
            task.spawn(function()
                while AutoEscape do
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.A, false, game)
                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.A, false, game)
                    if EscapeDelay > 0 then task.wait(EscapeDelay) else RunService.RenderStepped:Wait() end
                    
                    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.D, false, game)
                    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.D, false, game)
                    if EscapeDelay > 0 then task.wait(EscapeDelay) else RunService.RenderStepped:Wait() end
                end
            end)
        end
   end,
})

PlayerTab:CreateKeybind({
   Name = "Toggle Auto Escape Bind",
   CurrentKeybind = "None",
   HoldToInteract = false,
   Flag = "KeybindAutoEscape",
   Callback = function(Keybind)
       AutoEscapeToggleUI:Set(not AutoEscape) 
   end,
})

PlayerTab:CreateSlider({
   Name = "Escape Speed",
   Range = {0, 0.1},
   Increment = 0.005,
   Suffix = "s",
   CurrentValue = 0.05,
   Flag = "EscapeSpeed",
   Callback = function(Value)
        EscapeDelay = Value
   end,
})

PlayerTab:CreateToggle({
   Name = "Noclip",
   CurrentValue = false,
   Flag = "ButtonNoclip",
   Callback = function(Value)
        ToggleNoclip(Value)
   end,
})

PlayerTab:CreateSlider({
   Name = "WalkSpeed",
   Range = {0, 50},
   Increment = 1,
   Suffix = "Speed",
   CurrentValue = 16,
   Flag = "Slider1",
   Callback = function(Value)
        ValueSpeed = Value
   end,
})

PlayerTab:CreateToggle({
   Name = "Enable WalkSpeed",
   CurrentValue = false,
   Flag = "ButtonSpeed",
   Callback = function(Value)
        ActiveSpeedBoost = Value
        task.spawn(function()
            while ActiveSpeedBoost do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                    LocalPlayer.Character.Humanoid.WalkSpeed = ValueSpeed
                end
                task.wait(0.5)
            end
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid.WalkSpeed = 16
            end
        end)
   end,
})

local EspPlayerToggle = EspTab:CreateToggle({
   Name = "Players ESP",
   CurrentValue = false,
   Flag = "EspPlayer",
   Callback = function(Value)
        EspPlayers = Value
        task.spawn(function()
            while EspPlayers do
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then
                        CreateEsp(player.Character, Color3.fromRGB(0, 255, 0), player.Name, player.Character:FindFirstChild("Head") or player.Character.PrimaryPart, 2, "Player")
                    end
                end
                task.wait(1)
            end
            if not EspPlayers then
                for _, player in pairs(Players:GetPlayers()) do
                    RemoveEsp(player.Character)
                end
            end
        end)
   end,
})

local EspComputerToggle = EspTab:CreateToggle({
   Name = "Computer ESP",
   CurrentValue = false,
   Flag = "EspComputer",
   Callback = function(Value)
      EspComputer = Value
      task.spawn(function()
        while EspComputer do
            for _, child in pairs(workspace:GetChildren()) do
                if child:FindFirstChild("Map") and child.Map:FindFirstChild("Tasks") then
                    for _, Comp in pairs(child.Map.Tasks:GetChildren()) do
                        if Comp:IsA("Model") and Comp.Name == "Computer" then
                            if Comp:FindFirstChild("Meshes/t_Cube") then
                                CreateEsp(Comp, Color3.fromRGB(255, 165, 0), "Computer", Comp["Meshes/t_Cube"], 0, "Computer")
                            end
                        end
                    end
                end
            end
            task.wait(1)
        end
        if not EspComputer then
            for _, v in pairs(workspace:GetDescendants()) do
                if v.Name == "Computer" and v:FindFirstChild("ESP_Highlight") then
                    RemoveEsp(v)
                    if v:FindFirstChild("Meshes/t_Cube") then RemoveEsp(v["Meshes/t_Cube"]) end
                end
            end
        end
      end)
   end,
})

local EspBallPitToggle = EspTab:CreateToggle({
   Name = "Ball Pit ESP",
   CurrentValue = false,
   Flag = "EspBallPit",
   Callback = function(Value)
      EspBallPit = Value
      task.spawn(function()
        while EspBallPit do
             for _, child in pairs(workspace:GetChildren()) do
                if child:FindFirstChild("Map") and child.Map:FindFirstChild("Hooks") then
                    for _, Hook in pairs(child.Map.Hooks:GetChildren()) do
                        if Hook:IsA("Model") and Hook.PrimaryPart then
                            CreateEsp(Hook, Color3.fromRGB(255, 176, 0), "Ball Pit", Hook.PrimaryPart, 0, "Simple")
                        end
                    end
                end
            end
            task.wait(1)
        end
        if not EspBallPit then
             for _, child in pairs(workspace:GetChildren()) do
                if child:FindFirstChild("Map") and child.Map:FindFirstChild("Hooks") then
                    for _, Hook in pairs(child.Map.Hooks:GetChildren()) do
                        RemoveEsp(Hook)
                        if Hook.PrimaryPart then RemoveEsp(Hook.PrimaryPart) end
                    end
                end
            end
        end
      end)
   end,
})

SettingsTab:CreateButton({
   Name = "Unload Cheat",
   Callback = function()
      Rayfield:Destroy()
      if NoclipConnection then NoclipConnection:Disconnect() end
       if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CanCollide = true
        end
   end,
})

local ActiveDistanceForEspToggle = SettingsTab:CreateToggle({
   Name = "Show Distance on ESP",
   CurrentValue = false,
   Flag = "ButtonDistanceForEsp",
   Callback = function(Value)
      ActiveDistanceEsp = Value
   end,
})

local ActiveComputerProgressBarToggle = SettingsTab:CreateToggle({
   Name = "Show Computer Progress",
   CurrentValue = false,
   Flag = "ButtonComputerProgressBar",
   Callback = function(Value)
      ComputerProgress = Value
   end,
})

local Themes = {
   ["Default"] = "Default",
   ["Amber Glow"] = "AmberGlow",
   ["Amethyst"] = "Amethyst",
   ["Bloom"] = "Bloom",
   ["Dark Blue"] = "DarkBlue",
   ["Green"] = "Green",
   ["Light"] = "Light",
   ["Ocean"] = "Ocean",
   ["Serenity"] = "Serenity"
}

SettingsTab:CreateDropdown({
   Name = "Change Theme",
   Options = {"Default", "Amber Glow", "Amethyst", "Bloom", "Dark Blue", "Green", "Light", "Ocean", "Serenity"},
   CurrentOption = selectedTheme,
   Flag = "ThemeSelection",
   Callback = function(Selected)
      local ident = Themes[Selected[1]]
      Window.ModifyTheme(ident)
   end,
})

Rayfield:LoadConfiguration()

task.spawn(function()
    while true do
        task.wait(1)
        pcall(function()
            local playerCount = #Players:GetPlayers()
            local maxPlayers = Players.MaxPlayers
            local isStudio = RunService:IsStudio()
            
            local updatedContent = string.format(
                "🎮 Game: %s\n📌 PlaceId: %s\n🔑 JobId: %s\n🧪 IsStudio: %s\n👥 Players: %d/%d",
                infoGameName.Name,        
                tostring(game.PlaceId),
                game.JobId,
                tostring(isStudio),
                playerCount,
                maxPlayers
            )
        
            ParagraphInfoServer:Set({
                Title = "Server Info",
                Content = updatedContent
            })
        end)
    end
end)
