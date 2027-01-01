-- fastgrab.lua — test bez filtra, zbiera wszystko w promieniu 100 studów
print("✅ fastgrab.lua test start")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local enabled = true
local grabbed = 0
local promptCD = {}
local clickCD = {}
local touchCD = {}
local lastScanReport = 0

local function firePrompt(prompt)
    if not prompt or not prompt.Enabled then return end
    local now = tick()
    if promptCD[prompt] and now - promptCD[prompt] < 0.1 then return end
    promptCD[prompt] = now
    grabbed = grabbed + 1

    pcall(function()
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 200
        prompt.RequiresLineOfSight = false
        prompt.Enabled = true
    end)

    pcall(function() prompt:InputHoldBegin() end)
    task.delay(0.02, function() pcall(function() prompt:InputHoldEnd() end) end)
    task.delay(0.01, function() pcall(function() prompt:Fire() end) end)
    pcall(function()
        if firesignal then
            firesignal(prompt.PromptButtonHoldBegan)
            firesignal(prompt.PromptButtonHoldEnded)
        end
    end)
end

local function fireClick(det)
    if not det then return end
    local now = tick()
    if clickCD[det] and now - clickCD[det] < 0.1 then return end
    clickCD[det] = now
    grabbed = grabbed + 1
    pcall(function()
        det.MaxActivationDistance = 200
        det.Enabled = true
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
    local now = tick()
    if touchCD[part] and now - touchCD[part] < 0.1 then return end
    touchCD[part] = now
    grabbed = grabbed + 1
    pcall(function()
        if firetouchinterest then
            firetouchinterest(root, part, 0)
            firetouchinterest(root, part, 1)
        end
    end)
end

local function scan()
    if not enabled then return end
    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local myPos = root.Position

    local foundP, foundC, foundT = 0, 0, 0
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
            if dist <= 100 then
                foundP = foundP + 1
                firePrompt(obj)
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
                if dist <= 100 then
                    foundC = foundC + 1
                    fireClick(obj)
                end
            else
                local isT = false
                pcall(function() isT = obj:IsA("TouchTransmitter") end)
                if isT then
                    local par = obj.Parent
                    local dist = 999
                    pcall(function()
                        if par and par:IsA("BasePart") then
                            dist = (par.Position - myPos).Magnitude
                        end
                    end)
                    if dist <= 15 then
                        foundT = foundT + 1
                        fireTouch(par, root)
                    end
                end
            end
        end
    end

    if tick() - lastScanReport > 2 then
        lastScanReport = tick()
        if foundP > 0 or foundC > 0 or foundT > 0 then
            print(string.format("[FastGrab] prompts:%d clicks:%d touches:%d grabbed:%d", foundP, foundC, foundT, grabbed))
        end
    end
end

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

print("✅ fastgrab.lua TEST loaded — G = ON/OFF")
