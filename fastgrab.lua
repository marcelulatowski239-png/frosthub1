-- fastgrab.lua — Steal a Brainrot, prompty z AnimalPodiums
print("✅ fastgrab.lua SAB START")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local enabled = true
local grabbed = 0
local promptCD = {}
local lastReport = 0

local function report(str)
    if tick() - lastReport > 1 then
        lastReport = tick()
        print("[FastGrab] " .. str)
    end
end

local function getMyPos()
    local ch = LP.Character
    if not ch then return nil end
    local root = ch:FindFirstChild("HumanoidRootPart")
        or ch:FindFirstChild("UpperTorso")
        or ch:FindFirstChild("Torso")
    return root and root.Position or nil
end

local function fireStealPrompt(prompt)
    if not prompt or not prompt.Parent then return end
    local now = tick()
    if promptCD[prompt] and now - promptCD[prompt] < 0.15 then return end
    promptCD[prompt] = now
    grabbed = grabbed + 1

    -- 1. fireproximityprompt (najczęstsze w executorach)
    pcall(function()
        if fireproximityprompt then
            fireproximityprompt(prompt, 0)
        end
    end)

    -- 2. getconnections na Triggered
    pcall(function()
        if getconnections then
            local conns = getconnections(prompt.Triggered)
            for i = 1, #conns do
                local c = conns[i]
                if c.Function then pcall(c.Function) end
            end
        end
    end)

    -- 3. InputHoldBegin/End + Fire
    pcall(function() prompt:InputHoldBegin() end)
    task.delay(0.02, function() pcall(function() prompt:InputHoldEnd() end) end)
    task.delay(0.03, function() pcall(function() prompt:Fire() end) end)

    -- 4. firesignal
    task.delay(0.04, function()
        pcall(function()
            if firesignal then
                firesignal(prompt.PromptButtonHoldBegan)
                firesignal(prompt.PromptButtonHoldEnded)
            end
        end)
    end)
end

local function scan()
    if not enabled then return end
    local myPos = getMyPos()
    if not myPos then return end

    local plots = WS:FindFirstChild("Plots")
    if not plots then
        report("brak Workspace.Plots")
        return
    end

    local found = 0
    local fired = 0

    for _, plot in ipairs(plots:GetChildren()) do
        local podiums = plot:FindFirstChild("AnimalPodiums")
        if podiums then
            for _, obj in ipairs(podiums:GetDescendants()) do
                local isP = false
                pcall(function() isP = obj:IsA("ProximityPrompt") end)
                if isP then
                    local action = ""
                    pcall(function() action = (obj.ActionText or ""):lower() end)
                    if action:find("steal") or action == "" then
                        local par = obj.Parent
                        local promptPos = nil
                        pcall(function()
                            if par and par:IsA("BasePart") then
                                promptPos = par.Position
                            elseif par and par:IsA("Attachment") and par.Parent and par.Parent:IsA("BasePart") then
                                promptPos = par.Parent.Position
                            end
                        end)

                        if promptPos then
                            local dist = (promptPos - myPos).Magnitude
                            if dist <= 60 then
                                found = found + 1
                                local before = grabbed
                                fireStealPrompt(obj)
                                if grabbed > before then
                                    fired = fired + 1
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    report(string.format("prompty:%d odpalone:%d grabbed:%d", found, fired, grabbed))
end

task.spawn(function()
    while task.wait(0.1) do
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

print("✅ fastgrab.lua SAB READY — G = ON/OFF")
