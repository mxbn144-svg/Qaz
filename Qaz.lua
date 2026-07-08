--[[
  ██████  ТЕПЛОВИЗОР + AIMBOT С ГЛОБАЛЬНЫМ ВЫКЛЮЧАТЕЛЕМ ██████
  - Включение/выключение всего скрипта кнопкой Insert
  - Дальность ESP регулируется от 0 до 300 м
  - Отдельная дальность аимбота (1–50 м)
  - Прицел-круг и все предыдущие функции
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local localPlayer = Players.LocalPlayer
local character = localPlayer.Character
local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

-- ===== НАСТРОЙКИ =====
local settings = {
    ScriptEnabled = true,          -- глобальный выключатель
    ESPEnabled = true,
    AimbotEnabled = true,
    ShowCrosshair = false,
    MaxDistance = 250,             -- по умолчанию 250, но можно выставить до 300
    AimDistance = 50,
    AimKey = Enum.KeyCode.R,
    ShowNames = true,
    ShowHealth = true,
    ShowDistance = true,
    ShowOffscreen = true,
}

-- ===== СОЗДАНИЕ GUI МЕНЮ =====
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = localPlayer:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 240, 0, 430)   -- увеличили для новой кнопки
mainFrame.Position = UDim2.new(0, 10, 0, 10)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BackgroundTransparency = 0.2
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "⚡ ТЕПЛОВИЗОР ⚡"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

-- Функции создания элементов (без изменений)
local function createToggle(parent, labelText, yPos, getter, setter)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 30)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.Parent = frame

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 50, 1, -4)
    button.Position = UDim2.new(0.7, 0, 0, 2)
    button.BackgroundColor3 = getter() and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 0, 0)
    button.Text = getter() and "ON" or "OFF"
    button.TextColor3 = Color3.fromRGB(255,255,255)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.Parent = frame

    button.MouseButton1Click:Connect(function()
        setter(not getter())
        button.BackgroundColor3 = getter() and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 0, 0)
        button.Text = getter() and "ON" or "OFF"
    end)
    return button
end

local function createSlider(parent, labelText, yPos, minVal, maxVal, getter, setter, format)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 40)
    frame.Position = UDim2.new(0, 5, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 0.5, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.Parent = frame

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
    valueLabel.Position = UDim2.new(0.7, 0, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = format(getter())
    valueLabel.TextColor3 = Color3.fromRGB(255,255,0)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Font = Enum.Font.Gotham
    valueLabel.TextSize = 14
    valueLabel.Parent = frame

    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, 0, 0.3, 0)
    slider.Position = UDim2.new(0, 0, 0.5, 0)
    slider.BackgroundColor3 = Color3.fromRGB(80,80,80)
    slider.Parent = frame

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((getter() - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    fill.Parent = slider

    local dragging = false
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    slider.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    slider.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local pos = input.Position.X - slider.AbsolutePosition.X
            local newVal = math.clamp(minVal + (pos / slider.AbsoluteSize.X) * (maxVal - minVal), minVal, maxVal)
            setter(newVal)
            fill.Size = UDim2.new((newVal - minVal) / (maxVal - minVal), 0, 1, 0)
            valueLabel.Text = format(newVal)
        end
    end)
    return slider
end

-- ===== НАСТРОЙКА МЕНЮ =====
local y = 35
-- Глобальный выключатель (первый)
createToggle(mainFrame, "Скрипт", y, function() return settings.ScriptEnabled end, function(v)
    settings.ScriptEnabled = v
    -- Если выключаем, сразу скрываем прицел
    if not v then
        crosshair.Visible = false
    end
end)
y = y + 35
createToggle(mainFrame, "ESP", y, function() return settings.ESPEnabled end, function(v) settings.ESPEnabled = v end)
y = y + 35
createToggle(mainFrame, "Aimbot", y, function() return settings.AimbotEnabled end, function(v) settings.AimbotEnabled = v end)
y = y + 35
createToggle(mainFrame, "Показать прицел", y, function() return settings.ShowCrosshair end, function(v) settings.ShowCrosshair = v end)
y = y + 35
createToggle(mainFrame, "Имена", y, function() return settings.ShowNames end, function(v) settings.ShowNames = v end)
y = y + 35
createToggle(mainFrame, "Здоровье", y, function() return settings.ShowHealth end, function(v) settings.ShowHealth = v end)
y = y + 35
createToggle(mainFrame, "Расстояние", y, function() return settings.ShowDistance end, function(v) settings.ShowDistance = v end)
y = y + 40
createSlider(mainFrame, "Дальность ESP", y, 0, 300, function() return settings.MaxDistance end, function(v) settings.MaxDistance = v end, function(v) return string.format("%.0f м", v) end)
y = y + 45
createSlider(mainFrame, "Дальность аимбота", y, 1, 50, function() return settings.AimDistance end, function(v) settings.AimDistance = v end, function(v) return string.format("%.0f м", v) end)

-- ===== ПРИЦЕЛ (КРУГ) =====
local crosshair = Drawing.new("Circle")
crosshair.Radius = 25
crosshair.Thickness = 2
crosshair.Color = Color3.fromRGB(255, 0, 0)
crosshair.Filled = false
crosshair.Visible = false

local function updateCrosshair()
    if settings.ScriptEnabled and settings.ShowCrosshair then
        local viewport = Camera.ViewportSize
        crosshair.Position = Vector2.new(viewport.X / 2, viewport.Y / 2)
        crosshair.Visible = true
    else
        crosshair.Visible = false
    end
end

-- ===== ESP ОБЪЕКТЫ =====
local espObjects = {}

local function createEspObject(player)
    local box = Drawing.new("Square")
    box.Thickness = 1
    box.Color = Color3.fromRGB(255, 0, 0)
    box.Filled = false
    box.Visible = true

    local line = Drawing.new("Line")
    line.Thickness = 1
    line.Color = Color3.fromRGB(255, 255, 0)
    line.Visible = false

    local nameText = Drawing.new("Text")
    nameText.Size = 14
    nameText.Color = Color3.fromRGB(255, 255, 255)
    nameText.Center = true
    nameText.Visible = true

    local healthText = Drawing.new("Text")
    healthText.Size = 12
    healthText.Color = Color3.fromRGB(0, 255, 0)
    healthText.Center = true
    healthText.Visible = true

    local distText = Drawing.new("Text")
    distText.Size = 12
    distText.Color = Color3.fromRGB(200, 200, 200)
    distText.Center = true
    distText.Visible = true

    return {
        Box = box,
        Line = line,
        Name = nameText,
        Health = healthText,
        Distance = distText,
        Player = player
    }
end

-- ===== ОБНОВЛЕНИЕ ESP =====
local function updateESP()
    -- Если скрипт выключен или ESP выключен — всё прячем
    if not settings.ScriptEnabled or not settings.ESPEnabled then
        for _, obj in pairs(espObjects) do
            obj.Box.Visible = false
            obj.Line.Visible = false
            obj.Name.Visible = false
            obj.Health.Visible = false
            obj.Distance.Visible = false
        end
        return
    end

    local cameraPos = Camera.CFrame.Position
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, obj in pairs(espObjects) do
        local player = obj.Player
        if not player or not player.Character then
            obj.Box.Visible = false
            obj.Line.Visible = false
            obj.Name.Visible = false
            obj.Health.Visible = false
            obj.Distance.Visible = false
            continue
        end

        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if not root then
            obj.Box.Visible = false
            continue
        end

        local pos = root.Position
        local dist = (pos - cameraPos).Magnitude

        if dist > settings.MaxDistance then
            obj.Box.Visible = false
            obj.Line.Visible = false
            obj.Name.Visible = false
            obj.Health.Visible = false
            obj.Distance.Visible = false
            continue
        end

        local screenPos, onScreen = Camera:WorldToScreenPoint(pos)
        local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
        local health = humanoid and humanoid.Health or 0
        local maxHealth = humanoid and humanoid.MaxHealth or 100

        if onScreen then
            local size = math.clamp(80 / (screenPos.Z + 1) * 5, 20, 150)
            obj.Box.Size = Vector2.new(size, size * 1.5)
            obj.Box.Position = Vector2.new(screenPos.X - size/2, screenPos.Y - size*0.75)
            obj.Box.Visible = true
            obj.Line.Visible = false

            if settings.ShowNames then
                obj.Name.Text = player.Name
                obj.Name.Position = Vector2.new(screenPos.X, screenPos.Y - size*0.9)
                obj.Name.Visible = true
            else
                obj.Name.Visible = false
            end

            if settings.ShowHealth then
                local ratio = health / maxHealth
                obj.Health.Text = string.format("%.0f%%", ratio * 100)
                obj.Health.Position = Vector2.new(screenPos.X, screenPos.Y + size*0.2)
                obj.Health.Color = Color3.fromRGB(255 * (1 - ratio), 255 * ratio, 0)
                obj.Health.Visible = true
            else
                obj.Health.Visible = false
            end

            if settings.ShowDistance then
                obj.Distance.Text = string.format("%.0f м", dist)
                obj.Distance.Position = Vector2.new(screenPos.X, screenPos.Y + size*0.5)
                obj.Distance.Visible = true
            else
                obj.Distance.Visible = false
            end
        else
            obj.Box.Visible = false
            obj.Name.Visible = false
            obj.Health.Visible = false
            obj.Distance.Visible = false

            if settings.ShowOffscreen then
                local dir = (pos - cameraPos).Unit
                local screenDir = Camera:WorldToScreenPoint(cameraPos + dir * 10)
                if screenDir then
                    local screenPos2 = Vector2.new(screenDir.X, screenDir.Y)
                    local edgePos = screenCenter + (screenPos2 - screenCenter).Unit * math.min(Camera.ViewportSize.X, Camera.ViewportSize.Y) * 0.45
                    obj.Line.From = screenCenter
                    obj.Line.To = edgePos
                    obj.Line.Visible = true
                end
            else
                obj.Line.Visible = false
            end
        end
    end
end

-- ===== AIMBOT =====
local function getClosestEnemy()
    if not settings.ScriptEnabled or not settings.AimbotEnabled then
        return nil
    end
    local closest = nil
    local closestDist = math.huge
    local cameraPos = Camera.CFrame.Position

    if not humanoidRootPart then return nil end

    for _, player in pairs(Players:GetPlayers()) do
        if player == localPlayer then continue end
        if not player.Character then continue end
        local root = player.Character:FindFirstChild("HumanoidRootPart")
        if not root then continue end
        local dist = (root.Position - cameraPos).Magnitude
        if dist < closestDist and dist <= settings.AimDistance then
            closestDist = dist
            closest = player
        end
    end
    return closest, closestDist
end

local function aimAt(target)
    if not settings.ScriptEnabled or not settings.AimbotEnabled then return end
    if not target or not target.Character then return end
    local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not targetRoot then return end
    if not humanoidRootPart then return end

    local targetPos = targetRoot.Position
    local lookVector = (targetPos - humanoidRootPart.Position).Unit
    Camera.CFrame = CFrame.new(Camera.CFrame.Position, humanoidRootPart.Position + lookVector * 100)
end

-- Активация аимбота по клавише R
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == settings.AimKey then
        local target = getClosestEnemy()
        if target then
            aimAt(target)
        end
    end
end)

-- ===== ГОРЯЧАЯ КЛАВИША Insert ДЛЯ ВКЛЮЧЕНИЯ/ВЫКЛЮЧЕНИЯ СКРИПТА =====
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        settings.ScriptEnabled = not settings.ScriptEnabled
        -- Обновим состояние кнопки в меню (найдём её)
        for _, child in pairs(mainFrame:GetDescendants()) do
            if child:IsA("TextButton") and child.Parent and child.Parent:FindFirstChild("TextLabel") and child.Parent.TextLabel.Text == "Скрипт" then
                child.BackgroundColor3 = settings.ScriptEnabled and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 0, 0)
                child.Text = settings.ScriptEnabled and "ON" or "OFF"
                break
            end
        end
        if not settings.ScriptEnabled then
            crosshair.Visible = false
        end
    end
end)

-- ===== ДОБАВЛЕНИЕ / УДАЛЕНИЕ ИГРОКОВ =====
local function addPlayer(player)
    if player == localPlayer then return end
    if espObjects[player] then return end
    espObjects[player] = createEspObject(player)
end

for _, player in pairs(Players:GetPlayers()) do
    addPlayer(player)
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(function(player)
    if espObjects[player] then
        local obj = espObjects[player]
        obj.Box:Remove()
        obj.Line:Remove()
        obj.Name:Remove()
        obj.Health:Remove()
        obj.Distance:Remove()
        espObjects[player] = nil
    end
end)

-- ===== ОБНОВЛЕНИЕ КАЖДЫЙ КАДР =====
RunService.Heartbeat:Connect(function()
    if localPlayer.Character then
        humanoidRootPart = localPlayer.Character:FindFirstChild("HumanoidRootPart")
    else
        humanoidRootPart = nil
    end
    updateESP()
    updateCrosshair()
end)

-- Обновление при смене персонажа
localPlayer.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoidRootPart = newChar:FindFirstChild("HumanoidRootPart")
end)
