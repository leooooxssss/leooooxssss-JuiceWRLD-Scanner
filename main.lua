
-- Juice WRLD LIVE Animation Scanner
-- Cliente / Roblox Luau
-- Compatible con pantallas móviles

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local GUI = Instance.new("ScreenGui")
GUI.Name = "JuiceWRLDScanner"
GUI.ResetOnSpawn = false

local success = pcall(function()
    GUI.Parent = CoreGui
end)

if not success then
    GUI.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 310, 0, 390)
Main.Position = UDim2.new(0.5, -155, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -45, 0, 40)
Title.Position = UDim2.new(0, 10, 0, 5)
Title.BackgroundTransparency = 1
Title.Text = "JUICE WRLD | LIVE SCANNER"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 15
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

local Close = Instance.new("TextButton")
Close.Size = UDim2.new(0, 30, 0, 30)
Close.Position = UDim2.new(1, -35, 0, 8)
Close.Text = "X"
Close.TextColor3 = Color3.new(1,1,1)
Close.BackgroundColor3 = Color3.fromRGB(170, 45, 45)
Close.Parent = Main

Close.MouseButton1Click:Connect(function()
    GUI:Destroy()
end)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -20, 0, 25)
Status.Position = UDim2.new(0, 10, 0, 45)
Status.BackgroundTransparency = 1
Status.Text = "● SCANNING..."
Status.TextColor3 = Color3.fromRGB(80, 255, 120)
Status.TextSize = 12
Status.Font = Enum.Font.Gotham
Status.Parent = Main

local List = Instance.new("ScrollingFrame")
List.Size = UDim2.new(1, -20, 1, -135)
List.Position = UDim2.new(0, 10, 0, 75)
List.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
List.BorderSizePixel = 0
List.ScrollBarThickness = 4
List.AutomaticCanvasSize = Enum.AutomaticSize.Y
List.CanvasSize = UDim2.new()
List.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 6)
Layout.Parent = List

local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 6)
Padding.PaddingLeft = UDim.new(0, 6)
Padding.PaddingRight = UDim.new(0, 6)
Padding.Parent = List

local Clear = Instance.new("TextButton")
Clear.Size = UDim2.new(0.47, 0, 0, 35)
Clear.Position = UDim2.new(0.02, 0, 1, -45)
Clear.Text = "CLEAR"
Clear.BackgroundColor3 = Color3.fromRGB(170, 45, 45)
Clear.TextColor3 = Color3.new(1,1,1)
Clear.Font = Enum.Font.GothamBold
Clear.Parent = Main

local CopyAll = Instance.new("TextButton")
CopyAll.Size = UDim2.new(0.47, 0, 0, 35)
CopyAll.Position = UDim2.new(0.51, 0, 1, -45)
CopyAll.Text = "COPY ALL"
CopyAll.BackgroundColor3 = Color3.fromRGB(40, 120, 210)
CopyAll.TextColor3 = Color3.new(1,1,1)
CopyAll.Font = Enum.Font.GothamBold
CopyAll.Parent = Main

local Found = {}
local Connections = {}
local Active = true

local function matches(name)
    name = string.lower(name or "")
    return string.find(name, "juice", 1, true)
        or string.find(name, "wrld", 1, true)
end

local function addAnimation(track, source)
    local animation = track.Animation
    if not animation then return end

    local name = animation.Name
    if not matches(name) then return end

    local id = animation.AnimationId
    if not id or id == "" or Found[id] then return end

    Found[id] = {
        Name = name,
        Source = source,
        ID = id
    }

    local Item = Instance.new("Frame")
    Item.Size = UDim2.new(1, -4, 0, 75)
    Item.BackgroundColor3 = Color3.fromRGB(43, 43, 52)
    Item.Parent = List

    local ItemCorner = Instance.new("UICorner")
    ItemCorner.CornerRadius = UDim.new(0, 7)
    ItemCorner.Parent = Item

    local Info = Instance.new("TextLabel")
    Info.Size = UDim2.new(1, -75, 1, 0)
    Info.Position = UDim2.new(0, 7, 0, 0)
    Info.BackgroundTransparency = 1
    Info.TextColor3 = Color3.new(1,1,1)
    Info.TextSize = 11
    Info.TextWrapped = true
    Info.TextXAlignment = Enum.TextXAlignment.Left
    Info.Font = Enum.Font.Gotham
    Info.Text = name .. "\nID: " .. id .. "\nSOURCE: " .. source
    Info.Parent = Item

    local Copy = Instance.new("TextButton")
    Copy.Size = UDim2.new(0, 58, 0, 30)
    Copy.Position = UDim2.new(1, -64, 0.5, -15)
    Copy.Text = "COPY"
    Copy.TextSize = 10
    Copy.BackgroundColor3 = Color3.fromRGB(40, 120, 210)
    Copy.TextColor3 = Color3.new(1,1,1)
    Copy.Parent = Item

    Copy.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(id)
            Copy.Text = "DONE"
        else
            Copy.Text = "NO API"
        end
    end)
end

local function scanAnimator(animator, source)
    if not animator:IsA("Animator") then return end

    local success, tracks = pcall(function()
        return animator:GetPlayingAnimationTracks()
    end)

    if not success then return end

    for _, track in ipairs(tracks) do
        pcall(function()
            addAnimation(track, source)
        end)
    end
end

local function scanModel(model)
    if not model:IsA("Model") then return end

    local source = model.Name
    local player = Players:GetPlayerFromCharacter(model)

    if player then
        source = "PLAYER: " .. player.Name
    else
        source = "NPC/MODEL: " .. source
    end

    for _, obj in ipairs(model:GetDescendants()) do
        if obj:IsA("Animator") then
            scanAnimator(obj, source)
        end
    end
end

Clear.MouseButton1Click:Connect(function()
    Found = {}

    for _, child in ipairs(List:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
end)

CopyAll.MouseButton1Click:Connect(function()
    local ids = {}

    for id in pairs(Found) do
        table.insert(ids, id)
    end

    table.sort(ids)

    if setclipboard then
        setclipboard(table.concat(ids, "\n"))
        CopyAll.Text = "COPIED!"
        task.delay(1.5, function()
            if CopyAll.Parent then
                CopyAll.Text = "COPY ALL"
            end
        end)
    end
end)

-- Escaneo de personajes y modelos accesibles
local function scanAll()
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character then
            scanModel(player.Character)
        end
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") then
            scanModel(obj)
        end
    end
end

task.spawn(function()
    while Active and GUI.Parent do
        scanAll()
        task.wait(1)
    end
end)

-- Arrastrar interfaz con mouse o pantalla táctil
local dragging = false
local dragStart, startPos

Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

print("[JUICE WRLD SCANNER] Started!")
