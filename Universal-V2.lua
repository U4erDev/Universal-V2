-- U4erDev Universal — Part 1/7
-- Executor: Synapse X / Delta / Fluxus / Wave
-- CoreGui write required. Ganti CoreGui -> PlayerGui kalau executor reject.

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer

-- ================= STATE =================
local State = {
    fly = false,
    flySpeed = 50,
    infSpeed = false,
    tpwalk = false,
    tpwalkSpeed = 60,
    noclip = false,
    shocklock = false,
    infJump = false,
    esp = false,
    freecam = false,
    flyBV = nil,
    flyBG = nil,
    flyConn = nil,
    infSpeedConn = nil,
    tpwalkConn = nil,
    noclipConn = nil,
    shocklockConn = nil,
    infJumpConn = nil,
    freecamConn = nil,
    freecamCam = nil,
    highlights = {},
    espConn = nil,
    flyKeys = {},
}

-- ================= HELPERS =================
local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function corner(parent, r)
    return make("UICorner", {CornerRadius = UDim.new(0, r or 8)}, parent)
end

local function stroke(parent, color, thick)
    return make("UIStroke", {
        Color = color or Color3.fromRGB(60, 60, 60),
        Thickness = thick or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function newButton(parent, text, size, pos, color)
    local b = make("TextButton", {
        Size = size,
        Position = pos,
        BackgroundColor3 = color or Color3.fromRGB(35, 35, 35),
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = Color3.fromRGB(230, 230, 230),
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, parent)
    corner(b, 6)
    stroke(b, Color3.fromRGB(70, 70, 70), 1)
    return b
end

local function newLabel(parent, text, size, pos, color, textSize)
    return make("TextLabel", {
        Size = size,
        Position = pos,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Color3.fromRGB(230, 230, 230),
        TextSize = textSize or 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

-- ================= SCREENGUI =================
if CoreGui:FindFirstChild("U4erDevUniversal") then
    CoreGui.U4erDevUniversal:Destroy()
end
local gui = make("ScreenGui", {
    Name = "U4erDevUniversal",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
}, CoreGui)

-- ================= MAIN TAB (85%) =================
local main = make("Frame", {
    Name = "MainTab",
    Size = UDim2.new(0.85, 0, 0.85, 0),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(10, 10, 10),
    BorderSizePixel = 0,
    Active = true,
    Visible = true,
}, gui)
corner(main, 14)
stroke(main, Color3.fromRGB(80, 80, 80), 2)

-- top bar (buat drag)
local topBar = make("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, 46),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundTransparency = 1,
    Active = true,
}, main)

-- tombol X tutup main tab
local closeMain = newButton(topBar, "X",
    UDim2.new(0, 34, 0, 34),
    UDim2.new(1, -42, 0, 6),
    Color3.fromRGB(50, 20, 20))
closeMain.TextColor3 = Color3.fromRGB(255, 90, 90)
closeMain.TextSize = 20

-- label "U4erDev Universal" di bawah X
local brand = newLabel(main, "U4erDev Universal",
    UDim2.new(1, -20, 0, 20),
    UDim2.new(0, 10, 0, 50),
    Color3.fromRGB(180, 180, 180), 14)
brand.TextXAlignment = Enum.TextXAlignment.Left
brand.Font = Enum.Font.GothamBold

-- scroll body buat isi fitur
local body = make("ScrollingFrame", {
    Name = "Body",
    Size = UDim2.new(1, -20, 1, -80),
    Position = UDim2.new(0, 10, 0, 75),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 6,
    ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, main)

local bodyLayout = make("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, body)
make("UIPadding", {
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 4),
}, body)

-- drag main tab
local dragging, dragStart, startPos = false, nil, nil
topBar.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inp.Position
        startPos = main.Position
    end
end)
UIS.InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- ================= TOMBOL "U" KECIL =================
local mini = make("TextButton", {
    Name = "MiniButton",
    Size = UDim2.new(0, 52, 0, 52),
    Position = UDim2.new(0, 20, 0.5, -26),
    BackgroundColor3 = Color3.fromRGB(10, 10, 10),
    BorderSizePixel = 0,
    Text = "U",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 28,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    Visible = false,
    Active = true,
}, gui)
corner(mini, 8)
stroke(mini, Color3.fromRGB(255, 60, 60), 2)

-- mini draggable juga
local miniDrag, miniStart, miniPos = false, nil, nil
mini.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        miniDrag = true
        miniStart = inp.Position
        miniPos = mini.Position
    end
end)
UIS.InputChanged:Connect(function(inp)
    if miniDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - miniStart
        mini.Position = UDim2.new(miniPos.X.Scale, miniPos.X.Offset + d.X, miniPos.Y.Scale, miniPos.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        miniDrag = false
    end
end)

closeMain.MouseButton1Click:Connect(function()
    main.Visible = false
    mini.Visible = true
end)
mini.MouseButton1Click:Connect(function()
    main.Visible = true
    mini.Visible = false
end)

-- expose ke part selanjutnya
_G.U4er = {
    State = State,
    Gui = gui,
    Main = main,
    Body = body,
    Helpers = {make = make, corner = corner, stroke = stroke, newButton = newButton, newLabel = newLabel},
}
-- U4erDev Universal — Part 2/7
-- Requires Part 1 loaded.

local U = _G.U4er
local State, body = U.State, U.Body
local make, corner, stroke, newButton, newLabel = U.Helpers.make, U.Helpers.corner, U.Helpers.stroke, U.Helpers.newButton, U.Helpers.newLabel

local UIS, RunService, Workspace = game:GetService("UserInputService"), game:GetService("RunService"), game:GetService("Workspace")
local LP = game.Players.LocalPlayer

-- ================= FLY FRAME =================
local flyFrame = make("Frame", {
    Name = "FlyFrame",
    Size = UDim2.new(1, 0, 0, 240),
    BackgroundColor3 = Color3.fromRGB(18, 18, 18),
    BorderSizePixel = 0,
    LayoutOrder = 1,
}, body)
corner(flyFrame, 10)
stroke(flyFrame, Color3.fromRGB(70, 70, 70), 1)

local flyTitle = newLabel(flyFrame, "Fly",
    UDim2.new(1, -60, 0, 32),
    UDim2.new(0, 12, 0, 6),
    Color3.fromRGB(255, 255, 255), 18)
flyTitle.Font = Enum.Font.GothamBold

-- X besar buat close fly
local flyClose = newButton(flyFrame, "X",
    UDim2.new(0, 32, 0, 32),
    UDim2.new(1, -44, 0, 6),
    Color3.fromRGB(50, 20, 20))
flyClose.TextColor3 = Color3.fromRGB(255, 90, 90)
flyClose.TextSize = 18

-- kotak speed display (hitam)
local speedBox = make("TextLabel", {
    Name = "SpeedDisplay",
    Size = UDim2.new(0, 120, 0, 60),
    Position = UDim2.new(0, 12, 0, 46),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    Text = "Speed\n50",
    TextColor3 = Color3.fromRGB(100, 200, 255),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
}, flyFrame)
corner(speedBox, 8)
stroke(speedBox, Color3.fromRGB(60, 60, 60), 1)

-- tombol + / -
local speedPlus = newButton(flyFrame, "+",
    UDim2.new(0, 60, 0, 40),
    UDim2.new(0, 145, 0, 46),
    Color3.fromRGB(30, 50, 30))
speedPlus.TextColor3 = Color3.fromRGB(100, 255, 100)
speedPlus.TextSize = 22

local speedMinus = newButton(flyFrame, "-",
    UDim2.new(0, 60, 0, 40),
    UDim2.new(0, 145, 0, 92),
    Color3.fromRGB(50, 30, 30))
speedMinus.TextColor3 = Color3.fromRGB(255, 100, 100)
speedMinus.TextSize = 22

-- toggle fly
local flyToggle = newButton(flyFrame, "Fly: OFF",
    UDim2.new(0, 130, 0, 60),
    UDim2.new(0, 215, 0, 46),
    Color3.fromRGB(40, 40, 40))
flyToggle.TextSize = 15

-- tombol "X besar" close seluruh frame fly (matiin fly + hide)
local flyHide = newButton(flyFrame, "X CLOSE FLY",
    UDim2.new(1, -24, 0, 32),
    UDim2.new(0, 12, 0, 200),
    Color3.fromRGB(60, 20, 20))
flyHide.TextSize = 13
flyHide.TextColor3 = Color3.fromRGB(255, 120, 120)

-- ================= FLY LOGIC =================
local function updateSpeedUI()
    speedBox.Text = "Speed\n" .. tostring(math.floor(State.flySpeed))
end

local function stopFly()
    State.fly = false
    flyToggle.Text = "Fly: OFF"
    flyToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    if State.flyBV then State.flyBV:Destroy(); State.flyBV = nil end
    if State.flyBG then State.flyBG:Destroy(); State.flyBG = nil end
    if State.flyConn then State.flyConn:Disconnect(); State.flyConn = nil end
end

local function startFly()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    State.fly = true
    flyToggle.Text = "Fly: ON"
    flyToggle.BackgroundColor3 = Color3.fromRGB(30, 80, 30)

    local bv = Instance.new("BodyVelocity")
    bv.Name = "U4erFlyBV"
    bv.Velocity = Vector3.zero
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bv.Parent = hrp
    State.flyBV = bv

    local bg = Instance.new("BodyGyro")
    bg.Name = "U4erFlyBG"
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bg.P = 1000
    bg.D = 50
    bg.CFrame = hrp.CFrame
    bg.Parent = hrp
    State.flyBG = bg

    hum.PlatformStand = true

    local cam = Workspace.CurrentCamera
    State.flyConn = RunService.RenderStepped:Connect(function()
        if not State.fly or not State.flyBV or not State.flyBV.Parent then return end
        local move = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
        if move.Magnitude > 0 then move = move.Unit end
        State.flyBV.Velocity = move * State.flySpeed
        State.flyBG.CFrame = cam.CFrame
    end)
end

flyToggle.MouseButton1Click:Connect(function()
    if State.fly then stopFly() else startFly() end
end)

speedPlus.MouseButton1Click:Connect(function()
    State.flySpeed = math.min(State.flySpeed + 10, 1000)
    updateSpeedUI()
end)

speedMinus.MouseButton1Click:Connect(function()
    State.flySpeed = math.max(State.flySpeed - 10, 10)
    updateSpeedUI()
end)

-- X close fly: matiin fly + sembunyiin frame (bisa dibuka lagi nanti)
flyClose.MouseButton1Click:Connect(function()
    stopFly()
    flyFrame.Visible = false
    if _G.U4er.OnFlyClosed then _G.U4er.OnFlyClosed() end
end)

flyHide.MouseButton1Click:Connect(function()
    stopFly()
    flyFrame.Visible = false
    if _G.U4er.OnFlyClosed then _G.U4er.OnFlyClosed() end
end)

-- handler respawn
LP.CharacterAdded:Connect(function()
    if State.fly then
        task.wait(0.5)
        stopFly()
        startFly()
    end
end)

updateSpeedUI()
_G.U4er.FlyFrame = flyFrame
-- U4erDev Universal — Part 3/7
-- Requires Part 1+2.

local U = _G.U4er
local State, body = U.State, U.Body
local make, corner, stroke, newButton, newLabel = U.Helpers.make, U.Helpers.corner, U.Helpers.stroke, U.Helpers.newButton, U.Helpers.newLabel

local RunService, Workspace = game:GetService("RunService"), game:GetService("Workspace")
local UIS = game:GetService("UserInputService")
local LP = game.Players.LocalPlayer

-- helper: bikin row toggle button
local function toggleRow(text, layoutOrder, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Color3.fromRGB(18, 18, 18),
        BorderSizePixel = 0,
        LayoutOrder = layoutOrder,
    }, body)
    corner(row, 8)
    stroke(row, Color3.fromRGB(60, 60, 60), 1)
    local lbl = newLabel(row, text,
        UDim2.new(1, -130, 1, 0),
        UDim2.new(0, 14, 0, 0),
        Color3.fromRGB(230, 230, 230), 15)
    local btn = newButton(row, "OFF",
        UDim2.new(0, 100, 0, 32),
        UDim2.new(1, -110, 0, 6),
        Color3.fromRGB(45, 45, 45))
    btn.TextSize = 14
    local on = false
    btn.MouseButton1Click:Connect(function()
        on = not on
        if on then
            btn.Text = "ON"
            btn.BackgroundColor3 = Color3.fromRGB(30, 90, 30)
        else
            btn.Text = "OFF"
            btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        end
        callback(on)
    end)
    return row, btn
end

-- ================= INFINITE SPEED =================
toggleRow("Infinite Speed", 10, function(on)
    State.infSpeed = on
    if State.infSpeedConn then State.infSpeedConn:Disconnect(); State.infSpeedConn = nil end
    if on then
        State.infSpeedConn = RunService.Heartbeat:Connect(function()
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = math.huge > 1e6 and 1e6 or 1e6 end
        end)
    else
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16 end
    end
end)

-- ================= TPWALK =================
toggleRow("TPWalk", 11, function(on)
    State.tpwalk = on
    if State.tpwalkConn then State.tpwalkConn:Disconnect(); State.tpwalkConn = nil end
    if on then
        State.tpwalkConn = RunService.Heartbeat:Connect(function()
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hrp or not hum then return end
            local mv = hum.MoveDirection
            if mv.Magnitude > 0.1 then
                hrp.CFrame = hrp.CFrame + mv * (State.tpwalkSpeed / 60)
            end
        end)
    end
end)

-- ================= NOCLIP =================
toggleRow("Noclip", 12, function(on)
    State.noclip = on
    if State.noclipConn then State.noclipConn:Disconnect(); State.noclipConn = nil end
    if on then
        State.noclipConn = RunService.Stepped:Connect(function()
            local char = LP.Character
            if not char then return end
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    p.CanCollide = false
                end
            end
        end)
    else
        local char = LP.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end)

-- ================= SHOCKLOCK =================
-- shocklock = kunci target biar kena "shock" terus (BodyVelocity kecil + rotasi ngunci)
-- implementasi: kunci char di posisi tetap + spin
toggleRow("Shocklock", 13, function(on)
    State.shocklock = on
    if State.shocklockConn then State.shocklockConn:Disconnect(); State.shocklockConn = nil end
    if on then
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local anchorPos = hrp.Position
        State.shocklockConn = RunService.Heartbeat:Connect(function()
            local c = LP.Character
            local h = c and c:FindFirstChild("HumanoidRootPart")
            if not h then return end
            h.CFrame = CFrame.new(anchorPos) * CFrame.Angles(0, tick() * 5, 0)
        end)
    end
end)

-- ================= INF JUMP =================
toggleRow("Inf Jump", 14, function(on)
    State.infJump = on
    if State.infJumpConn then State.infJumpConn:Disconnect(); State.infJumpConn = nil end
    if on then
        State.infJumpConn = UIS.JumpRequest:Connect(function()
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end
end)
-- U4erDev Universal — Part 4/7
-- Requires Part 1+2+3.

local U = _G.U4er
local State, body = U.State, U.Body
local make, corner, stroke, newButton, newLabel = U.Helpers.make, U.Helpers.corner, U.Helpers.stroke, U.Helpers.newButton, U.Helpers.newLabel

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer

-- ================= ESP ROW =================
local espRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Color3.fromRGB(18, 18, 18),
    BorderSizePixel = 0,
    LayoutOrder = 20,
}, body)
corner(espRow, 8)
stroke(espRow, Color3.fromRGB(60, 60, 60), 1)

local espLbl = newLabel(espRow, "Player ESP (cyan)",
    UDim2.new(1, -130, 1, 0),
    UDim2.new(0, 14, 0, 0),
    Color3.fromRGB(230, 230, 230), 15)

local espBtn = newButton(espRow, "OFF",
    UDim2.new(0, 100, 0, 32),
    UDim2.new(1, -110, 0, 6),
    Color3.fromRGB(45, 45, 45))
espBtn.TextSize = 14

-- ================= ESP LOGIC =================
local function clearESP()
    for _, h in pairs(State.highlights) do
        if h and h.Parent then h:Destroy() end
    end
    State.highlights = {}
end

local function buildESPFor(char)
    if not char then return end
    local hl = char:FindFirstChild("U4erESP")
    if hl then hl:Destroy() end
    local new = Instance.new("Highlight")
    new.Name = "U4erESP"
    new.FillColor = Color3.fromRGB(120, 220, 255)
    new.OutlineColor = Color3.fromRGB(180, 240, 255)
    new.FillTransparency = 0.55
    new.OutlineTransparency = 0.0
    new.Adornee = char
    new.Parent = char
    State.highlights[char] = new

    -- billboard nama
    local head = char:FindFirstChild("Head")
    if head then
        local existing = head:FindFirstChild("U4erName")
        if existing then existing:Destroy() end
        local bb = Instance.new("BillboardGui")
        bb.Name = "U4erName"
        bb.Size = UDim2.new(0, 200, 0, 30)
        bb.StudsOffset = Vector3.new(0, 2.5, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.Parent = head
        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.BackgroundTransparency = 1
        txt.Text = LP.Name -- replaced below
        txt.TextColor3 = Color3.fromRGB(120, 220, 255)
        txt.TextStrokeTransparency = 0.5
        txt.TextSize = 14
        txt.Font = Enum.Font.GothamBold
        txt.Parent = bb
    end
end

local function refreshESP()
    -- hapus yang bukan player lagi
    for char, hl in pairs(State.highlights) do
        if not char.Parent or not char:FindFirstChildOfClass("Humanoid") then
            hl:Destroy()
            State.highlights[char] = nil
        end
    end
    -- tambah pemain baru
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local char = plr.Character
            if not State.highlights[char] or not State.highlights[char].Parent then
                buildESPFor(char)
            end
            -- update nama
            local head = char:FindFirstChild("Head")
            if head then
                local bb = head:FindFirstChild("U4erName")
                if bb then
                    local txt = bb:FindFirstChildOfClass("TextLabel")
                    if txt then txt.Text = plr.Name end
                end
            end
        end
    end
end

local function startESP()
    State.esp = true
    espBtn.Text = "ON"
    espBtn.BackgroundColor3 = Color3.fromRGB(30, 90, 30)
    refreshESP()
    State.espConn = RunService.Heartbeat:Connect(function()
        if State.esp then refreshESP() end
    end)
end

local function stopESP()
    State.esp = false
    espBtn.Text = "OFF"
    espBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    if State.espConn then State.espConn:Disconnect(); State.espConn = nil end
    clearESP()
end

espBtn.MouseButton1Click:Connect(function()
    if State.esp then stopESP() else startESP() end
end)

-- respawn handling
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function(char)
        if State.esp then task.wait(0.3); buildESPFor(char) end
    end)
end)
LP.CharacterAdded:Connect(function()
    if State.esp then
        task.wait(0.5)
        stopESP()
        startESP()
    end
end)
-- U4erDev Universal — Part 5/7
-- Requires Part 1-4.

local U = _G.U4er
local State, body = U.State, U.Body
local make, corner, stroke, newButton, newLabel = U.Helpers.make, U.Helpers.corner, U.Helpers.stroke, U.Helpers.newButton, U.Helpers.newLabel

local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

-- ================= FREECAM =================
local freecamRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Color3.fromRGB(18, 18, 18),
    BorderSizePixel = 0,
    LayoutOrder = 30,
}, body)
corner(freecamRow, 8)
stroke(freecamRow, Color3.fromRGB(60, 60, 60), 1)
newLabel(freecamRow, "Freecam (WASD+Q/E, Shift speed)",
    UDim2.new(1, -130, 1, 0), UDim2.new(0, 14, 0, 0), Color3.fromRGB(230, 230, 230), 13)
local freecamBtn = newButton(freecamRow, "OFF",
    UDim2.new(0, 100, 0, 32), UDim2.new(1, -110, 0, 6), Color3.fromRGB(45, 45, 45))
freecamBtn.TextSize = 14

local function stopFreecam()
    State.freecam = false
    freecamBtn.Text = "OFF"
    freecamBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    if State.freecamConn then State.freecamConn:Disconnect(); State.freecamConn = nil end
    if State.freecamCam then
        State.freecamCam:Destroy()
        State.freecamCam = nil
    end
    Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    local char = LP.Character
    local head = char and char:FindFirstChild("Head")
    if head then Workspace.CurrentCamera.CameraSubject = head end
end

local function startFreecam()
    State.freecam = true
    freecamBtn.Text = "ON"
    freecamBtn.BackgroundColor3 = Color3.fromRGB(30, 90, 30)

    local cam = Workspace.CurrentCamera
    local camCF = cam.CFrame
    local camPos = camCF.Position

    cam.CameraType = Enum.CameraType.Scriptable

    local yaw, pitch = 0, 0
    local speed = 60

    State.freecamConn = UIS.InputChanged:Connect(function(inp)
        if not State.freecam then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement then
            yaw -= inp.Delta.X * 0.3
            pitch = math.clamp(pitch - inp.Delta.Y * 0.3, -89, 89)
        end
    end)

    local moveConn = UIS.InputBegan:Connect(function(inp, gp)
        if gp then return end
    end)
    -- cleanup moveConn with freecamConn
    table.insert(_G.U4er, nil) -- noop to keep table shape
    State.freecamMoveConn = moveConn

    local renderConn = RunService.RenderStepped:Connect(function(dt)
        if not State.freecam then return end
        local rot = CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, 0)
        local fwd = rot.LookVector
        local right = rot.RightVector
        local up = Vector3.new(0, 1, 0)
        local mv = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then mv += fwd end
        if UIS:IsKeyDown(Enum.KeyCode.S) then mv -= fwd end
        if UIS:IsKeyDown(Enum.KeyCode.D) then mv += right end
        if UIS:IsKeyDown(Enum.KeyCode.A) then mv -= right end
        if UIS:IsKeyDown(Enum.KeyCode.E) then mv += up end
        if UIS:IsKeyDown(Enum.KeyCode.Q) then mv -= up end
        local sp = speed * (UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 3 or 1)
        if mv.Magnitude > 0 then mv = mv.Unit * sp * dt end
        camPos = camPos + mv
        cam.CFrame = CFrame.new(camPos) * rot
    end)
    State.freecamRenderConn = renderConn
end

freecamBtn.MouseButton1Click:Connect(function()
    if State.freecam then stopFreecam() else startFreecam() end
end)

-- pastikan freecam cleanup rapi
local oldStop = stopFreecam
stopFreecam = function()
    oldStop()
    if State.freecamRenderConn then State.freecamRenderConn:Disconnect(); State.freecamRenderConn = nil end
    if State.freecamMoveConn then State.freecamMoveConn:Disconnect(); State.freecamMoveConn = nil end
end

-- ================= TELEPORT =================
local tpRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Color3.fromRGB(18, 18, 18),
    BorderSizePixel = 0,
    LayoutOrder = 40,
}, body)
corner(tpRow, 8)
stroke(tpRow, Color3.fromRGB(60, 60, 60), 1)
newLabel(tpRow, "Teleport (ke mouse aim)",
    UDim2.new(1, -130, 1, 0), UDim2.new(0, 14, 0, 0), Color3.fromRGB(230, 230, 230), 14)
local tpBtn = newButton(tpRow, "GO",
    UDim2.new(0, 100, 0, 32), UDim2.new(1, -110, 0, 6), Color3.fromRGB(30, 60, 90))
tpBtn.TextSize = 14

tpBtn.MouseButton1Click:Connect(function()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local cam = Workspace.CurrentCamera
    local mouse = UIS:GetMouseLocation()
    local ray = cam:ViewportPointToRay(mouse.X, mouse.Y)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {char}
    params.FilterType = Enum.RaycastFilterType.Blacklist
    local result = Workspace:Raycast(ray.Origin, ray.Direction * 500, params)
    if result then
        hrp.CFrame = CFrame.new(result.Position + Vector3.new(0, 3, 0))
    end
end)

-- ================= WALL TP =================
local wallRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Color3.fromRGB(18, 18, 18),
    BorderSizePixel = 0,
    LayoutOrder = 41,
}, body)
corner(wallRow, 8)
stroke(wallRow, Color3.fromRGB(60, 60, 60), 1)
newLabel(wallRow, "Wall TP (nembus tembok ke arah kamera)",
    UDim2.new(1, -130, 1, 0), UDim2.new(0, 14, 0, 0), Color3.fromRGB(230, 230, 230), 13)
local wallBtn = newButton(wallRow, "GO",
    UDim2.new(0, 100, 0, 32), UDim2.new(1, -110, 0, 6), Color3.fromRGB(30, 60, 90))
wallBtn.TextSize = 14

wallBtn.MouseButton1Click:Connect(function()
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local cam = Workspace.CurrentCamera
    local target = cam.CFrame.Position + cam.CFrame.LookVector * 30
    hrp.CFrame = CFrame.new(target + Vector3.new(0, 3, 0))
end)
-- U4erDev Universal — Part 6/7
-- Requires Part 1-5.

local U = _G.U4er
local State, body = U.State, U.Body
local make, corner, stroke, newButton, newLabel = U.Helpers.make, U.Helpers.corner, U.Helpers.stroke, U.Helpers.newButton, U.Helpers.newLabel

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

-- ================= BRUTAL MODE (dari script lo) =================
local DAMAGE_INTERVAL = 0.5
local DAMAGE_PER_TICK = 25
local VOID_Y_POSITION = -500
local MIN_NAME_LENGTH = 3

local isActive = false
local targetNames = {}
local activeThreads = {}

local function isPlayerTargeted(playerName)
    local lowerName = string.lower(playerName)
    if targetNames[lowerName] then return true end
    for targetName in pairs(targetNames) do
        if string.find(lowerName, targetName, 1, true) then return true end
    end
    return false
end

local function brutalizeAndVoid(targetPlayer)
    if activeThreads[targetPlayer] then task.cancel(activeThreads[targetPlayer]) end
    activeThreads[targetPlayer] = task.spawn(function()
        while isActive do
            local character = targetPlayer.Character
            if not character then break end
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if not humanoid or humanoid.Health <= 0 then break end
            humanoid:TakeDamage(DAMAGE_PER_TICK)
            task.wait(DAMAGE_INTERVAL)
        end
        if isActive then
            task.wait(0.1)
            local deadChar = targetPlayer.Character
            if deadChar and deadChar.PrimaryPart then
                deadChar:SetPrimaryPartCFrame(CFrame.new(0, VOID_Y_POSITION, 0))
                local explosion = Instance.new("Explosion")
                explosion.Position = Vector3.new(0, VOID_Y_POSITION, 0)
                explosion.BlastRadius = 15
                explosion.Parent = workspace
                local humanoid = deadChar:FindFirstChildOfClass("Humanoid")
                if humanoid then humanoid.Health = 0 end
            end
        end
    end)
end

local function updateAllPlayers()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP then
            if isActive and isPlayerTargeted(player.Name) then
                brutalizeAndVoid(player)
            else
                if activeThreads[player] then
                    task.cancel(activeThreads[player])
                    activeThreads[player] = nil
                end
            end
        end
    end
end

-- UI Brutal Mode
local brutalFrame = make("Frame", {
    Size = UDim2.new(1, 0, 0, 200),
    BackgroundColor3 = Color3.fromRGB(18, 18, 18),
    BorderSizePixel = 0,
    LayoutOrder = 50,
}, body)
corner(brutalFrame, 8)
stroke(brutalFrame, Color3.fromRGB(80, 30, 30), 1)

local brutalTitle = newLabel(brutalFrame, "Brutal Mode",
    UDim2.new(1, -20, 0, 28), UDim2.new(0, 12, 0, 6), Color3.fromRGB(255, 90, 90), 18)
brutalTitle.Font = Enum.Font.GothamBold

local brutalInput = make("TextBox", {
    Size = UDim2.new(1, -24, 0, 32),
    Position = UDim2.new(0, 12, 0, 40),
    BackgroundColor3 = Color3.fromRGB(30, 30, 30),
    BorderSizePixel = 0,
    PlaceholderText = "nama target (pisah koma)",
    Text = "",
    TextColor3 = Color3.fromRGB(230, 230, 230),
    TextSize = 14,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
}, brutalFrame)
corner(brutalInput, 6)
stroke(brutalInput, Color3.fromRGB(70, 70, 70), 1)

local brutalBtn = newButton(brutalFrame, "OFF",
    UDim2.new(0, 120, 0, 36), UDim2.new(0, 12, 0, 82), Color3.fromRGB(45, 45, 45))
brutalBtn.TextSize = 14

local brutalStatus = newLabel(brutalFrame, "Target: 0",
    UDim2.new(1, -24, 0, 20), UDim2.new(0, 12, 0, 126), Color3.fromRGB(150, 150, 150), 12)

brutalBtn.MouseButton1Click:Connect(function()
    isActive = not isActive
    if isActive then
        brutalBtn.Text = "ON"
        brutalBtn.BackgroundColor3 = Color3.fromRGB(30, 90, 30)
    else
        brutalBtn.Text = "OFF"
        brutalBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    end
    updateAllPlayers()
end)

brutalInput:GetPropertyChangedSignal("Text"):Connect(function()
    targetNames = {}
    local inputText = brutalInput.Text
    if #inputText >= MIN_NAME_LENGTH then
        for name in string.gmatch(inputText, "[^,%s]+") do
            if #name >= MIN_NAME_LENGTH then
                targetNames[string.lower(name)] = true
            end
        end
    end
    local count = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and isPlayerTargeted(player.Name) then count = count + 1 end
    end
    brutalStatus.Text = "Target: " .. count
    if isActive then updateAllPlayers() end
end)

Players.PlayerAdded:Connect(function(player)
    if player ~= LP then
        player.CharacterAdded:Connect(function()
            if isActive and isPlayerTargeted(player.Name) then
                task.wait(1)
                brutalizeAndVoid(player)
            end
        end)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if activeThreads[player] then
        task.cancel(activeThreads[player])
        activeThreads[player] = nil
    end
end)

-- ================= REJOIN =================
local rejoinRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Color3.fromRGB(18, 18, 18),
    BorderSizePixel = 0,
    LayoutOrder = 60,
}, body)
corner(rejoinRow, 8)
stroke(rejoinRow, Color3.fromRGB(60, 60, 60), 1)
newLabel(rejoinRow, "Rejoin server", UDim2.new(1, -130, 1, 0), UDim2.new(0, 14, 0, 0), Color3.fromRGB(230, 230, 230), 15)
local rejoinBtn = newButton(rejoinRow, "REJOIN",
    UDim2.new(0, 100, 0, 32), UDim2.new(1, -110, 0, 6), Color3.fromRGB(40, 70, 120))
rejoinBtn.TextSize = 13

rejoinBtn.MouseButton1Click:Connect(function()
    local TS = game:GetService("TeleportService")
    local ok, err = pcall(function()
        TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
    end)
    if not ok then
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Rejoin",
                Text = "Gagal rejoin: " .. tostring(err),
            })
        end)
    end
end)

_G.U4er.Brutal = {
    isActive = function() return isActive end,
    reset = function() isActive = false; brutalBtn.Text = "OFF"; brutalBtn.BackgroundColor3 = Color3.fromRGB(45,45,45); updateAllPlayers() end,
}
-- U4erDev Universal — Part 7/7
-- Requires Part 1-6.
-- Cleanup handler + final wiring.

local U = _G.U4er
local State, gui = U.State, U.Gui
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer

-- ================= RESPAWN CLEANUP =================
-- reset semua koneksi yang terikat char lama biar nggak ada stale ref
LP.CharacterAdded:Connect(function()
    task.wait(0.2)
    -- stop yang pakai body mover
    if State.flyBV then State.flyBV:Destroy(); State.flyBV = nil end
    if State.flyBG then State.flyBG:Destroy(); State.flyBG = nil end
    if State.flyConn then State.flyConn:Disconnect(); State.flyConn = nil end
    -- update noclip state (re-apply kalau masih on)
    if State.noclip then
        task.spawn(function()
            while State.noclip do
                local c = LP.Character
                if c then
                    for _, p in ipairs(c:GetDescendants()) do
                        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
                    end
                end
                task.wait(0.5)
            end
        end)
    end
    -- refresh esp
    if State.esp then
        task.wait(0.3)
        -- ESP refresh handled by its own respawn handler in part 4
    end
end)

-- ================= HOTKEY =================
-- RightShift toggle main tab
game:GetService("UserInputService").InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Enum.KeyCode.RightShift then
        U.Main.Visible = not U.Main.Visible
        if gui:FindFirstChild("MiniButton") then
            gui.MiniButton.Visible = not U.Main.Visible
        end
    end
end)

-- ================= CLEANUP ON UNLOAD =================
-- kalau executor support destroy, ini bakal cleanup rapi
local function fullCleanup()
    -- fly
    State.fly = false
    if State.flyBV then pcall(function() State.flyBV:Destroy() end); State.flyBV = nil end
    if State.flyBG then pcall(function() State.flyBG:Destroy() end); State.flyBG = nil end
    if State.flyConn then pcall(function() State.flyConn:Disconnect() end); State.flyConn = nil end
    -- infSpeed
    State.infSpeed = false
    if State.infSpeedConn then pcall(function() State.infSpeedConn:Disconnect() end); State.infSpeedConn = nil end
    -- tpwalk
    State.tpwalk = false
    if State.tpwalkConn then pcall(function() State.tpwalkConn:Disconnect() end); State.tpwalkConn = nil end
    -- noclip
    State.noclip = false
    if State.noclipConn then pcall(function() State.noclipConn:Disconnect() end); State.noclipConn = nil end
    local char = LP.Character
    if char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = true end
        end
    end
    -- shocklock
    State.shocklock = false
    if State.shocklockConn then pcall(function() State.shocklockConn:Disconnect() end); State.shocklockConn = nil end
    -- infjump
    State.infJump = false
    if State.infJumpConn then pcall(function() State.infJumpConn:Disconnect() end); State.infJumpConn = nil end
    -- esp
    State.esp = false
    if State.espConn then pcall(function() State.espConn:Disconnect() end); State.espConn = nil end
    for _, h in pairs(State.highlights) do pcall(function() if h.Parent then h:Destroy() end end) end
    State.highlights = {}
    -- freecam
    State.freecam = false
    if State.freecamConn then pcall(function() State.freecamConn:Disconnect() end); State.freecamConn = nil end
    if State.freecamRenderConn then pcall(function() State.freecamRenderConn:Disconnect() end); State.freecamRenderConn = nil end
    if State.freecamMoveConn then pcall(function() State.freecamMoveConn:Disconnect() end); State.freecamMoveConn = nil end
    if Workspace.CurrentCamera then
        Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    end
    -- brutal
    if _G.U4er and _G.U4er.Brutal then _G.U4er.Brutal.reset() end
    -- gui
    if gui and gui.Parent then gui:Destroy() end
    _G.U4er = nil
end

-- expose buat debugging / unload manual
_G.U4erUnload = fullCleanup

-- ================= DONE =================
print("[U4erDev Universal] loaded. RightShift = toggle tab.")
print("[U4erDev Universal] unload: _G.U4erUnload()")
