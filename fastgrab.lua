-- fastgrab.lua — uniwersalny, sam wykrywa co robić
print("✅ fastgrab.lua START")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local enabled = true
local grabbed = 0
local lastReport = 0
local lastPromptFire = 0
local lastKeyE = 0
local promptCD = {}
local clickCD = {}
local touchCD = {}

local function report(str)
    if tick() - lastReport > 1 then
        lastReport = tick()
        print("[FastGrab] " .. str)
    end
end

local function firePrompt(prompt, part)
    if not prompt then return end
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

    -- 1. InputHoldBegin/End
    pcall(function() prompt:InputHoldBegin() end)
    task.delay(0.01, function()
        pcall(function() prompt:InputHoldEnd() end)
    end)

    -- 2. Fire
    task.delay(0.02, function()
        pcall(function() prompt:Fire() end)
    end)

    -- 3. firesignal
    task.delay(0.03, function()
        pcall(function()
            if firesignal then
                firesignal(prompt.PromptButtonHoldBegan)
                firesignal(prompt.PromptButtonHoldEnded)
            end
        end)
    end)

    -- 4. prawdziwy klawisz E (gdyby gra wymagała naciśnięcia)
    task.delay(0.05, function()
        local nowE = tick()
        if nowE - lastKeyE < 0.1 then return end
        lastKeyE = nowE
        pcall(function()
            VU:CaptureController()
            VU:SendKeyEvent(Enum.KeyCode.E, true)
            task.wait(0.02)
            VU:SendKeyEvent(Enum.KeyCode.E, false)
        end)
    end)

    -- 5. klik w stronę obiektu (mouse1)
    task.delay(0.06, function()
        if part then
            pcall(function()
                local cam = WS.CurrentCamera
                local sp, on = cam:WorldToViewportPoint(part.Position)
                if on then
                    VU:CaptureController()
                    VU:ClickButton1(Vector2.new(sp.X, sp.Y))
                end
            end)
        end
    end)
end

local function fireClick(det, part)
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
    -- plus klik w sam obiekt
    if part then
        task.delay(0.02, function()
            pcall(function()
                local cam = WS.CurrentCamera
                local sp, on = cam:WorldToViewportPoint(part.Position)
                if on then
                    VU:CaptureController()
                    VU:ClickButton1(Vector2.new(sp.X, sp.Y))
                end
            end)
        end)
    end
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
    local cam = WS.CurrentCamera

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
                firePrompt(obj, par)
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
                    fireClick(obj, par)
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

    report(string.format("prompts:%d clicks:%d touches:%d grabbed:%d", foundP, foundC, foundT, grabbed))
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

print("✅ fastgrab.lua READY — G = ON/OFF")
