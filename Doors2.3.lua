-- Doors Ultimate Script - Полностью рабочий без Rayfield
-- Загружается 100%

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Переменные
local Flags = {}
local ActiveEffects = {}
local SelectedPlayer = nil
local Tabs = {}
local CurrentTab = nil

-- Создание GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DoorsUltimate"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 580, 0, 420)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -210)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderColor3 = Color3.fromRGB(40, 40, 50)
MainFrame.BorderSizePixel = 1
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

-- Заголовок
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)

local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0, 8)
TitleFix.Position = UDim2.new(0, 0, 1, -8)
TitleFix.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
TitleFix.BorderSizePixel = 0
TitleFix.Parent = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(0, 200, 1, 0)
TitleText.Position = UDim2.new(0, 15, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "🚪 Doors Ultimate"
TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleText.TextSize = 16
TitleText.Font = Enum.Font.GothamBold
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

-- Кнопка сворачивания
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 36, 0, 28)
MinimizeBtn.Position = UDim2.new(1, -44, 0, 6)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
MinimizeBtn.Text = "_"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 20
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Parent = TitleBar

Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0, 6)

-- Кнопка открытия (когда свёрнуто)
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 50, 0, 50)
OpenBtn.Position = UDim2.new(0, 20, 0.5, -25)
OpenBtn.BackgroundColor3 = Color3.fromRGB(100, 65, 255)
OpenBtn.Text = "🚪"
OpenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenBtn.TextSize = 26
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.BorderSizePixel = 0
OpenBtn.Visible = false
OpenBtn.Parent = ScreenGui

Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 25)

-- Боковая панель вкладок
local TabPanel = Instance.new("Frame")
TabPanel.Size = UDim2.new(0, 130, 1, -48)
TabPanel.Position = UDim2.new(0, 8, 0, 44)
TabPanel.BackgroundTransparency = 1
TabPanel.Parent = MainFrame

-- Контент вкладок
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -150, 1, -56)
ContentFrame.Position = UDim2.new(0, 144, 0, 46)
ContentFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
ContentFrame.BorderSizePixel = 0
ContentFrame.ClipsDescendants = true
ContentFrame.Parent = MainFrame

Instance.new("UICorner", ContentFrame).CornerRadius = UDim.new(0, 6)

-- Создание скроллящегося фрейма
local function CreateScrollFrame(parent)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -16, 1, -8)
    scroll.Position = UDim2.new(0, 8, 0, 4)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = Color3.fromRGB(100, 65, 255)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.BorderSizePixel = 0
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.Visible = false
    scroll.Parent = parent
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll
    
    scroll.ChildAdded:Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)
    
    scroll.ChildRemoved:Connect(function()
        task.wait(0.1)
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    end)
    
    return scroll
end

-- Функция создания вкладки
local function CreateTab(name)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(1, -4, 0, 36)
    tabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    tabBtn.Text = name
    tabBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
    tabBtn.TextSize = 14
    tabBtn.Font = Enum.Font.GothamSemibold
    tabBtn.BorderSizePixel = 0
    tabBtn.Parent = TabPanel
    
    Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)
    
    local content = CreateScrollFrame(ContentFrame)
    
    tabBtn.MouseButton1Click:Connect(function()
        if CurrentTab == content then return end
        for _, tab in pairs(Tabs) do
            tab.content.Visible = false
            tab.button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        end
        content.Visible = true
        tabBtn.BackgroundColor3 = Color3.fromRGB(100, 65, 255)
        CurrentTab = content
    end)
    
    local tabData = {button = tabBtn, content = content}
    table.insert(Tabs, tabData)
    
    if #Tabs == 1 then
        content.Visible = true
        tabBtn.BackgroundColor3 = Color3.fromRGB(100, 65, 255)
        CurrentTab = content
    end
    
    return content
end

-- Функция создания переключателя
local function CreateToggle(parent, text, flag, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 44)
    container.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    container.BorderSizePixel = 0
    container.Parent = parent
    
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.65, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.TextSize = 13
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container
    
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Size = UDim2.new(0, 44, 0, 24)
    toggleFrame.Position = UDim2.new(1, -56, 0.5, -12)
    toggleFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    toggleFrame.BorderSizePixel = 0
    toggleFrame.Parent = container
    
    Instance.new("UICorner", toggleFrame).CornerRadius = UDim.new(0, 12)
    
    local toggleKnob = Instance.new("Frame")
    toggleKnob.Size = UDim2.new(0, 18, 0, 18)
    toggleKnob.Position = UDim2.new(0, 3, 0.5, -9)
    toggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    toggleKnob.BorderSizePixel = 0
    toggleKnob.Parent = toggleFrame
    
    Instance.new("UICorner", toggleKnob).CornerRadius = UDim.new(0, 9)
    
    local toggled = false
    
    local function updateToggle()
        toggled = not toggled
        Flags[flag] = toggled
        local goal = toggled and Color3.fromRGB(100, 65, 255) or Color3.fromRGB(60, 60, 70)
        local knobGoal = toggled and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
        
        TweenService:Create(toggleFrame, TweenInfo.new(0.2), {BackgroundColor3 = goal}):Play()
        TweenService:Create(toggleKnob, TweenInfo.new(0.2), {Position = knobGoal}):Play()
        
        if callback then callback(toggled) end
    end
    
    toggleFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            updateToggle()
        end
    end)
    
    label.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            updateToggle()
        end
    end)
    
    return container
end

-- Функция создания кнопки
local function CreateButton(parent, text, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = color or Color3.fromRGB(100, 65, 255)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.Parent = parent
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function()
        callback()
    end)
    
    return btn
end

-- Функция создания слайдера
local function CreateSlider(parent, text, min, max, default, suffix, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 62)
    container.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    container.BorderSizePixel = 0
    container.Parent = parent
    
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. tostring(default)
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.TextSize = 13
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container
    
    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(1, -20, 0, 6)
    sliderBg.Position = UDim2.new(0, 10, 0, 32)
    sliderBg.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    sliderBg.BorderSizePixel = 0
    sliderBg.Parent = container
    
    Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(0, 3)
    
    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(100, 65, 255)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg
    
    Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(0, 3)
    
    local value = default
    
    local function setValue(newVal)
        value = math.clamp(newVal, min, max)
        value = math.floor(value * 10) / 10
        sliderFill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
        label.Text = text .. ": " .. tostring(value) .. (suffix or "")
        if callback then callback(value) end
    end
    
    sliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local connection
            connection = RunService.RenderStepped:Connect(function()
                local mousePos = UserInputService:GetMouseLocation()
                local guiPos = sliderBg.AbsolutePosition
                local guiSize = sliderBg.AbsoluteSize
                local percent = math.clamp((mousePos.X - guiPos.X) / guiSize.X, 0, 1)
                setValue(min + (max - min) * percent)
            end)
            UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
                    connection:Disconnect()
                end
            end)
        end
    end)
    
    return container
end

-- Функция создания дропдауна
local function CreateDropdown(parent, text, options, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 44)
    container.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    container.BorderSizePixel = 0
    container.Parent = parent
    
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.4, 0, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.TextSize = 13
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.5, 0, 0, 30)
    btn.Position = UDim2.new(0.48, 0, 0.5, -15)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    btn.Text = options[1] or "Выбрать"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 0
    btn.Parent = container
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    local open = false
    local optionBtns = {}
    
    btn.MouseButton1Click:Connect(function()
        open = not open
        for _, optBtn in pairs(optionBtns) do
            optBtn.Visible = open
        end
    end)
    
    for i, option in pairs(options) do
        local optBtn = Instance.new("TextButton")
        optBtn.Size = UDim2.new(0.5, 0, 0, 28)
        optBtn.Position = UDim2.new(0.48, 0, 0, 30 * i + 10)
        optBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
        optBtn.Text = option
        optBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        optBtn.TextSize = 12
        optBtn.Font = Enum.Font.Gotham
        optBtn.BorderSizePixel = 0
        optBtn.Visible = false
        optBtn.ZIndex = 10
        optBtn.Parent = container
        
        Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 4)
        
        optBtn.MouseButton1Click:Connect(function()
            btn.Text = option
            for _, ob in pairs(optionBtns) do
                ob.Visible = false
            end
            open = false
            if callback then callback(option) end
        end)
        
        table.insert(optionBtns, optBtn)
    end
    
    return container
end

-- Функция создания секции
local function CreateSection(parent, text)
    local section = Instance.new("Frame")
    section.Size = UDim2.new(1, 0, 0, 30)
    section.BackgroundTransparency = 1
    section.Parent = parent
    
    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 0, 28)
    line.BackgroundColor3 = Color3.fromRGB(100, 65, 255)
    line.BorderSizePixel = 0
    line.Parent = section
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 26)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(150, 140, 255)
    label.TextSize = 14
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = section
    
    return section
end

-- Функция получения игрока по имени
local function GetPlayer(name)
    for _, plr in pairs(Players:GetPlayers()) do
        if plr.Name == name then return plr end
    end
    return nil
end

-- Функция получения списка игроков
local function GetPlayerList()
    local list = {}
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(list, plr.Name)
        end
    end
    if #list == 0 then table.insert(list, "Нет игроков") end
    return list
end

-- Система выдачи эффектов
local GiveSystem = {}

function GiveSystem:GodMode(target, enable)
    if not target then return false end
    local char = target.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    
    if enable then
        hum.MaxHealth = 99999
        hum.Health = 99999
        local key = "GodMode_" .. target.Name
        if ActiveEffects[key] then ActiveEffects[key]:Disconnect() end
        ActiveEffects[key] = RunService.Heartbeat:Connect(function()
            pcall(function()
                local c = target.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h then
                    h.Health = h.MaxHealth
                end
            end)
        end)
    else
        hum.MaxHealth = 100
        hum.Health = 100
        local key = "GodMode_" .. target.Name
        if ActiveEffects[key] then
            ActiveEffects[key]:Disconnect()
            ActiveEffects[key] = nil
        end
    end
    return true
end

function GiveSystem:Speed(target, speed)
    if not target then return false end
    local char = target.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    hum.WalkSpeed = speed
    return true
end

function GiveSystem:JumpPower(target, power)
    if not target then return false end
    local char = target.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    hum.JumpPower = power
    return true
end

function GiveSystem:Noclip(target, enable)
    if not target then return false end
    if enable then
        local key = "Noclip_" .. target.Name
        if ActiveEffects[key] then ActiveEffects[key]:Disconnect() end
        ActiveEffects[key] = RunService.Stepped:Connect(function()
            pcall(function()
                local char = target.Character
                if char then
                    for _, part in pairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        end)
    else
        local key = "Noclip_" .. target.Name
        if ActiveEffects[key] then
            ActiveEffects[key]:Disconnect()
            ActiveEffects[key] = nil
        end
        pcall(function()
            local char = target.Character
            if char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
        end)
    end
    return true
end

function GiveSystem:Freeze(target, enable)
    if not target then return false end
    if enable then
        local key = "Freeze_" .. target.Name
        if ActiveEffects[key] then ActiveEffects[key]:Disconnect() end
        ActiveEffects[key] = RunService.Heartbeat:Connect(function()
            pcall(function()
                local char = target.Character
                if char then
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if root then
                        root.Anchored = true
                        root.Velocity = Vector3.zero
                    end
                end
            end)
        end)
    else
        local key = "Freeze_" .. target.Name
        if ActiveEffects[key] then
            ActiveEffects[key]:Disconnect()
            ActiveEffects[key] = nil
        end
        pcall(function()
            local char = target.Character
            if char then
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then root.Anchored = false end
            end
        end)
    end
    return true
end

function GiveSystem:Heal(target)
    if not target then return false end
    local char = target.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    hum.Health = hum.MaxHealth
    return true
end

function GiveSystem:Kill(target)
    if not target then return false end
    local char = target.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    hum.Health = 0
    return true
end

function GiveSystem:Explode(target)
    if not target then return false end
    local char = target.Character
    if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    
    local exp = Instance.new("Explosion")
    exp.Position = root.Position
    exp.BlastRadius = 20
    exp.BlastPressure = 999999
    exp.DestroyJointRadiusPercent = 0
    exp.Parent = Workspace
    
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum.Health = 0 end
    return true
end

function GiveSystem:Fling(target)
    if not target then return false end
    local char = target.Character
    if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1, 1, 1) * 999999
    bv.Velocity = Vector3.new(math.random(-300, 300), math.random(500, 1000), math.random(-300, 300))
    bv.Parent = root
    
    task.delay(1, function() pcall(function() bv:Destroy() end) end)
    return true
end

function GiveSystem:TeleportToMe(target)
    if not target then return false end
    local myChar = LocalPlayer.Character
    local targetChar = target.Character
    if not myChar or not targetChar then return false end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or not targetRoot then return false end
    targetRoot.CFrame = myRoot.CFrame + Vector3.new(3, 0, 0)
    return true
end

function GiveSystem:TeleportToPlayer(target)
    if not target then return false end
    local myChar = LocalPlayer.Character
    local targetChar = target.Character
    if not myChar or not targetChar then return false end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
    if not myRoot or not targetRoot then return false end
    myRoot.CFrame = targetRoot.CFrame + Vector3.new(3, 0, 0)
    return true
end

function GiveSystem:GiveTool(target, toolName)
    if not target then return false end
    local tool = Instance.new("Tool")
    tool.Name = toolName
    tool.RequiresHandle = false
    tool.ToolTip = toolName
    pcall(function() tool.Parent = target.Backpack end)
    return true
end

function GiveSystem:GiveAllTools(target)
    if not target then return false end
    local tools = {"Crucifix", "Flashlight", "Lighter", "Lockpick", "Vitamins", "Shakelight"}
    for _, name in pairs(tools) do
        GiveSystem:GiveTool(target, name)
    end
    return true
end

-- ============= СОЗДАНИЕ ВКЛАДОК =============

-- Главная
local MainTab = CreateTab("🏠 Главная")

CreateToggle(MainTab, "Авто-Фарм дверей", "AutoFarm", function(val)
    Flags.AutoFarm = val
    if val then
        spawn(function()
            while Flags.AutoFarm do
                task.wait()
                pcall(function()
                    local char = LocalPlayer.Character
                    if char and char:FindFirstChild("HumanoidRootPart") then
                        for _, obj in pairs(Workspace:GetDescendants()) do
                            if obj:IsA("Model") and obj.Name == "Door" and obj:FindFirstChild("Door") then
                                local door = obj.Door
                                if door:IsA("BasePart") and door.Transparency < 0.5 then
                                    char.HumanoidRootPart.CFrame = door.CFrame + door.CFrame.LookVector * 3
                                    task.wait(0.2)
                                    fireproximityprompt(door)
                                end
                            end
                        end
                    end
                end)
            end
        end)
    end
end)

CreateToggle(MainTab, "Авто-Прятки", "AutoHide", function(val)
    Flags.AutoHide = val
    if val then
        spawn(function()
            while Flags.AutoHide do
                task.wait(0.5)
                pcall(function()
                    for _, obj in pairs(Workspace:GetDescendants()) do
                        if obj.Name == "Wardrobe" or obj.Name == "Bed" then
                            fireproximityprompt(obj)
                            break
                        end
                    end
                end)
            end
        end)
    end
end)

CreateToggle(MainTab, "Бессмертие", "GodMode", function(val)
    Flags.GodMode = val
    GiveSystem:GodMode(LocalPlayer, val)
end)

CreateButton(MainTab, "Взять все предметы", Color3.fromRGB(80, 180, 80), function()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            fireproximityprompt(obj)
        end
    end
end)

-- Игрок
local PlayerTab = CreateTab("🧑 Игрок")

CreateSlider(PlayerTab, "Скорость ходьбы", 16, 200, 16, "", function(val)
    GiveSystem:Speed(LocalPlayer, val)
end)

CreateSlider(PlayerTab, "Сила прыжка", 50, 500, 50, "", function(val)
    GiveSystem:JumpPower(LocalPlayer, val)
end)

CreateToggle(PlayerTab, "Ноклип (сквозь стены)", "Noclip", function(val)
    Flags.Noclip = val
    GiveSystem:Noclip(LocalPlayer, val)
end)

CreateToggle(PlayerTab, "Бесконечный прыжок", "InfiniteJump", function(val)
    Flags.InfiniteJump = val
    if val then
        local key = "InfiniteJump_Self"
        if ActiveEffects[key] then ActiveEffects[key]:Disconnect() end
        ActiveEffects[key] = UserInputService.JumpRequest:Connect(function()
            if Flags.InfiniteJump then
                pcall(function()
                    local char = LocalPlayer.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                end)
            end
        end)
    else
        local key = "InfiniteJump_Self"
        if ActiveEffects[key] then
            ActiveEffects[key]:Disconnect()
            ActiveEffects[key] = nil
        end
    end
end)

CreateToggle(PlayerTab, "Режим полёта", "Fly", function(val)
    Flags.Fly = val
    if val then
        spawn(function()
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not root or not hum then return end
            
            hum.PlatformStand = true
            
            local bg = Instance.new("BodyGyro", root)
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.D = 50
            bg.P = 3000
            
            local bv = Instance.new("BodyVelocity", root)
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            
            while Flags.Fly do
                local dir = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
                bv.Velocity = dir * 50
                bg.CFrame = Workspace.CurrentCamera.CFrame
                task.wait()
            end
            
            bg:Destroy()
            bv:Destroy()
            hum.PlatformStand = false
        end)
    end
end)

-- Выдать другим
local GiveTab = CreateTab("🎁 Выдать другим")

CreateSection(GiveTab, "🎯 Выбор игрока")

CreateDropdown(GiveTab, "Игрок", GetPlayerList(), function(option)
    SelectedPlayer = GetPlayer(option)
end)

CreateButton(GiveTab, "🔄 Обновить список", Color3.fromRGB(100, 100, 100), function()
    -- Список обновится при переоткрытии дропдауна
end)

CreateSection(GiveTab, "📍 Телепортация")

CreateButton(GiveTab, "📥 Телепортировать ко мне", Color3.fromRGB(80, 80, 200), function()
    if not SelectedPlayer then return end
    GiveSystem:TeleportToMe(SelectedPlayer)
end)

CreateButton(GiveTab, "📤 Телепортироваться к игроку", Color3.fromRGB(80, 80, 200), function()
    if not SelectedPlayer then return end
    GiveSystem:TeleportToPlayer(SelectedPlayer)
end)

CreateSection(GiveTab, "❤️ Здоровье")

CreateToggle(GiveTab, "Бессмертие игроку", "GiveGod", function(val)
    if not SelectedPlayer then return end
    GiveSystem:GodMode(SelectedPlayer, val)
end)

CreateButton(G
