-- // SERVICES
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- // SETTINGS
local machineName = "PetMutationMachine"

local commonMutations = {
    "Shiny", "Inverted", "Frozen", "Windy", "Tiny",
    "Ironskin"
}
local rareMutations = {
    "Mega", "Golden", "Rainbow", "Radiant", "Ascended", "Shocked"
}

-- // VARIABLES
local espEnabled = true
local rolling = false
local currentMutation = "No Mutation"

-- // FIND MACHINE
local machine = workspace:FindFirstChild(machineName, true)
if not machine then
    warn("Machine not found:", machineName)
    return
end

local attachPart = machine:IsA("Model") and (machine.PrimaryPart or machine:FindFirstChildWhichIsA("BasePart", true)) or machine
if not attachPart then
    warn("No part found in machine")
    return
end

-- // CREATE BILLBOARD GUI (ESP)
local billboard = Instance.new("BillboardGui")
billboard.Size = UDim2.new(0, 200, 0, 50)
billboard.StudsOffset = Vector3.new(0, 4, 0)
billboard.AlwaysOnTop = true
billboard.Parent = attachPart

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.Font = Enum.Font.GothamBold
label.TextSize = 20
label.TextColor3 = Color3.fromRGB(170, 85, 255) -- Purple default
label.TextStrokeTransparency = 0
label.Text = currentMutation
label.Parent = billboard

-- // HELPER FUNCTION: weighted random mutation for final pick
local function getWeightedMutation()
    local roll = math.random(1, 1000)
    if roll <= 20 then -- ~2% chance for rare mutations
        return rareMutations[math.random(#rareMutations)]
    else
        return commonMutations[math.random(#commonMutations)]
    end
end

-- // UPDATE MUTATION DISPLAY
local function updateMutation(name, color)
    currentMutation = name
    label.Text = name
    label.TextColor3 = color
end

updateMutation(getWeightedMutation(), Color3.fromRGB(170, 85, 255))

-- // GUI CREATION
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Pet Mutation Reroll" -- GUI name
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 300, 0, 160)
frame.Position = UDim2.new(0.5, -150, 0.5, -80)
frame.BackgroundColor3 = Color3.fromRGB(60, 0, 80)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = frame

local title = Instance.new("TextLabel")
title.Name = "TitleLabel"
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = "Pet Mutation Reroll"
title.Parent = frame

local rerollButton = Instance.new("TextButton")
rerollButton.Name = "RerollButton"
rerollButton.Size = UDim2.new(1, -20, 0, 40)
rerollButton.Position = UDim2.new(0, 10, 0, 40)
rerollButton.BackgroundColor3 = Color3.fromRGB(110, 0, 160)
rerollButton.Font = Enum.Font.GothamBold
rerollButton.TextSize = 18
rerollButton.TextColor3 = Color3.fromRGB(255, 255, 255)
rerollButton.Text = "Reroll Mutation"
rerollButton.Parent = frame

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(1, -20, 0, 40)
toggleButton.Position = UDim2.new(0, 10, 0, 90)
toggleButton.BackgroundColor3 = Color3.fromRGB(90, 0, 130)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 18
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Text = "Toggle Mutation ESP"
toggleButton.Parent = frame

local footer = Instance.new("TextLabel")
footer.Name = "Footer"
footer.Size = UDim2.new(1, 0, 0, 20)
footer.Position = UDim2.new(0, 0, 1, -20)
footer.BackgroundTransparency = 1
footer.Font = Enum.Font.Gotham
footer.TextSize = 14
footer.TextColor3 = Color3.fromRGB(200, 150, 255)
footer.TextStrokeTransparency = 0.2
footer.Text = "YT: ZuriScript | Made By ZuriHub"
footer.Parent = frame

-- Exit button
local exitButton = Instance.new("TextButton")
exitButton.Name = "ExitButton"
exitButton.Size = UDim2.new(0, 25, 0, 25)
exitButton.Position = UDim2.new(1, -30, 0, 2)
exitButton.BackgroundColor3 = Color3.fromRGB(180, 30, 30) -- red color
exitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
exitButton.Font = Enum.Font.GothamBold
exitButton.TextSize = 20
exitButton.Text = "X"
exitButton.Parent = frame

exitButton.MouseButton1Click:Connect(function()
    -- Disable buttons during animation
    rerollButton.Active = false
    toggleButton.Active = false
    exitButton.Active = false

    local tween = TweenService:Create(frame, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = UDim2.new(frame.Position.X.Scale, frame.Position.X.Offset, 1, 50) -- Slide frame below screen
    })
    tween:Play()
    tween.Completed:Wait()

    screenGui.Enabled = false
    billboard.Enabled = false -- Hide mutation label on machine too
end)

-- // BUTTON FUNCTIONS
rerollButton.MouseButton1Click:Connect(function()
    if rolling then return end
    rolling = true
    rerollButton.Text = "Rerolling..."

    -- Combine all mutations for rolling animation
    local allMutations = {}
    for _, mut in ipairs(commonMutations) do table.insert(allMutations, mut) end
    for _, mut in ipairs(rareMutations) do table.insert(allMutations, mut) end

    local totalTime = 5
    local elapsed = 0
    local waitTime = 0.05

    while elapsed < totalTime do
        -- Pick any mutation uniformly during rolling (rare appear just like common)
        local rollMutation = allMutations[math.random(#allMutations)]
        updateMutation(rollMutation, Color3.fromRGB(255, 255, 0)) -- Yellow while rolling
        task.wait(waitTime)
        elapsed = elapsed + waitTime
        waitTime = waitTime + 0.02 -- slow down gradually
    end

    -- Final mutation uses weighted chance (rare very rare)
    local finalMutation = getWeightedMutation()
    updateMutation(finalMutation, Color3.fromRGB(170, 85, 255)) -- Purple done
    rerollButton.Text = "Reroll Mutation"
    rolling = false
end)

toggleButton.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    billboard.Enabled = espEnabled
    toggleButton.Text = "Toggle Mutation ESP: " .. (espEnabled and "ON" or "OFF")
end)

-- DRAGGING LOGIC
local dragging = false
local dragInput
local dragStart
local startPos

local function updateInput(input)
    local delta = input.Position - dragStart
    frame.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + delta.X,
        startPos.Y.Scale,
        startPos.Y.Offset + delta.Y
    )
end

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        updateInput(input)
    end
end)

