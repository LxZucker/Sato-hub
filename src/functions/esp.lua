local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local ESP = {}
local folder = Instance.new("Folder")
folder.Name = "BF_ESP"
folder.Parent = game.CoreGui
local conn

local function create(obj)
    if not obj or obj:FindFirstChild("BF_ESP_Tag") then return end
    local hl = Instance.new("Highlight", folder)
    hl.Name = "BF_ESP_Tag"
    hl.Adornee = obj
    hl.FillColor = Color3.fromRGB(255, 60, 60)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.6
end

function ESP.toggle(on)
    if conn then conn:Disconnect(); conn = nil end
    folder:ClearAllChildren()
    if not on then return end
    for _, mob in ipairs(Workspace:GetDescendants()) do
        if mob:IsA("Model") and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0
        and not Players:GetPlayerFromCharacter(mob) then
            create(mob)
        end
  end
