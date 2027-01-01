-- fastgrab.lua — szybkie zbieranie TYLKO brainrotów
print("✅ fastgrab.lua start")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local enabled = true
local grabbed = 0
local lastGrab = 0

local promptCD = {}
local touchCD = {}
local clickCD = {}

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
    local p = obj.Parent
    for _ = 1, 4 do
        if not p then break end
        local pn = (p.Name or ""):lower()
        for i = 1, #BRAINROT_WORDS do
            if pn:find(BRAINROT_WORDS[i]) then return true end
        end
        p = p.Parent
    end
    local ok = pcall(function()
        return obj:GetAttribute("Brainrot") ~= nil
            or obj:GetAttribute("IsBrainrot") ~= nil
            or obj:GetAttribute("Rarity") ~= nil
    end)
    if ok and obj:GetAttribute("Brainrot") ~= nil then return true end
    if ok and obj:GetAttribute("IsBrainrot") ~= nil then return true end
    if ok and obj:GetAttribute("Rarity") ~= nil then return true end
    local ok2, val = pcall(function()
        local v = obj:FindFirstChildWhichIsA("NumberValue", true)
        if v then return v.Value end
        return nil
    end)
    if ok2 and val and val > 0 then return true end
    return false
end

local function firePrompt(prompt)
    if not prompt or not prompt.Enabled then return end
    if not isBrainrot(prompt) and not isBrainrot(prompt.Parent) then return end
    local now = tick()
    if promptCD[prompt] and now - promptCD[prompt] < 0.15 then return end
    promptCD[prompt] = now
    grabbed = grabbed + 1
    pcall(function()
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = math.max(prompt.MaxActivationDistance, 60)
        prompt.RequiresLineOfSight = false
    end)
    pcall(function() prompt:InputHoldBegin() end)
    task.delay(0.03, function() pcall(function() prompt:InputHoldEnd() end) end)
    pcall(function()
        if firesignal then firesignal(prompt.PromptButtonHoldBegan) end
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
            local isPad = false
            pcall(function()
                isPad = obj:IsA("BasePart") and obj.Name:lower():find("pad")
            end)
            if isPad then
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
        enabled = not enabled
        print("[FastGrab]", enabled and "ON" or "OFF", "grabbed:", grabbed)
    end
end)

print("✅ fastgrab.lua loaded — G = ON/OFF")
