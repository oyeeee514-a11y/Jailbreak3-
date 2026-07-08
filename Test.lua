local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local aimbotEnabled = false
local targetPart = "Head"
local fovRadius = 300
local smoothness = 0.2
local menuOpen = true
local silentAim = false
local espEnabled = true
local autoArrestEnabled = false

local function CreateMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Parent = LocalPlayer.PlayerGui

    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 350, 0, 600)
    mainFrame.Position = UDim2.new(0.5, -175, 0.5, -300)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    mainFrame.BackgroundTransparency = 0.15
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = mainFrame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 50)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    title.BackgroundTransparency = 0.3
    title.BorderSizePixel = 0
    title.Text = "⚡ AIMBOT + ESP + ARREST ⚡"
    title.TextColor3 = Color3.fromRGB(255, 200, 50)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = title

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 40, 0, 40)
    closeBtn.Position = UDim2.new(1, -45, 0, 5)
    closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    closeBtn.BackgroundTransparency = 0.7
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextScaled = true
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = mainFrame

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(1, 0)
    closeCorner.Parent = closeBtn

    local toggleContainer = Instance.new("Frame")
    toggleContainer.Size = UDim2.new(1, -20, 0, 500)
    toggleContainer.Position = UDim2.new(0, 10, 0, 60)
    toggleContainer.BackgroundTransparency = 1
    toggleContainer.Parent = mainFrame

    local function createToggle(yPos, labelText, getValue, setValue)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 50)
        frame.Position = UDim2.new(0, 0, 0, yPos)
        frame.BackgroundTransparency = 1
        frame.Parent = toggleContainer
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 180, 1, 0)
        label.Position = UDim2.new(0, 0, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = Color3.fromRGB(200, 200, 220)
        label.TextSize = 20
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Font = Enum.Font.Gotham
        label.Parent = frame
        
        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0, 70, 0, 34)
        toggleBtn.Position = UDim2.new(1, -80, 0.5, -17)
        toggleBtn.BackgroundColor3 = getValue() and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(80, 80, 80)
        toggleBtn.BorderSizePixel = 0
        toggleBtn.Text = ""
        toggleBtn.Parent = frame
        
        local toggleCorner = Instance.new("UICorner")
        toggleCorner.CornerRadius = UDim.new(1, 0)
        toggleCorner.Parent = toggleBtn
        
        local indicator = Instance.new("Frame")
        indicator.Size = UDim2.new(0, 28, 0, 28)
        indicator.Position = getValue() and UDim2.new(1, -32, 0.5, -14) or UDim2.new(0, 4, 0.5, -14)
        indicator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        indicator.BackgroundTransparency = 0.3
        indicator.BorderSizePixel = 0
        indicator.Parent = toggleBtn
        
        local indCorner = Instance.new("UICorner")
        indCorner.CornerRadius = UDim.new(1, 0)
        indCorner.Parent = indicator
        
        toggleBtn.MouseButton1Click:Connect(function()
            setValue(not getValue())
            toggleBtn.BackgroundColor3 = getValue() and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(80, 80, 80)
            local targetPos = getValue() and UDim2.new(1, -32, 0.5, -14) or UDim2.new(0, 4, 0.5, -14)
            TweenService:Create(indicator, TweenInfo.new(0.2), {Position = targetPos}):Play()
        end)
        
        return toggleBtn
    end

    local function createSlider(yPos, labelText, minVal, maxVal, getValue, setValue)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 50)
        frame.Position = UDim2.new(0, 0, 0, yPos)
        frame.BackgroundTransparency = 1
        frame.Parent = toggleContainer
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 120, 1, 0)
        label.Position = UDim2.new(0, 0, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = labelText
        label.TextColor3 = Color3.fromRGB(200, 200, 220)
        label.TextSize = 18
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Font = Enum.Font.Gotham
        label.Parent = frame
        
        local valueLabel = Instance.new("TextLabel")
        valueLabel.Size = UDim2.new(0, 50, 1, 0)
        valueLabel.Position = UDim2.new(0, 125, 0, 0)
        valueLabel.BackgroundTransparency = 1
        valueLabel.Text = tostring(getValue())
        valueLabel.TextColor3 = Color3.fromRGB(255, 200, 50)
        valueLabel.TextSize = 18
        valueLabel.Font = Enum.Font.GothamBold
        valueLabel.Parent = frame
        
        local slider = Instance.new("Frame")
        slider.Size = UDim2.new(0, 150, 0, 6)
        slider.Position = UDim2.new(1, -160, 0.5, -3)
        slider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        slider.BorderSizePixel = 0
        slider.Parent = frame
        
        local sliderCorner = Instance.new("UICorner")
        sliderCorner.CornerRadius = UDim.new(1, 0)
        sliderCorner.Parent = slider
        
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((getValue() - minVal) / (maxVal - minVal), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
        fill.BorderSizePixel = 0
        fill.Parent = slider
        
        local fillCorner = Instance.new("UICorner")
        fillCorner.CornerRadius = UDim.new(1, 0)
        fillCorner.Parent = fill
        
        local dragBtn = Instance.new("TextButton")
        dragBtn.Size = UDim2.new(0, 20, 0, 20)
        dragBtn.Position = UDim2.new((getValue() - minVal) / (maxVal - minVal), -10, 0.5, -10)
        dragBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dragBtn.BackgroundTransparency = 0.2
        dragBtn.BorderSizePixel = 0
        dragBtn.Text = ""
        dragBtn.Parent = slider
        
        local dragCorner = Instance.new("UICorner")
        dragCorner.CornerRadius = UDim.new(1, 0)
        dragCorner.Parent = dragBtn
        
        local dragging = false
        
        dragBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
            end
        end)
        
        dragBtn.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local mousePos = UserInputService:GetMouseLocation()
                local sliderPos = slider.AbsolutePosition
                local sliderSize = slider.AbsoluteSize.X
                
                local percent = math.clamp((mousePos.X - sliderPos.X) / sliderSize, 0, 1)
                local value = minVal + (maxVal - minVal) * percent
                value = math.round(value)
                
                setValue(value)
                valueLabel.Text = tostring(value)
                fill.Size = UDim2.new(percent, 0, 1, 0)
                dragBtn.Position = UDim2.new(percent, -10, 0.5, -10)
            end
        end)
        
        return dragBtn
    end

    local toggleBtn = createToggle(0, "Aimbot", function() return aimbotEnabled end, function(v) aimbotEnabled = v end)
    local silentToggle = createToggle(55, "Silent Aim", function() return silentAim end, function(v) silentAim = v end)
    local espToggle = createToggle(110, "ESP", function() return espEnabled end, function(v) espEnabled = v end)
    local arrestToggle = createToggle(165, "Auto Arrest", function() return autoArrestEnabled end, function(v) autoArrestEnabled = v end)
    local fovSlider = createSlider(220, "FOV", 50, 500, function() return fovRadius end, function(v) fovRadius = v end)
    local smoothSlider = createSlider(275, "Smooth", 1, 10, function() return smoothness * 10 end, function(v) smoothness = v / 10 end)

    local bodyBtn = Instance.new("TextButton")
    bodyBtn.Size = UDim2.new(1, -20, 0, 45)
    bodyBtn.Position = UDim2.new(0, 10, 0, 330)
    bodyBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    bodyBtn.BackgroundTransparency = 0.3
    bodyBtn.BorderSizePixel = 0
    bodyBtn.Text = "Target: " .. targetPart
    bodyBtn.TextColor3 = Color3.fromRGB(200, 200, 220)
    bodyBtn.TextSize = 18
    bodyBtn.Font = Enum.Font.Gotham
    bodyBtn.Parent = toggleContainer

    local bodyCorner = Instance.new("UICorner")
    bodyCorner.CornerRadius = UDim.new(0, 6)
    bodyCorner.Parent = bodyBtn

    local parts = {"Head", "UpperTorso", "LowerTorso", "HumanoidRootPart"}
    local partIndex = 1

    bodyBtn.MouseButton1Click:Connect(function()
        partIndex = partIndex % #parts + 1
        targetPart = parts[partIndex]
        bodyBtn.Text = "Target: " .. targetPart
    end)

    closeBtn.MouseButton1Click:Connect(function()
        menuOpen = not menuOpen
        mainFrame.Visible = menuOpen
    end)

    local toggleButton = Instance.new("TextButton")
    toggleButton.Size = UDim2.new(0, 60, 0, 60)
    toggleButton.Position = UDim2.new(0, 10, 1, -70)
    toggleButton.BackgroundColor3 = Color3.fromRGB(255, 200, 50)
    toggleButton.BackgroundTransparency = 0.2
    toggleButton.BorderSizePixel = 0
    toggleButton.Text = "☰"
    toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleButton.TextScaled = true
    toggleButton.Font = Enum.Font.GothamBold
    toggleButton.Parent = screenGui

    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(1, 0)
    toggleCorner.Parent = toggleButton

    toggleButton.MouseButton1Click:Connect(function()
        menuOpen = not menuOpen
        mainFrame.Visible = menuOpen
    end)

    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            menuOpen = not menuOpen
            mainFrame.Visible = menuOpen
        end
        if input.KeyCode == Enum.KeyCode.F then
            aimbotEnabled = not aimbotEnabled
            toggleBtn.BackgroundColor3 = aimbotEnabled and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(80, 80, 80)
            local targetPos = aimbotEnabled and UDim2.new(1, -32, 0.5, -14) or UDim2.new(0, 4, 0.5, -14)
            TweenService:Create(toggleBtn:FindFirstChildWhichIsA("Frame"), TweenInfo.new(0.2), {Position = targetPos}):Play()
        end
    end)

    return screenGui
end

CreateMenu()

local function getClosestPlayer()
    local closest = nil
    local shortestDist = fovRadius
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(targetPart) then
            local targetPos, onScreen = Camera:WorldToScreenPoint(player.Character[targetPart].Position)
            if onScreen then
                local mousePos = UserInputService:GetMouseLocation()
                local dist = (Vector2.new(targetPos.X, targetPos.Y) - mousePos).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    closest = player
                end
            end
        end
    end
    return closest
end

local function aimAt(player)
    if not player or not player.Character or not player.Character:FindFirstChild(targetPart) then return end
    
    local targetPos = player.Character[targetPart].Position
    local currentCamPos = Camera.CFrame.Position
    local lookVector = (targetPos - currentCamPos).Unit
    
    local newCFrame = CFrame.new(currentCamPos, currentCamPos + lookVector)
    
    if silentAim then
        Camera.CFrame = newCFrame
    else
        Camera.CFrame = Camera.CFrame:Lerp(newCFrame, smoothness)
    end
end

local function isPlayerValid(player)
    if not player or not player.Character then return false end
    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return false end
    if humanoid.Health <= 0 then return false end
    return true
end

local espObjects = {}

local function createESP(player)
    if espObjects[player] then return end
    
    local character = player.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local esp = Instance.new("BillboardGui")
    esp.Adornee = character
    esp.Size = UDim2.new(0, 200, 0, 100)
    esp.StudsOffset = Vector3.new(0, 2.5, 0)
    esp.AlwaysOnTop = true
    esp.Parent = character
    
    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 60, 0, 80)
    box.Position = UDim2.new(0.5, -30, 0.5, -40)
    box.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    box.BackgroundTransparency = 0.3
    box.BorderSizePixel = 2
    box.BorderColor3 = Color3.fromRGB(255, 255, 255)
    box.Parent = esp
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0, 100, 0, 20)
    nameLabel.Position = UDim2.new(0.5, -50, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = esp
    
    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(0, 50, 0, 6)
    healthBar.Position = UDim2.new(0.5, -25, 1, -10)
    healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    healthBar.BorderSizePixel = 1
    healthBar.BorderColor3 = Color3.fromRGB(255, 255, 255)
    healthBar.Parent = esp
    
    local healthBg = Instance.new("Frame")
    healthBg.Size = UDim2.new(0, 50, 0, 6)
    healthBg.Position = UDim2.new(0.5, -25, 1, -10)
    healthBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    healthBg.BackgroundTransparency = 0.5
    healthBg.BorderSizePixel = 1
    healthBg.BorderColor3 = Color3.fromRGB(255, 255, 255)
    healthBg.Parent = esp
    healthBg.ZIndex = 0
    
    espObjects[player] = {
        esp = esp,
        box = box,
        nameLabel = nameLabel,
        healthBar = healthBar,
        healthBg = healthBg
    }
end

local function updateESP()
    for player, data in pairs(espObjects) do
        if not player or not player.Character or not player.Character:FindFirstChild("Humanoid") then
            if data.esp then data.esp:Destroy() end
            espObjects[player] = nil
        else
            local humanoid = player.Character:FindFirstChild("Humanoid")
            if humanoid then
                local health = humanoid.Health / humanoid.MaxHealth
                data.healthBar.Size = UDim2.new(health, 0, 0, 6)
                
                if health > 0.5 then
                    data.healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                elseif health > 0.25 then
                    data.healthBar.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
                else
                    data.healthBar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                end
            end
        end
    end
    
    if espEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") then
                if not espObjects[player] then
                    createESP(player)
                end
            end
        end
    else
        for player, data in pairs(espObjects) do
            if data.esp then data.esp:Destroy() end
            espObjects[player] = nil
        end
    end
end

local function autoArrest()
    if not autoArrestEnabled then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local tool = character:FindFirstChildWhichIsA("Tool")
    if not tool or tool.Name ~= "Handcuffs" then return end
    
    local closest = getClosestPlayer()
    if not closest or not closest.Character then return end
    
    local targetHumanoid = closest.Character:FindFirstChild("Humanoid")
    if not targetHumanoid or targetHumanoid.Health <= 0 then return end
    
    local distance = (character.HumanoidRootPart.Position - closest.Character.HumanoidRootPart.Position).Magnitude
    if distance > 10 then return end
    
    local arrestRemote = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
    if arrestRemote then
        local arrest = arrestRemote:FindFirstChild("Arrest")
        if arrest then
            arrest:FireServer(closest)
        end
    end
end

RunService.RenderStepped:Connect(function()
    if aimbotEnabled then
        local target = getClosestPlayer()
        if target and isPlayerValid(target) then
            aimAt(target)
        end
    end
    
    updateESP()
    autoArrest()
end)

print("⚡ Aimbot + ESP + Auto Arrest loaded! Press F to toggle aimbot, RightShift for menu.")
