-- Floating menu + head aim + colored ESP
-- FOV = 50 pixels from the center of the screen

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local FOV = 50

-- Key screen: local expiry check only, not secure authentication.
local oldKeyScreen = playerGui:FindFirstChild("FloatingAimESPKey")
if oldKeyScreen then oldKeyScreen:Destroy() end
local keyGui = Instance.new("ScreenGui")
keyGui.Name = "FloatingAimESPKey"
keyGui.ResetOnSpawn = false
keyGui.IgnoreGuiInset = true
keyGui.Parent = playerGui

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromRGB(8, 5, 10)
backdrop.BackgroundTransparency = 0.35
backdrop.BorderSizePixel = 0
backdrop.Parent = keyGui

local card = Instance.new("Frame")
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.new(0.90, 0, 0.88, 0)
card.BackgroundColor3 = Color3.fromRGB(23, 12, 19)
card.BorderSizePixel = 0
card.ClipsDescendants = true
card.Parent = keyGui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(370, 300)
limit.Parent = card
local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 14)
cardCorner.Parent = card
local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(208, 34, 51)
border.Thickness = 2
border.Parent = card

-- The executor must support both functions to display the local image.
local picture = Instance.new("ImageLabel")
picture.Name = "KeyScreenPhoto"
picture.Size = UDim2.fromScale(1, 1)
picture.BackgroundTransparency = 1
picture.ImageTransparency = 0.48
picture.ScaleType = Enum.ScaleType.Crop
picture.ZIndex = 1
picture.Parent = card
task.spawn(function()
    pcall(function()
        if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then return end
        local url = "https://raw.githubusercontent.com/jh5245629-byteA/floating-aim-esp/refs/heads/main/key-photo.jpg"
        local data = game:HttpGet(url)
        if type(data) ~= "string" or #data == 0 then return end
        local path = "floating-aim-esp-key-photo.jpg"
        writefile(path, data)
        local asset = getcustomasset(path)
        if keyGui.Parent and type(asset) == "string" and asset ~= "" then picture.Image = asset end
    end)
end)
local shade = Instance.new("Frame")
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundColor3 = Color3.fromRGB(12, 5, 9)
shade.BackgroundTransparency = 0.4
shade.BorderSizePixel = 0
shade.ZIndex = 2
shade.Parent = card

local heading = Instance.new("TextLabel")
heading.Size = UDim2.new(1, -24, 0.13, 0)
heading.Position = UDim2.new(0, 12, 0.08, 0)
heading.BackgroundTransparency = 1
heading.Text = "SCRIPT FROM THE AIR"
heading.TextColor3 = Color3.fromRGB(255, 255, 255)
heading.TextScaled = true
heading.Font = Enum.Font.GothamBold
heading.ZIndex = 3
heading.Parent = card
local keyHeading = Instance.new("TextLabel")
keyHeading.Size = UDim2.new(1, -24, 0.12, 0)
keyHeading.Position = UDim2.new(0, 12, 0.23, 0)
keyHeading.BackgroundTransparency = 1
keyHeading.Text = "KEY"
keyHeading.TextColor3 = Color3.fromRGB(255, 48, 61)
keyHeading.TextScaled = true
keyHeading.Font = Enum.Font.GothamBlack
keyHeading.ZIndex = 3
keyHeading.Parent = card
local keyBox = Instance.new("TextBox")
keyBox.Size = UDim2.new(1, -32, 0.16, 0)
keyBox.Position = UDim2.new(0, 16, 0.41, 0)
keyBox.BackgroundColor3 = Color3.fromRGB(32, 27, 32)
keyBox.BackgroundTransparency = 0.08
keyBox.TextColor3 = Color3.new(1, 1, 1)
keyBox.PlaceholderText = "Paste the key from the app"
keyBox.PlaceholderColor3 = Color3.fromRGB(190, 180, 185)
keyBox.Text = ""
keyBox.TextSize = 11
keyBox.Font = Enum.Font.Gotham
keyBox.ClearTextOnFocus = false
keyBox.ZIndex = 3
keyBox.Parent = card
local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 8)
inputCorner.Parent = keyBox
local submit = Instance.new("TextButton")
submit.Size = UDim2.new(1, -32, 0.16, 0)
submit.Position = UDim2.new(0, 16, 0.61, 0)
submit.BackgroundColor3 = Color3.fromRGB(195, 30, 47)
submit.TextColor3 = Color3.new(1, 1, 1)
submit.Text = "UNLOCK"
submit.TextSize = 16
submit.Font = Enum.Font.GothamBold
submit.ZIndex = 3
submit.Parent = card
local submitCorner = Instance.new("UICorner")
submitCorner.CornerRadius = UDim.new(0, 8)
submitCorner.Parent = submit
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -32, 0.16, 0)
status.Position = UDim2.new(0, 16, 0.80, 0)
status.BackgroundTransparency = 1
status.Text = ""
status.TextColor3 = Color3.fromRGB(255, 135, 140)
status.TextSize = 13
status.TextWrapped = true
status.Font = Enum.Font.Gotham
status.ZIndex = 3
status.Parent = card
local unlocked = false
submit.MouseButton1Click:Connect(function()
    local key = string.upper(keyBox.Text):gsub("^%s+", ""):gsub("%s+$", "")
    local payload = key:match("^KEY%-BR([0-9A-Z]+)$")
    local expiryMinute = nil
    if payload and #payload == 8 then
        local value = 0
        local valid = true
        for i = 1, 5 do
            local digit = string.byte(payload, i)
            local n
            if digit >= 48 and digit <= 57 then n = digit - 48
            elseif digit >= 65 and digit <= 90 then n = digit - 65 + 10
            else valid = false; break end
            value = value * 36 + n
        end
        if valid then expiryMinute = value end
    end
    -- Continue accepting the previous long key format until its expiry.
    local oldExpiry, oldToken = key:match("^KEY%-(%d+)%-(%x+)$")
    if oldExpiry and oldToken and #oldToken == 32 then
        if os.time() < tonumber(oldExpiry) then
            unlocked = true
        else
            status.Text = "This key has expired. Generate a new one."
        end
    elseif expiryMinute then
        if math.floor(os.time() / 60) < expiryMinute then
            unlocked = true
        else
            status.Text = "This key has expired. Generate a new one."
        end
    else
        status.Text = "Invalid key. Generate one in the Timed Key Generator app."
    end
end)
while keyGui.Parent and not unlocked do task.wait(0.1) end
if not unlocked then return end
keyGui:Destroy()

-- Remove the previous copy.
local previous = playerGui:FindFirstChild("FloatingAimESP")
if previous then
    previous:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "FloatingAimESP"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local connections = {}
local highlights = {}
local aimEnabled = false
local espEnabled = false
local hitboxEnabled = false
local box2DEnabled = false
local overlays = {}
local originalHitboxes = {}
local hitboxBoxes = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function round(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = object
end

-- Draggable square
local square = Instance.new("TextButton")
square.Name = "Square"
square.Size = UDim2.fromOffset(54, 54)
square.Position = UDim2.fromOffset(30, 170)
square.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
square.Text = "+"
square.TextColor3 = Color3.new(1, 1, 1)
square.TextSize = 30
square.Font = Enum.Font.GothamBold
square.Parent = gui
round(square, 9)

-- Show the chosen picture on the draggable menu button, if the executor
-- supports writing files and converting them to a local Roblox asset.
task.spawn(function()
    local ok = pcall(function()
        if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then return end
        local path = "floating-aim-esp-menu-photo.jpg"
        local url = "https://raw.githubusercontent.com/jh5245629-byteA/floating-aim-esp/refs/heads/main/menu-photo.jpg"
        local data = game:HttpGet(url)
        if type(data) ~= "string" or #data == 0 then return end
        writefile(path, data)
        local asset = getcustomasset(path)
        if not gui.Parent or type(asset) ~= "string" or asset == "" then return end
        local picture = Instance.new("ImageLabel")
        picture.Name = "MenuPhoto"
        picture.Size = UDim2.fromScale(1, 1)
        picture.BackgroundTransparency = 1
        picture.Image = asset
        picture.ScaleType = Enum.ScaleType.Crop
        picture.Active = false
        picture.Parent = square
        round(picture, 9)
        square.Text = ""
        square.ClipsDescendants = true
    end)
    if not ok then warn("Menu photo could not be loaded; using the + button instead.") end
end)

-- Menu
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(200, 260)
panel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
panel.Visible = false
panel.Parent = gui
round(panel, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 36)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "AIM + ESP"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -35, 0, 5)
close.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 16
close.Font = Enum.Font.GothamBold
close.Parent = panel
round(close, 6)

local function positionPanel()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    local pos = square.AbsolutePosition
    local x = pos.X + square.AbsoluteSize.X + 8
    local y = pos.Y

    if x + panel.AbsoluteSize.X > viewport.X then
        x = pos.X - panel.AbsoluteSize.X - 8
    end

    x = math.clamp(x, 0, math.max(0, viewport.X - panel.AbsoluteSize.X))
    y = math.clamp(y, 0, math.max(0, viewport.Y - panel.AbsoluteSize.Y))
    panel.Position = UDim2.fromOffset(x, y)
end

local function makeToggle(label, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 42)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 15
    button.Font = Enum.Font.GothamBold
    button.Text = label .. ": OFF"
    button.Parent = panel
    round(button, 7)

    connect(button.MouseButton1Click, function()
        local enabled = callback()
        button.Text = label .. (enabled and ": ON" or ": OFF")
        button.BackgroundColor3 = enabled
            and Color3.fromRGB(35, 140, 75)
            or Color3.fromRGB(60, 60, 60)
    end)
end

local function clearESP()
    for other, highlight in pairs(highlights) do
        highlight:Destroy()
        highlights[other] = nil
    end
end

makeToggle("Head aim", 45, function()
    aimEnabled = not aimEnabled
    return aimEnabled
end)

makeToggle("Color ESP", 95, function()
    espEnabled = not espEnabled
    if not espEnabled then
        clearESP()
    end
    return espEnabled
end)

-- Client-side size change only: server-side hit validation may reject side shots.
local function restoreHitboxes()
    for part, box in pairs(hitboxBoxes) do
        box:Destroy()
        hitboxBoxes[part] = nil
    end
    for part, original in pairs(originalHitboxes) do
        if part.Parent then
            pcall(function()
                part.Size = original.Size
                part.CanCollide = original.CanCollide
            end)
        end
        originalHitboxes[part] = nil
    end
end

makeToggle("Hitbox 50", 145, function()
    hitboxEnabled = not hitboxEnabled
    if not hitboxEnabled then restoreHitboxes() end
    return hitboxEnabled
end)

-- 2D player boxes and health bars, independent of the 3D highlight.
local function clear2D()
    for other, item in pairs(overlays) do
        item.frame:Destroy()
        overlays[other] = nil
    end
end

makeToggle("2D Box + HP", 195, function()
    box2DEnabled = not box2DEnabled
    if not box2DEnabled then clear2D() end
    return box2DEnabled
end)

local function createOverlay(other)
    local frame = Instance.new("Frame")
    frame.Name = "Player2DBox"
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.ZIndex = 2
    frame.Parent = gui

    local outline = Instance.new("UIStroke")
    outline.Color = Color3.fromHSV((other.UserId % 100) / 100, 1, 1)
    outline.Thickness = 2
    outline.Parent = frame

    local background = Instance.new("Frame")
    background.Position = UDim2.new(0, -8, 0, 0)
    background.Size = UDim2.new(0, 5, 1, 0)
    background.BackgroundColor3 = Color3.new(0, 0, 0)
    background.BorderSizePixel = 0
    background.ZIndex = 3
    background.Parent = frame

    local bar = Instance.new("Frame")
    bar.AnchorPoint = Vector2.new(0, 1)
    bar.Position = UDim2.new(0, 1, 1, -1)
    bar.Size = UDim2.new(1, -2, 1, -2)
    bar.BorderSizePixel = 0
    bar.ZIndex = 4
    bar.Parent = background

    local label = Instance.new("TextLabel")
    label.Position = UDim2.new(0, 0, 0, -19)
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0
    label.TextSize = 12
    label.Font = Enum.Font.GothamBold
    label.ZIndex = 3
    label.Parent = frame
    return {frame = frame, bar = bar, label = label}
end

connect(RunService.RenderStepped, function()
    if not box2DEnabled then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local active = {}
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= localPlayer then
            local character = other.Character
            local head = character and character:FindFirstChild("Head")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local human = character and character:FindFirstChildOfClass("Humanoid")
            if head and root and human and human.Health > 0 and human.MaxHealth > 0 then
                active[other] = true
                local item = overlays[other]
                if not item then
                    item = createOverlay(other)
                    overlays[other] = item
                end
                -- Use positions, not the root part size, so Hitbox 50 doesn't inflate the 2D box.
                local top, topVisible = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.8, 0))
                local bottom = camera:WorldToViewportPoint(root.Position - Vector3.new(0, human.HipHeight + 1.2, 0))
                local height = math.abs(bottom.Y - top.Y)
                if topVisible and top.Z > 0 and bottom.Z > 0 and height >= 2 then
                    height = math.clamp(height, 2, camera.ViewportSize.Y * 2)
                    local width = height * 0.6
                    item.frame.Position = UDim2.fromOffset(top.X - width / 2, math.min(top.Y, bottom.Y))
                    item.frame.Size = UDim2.fromOffset(width, height)
                    local fraction = math.clamp(human.Health / human.MaxHealth, 0, 1)
                    item.bar.Size = UDim2.new(1, -2, fraction, -2 * fraction)
                    item.bar.BackgroundColor3 = Color3.fromHSV(fraction / 3, 1, 1)
                    item.label.Text = math.ceil(human.Health) .. " / " .. math.ceil(human.MaxHealth)
                    item.frame.Visible = true
                else
                    item.frame.Visible = false
                end
            end
        end
    end
    for other, item in pairs(overlays) do
        if not active[other] then
            item.frame:Destroy()
            overlays[other] = nil
        end
    end
end)

task.spawn(function()
    while gui.Parent do
        if hitboxEnabled then
            for _, other in ipairs(Players:GetPlayers()) do
                if other ~= localPlayer then
                    local character = other.Character
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    if root and root:IsA("BasePart") then
                        pcall(function()
                            if not originalHitboxes[root] then
                                originalHitboxes[root] = {
                                    Size = root.Size, CanCollide = root.CanCollide
                                }
                            end
                            root.Size = Vector3.new(50, 50, 50)
                            root.CanCollide = false
                            if not hitboxBoxes[root] then
                                local box = Instance.new("BoxHandleAdornment")
                                box.Name = "Hitbox50Visual"
                                box.Adornee = root
                                box.Size = Vector3.new(50, 50, 50)
                                box.Color3 = Color3.fromHSV((other.UserId % 100) / 100, 1, 1)
                                box.Transparency = 0.8
                                box.AlwaysOnTop = true
                                box.ZIndex = 1
                                box.Parent = gui
                                hitboxBoxes[root] = box
                            end
                        end)
                    end
                end
            end
            for part in pairs(originalHitboxes) do
                if not part.Parent then
                    originalHitboxes[part] = nil
                    if hitboxBoxes[part] then
                        hitboxBoxes[part]:Destroy()
                        hitboxBoxes[part] = nil
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

connect(close.MouseButton1Click, function()
    panel.Visible = false
end)

-- Drag with touch or mouse. Tap without dragging to open/close.
local dragInput
local startPointer
local startPosition
local moved = false

connect(square.InputBegan, function(input)
    local kind = input.UserInputType

    if kind ~= Enum.UserInputType.Touch
        and kind ~= Enum.UserInputType.MouseButton1 then
        return
    end

    dragInput = input
    startPointer = input.Position
    startPosition = square.AbsolutePosition
    moved = false
end)

connect(UserInputService.InputChanged, function(input)
    if not dragInput then return end

    local isTouch = dragInput.UserInputType == Enum.UserInputType.Touch

    if isTouch and input ~= dragInput then return end
    if not isTouch
        and input.UserInputType ~= Enum.UserInputType.MouseMovement then
        return
    end

    local delta = input.Position - startPointer
    if delta.Magnitude > 5 then
        moved = true
    end

    if moved then
        local camera = workspace.CurrentCamera
        if not camera then return end

        local viewport = camera.ViewportSize
        local x = startPosition.X + delta.X
        local y = startPosition.Y + delta.Y

        square.Position = UDim2.fromOffset(
            math.clamp(x, 0, math.max(0, viewport.X - 54)),
            math.clamp(y, 0, math.max(0, viewport.Y - 54))
        )

        positionPanel()
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input ~= dragInput then return end

    dragInput = nil

    if not moved then
        panel.Visible = not panel.Visible
        if panel.Visible then
            positionPanel()
        end
    end
end)

-- FOV circle
local circle = Instance.new("Frame")
circle.Name = "FOV"
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.Position = UDim2.fromScale(0.5, 0.5)
circle.Size = UDim2.fromOffset(FOV * 2, FOV * 2)
circle.BackgroundTransparency = 1
circle.Visible = false
circle.Parent = gui
round(circle, FOV)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.new(1, 1, 1)
stroke.Thickness = 1.5
stroke.Parent = circle

-- Closest living player's head within the FOV.
local function findTarget(camera)
    local center = camera.ViewportSize / 2
    local closest = nil
    local closestDistance = FOV

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= localPlayer then
            local character = other.Character
            local head = character and character:FindFirstChild("Head")
            local humanoid = character
                and character:FindFirstChildOfClass("Humanoid")

            if head and humanoid and humanoid.Health > 0 then
                local point, onScreen =
                    camera:WorldToViewportPoint(head.Position)

                if onScreen and point.Z > 0 then
                    local distance =
                        (Vector2.new(point.X, point.Y) - center).Magnitude

                    if distance < closestDistance then
                        closestDistance = distance
                        closest = head
                    end
                end
            end
        end
    end

    return closest
end

-- Run after Roblox's normal camera update.
local renderName = "FloatingAimESP_Camera"

RunService:BindToRenderStep(
    renderName,
    Enum.RenderPriority.Camera.Value + 1,
    function()
        circle.Visible = aimEnabled
        if not aimEnabled then return end

        local camera = workspace.CurrentCamera
        if not camera then return end

        local head = findTarget(camera)
        if head then
            camera.CFrame = CFrame.lookAt(
                camera.CFrame.Position,
                head.Position
            )
        end
    end
)

-- Colorful ESP, updated when players spawn or leave.
task.spawn(function()
    while gui.Parent do
        if espEnabled then
            local active = {}

            for _, other in ipairs(Players:GetPlayers()) do
                if other ~= localPlayer and other.Character then
                    local character = other.Character
                    active[other] = true

                    local highlight = highlights[other]

                    if not highlight or highlight.Adornee ~= character then
                        if highlight then
                            highlight:Destroy()
                        end

                        highlight = Instance.new("Highlight")
                        highlight.Adornee = character
                        highlight.DepthMode =
                            Enum.HighlightDepthMode.AlwaysOnTop
                        highlight.FillColor = Color3.fromHSV(
                            (other.UserId % 100) / 100,
                            1,
                            1
                        )
                        highlight.OutlineColor = Color3.new(1, 1, 1)
                        highlight.FillTransparency = 0.45
                        highlight.Parent = gui
                        highlights[other] = highlight
                    end
                end
            end

            for other, highlight in pairs(highlights) do
                if not active[other] then
                    highlight:Destroy()
                    highlights[other] = nil
                end
            end
        end

        task.wait(0.5)
    end
end)

gui.Destroying:Connect(function()
    clear2D()
    restoreHitboxes()
    RunService:UnbindFromRenderStep(renderName)
    clearESP()

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end
end)
