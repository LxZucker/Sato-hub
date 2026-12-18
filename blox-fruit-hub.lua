--[[
    BLOX FRUIT MOBILE HUB v1.1  (single-file / Delta)
    Executor : Delta (mobile)
    Uso      : colar inteiro no executor e executar
    Licenca  : MIT
]]

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting   = game:GetService("Lighting")
local Workspace  = game:GetService("Workspace")
local LP = Players.LocalPlayer

-- ================= CONFIG =================
local Config = {
    Farm = false, KillAura = false, ESP = false, FastAttack = true,
    LowGFX = false, WalkSpeed = 32, JumpPower = 50,
}

-- ================= OTIMIZACAO =================
local Optimize = {}
function Optimize.lowGFX(on)
    pcall(function()
        if on then
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 9e9
            Lighting.Brightness = 1
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") then v.Enabled = false end
            end
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            Workspace.Terrain.WaterWaveSize = 0
            Workspace.Terrain.WaterWaveSpeed = 0
            Workspace.Terrain.WaterReflectance = 0
            Workspace.Terrain.WaterTransparency = 1
        else
            Lighting.GlobalShadows = true
            Lighting.FogEnd = 100000
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level07
        end
    end)
end
function Optimize.removeParticles()
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
        or v:IsA("Fire") or v:IsA("Sparkles") then
            pcall(function() v.Enabled = false end)
        end
    end
end
function Optimize.noFog()
    pcall(function() Lighting.FogStart = 9e9; Lighting.FogEnd = 9e9 end)
end

-- ================= MOVIMENTO =================
local Movement = {}
function Movement.setSpeed(v) pcall(function() LP.Character.Humanoid.WalkSpeed = v end) end
function Movement.setJump(v)
    pcall(function()
        LP.Character.Humanoid.JumpPower = v
        LP.Character.Humanoid.UseJumpPower = true
    end)
end

-- ================= COMBATE =================
local Combat = {}
local fastConn, auraConn
function Combat.toggleFastAttack(on)
    if fastConn then fastConn:Disconnect(); fastConn = nil end
    if not on then return end
    fastConn = RunService.RenderStepped:Connect(function()
        local char = LP.Character; if not char then return end
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then pcall(function() tool:Activate() end) end
    end)
end
function Combat.toggleKillAura(on)
    if auraConn then auraConn:Disconnect(); auraConn = nil end
    if not on then return end
    auraConn = RunService.Heartbeat:Connect(function()
        local char = LP.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart"); if not root then return end
        for _, mob in ipairs(Workspace:GetDescendants()) do
            if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0
            and mob ~= char and not Players:GetPlayerFromCharacter(mob) then
                local mr = mob:FindFirstChild("HumanoidRootPart")
                if mr and (mr.Position - root.Position).Magnitude < 40 then
                    pcall(function()
                        firetouchinterest(root, mr, 0)
                        task.wait()
                        firetouchinterest(root, mr, 1)
                    end)
                end
            end
        end
    end)
end
function Combat.autoHaki()
    local char = LP.Character; if not char then return end
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Tool") and (v.Name:find("Haki") or v.Name:find("Buso")) then
            pcall(function() v:Activate() end)
        end
    end
end

-- ================= ESP =================
local ESP = {}
local espFolder = Instance.new("Folder", game.CoreGui)
espFolder.Name = "BF_ESP"
local espConn
local function createESP(obj)
    if not obj or obj:FindFirstChild("BF_ESP_Tag") then return end
    local hl = Instance.new("Highlight", espFolder)
    hl.Name = "BF_ESP_Tag"; hl.Adornee = obj
    hl.FillColor = Color3.fromRGB(255, 60, 60)
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.6
end
function ESP.toggle(on)
    if espConn then espConn:Disconnect(); espConn = nil end
    espFolder:ClearAllChildren()
    if not on then return end
    for _, mob in ipairs(Workspace:GetDescendants()) do
        if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0
        and not Players:GetPlayerFromCharacter(mob) then createESP(mob) end
    end
    espConn = Workspace.DescendantAdded:Connect(function(d)
        if d:IsA("Model") and d:FindFirstChild("Humanoid") then
            task.wait(0.2)
            if d and d.Parent and not Players:GetPlayerFromCharacter(d) then createESP(d) end
        end
    end)
end

-- ================= FARM =================
local Farm = {}
local farmConn
function Farm.toggle(on)
    if farmConn then farmConn:Disconnect(); farmConn = nil end
    if not on then return end
    farmConn = task.spawn(function()
        while Config.Farm do
            local char = LP.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                local best, bestDist = nil, math.huge
                for _, mob in ipairs(Workspace:GetDescendants()) do
                    if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                        local mr = mob:FindFirstChild("HumanoidRootPart")
                        if mr and not Players:GetPlayerFromCharacter(mob) then
                            local d = (mr.Position - root.Position).Magnitude
                            if d < bestDist then best, bestDist = mr, d end
                        end
                    end
                end
                if best then
                    pcall(function() root.CFrame = best.CFrame * CFrame.new(0, 0, 4) end)
                end
            end
            task.wait(0.35)
        end
    end)
end

-- ================= UI =================
local function buildGUI()
    local screen = Instance.new("ScreenGui")
    screen.Name = "BF_Hub"; screen.ResetOnSpawn = false
    screen.Parent = game.CoreGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 250, 0, 340)
    frame.Position = UDim2.new(0, 20, 0, 60)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    frame.BorderSizePixel = 0
    frame.Active = true; frame.Draggable = true
    frame.Parent = screen
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 34)
    title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    title.Text = "BF HUB • mobile"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
