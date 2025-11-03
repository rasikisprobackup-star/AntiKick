-- Reno Scripts Hub – 2-second forward walk (Humanoid:MoveTo) + snap back
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

--// AFK vars ---------------------------------------------------------
local afkEnabled = true
local afkTask = nil
local repeatDelay = 8   -- seconds to wait after snap-back (total cycle ≈ 10 s)

--// AFK routine -------------------------------------------------------
local function startAFK()
    if afkTask then return end
    afkTask = task.spawn(function()
        while afkEnabled and screenGui.Parent do
            local char = player.Character or player.CharacterAdded:Wait()
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if not (hum and root) then task.wait(1) continue end

            local startPos = root.Position
            local forwardPos = startPos + root.CFrame.LookVector * 12   -- 12 studs forward

            -- 1. Walk forward for 2 seconds
            hum:MoveTo(forwardPos)
            task.wait(2)   -- exactly 2 seconds

            -- 2. Snap back instantly
            root.CFrame = CFrame.new(startPos, startPos + root.CFrame.LookVector)

            -- 3. Wait before next cycle
            task.wait(repeatDelay)
        end
        afkTask = nil
    end)
end

local function stopAFK()
    afkEnabled = false
    if afkTask then task.cancel(afkTask) afkTask = nil end
end

--// GUI ---------------------------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RenoScriptsHub"
screenGui.ResetOnSpawn = false
screenGui.Parent = CoreGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 210)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -105)
mainFrame.BackgroundColor3 = Color3.fromRGB(25,25,35)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner", mainFrame)
corner.CornerRadius = UDim.new(0,12)

local gradient = Instance.new("UIGradient", mainFrame)
gradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25,25,35)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(45,45,55))
}
gradient.Rotation = 45

-- Title
local title = Instance.new("TextLabel", mainFrame)
title.Size = UDim2.new(1,-50,0,30)
title.Position = UDim2.new(0,10,0,10)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "Reno Scripts"
title.TextColor3 = Color3.fromRGB(0,255,150)
title.TextSize = 24
title.TextXAlignment = Enum.TextXAlignment.Left

-- Minimize button
local minBtn = Instance.new("TextButton", mainFrame)
minBtn.Size = UDim2.new(0,20,0,20)
minBtn.Position = UDim2.new(1,-30,0,10)
minBtn.BackgroundColor3 = Color3.fromRGB(255,0,0)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.Font = Enum.Font.GothamBold
local mc = Instance.new("UICorner", minBtn); mc.CornerRadius = UDim.new(0,4)

-- Welcome
local welcome = Instance.new("TextLabel", mainFrame)
welcome.Size = UDim2.new(1,-20,0,30)
welcome.Position = UDim2.new(0,10,0,45)
welcome.BackgroundTransparency = 1
welcome.Font = Enum.Font.Gotham
welcome.Text = "AFK: Walk 2 s forward → snap back"
welcome.TextColor3 = Color3.fromRGB(200,200,200)
welcome.TextSize = 14
welcome.TextWrapped = true

-- AFK toggle
local afkBtn = Instance.new("TextButton", mainFrame)
afkBtn.Size = UDim2.new(1,-20,0,30)
afkBtn.Position = UDim2.new(0,10,0,80)
afkBtn.BackgroundColor3 = Color3.fromRGB(0,200,100)
afkBtn.Text = "AFK: ON (2 s walk → back)"
afkBtn.TextColor3 = Color3.new(1,1,1)
afkBtn.Font = Enum.Font.GothamSemibold
local ac = Instance.new("UICorner", afkBtn); ac.CornerRadius = UDim.new(0,6)

afkBtn.MouseButton1Click:Connect(function()
    afkEnabled = not afkEnabled
    if afkEnabled then
        startAFK()
        afkBtn.Text = "AFK: ON (2 s walk → back)"
        afkBtn.BackgroundColor3 = Color3.fromRGB(0,200,100)
    else
        stopAFK()
        afkBtn.Text = "AFK: OFF"
        afkBtn.BackgroundColor3 = Color3.fromRGB(200,0,0)
    end
end)

-- Discord button
local discBtn = Instance.new("TextButton", mainFrame)
discBtn.Size = UDim2.new(1,-20,0,40)
discBtn.Position = UDim2.new(0,10,0,120)
discBtn.BackgroundColor3 = Color3.fromRGB(88,101,242)
discBtn.Text = "Join Discord"
discBtn.TextColor3 = Color3.new(1,1,1)
discBtn.Font = Enum.Font.GothamSemibold
local dc = Instance.new("UICorner", discBtn); dc.CornerRadius = UDim.new(0,6)

discBtn.MouseButton1Click:Connect(function()
    setclipboard("https://discord.gg/gJCtp7Rc")
    discBtn.Text = "Copied!"
    discBtn.BackgroundColor3 = Color3.fromRGB(0,200,100)
    task.wait(1)
    discBtn.Text = "Join Discord"
    discBtn.BackgroundColor3 = Color3.fromRGB(88,101,242)
end)

-- Close button
local closeBtn = Instance.new("TextButton", mainFrame)
closeBtn.Size = UDim2.new(0,20,0,20)
closeBtn.Position = UDim2.new(1,-25,0,5)
closeBtn.BackgroundColor3 = Color3.fromRGB(255,50,50)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Font = Enum.Font.GothamBold
local cc = Instance.new("UICorner", closeBtn); cc.CornerRadius = UDim.new(0,4)

closeBtn.MouseButton1Click:Connect(function()
    stopAFK()
    screenGui:Destroy()
end)

--// Minimize → AK circle --------------------------------------------
local miniCircle = nil
minBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    if miniCircle then miniCircle:Destroy() end

    miniCircle = Instance.new("Frame")
    miniCircle.Size = UDim2.new(0,30,0,30)
    miniCircle.Position = UDim2.new(0.5,-15,0.5,-15)
    miniCircle.BackgroundColor3 = Color3.fromRGB(0,255,150)
    miniCircle.Active = true
    miniCircle.Draggable = true
    miniCircle.Parent = screenGui

    local c = Instance.new("UICorner", miniCircle)
    c.CornerRadius = UDim.new(1,0)

    local lbl = Instance.new("TextLabel", miniCircle)
    lbl.Size = UDim2.new(1,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.Text = "AK"
    lbl.TextColor3 = Color3.new(0,0,0)
    lbl.TextScaled = true

    miniCircle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            mainFrame.Visible = true
            miniCircle:Destroy()
            miniCircle = nil
        end
    end)
end)

--// Start AFK ---------------------------------------------------------
startAFK()
print("[Reno Scripts] Hub loaded – 2-second forward walk AFK active")
