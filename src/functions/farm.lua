local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer

local Farm = {}
local conn

function Farm.toggle(on, config)
    if conn then conn:Disconnect(); conn = nil end
    if not on then return end
    conn = task.spawn(function()
        while config.Farm do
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
                    pcall(function()
                        root.CFrame = best.CFrame * CFrame.new(0, 0, 4)
                    end)
                end
            end
            task.wait(0.35)
        end
    end)
end

return Farm
