-- FASTGRAB + FROSTHUB GUI

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local enabled = true
local grabbed = 0
local lastGrab = 0

local promptCD = {}
local clickCD = {}
local touchCD = {}

local BRAINROT_WORDS = {
    "brainrot", "tralalero", "tralala", "bombardiro", "crocodilo",
    "tung", "sahur", "lirili", "larila", "bombombini", "gusini",
    "cappuccino", "assassino", "frigo", "camelo", "ballerina",
    "cacto", "hippopotamo", "patapim", "brr", "skibidi",
    "secret", "legendary", "mythic", "god",
}

local function isBrainrot(obj)
    if not obj then return false end
    local name = (obj.Name or ""):lower()
    for i = 1, #BRAINROT_WORDS do
        if name:find(BRAINROT_WORDS[i]) then return true end
    end
    local parent = obj.Parent
    for _ = 1, 4 do
        if not parent then break end
        local pn = (parent.Name or ""):lower()
        for i = 1, #BRAINROT_WORDS do
            if pn:find(BRAINROT_WORDS[i]) then return true end
        end
        parent = parent.Parent
    end
    local ok, hasAttr = pcall(function()
        return obj:GetAttribute("Brainrot") ~= nil
            or obj:GetAttribute("IsBrainrot") ~= nil
            or obj:GetAttribute("Rarity") ~= nil
    end)
    if ok and hasAttr then return true end
    local ok2, val = pcall(function()
        local v = obj:FindFirstChildWhichIsA("NumberValue", true)
        if v then return v.Value end
        return nil
    end)
    if ok2 and val and val > 0 then return true end
    return false
end

-- =====================================================
-- GUI (styl FrostHub)
-- =====================================================

pcall(function()
    local parent = gethui()
    local old = parent and parent:FindFirstChild("FrostHubFastGrab")
    if old then old:Destroy() end
    local old2 = LP and LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("FrostHubFastGrab")
    if old2 then old2:Destroy() end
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
frame.Size = UDim2.fromOffset(320, 215)
frame.Position = UDim2.new(0.5, -160, 0.5, -107)
frame.BackgroundColor3 = Color3.fromRGB(14, 16, 28)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(100, 140, 210)
stroke.Thickness = 1.5
stroke.Transparency = 0.2
stroke.Parent = frame

local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 18, 32)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(20, 30, 55)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 25, 65)),
})
grad.Rotation = 35
grad.Parent = frame

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(22, 28, 48)
header.BackgroundTransparency = 0.1
header.BorderSizePixel = 0
header.Parent = frame

local hc = Instance.new("UICorner")
hc.CornerRadius = UDim.new(0, 14)
hc.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Text = "❄  FROSTHUB  |  FASTGRAB"
title.TextColor3 = Color3.fromRGB(235, 242, 255)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(28, 28)
closeButton.Position = UDim2.new(1, -36, 0, 7)
closeButton.BackgroundColor3 = Color3.fromRGB(180, 55, 75)
closeButton.Text = "×"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.TextSize = 16
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = header
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 8)
closeButton.MouseButton1Click:Connect(function()
    gui.Enabled = false
end)

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -28, 0, 20)
subtitle.Position = UDim2.fromOffset(14, 49)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Szybkie zbieranie brainrotów"
subtitle.TextColor3 = Color3.fromRGB(145, 165, 205)
subtitle.TextSize = 11
subtitle.Font = Enum.Font.Gotham
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = frame

local statusBox = Instance.new("Frame")
statusBox.Size = UDim2.new(1, -28, 0, 40)
statusBox.Position = UDim2.fromOffset(14, 74)
statusBox.BackgroundColor3 = Color3.fromRGB(22, 30, 52)
statusBox.BackgroundTransparency = 0.1
statusBox.BorderSizePixel = 0
statusBox.Parent = frame
Instance.new("UICorner", statusBox).CornerRadius = UDim.new(0, 10)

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

local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(1, -28, 0, 34)
toggleButton.Position = UDim2.fromOffset(14, 124)
toggleButton.BackgroundColor3 = Color3.fromRGB(25, 135, 195)
toggleButton.Text = "WYŁĄCZ FASTGRAB"
toggleButton.TextColor3 = Color3.new(1, 1, 1)
toggleButton.TextSize = 12
toggleButton.Font = Enum.Font.GothamBold
toggleButton.BorderSizePixel = 0
toggleButton.Parent = frame
Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(0, 8)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -28, 0, 18)
hint.Position = UDim2.fromOffset(14, 170)
hint.BackgroundTransparency = 1
hint.Text = "G - FastGrab   |   P - Ukryj / Pokaż GUI"
hint.TextColor3 = Color3.fromRGB(140, 165, 205)
hint.TextSize = 10
hint.Font = Enum.Font.Gotham
hint.Parent = frame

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
updateUI()

-- =====================================================
-- FASTGRAB (brainroty, cooldown 0.15s)
-- =====================================================

local function firePrompt(prompt)
    if not prompt or not prompt.Enabled then return end
    if not isBrainrot(prompt) and not isBrainrot(prompt.Parent) then return end
    local now = tick()
    if promptCD[prompt] and now - promptCD[prompt] < 0.15 then return end
    promptCD[prompt] = now
    grabbed = grabbed + 1
    updateUI()

    pcall(function()
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = math.max(prompt.MaxActivationDistance, 60)
        prompt.RequiresLineOfSight = false
    end)

    pcall(function()
        prompt:InputHoldBegin()
    end)
    task.delay(0.03, function()
        pcall(function() prompt:InputHoldEnd() end)
    end)
    pcall(function()
        if firesignal then
            firesignal(prompt.PromptButtonHoldBegan)
        end
    end)
    task.delay(0.05, function()
        pcall(function()
            if firesignal then firesignal(prompt.PromptButtonHoldEnded) end
        end)
    end)
end

local function fireClick(det)
    if not det or not det.Enabled then return end
    if not isBrainrot(det) and not isBrainrot(det.Parent) then return end
    local now = tick()
    if clickCD[det] and now - clickCD[det] < 0.15 then return end
    clickCD[det] = now
    grabbed = grabbed + 1
    updateUI()
    pcall(function()
        det.MaxActivationDistance = math.max(det.MaxActivationDistance, 60)
    end)
    pcall(function()
        if fireclickdetector then
            fireclickdetector(det)
        elseif getconnections then
            local conns = getconnections(det.MouseClick)
            for i = 1, #conns do
                local c = conns[i]
                if c.Function then pcall(c.Function) end
            end
        end
    end)
end

local function fireTouch(part, root)
    if not part or not root then return end
    if not isBrainrot(part) then return end
    local now = tick()
    if touchCD[part] and now - touchCD[part] < 0.15 then return end
    touchCD[part] = now
    grabbed = grabbed + 1
    updateUI()
    pcall(function()
        if firetouchinterest then
            firetouchinterest(root, part, 0)
            task.wait(0.02)
            firetouchinterest(root, part, 1)
        end
    end)
end

local function scan()
    if not enabled then return end
    local now = tick()
    if now - lastGrab < 0.15 then return end
    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local myPos = root.Position

    local list = WS:GetDescendants()
    for i = 1, #list do
        local obj = list[i]

        local isP = false
        pcall(function() isP = obj:IsA("ProximityPrompt") end)
        if isP then
            local par = obj.Parent
            local dist = 999
            pcall(function()
                if par and par:IsA("BasePart") then
                    dist = (par.Position - myPos).Magnitude
                end
            end)
            if dist <= 60 then
                firePrompt(obj)
                lastGrab = tick()
                return
            end
        else
            local isT = false
            pcall(function()
                isT = obj:IsA("BasePart") and obj.Name:lower():find("pad")
            end)
            if isT then
                local dist = (obj.Position - myPos).Magnitude
                if dist <= 30 then
                    fireTouch(obj, root)
                    lastGrab = tick()
                    return
                end
            else
                local isC = false
                pcall(function() isC = obj:IsA("ClickDetector") end)
                if isC then
                    local par = obj.Parent
                    local dist = 999
                    pcall(function()
                        if par and par:IsA("BasePart") then
                            dist = (par.Position - myPos).Magnitude
                        end
                    end)
                    if dist <= 60 then
                        fireClick(obj)
                        lastGrab = tick()
                        return
                    end
                end
            end
        end
    end
end

WS.DescendantAdded:Connect(function(obj)
    task.defer(function()
        if not enabled then return end
        pcall(function()
            if obj:IsA("ProximityPrompt") and isBrainrot(obj) then
                obj.HoldDuration = 0
                obj.MaxActivationDistance = math.max(obj.MaxActivationDistance, 60)
                obj.RequiresLineOfSight = false
                firePrompt(obj)
            end
        end)
    end)
end)

task.spawn(function()
    while task.wait(0.05) do
        pcall(scan)
    end
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp or UIS:GetFocusedTextBox() then return end
    if inp.KeyCode == Enum.KeyCode.G then
        toggleFastGrab()
    elseif inp.KeyCode == Enum.KeyCode.P then
        gui.Enabled = not gui.Enabled
    end
end)

print("❄ FrostHub FastGrab loaded!")
print("G = ON/OFF | P = Hide/Show GUIE")
