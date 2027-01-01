-- fastgrab.lua — Steal a Brainrot, trzyma pasek do końca
print("✅ fastgrab.lua SAB v4 START")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local enabled = true
local grabbed = 0
local lastReport = 0

-- trzymane prompty (pasek w trakcie ładowania)
local holding = {}   -- [prompt] = true
local cooldown = {}  -- [prompt] = tick()
local holdStart = {} -- [prompt] = tick()

local HOLD_TIME = 2.2 -- maksymalny czas trzymania paska (sekundy)
local RELEASE_AFTER = 0.25 -- przerwa po puszczeniu zanim spróbujemy znowu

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

local function getPromptPos(prompt)
    local par = prompt.Parent
    if not par then return nil end
    if par:IsA("BasePart") then return par.Position end
    if par:IsA("Attachment") and par.Parent and par.Parent:IsA("BasePart") then
        return par.Parent.Position
    end
    if par:IsA("Model") then
        local p = par:FindFirstChildWhichIsA("BasePart")
        if p then return p.Position end
    end
    return nil
end

-- 1. Start trzymania
local function beginHold(prompt)
    if holding[prompt] then return end
    holding[prompt] = true
    holdStart[prompt] = tick()
    grabbed = grabbed + 1

    pcall(function()
        prompt.HoldDuration = 0
        prompt.MaxActivationDistance = 100
        prompt.RequiresLineOfSight = false
        prompt.Enabled = true
    end)

    -- fireproximityprompt odpala natychmiastowy trigger (niektóre executorki)
    pcall(function()
        if fireproximityprompt then
            fireproximityprompt(prompt, 0)
        end
    end)

    -- InputHoldBegin trzyma pasek
    pcall(function() prompt:InputHoldBegin() end)

    -- firesignal na hold start
    pcall(function()
        if firesignal then
            firesignal(prompt.PromptButtonHoldBegan)
        end
    end)

    -- Triggered (natychmiastowe)
    pcall(function()
        if getconnections then
            local conns = getconnections(prompt.Triggered)
            for i = 1, #conns do
                local c = conns[i]
                if c.Function then pcall(c.Function) end
            end
        end
    end)
end

-- 2. Puszczenie (po zakończeniu paska lub timeout)
local function endHold(prompt, success)
    if not holding[prompt] then return end
    holding[prompt] = nil
    cooldown[prompt] = tick()
    holdStart[prompt] = nil

    pcall(function() prompt:InputHoldEnd() end)
    pcall(function() prompt:Fire() end)
    pcall(function()
        if firesignal then
            firesignal(prompt.PromptButtonHoldEnded)
        end
    end)

    if success then
        print("[FastGrab] ✅ zebrane (było trzymane " .. string.format("%.2f", tick() - (cooldown[prompt] or tick())) .. "s)")
    end
end

local function scan()
    if not enabled then return end
    local myPos = getMyPos()
    if not myPos then return end
    local now = tick()

    local plots = WS:FindFirstChild("Plots")
    if not plots then
        report("brak Workspace.Plots")
        return
    end

    local candidates = {}

    for _, plot in ipairs(plots:GetChildren()) do
        local podiums = plot:FindFirstChild("AnimalPodiums")
        if podiums then
            for _, obj in ipairs(podiums:GetDescendants()) do
                local isP = false
                pcall(function() isP = obj:IsA("ProximityPrompt") end)
                if isP then
                    local action = ""
                    pcall(function() action = (obj.ActionText or ""):lower() end)
                    if action:find("steal") or action:find("kradn") or action == "" then
                        local pos = getPromptPos(obj)
                        if pos then
                            local dist = (pos - myPos).Magnitude
                            if dist <= 80 then
                                candidates[#candidates + 1] = { prompt = obj, dist = dist }
                            end
                        end
                    end
                end
            end
        end
    end

    table.sort(candidates, function(a, b) return a.dist < b.dist end)

    -- zacznij trzymanie dla najbliższego, jeśli nie trzymamy
    if #candidates > 0 then
        local target = candidates[1].prompt
        if not holding[target] and (not cooldown[target] or now - cooldown[target] > RELEASE_AFTER) then
            beginHold(target)
        end
    end

    -- sprawdź wszystkie trzymane prompty: czy pasek się zamknął albo minął timeout
    for prompt, startT in pairs(holdStart) do
        local elapsed = now - startT
        local done = false
        -- jeśli gra sama wyłączyła prompt / zniknął z drzewa → sukces
        pcall(function()
            if not prompt or not prompt.Parent or not prompt.Enabled then
                done = true
            end
        end)

        if done or elapsed >= HOLD_TIME then
            endHold(prompt, done)
        end
    end

    report(string.format("kandydaci:%d trzymane:%d grabbed:%d", #candidates, (function()
        local c = 0; for _ in pairs(holding) do c = c + 1 end; return c
    end)(), grabbed))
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

print("✅ fastgrab.lua SAB v4 READY — G = ON/OFF")
