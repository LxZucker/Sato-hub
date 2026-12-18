local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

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

function Optimize.removeParticles(on)
    if not on then return end
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke")
        or v:IsA("Fire") or v:IsA("Sparkles") then
            pcall(function() v.Enabled = false end)
        end
    end
end

function Optimize.noFog(on)
    if on then
        pcall(function()
            Lighting.FogStart = 9e9
            Lighting.FogEnd = 9e9
        end)
    end
end

return Optimize
