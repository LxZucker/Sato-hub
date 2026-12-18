local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local GUI = {}

function GUI.build(config, handlers)
    local screen = Instance.new("ScreenGui")
    screen.Name = "BF_Hub"
    screen.ResetOnSpawn = false
    screen.Parent = game.CoreGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 260, 0, 360)
    frame.Position = UDim2.new(0, 20, 0, 60)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = screen
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 34)
    title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    title.Text = "BF HUB • mobile"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 14
    title.Parent = frame
    Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -10, 1, -44)
    scroll.Position = UDim2.new(0, 5, 0, 38)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 4
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = scroll

    local function addButton(label, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
        btn.Text = label
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 13
        btn.Parent = scroll
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    addButton("Toggle Farm", function()
        config.Farm = not config.Farm
        handlers.farm(config.Farm)
    end)

    addButton("Toggle Kill Aura", function()
        config.KillAura = not config.KillAura
        handlers.killAura(config.KillAura)
    end)

    addButton("Toggle ESP", function()
        config.ESP = not config.ESP
        handlers.esp(config.ESP)
    end)

    addButton("Toggle Fast Attack", function()
        config.FastAttack = not config.FastAttack
        handlers.fastAttack(config.FastAttack)
    end)

    addButton("Toggle Low GFX", function()
        config.LowGFX = not config.LowGFX
        handlers.lowGFX(config.LowGFX)
    end)

    addButton("Remove Particles", function()
        config.RemoveParticles = true
        handlers.removeParticles(true)
    end)

    addButton("No Fog", function()
        config.NoFog = true
        handlers.noFog(true)
    end)

    addButton("Speed +10", function()
        config.WalkSpeed += 10
        handlers.speed(config.WalkSpeed)
    end)

    addButton("Speed -10", function()
        config.WalkSpeed = math.max(16, config.WalkSpeed - 10)
        handlers.speed(config.WalkSpeed)
    end)

    addButton("Auto Haki", function()
        handlers.haki(true)
    end)

    return screen
end

return GUI
