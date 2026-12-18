local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local Misc = {}

function Misc.fastRespawn(on)
    if not on then return end
    LP.CharacterAdded:Connect(function(char)
        local hum = char:WaitForChild("Humanoid")
        hum.Died:Connect(function()
            task.wait(0.1)
            pcall(function() LP.Character:BreakJoints() end)
        end)
    end)
end

return Misc
