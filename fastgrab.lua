-- fastgrab.lua — samodzielny, nic nie psuje w FrostHubie
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = Players.LocalPlayer

local enabled = true
local grabbed = 0
local promptCD = {}
local clickCD = {}
local touchCD = {}

local function firePrompt(prompt)
    if not prompt or not prompt.Enabled then return end
    local now = tick()
    if promptCD[prompt] and now - promptCD[prompt] < 0.08 then return end
    promptCD[prompt] = now
    grabbed = grabbed + 1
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
        if not ok then pcall(function() prompt:Fire() end) end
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
    if clickCD[det] and now - clickCD[det] < 0.08 then return end
    clickCD[det] = now
    grabbed = grabbed + 1
    pcall(function() det.MaxActivationDistance = math.max(det.MaxActivationDistance, 50) end)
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
    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local myPos = root and root.Position or Vector3.zero
    local list = WS:GetDescendants()
    for i = 1, #list do
        local obj = list[i]
        local isP = false
        pcall(function() isP = obj:IsA("ProximityPrompt") end)
        if isP then
            local par = obj.Parent
            local dist = 999
            pcall(function()
                if par and par:IsA("BasePart") then dist = (par.Position - myPos).Magnitude end
            end)
            if dist <= 50 then firePrompt(obj) end
        else
            local isC = false
            pcall(function() isC = obj:IsA("ClickDetector") end)
            if isC then
                local par = obj.Parent
                local dist = 999
                pcall(function()
                    if par and par:IsA("BasePart") then dist = (par.Position - myPos).Magnitude end
                end)
                if dist <= 50 then fireClick(obj) end
            else
                local isT = false
                pcall(function() isT = obj:IsA("TouchTransmitter") end)
                if isT then
                    local par = obj.Parent
                    local dist = 999
                    pcall(function()
                        if par and par:IsA("BasePart") then dist = (par.Position - myPos).Magnitude end
                    end)
                    if dist <= 12 then fireTouch(par, root) end
                end
            end
        end
    end
end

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

task.spawn(function()
    while task.wait(0.02) do
        if enabled then pcall(scan) end
    end
end)

UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.G then
        enabled = not enabled
        print("[FastGrab]", enabled and "ON" or "OFF", "grabbed:", grabbed)
    end
end)

print("✅ fastgrab.lua loaded — G = ON/OFF")
