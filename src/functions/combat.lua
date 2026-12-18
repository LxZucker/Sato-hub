local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer

local Combat = {}
local fastAttackConn
local killAuraConn

function Combat.toggleFastAttack(on)
    if fastAttackConn then fastAttackConn:Disconnect(); fastAttackConn = nil end
    if not on then return end
    fastAttackConn = RunService.RenderStepped:Connect(function()
        local char = LP.Character
        if not char then return end
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then pcall(function() tool:Activate() end) end
    end)
end

function Combat.toggleKillAura(on)
    if killAuraConn then killAuraConn:Disconnect(); killAuraConn = nil end
    if not on then return end
    killAuraConn = RunService.Heartbeat:Connect(function()
        local char = LP.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        for _, mob in ipairs(Workspace:GetDescendants()) do
            if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                if mob ~= char and not Players:GetPlayerFromCharacter(mob) then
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
        end
    end)
end

function Combat.autoHaki(on)
    if not on then return end
    local char = LP.Character
    if not char then return end
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Tool") and (v.Name:find("Haki") or v.Name:find("Buso")) then
            pcall(function() v:Activate() end)
        end
    end
end

return Combat
