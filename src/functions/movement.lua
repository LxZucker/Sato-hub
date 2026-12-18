local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Movement = {}

function Movement.setSpeed(v)
    pcall(function()
        LP.Character.Humanoid.WalkSpeed = v
    end)
end

function Movement.setJump(v)
    pcall(function()
        LP.Character.Humanoid.JumpPower = v
        LP.Character.Humanoid.UseJumpPower = true
    end)
end

return Movement
