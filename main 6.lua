local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- SETTINGS
local walkSpeed, jumpPower, chaseSpeed, flyVelocity = 20, 70, 5, 50
local flying, noclip, autoChase, infiniteJump, flyLowHP = false, false, false, false, false
local activeConnections = {}
local lowHealthThreshold = 0.4

-- GUI SETUP
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = playerGui
ScreenGui.ResetOnSpawn = false

local MainUI = Instance.new("Frame")
MainUI.Size = UDim2.new(0, 300, 0, 400)
MainUI.Position = UDim2.new(0, 10, 0, 10)
MainUI.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainUI.BorderSizePixel = 2
MainUI.Parent = ScreenGui

-- GUI Toggle Button
local guiToggle = Instance.new("TextButton")
guiToggle.Size = UDim2.new(0, 80, 0, 25)
guiToggle.Position = UDim2.new(0, 10, 0, 0)
guiToggle.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
guiToggle.TextColor3 = Color3.fromRGB(255,255,255)
guiToggle.Font = Enum.Font.GothamBold
guiToggle.TextSize = 14
guiToggle.Text = "Hide GUI"
guiToggle.Parent = ScreenGui
guiToggle.MouseButton1Click:Connect(function()
    MainUI.Visible = not MainUI.Visible
    guiToggle.Text = MainUI.Visible and "Hide GUI" or "Show GUI"
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,30)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Text = "SentryHub Aura Battles"
title.Position = UDim2.new(0,0,0,25)
title.Parent = MainUI

-- Scrolling container for buttons/sliders
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -10, 1, -70)
scrollFrame.Position = UDim2.new(0, 5, 0, 60)
scrollFrame.BackgroundTransparency = 1
scrollFrame.ScrollBarThickness = 6
scrollFrame.CanvasSize = UDim2.new(0,0,2,0)
scrollFrame.Parent = MainUI

local UIList = Instance.new("UIListLayout")
UIList.Parent = scrollFrame
UIList.Padding = UDim.new(0,5)
UIList.SortOrder = Enum.SortOrder.LayoutOrder

-- Status Label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1,0,0,30)
statusLabel.Position = UDim2.new(0,0,1,-35)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(0,255,255)
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 14
statusLabel.Text = "Status: Ready"
statusLabel.TextWrapped = true
statusLabel.Parent = MainUI

-- Utility Functions
local function CreateToggleButton(name, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,0,30)
    btn.BackgroundColor3 = Color3.fromRGB(200,0,0)
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Text = name.." OFF"
    btn.Parent = scrollFrame
    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = name.." "..(state and "ON" or "OFF")
        btn.BackgroundColor3 = state and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
        callback(state)
        statusLabel.Text = "Status: "..name.." "..(state and "enabled" or "disabled")
    end)
    return btn
end

local function CreateSlider(name, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1,0,0,40)
    frame.BackgroundTransparency = 1
    frame.Parent = scrollFrame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,0,0,20)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255,255,255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Text = name..": "..default
    label.Parent = frame

    local textbox = Instance.new("TextBox")
    textbox.Size = UDim2.new(1,0,0,20)
    textbox.Position = UDim2.new(0,0,0,20)
    textbox.Text = tostring(default)
    textbox.BackgroundColor3 = Color3.fromRGB(50,50,50)
    textbox.TextColor3 = Color3.fromRGB(255,255,255)
    textbox.ClearTextOnFocus = false
    textbox.Font = Enum.Font.GothamBold
    textbox.TextSize = 14
    textbox.Parent = frame

    textbox:GetPropertyChangedSignal("Text"):Connect(function()
        local val = tonumber(textbox.Text)
        if val then
            if val<min then val=min end
            if val>max then val=max end
            callback(val)
            label.Text = name..": "..val
            statusLabel.Text = "Status: "..name.." set to "..val
        end
    end)
end

-- BUTTONS
CreateToggleButton("Infinite Jump", function(state) infiniteJump = state end)
CreateToggleButton("Flying", function(state) flying = state end)
CreateToggleButton("Noclip", function(state) noclip = state end)
CreateToggleButton("Auto Chase", function(state) autoChase = state end)
CreateToggleButton("Fly Low Health Player", function(state) flyLowHP = state end)

-- SLIDERS
CreateSlider("Walk Speed", 16, 500, walkSpeed, function(val) walkSpeed=val end)
CreateSlider("Jump Power", 50, 500, jumpPower, function(val) jumpPower=val end)
CreateSlider("Chase Speed", 1, 20, chaseSpeed, function(val) chaseSpeed=val end)

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end

    hum.WalkSpeed = walkSpeed
    hum.JumpPower = jumpPower

    -- Infinite jump
    if infiniteJump then
        UIS.JumpRequest:Connect(function()
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end

    -- Noclip
    if noclip then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide=false
            end
        end
    end

    -- Fly
    if flying then
        if not activeConnections.flyVel then
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(0, math.huge, 0)
            bv.Velocity = Vector3.new(0,0,0)
            bv.Parent = hrp
            activeConnections.flyVel = bv
        end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            activeConnections.flyVel.Velocity = Vector3.new(0,flyVelocity,0)
        else
            activeConnections.flyVel.Velocity = Vector3.new(0,0,0)
        end
    else
        if activeConnections.flyVel then
            activeConnections.flyVel:Destroy()
            activeConnections.flyVel = nil
        end
    end

    -- Auto chase
    if autoChase then
        local target
        local minDist=math.huge
        for _,plr in pairs(Players:GetPlayers()) do
            if plr~=player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local dist=(plr.Character.HumanoidRootPart.Position-hrp.Position).Magnitude
                if dist<minDist then minDist=dist target=plr end
            end
        end
        if target then
            local dir = (target.Character.HumanoidRootPart.Position-hrp.Position)
            local step = math.min(chaseSpeed,dir.Magnitude)
            hrp.CFrame = hrp.CFrame + dir.Unit*step
        end
    end

    -- Fly to low health player
    if flyLowHP then
        local target, lowestHealth = nil, math.huge
        for _,plr in pairs(Players:GetPlayers()) do
            if plr ~= player and plr.Character then
                local humT = plr.Character:FindFirstChild("Humanoid")
                local rootT = plr.Character:FindFirstChild("HumanoidRootPart")
                if humT and rootT and humT.Health > 0 then
                    local healthPercent = humT.Health / humT.MaxHealth
                    if healthPercent <= lowHealthThreshold and healthPercent < lowestHealth then
                        lowestHealth = healthPercent
                        target = plr
                    end
                end
            end
        end
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local targetPos = target.Character.HumanoidRootPart.Position + Vector3.new(0, flyVelocity,0)
            hrp.CFrame = CFrame.new(targetPos)
            statusLabel.Text = "Status: Flying above "..target.Name.." ("..math.floor(lowestHealth*100).."% HP)"
        end
    end
end)