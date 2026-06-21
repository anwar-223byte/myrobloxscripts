local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local FlyGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local ToggleButton = Instance.new("TextButton")
local SpeedLabel = Instance.new("TextLabel")
local SpeedSlider = Instance.new("TextButton")
local SliderBar = Instance.new("Frame")
FlyGui.Name = "DeltaFlyGui"
FlyGui.Parent = game.CoreGui or player:WaitForChild("PlayerGui")
FlyGui.ResetOnSpawn = false
MainFrame.Name = "MainFrame"
MainFrame.Parent = FlyGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.Position = UDim2.new(0.1, 0, 0.4, 0)
MainFrame.Size = UDim2.new(0, 180, 0, 150)
MainFrame.Active = true
MainFrame.Draggable = true
Title.Parent = MainFrame
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
Title.Text = "DELTA FLY MENU"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 14
Title.Font = Enum.Font.SourceSansBold
ToggleButton.Parent = MainFrame
ToggleButton.Position = UDim2.new(0.05, 0, 0.25, 0)
ToggleButton.Size = UDim2.new(0.9, 0, 0, 35)
ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
ToggleButton.Text = "Fly: OFF"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 16
ToggleButton.Font = Enum.Font.SourceSansSemibold
SpeedLabel.Parent = MainFrame
SpeedLabel.Position = UDim2.new(0.05, 0, 0.55, 0)
SpeedLabel.Size = UDim2.new(0.9, 0, 0, 20)
SpeedLabel.Text = "Speed: 50"
SpeedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.TextSize = 14
SpeedSlider.Parent = MainFrame
SpeedSlider.Position = UDim2.new(0.05, 0, 0.75, 0)
SpeedSlider.Size = UDim2.new(0.9, 0, 0, 20)
SpeedSlider.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
SpeedSlider.Text = ""
SliderBar.Parent = SpeedSlider
SliderBar.Size = UDim2.new(0.5, 0, 1, 0)
SliderBar.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
SliderBar.BorderSizePixel = 0
local flying = false
local flySpeed = 50
local bv, bg
local function startFlying()
    local char = player.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    if bg then bg:Destroy() end
    if bv then bv:Destroy() end
    bg = Instance.new("BodyGyro")
    bg.maxTorque = Vector3.new(4e5, 4e5, 4e5)
    bg.cframe = root.CFrame
    bg.Parent = root
    bv = Instance.new("BodyVelocity")
    bv.maxForce = Vector3.new(4e5, 4e5, 4e5)
    bv.velocity = Vector3.new(0, 0, 0)
    bv.Parent = root
    hum.PlatformStand = true
    task.spawn(function()
        local camera = workspace.CurrentCamera
        while flying and root and root.Parent do
            local moveDir = hum.MoveDirection
            if moveDir.Magnitude > 0 then
                bv.velocity = camera.CFrame.LookVector * (moveDir.Magnitude * flySpeed)
            else
                bv.velocity = Vector3.new(0, 0.1, 0)
            end
            bg.cframe = camera.CFrame
            task.wait()
        end
    end)
end
local function stopFlying()
    if bg then bg:Destroy() end
    if bv then bv:Destroy() end
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end
ToggleButton.MouseButton1Click:Connect(function()
    flying = not flying
    if flying then
        ToggleButton.Text = "Fly: ON"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
        startFlying()
    else
        ToggleButton.Text = "Fly: OFF"
        ToggleButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        stopFlying()
    end
end)
local function updateSlider(inputX)
    local relativeX = inputX - SpeedSlider.AbsolutePosition.X
    local percentage = math.clamp(relativeX / SpeedSlider.AbsoluteSize.X, 0, 1)
    SliderBar.Size = UDim2.new(percentage, 0, 1, 0)
    flySpeed = math.floor(10 + (percentage * 190))
    SpeedLabel.Text = "Speed: " .. tostring(flySpeed)
end
SpeedSlider.MouseButton1Down:Connect(function()
    local connection
    connection = mouse.Move:Connect(function()
        updateSlider(mouse.X)
    end)
    mouse.Button1Up:Connect(function()
        if connection then connection:Disconnect() end
    end)
    updateSlider(mouse.X)
end)
player.CharacterAdded:Connect(function()
    if flying then
        task.wait(1)
        startFlying()
    end
end)
