-- Убедимся, что скрипт выполняется локально
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Удаляем старое меню, если оно было
if PlayerGui:FindFirstChild("MobileScriptHub") then
    PlayerGui.MobileScriptHub:Destroy()
end

-- Создание главного GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MobileScriptHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- Кнопка открытия/закрытия меню (плавающая на экране)
local OpenButton = Instance.new("TextButton")
OpenButton.Size = UDim2.new(0, 50, 0, 50)
OpenButton.Position = UDim2.new(0, 20, 0, 100)
OpenButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
OpenButton.BorderColor3 = Color3.fromRGB(0, 255, 255)
OpenButton.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenButton.Text = "MENU"
OpenButton.TextSize = 12
OpenButton.Font = Enum.Font.SourceSansBold
OpenButton.Parent = ScreenGui

local OpenButtonCorner = Instance.new("UICorner")
OpenButtonCorner.CornerRadius = UDim.new(0, 10)
OpenButtonCorner.Parent = OpenButton

-- Главное окно меню
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 320)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderColor3 = Color3.fromRGB(50, 50, 50)
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Draggable = true -- Можно двигать пальцем по экрану
MainFrame.Parent = ScreenGui

local MainFrameCorner = Instance.new("UICorner")
MainFrameCorner.CornerRadius = UDim.new(0, 12)
MainFrameCorner.Parent = MainFrame

-- Заголовок меню
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Title.TextColor3 = Color3.fromRGB(0, 255, 255)
Title.Text = "MOBILE HUB"
Title.TextSize = 16
Title.Font = Enum.Font.SourceSansBold
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = Title

-- Кнопка закрытия внутри меню
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Text = "X"
CloseButton.TextSize = 14
CloseButton.Font = Enum.Font.SourceSansBold
CloseButton.Parent = MainFrame

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseButton

-- Контейнер для кнопок функций
local UIListLayout = Instance.new("UIListLayout")
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 10)
UIListLayout.Parent = MainFrame

-- Отступ сверху для списка
local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingTop = UDim.new(0, 50)
UIPadding.Parent = MainFrame

-- Функция создания красивой кнопки-переключателя
local function createToggle(name, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 230, 0, 38)
    Btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Text = name .. ": OFF"
    Btn.TextSize = 14
    Btn.Font = Enum.Font.SourceSansSemibold
    Btn.Parent = MainFrame

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Btn

    local toggled = false
    Btn.MouseButton1Click:Connect(function()
        toggled = not toggled
        if toggled then
            Btn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            Btn.Text = name .. ": ON"
        else
            Btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            Btn.Text = name .. ": OFF"
        end
        callback(toggled)
    end)
end

-- Логика открытия/закрытия
OpenButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

CloseButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- ПЕРЕМЕННЫЕ ФУНКЦИЙ
local noclipEnabled = false
local espEnabled = false
local flyEnabled = false
local speedEnabled = false
local jumpEnabled = false

local highlights = {}

-- 1. NO CLIP (Хождение сквозь стены)
RunService.Stepped:Connect(function()
    if noclipEnabled and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

createToggle("Noclip", function(state)
    noclipEnabled = state
end)

-- 2. ESP (Подсветка игроков через стены)
RunService.RenderStepped:Connect(function()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if espEnabled then
                if player.Character and not highlights[player] then
                    local hl = Instance.new("Highlight")
                    hl.FillColor = Color3.fromRGB(255, 0, 0)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.Parent = player.Character
                    highlights[player] = hl
                end
            else
                if highlights[player] then
                    highlights[player]:Destroy()
                    highlights[player] = nil
                end
            end
        end
    end
end)

createToggle("ESP", function(state)
    espEnabled = state
    if not state then
        for _, hl in pairs(highlights) do
            hl:Destroy()
        end
        highlights = {}
    end
end)

-- 3. SPEED (Большая скорость)
RunService.Heartbeat:Connect(function()
    if speedEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 100
    elseif LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and not speedEnabled then
        if LocalPlayer.Character.Humanoid.WalkSpeed == 100 then
            LocalPlayer.Character.Humanoid.WalkSpeed = 16
        end
    end
end)

createToggle("Super Speed", function(state)
    speedEnabled = state
end)

-- 4. HIGH JUMP (Высокий прыжок)
RunService.Heartbeat:Connect(function()
    if jumpEnabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = 150
    elseif LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and not jumpEnabled then
        if LocalPlayer.Character.Humanoid.JumpPower == 150 then
            LocalPlayer.Character.Humanoid.JumpPower = 50
        end
    end
end)

createToggle("High Jump", function(state)
    jumpEnabled = state
end)

-- 5. FLY (Полет по направлению камеры)
local bodyVel, bodyGyro

createToggle("Fly", function(state)
    flyEnabled = state
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    if flyEnabled then
        bodyVel = Instance.new("BodyVelocity")
        bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bodyVel.Velocity = Vector3.new(0, 0, 0)
        bodyVel.Parent = char.HumanoidRootPart

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        bodyGyro.CFrame = char.HumanoidRootPart.CFrame
        bodyGyro.Parent = char.HumanoidRootPart

        task.spawn(function()
            while flyEnabled and char and char.Parent do
                local cam = workspace.CurrentCamera
                bodyGyro.CFrame = cam.CFrame
                bodyVel.Velocity = cam.CFrame.LookVector * 50
                task.wait()
            end
        end)
    else
        if bodyVel then bodyVel:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
    end
end)
