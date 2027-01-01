-- FASTGRAB + FROSTHUB GUI

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local enabled = true
local grabbed = 0

local promptCD = {}
local clickCD = {}
local touchCD = {}

-- =====================================================
-- GUI
-- =====================================================

local oldGui = nil

pcall(function()
    local parent = gethui()
    oldGui = parent:FindFirstChild("FrostHubFastGrab")
    if oldGui then oldGui:Destroy() end
end)

local guiParent

pcall(function()
    guiParent = gethui()
end)

if not guiParent then
    guiParent = LP:WaitForChild("PlayerGui")
end

local gui = Instance.new("ScreenGui")
gui.Name = "FrostHubFastGrab"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.Parent = guiParent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(320, 210)
frame.Position = UDim2.new(0.5, -160, 0.5, -105)
frame.BackgroundColor3 = Color3.fromRGB(12, 17, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 190, 255)
stroke.Thickness = 1.5
stroke.Transparency = 0.1
stroke.Parent = frame

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 20, 45)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(15, 35, 65)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 25, 65))
})
gradient.Rotation = 35
gradient.Parent = frame

-- Górny pasek

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 43)
header.BackgroundColor3 = Color3.fromRGB(20, 65, 105)
header.BackgroundTransparency = 0.25
header.BorderSizePixel = 0
header.Parent = frame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 12)
headerCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 1, 0)
title.Position = UDim2.fromOffset(15, 0)
title.BackgroundTransparency = 1
title.Text = "❄  FROSTHUB  |  FASTGRAB"
title.TextColor3 = Color3.fromRGB(220, 245, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(30, 30)
closeButton.Position = UDim2.new(1, -38, 0, 6)
closeButton.BackgroundColor3 = Color3.fromRGB(180, 55, 75)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 14
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = header

Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 7)

closeButton.MouseButton1Click:Connect(function()
    gui.Enabled = false
end)

-- Podtytuł

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -30, 0, 23)
subtitle.Position = UDim2.fromOffset(15, 51)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Automatyczne zbieranie przedmiotów"
subtitle.TextColor3 = Color3.fromRGB(145, 190, 220)
subtitle.TextSize = 11
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = frame

-- Status

local statusBox = Instance.new("Frame")
statusBox.Size = UDim2.new(1, -30, 0, 43)
statusBox.Position = UDim2.fromOffset(15, 80)
statusBox.BackgroundColor3 = Color3.fromRGB(20, 35, 55)
statusBox.BackgroundTransparency = 0.1
statusBox.BorderSizePixel = 0
statusBox.Parent = frame

Instance.new("UICorner", statusBox).CornerRadius = UDim.new(0, 8)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.5, 0, 1, 0)
statusLabel.Position = UDim2.fromOffset(12, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "STATUS: ON"
statusLabel.TextColor3 = Color3.fromRGB(80, 255, 160)
statusLabel.TextSize = 12
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = statusBox

local countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(0.5, -12, 1, 0)
countLabel.Position = UDim2.new(0.5, 0, 0, 0)
countLabel.BackgroundTransparency = 1
countLabel.Text = "Akcje: 0"
countLabel.TextColor3 = Color3.fromRGB(220, 235, 255)
countLabel.TextSize = 12
countLabel.Font = Enum.Font.GothamBold
countLabel.TextXAlignment = Enum.TextXAlignment.Right
countLabel.Parent = statusBox

-- Przycisk ON/OFF

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(1, -30, 0, 36)
toggleButton.Position = UDim2.fromOffset(15, 135)
toggleButton.BackgroundColor3 = Color3.fromRGB(25, 135, 195)
toggleButton.Text = "WYŁĄCZ FASTGRAB"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.TextSize = 12
toggleButton.Font = Enum.Font.GothamBold
toggleButton.BorderSizePixel = 0
toggleButton.Parent = frame

Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(0, 8)

local updateUI

updateUI = function()
    statusLabel.Text = enabled and "STATUS: ON" or "STATUS: OFF"
    statusLabel.TextColor3 = enabled
        and Color3.fromRGB(80, 255, 160)
        or Color3.fromRGB(255, 100, 110)

    toggleButton.Text = enabled and "WYŁĄCZ FASTGRAB" or "WŁĄCZ FASTGRAB"
    toggleButton.BackgroundColor3 = enabled
        and Color3.fromRGB(25, 135, 195)
        or Color3.fromRGB(45, 145, 90)

    countLabel.Text = "Akcje: " .. tostring(grabbed)
end

local function toggleFastGrab()
    enabled = not enabled
    updateUI()
    print("[FastGrab]", enabled and "ON" or "OFF")
end

toggleButton.MouseButton1Click:Connect(toggleFastGrab)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -30, 0, 18)
hint.Position = UDim2.fromOffset(15, 178)
hint.BackgroundTransparency = 1
hint.Text = "G - FastGrab     |     P - Ukryj / Pokaż GUI"
hint.TextColor3 = Color3.fromRGB(140, 180, 210)
hint.TextSize = 10
hint.Font = Enum.Font.Gotham
hint.Parent = frame

updateUI()

-- =====================================================
-- FASTGRAB
-- =====================================================

local function firePrompt(prompt)
    if not prompt or not prompt.Enabled then return end

    local now = tick()

    if promptCD[prompt] and now - promptCD[prompt] < 0.08 then
        return
    end

    promptCD[prompt] = now
    grabbed = grabbed + 1
    updateUI()

    pcall(function()
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = math.max(prompt.MaxActivationDistance, 50)
        prompt.RequiresLineOfSight = false
    end)

    pcall(function()
        local ok = pcall(function()
            prompt:InputHoldBegin()
            task.wait(0.01)
            prompt:InputHoldEnd()
        end)

        if not ok then
            pcall(function()
                prompt:Fire()
            end)
        end
    end)

    pcall(function()
        if firesignal then
            firesignal(prompt.PromptButtonHoldBegan)
            firesignal(prompt.PromptButtonHoldEnded)
        end
    end)
end

local function fireClick(det)
    if not det or not det.Enabled then return end

    local now = tick()

    if clickCD[det] and now - clickCD[det] < 0.08 then
        return
    end

    clickCD[det] = now
    grabbed = grabbed + 1
    updateUI()

    pcall(function()
        det.MaxActivationDistance = math.max(det.MaxActivationDistance, 50)
    end)

    pcall(function()
        if fireclickdetector then
            fireclickdetector(det)
        elseif getconnections then
            local conns = getconnections(det.MouseClick)

            for i = 1, #conns do
                local c = conns[i]

                if c.Function then
                    pcall(c.Function)
                end
            end
        end
    end)
end

local function fireTouch(part, root)
    if not part or not root then return end

    local now = tick()

    if touchCD[part] and now - touchCD[part] < 0.1 then
        return
    end

    touchCD[part] = now
    grabbed = grabbed + 1
    updateUI()

    pcall(function()
        if firetouchinterest then
            firetouchinterest(root, part, 0)
            firetouchinterest(root, part, 1)
        end
    end)
end

local function scan()
    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local myPos = root.Position
    local list = WS:GetDescendants()

    for i = 1, #list do
        local obj = list[i]

        local isP = false
        pcall(function()
            isP = obj:IsA("ProximityPrompt")
        end)

        if isP then
            local par = obj.Parent
            local dist = 999

            pcall(function()
                if par and par:IsA("BasePart") then
                    dist = (par.Position - myPos).Magnitude
                end
            end)

            if dist <= 50 then
                firePrompt(obj)
            end
        else
            local isC = false

            pcall(function()
                isC = obj:IsA("ClickDetector")
            end)

            if isC then
                local par = obj.Parent
                local dist = 999

                pcall(function()
                    if par and par:IsA("BasePart") then
                        dist = (par.Position - myPos).Magnitude
                    end
                end)

                if dist <= 50 then
                    fireClick(obj)
                end
            else
                local isT = false

                pcall(function()
                    isT = obj:IsA("TouchTransmitter")
                end)

                if isT then
                    local par = obj.Parent
                    local dist = 999

                    pcall(function()
                        if par and par:IsA("BasePart") then
                            dist = (par.Position - myPos).Magnitude
                        end
                    end)

                    if dist <= 12 then
                        fireTouch(par, root)
                    end
                end
            end
        end
    end
end

-- Nowe obiekty

WS.DescendantAdded:Connect(function(obj)
    task.defer(function()
        if not enabled then return end

        pcall(function()
            if obj:IsA("ProximityPrompt") then
                obj.HoldDuration = 0
                obj.MaxActivationDistance = math.max(obj.MaxActivationDistance, 50)
                obj.RequiresLineOfSight = false
                firePrompt(obj)

            elseif obj:IsA("ClickDetector") then
                fireClick(obj)
            end
        end)
    end)
end)

-- Skanowanie

task.spawn(function()
    while task.wait(0.02) do
        if enabled then
            pcall(scan)
        end
    end
end)

-- =====================================================
-- KLAWISZE
-- =====================================================

UIS.InputBegan:Connect(function(inp, gp)
    if gp or UIS:GetFocusedTextBox() then return end

    if inp.KeyCode == Enum.KeyCode.G then
        toggleFastGrab()

    elseif inp.KeyCode == Enum.KeyCode.P then
        gui.Enabled = not gui.Enabled
    end
end)

print("❄ FrostHub FastGrab loaded!")
print("G = ON/OFF | P = Hide/Show GUI")
