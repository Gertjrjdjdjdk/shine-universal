local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Lighting = game:GetService("Lighting")
local InsertService = game:GetService("InsertService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")
local CoreGui = game:GetService("CoreGui")
local Terrain = workspace:FindFirstChildOfClass("Terrain")

local localPlayer = Players.LocalPlayer
local camera = workspace.CurrentCamera

local function GetGuiParent()
    if typeof(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res then return res end
    end
    local ok, res = pcall(function() return CoreGui end)
    if ok and res then return res end
    return localPlayer:WaitForChild("PlayerGui")
end
local parentGui = GetGuiParent()

for _, name in ipairs({ "shine_main_gui", "shine_legacy_gui" }) do
    local old = parentGui:FindFirstChild(name)
    if old then old:Destroy() end
end

local state = {
    menuKey = Enum.KeyCode.LeftAlt,
    vectorAimEnabled = false, vectorAimHoldRmb = true, vectorAimStickyLock = true,
    vectorAimFovVisible = false, vectorAimRadius = 180, vectorAimSmooth = 1.0, vectorAimBone = "Head",
    silentAimEnabled = false, silentAimKey = Enum.KeyCode.None, silentAimClickOnly = false,
    silentAimMethod = "hook", silentAimPart = "Head", silentAimFov = 140, silentAimChance = 100,
    silentAimPrediction = 0, silentAimTeamCheck = true, silentAimWallCheck = false,
    silentAimSnapline = true, silentAimFovCircle = true, waitingSilentAimBind = false,
    espEnabled = true, espChams = true, espSkeleton = true, espNames = true, espBox = true, espBox2 = true,
    espHealth = true, espDistance = true, espArmor = true, espTracers = false, espTracerColor = Color3.fromRGB(255,255,255),
    espRainbow = false, espGlowRainbow = false, espBoxFill = false, espHealthText = true, espRoleEnabled = false,
    espRoleMurdererColor = Color3.fromRGB(255,55,65), espRoleSheriffColor = Color3.fromRGB(70,220,255), espRoleInnocentColor = Color3.fromRGB(245,245,245),
    espColorOverrides = {}, skyTheme = "Pitch Black",
    hitEnabled = true, hitMarkerEnabled = true, hitSoundEnabled = false, killSoundEnabled = true, hitSoundChoice = 1, killSoundChoice = 1, hitEffectEnabled = true,
    hitParticlesEnabled = true, sonicRingEnabled = false, hitMarkerSize = 10, hitMarkerDuration = 0.5,
    hitColor = Color3.fromRGB(255,255,255),
    contrastEnabled = false, contrastValue = 0.15,
    stretchEnabled = false, stretchY = 0.7, customFovEnabled = false, customFov = 70, customTimeEnabled = false, customTime = 14, noFallEnabled = false,
    speedEnabled = false, speedValue = 16, jumpEnabled = false, jumpValue = 50,
    spinBotEnabled = false, spinBotSpeed = 50, spinBotBind = Enum.KeyCode.None, waitingSpinBind = false,
    autoLoadConfig = false, menuScale = 1, watermarkEnabled = true, watermarkScale = 1, glassTransparency = 0.15,
    radarEnabled = false, radarRadius = 250, radarTeamCheck = true,
    spectatorListEnabled = false, systemMonitorEnabled = true,
    noclipEnabled = false, flyEnabled = false, vehSpeedBoost = false, vehMaxSpeed = 200,
    playerBinds = {
        WalkSpeed = Enum.KeyCode.None, JumpPower = Enum.KeyCode.None, Noclip = Enum.KeyCode.None,
        Flight = Enum.KeyCode.None, ClickTeleport = Enum.KeyCode.None, LocalInvisibility = Enum.KeyCode.None,
        ESPBox3D = Enum.KeyCode.None, ESPBox2D = Enum.KeyCode.None, ESPHealth = Enum.KeyCode.None,
        ESPTracers = Enum.KeyCode.None, ESPSkeleton = Enum.KeyCode.None, ESPRole = Enum.KeyCode.None,
        NoFall = Enum.KeyCode.None, Freecam = Enum.KeyCode.None,
    },
    waitingPlayerBind = nil,
    vehFly = false, vehWheelSize = false, fpsBoost = false, invisEnabled = false, clickTpEnabled = false, freecamEnabled = false,
    clickSoundEnabled = true, theme = "Midnight Blue", invisKey = Enum.KeyCode.None, waitingInvisBind = false, waitingMenuBind = false,
    espColor = Color3.fromRGB(24, 92, 230), espHpColor = Color3.fromRGB(0, 255, 0), espArmorColor = Color3.fromRGB(0, 150, 255),
    espBoxColor = Color3.fromRGB(255, 255, 255), espBox2Color = Color3.fromRGB(255, 0, 0),
    espSkeletonColor = Color3.fromRGB(255, 255, 255), espHeadColor = Color3.fromRGB(255, 50, 50), espSkeletonThickness = 1.5
}

local saveConfig, loadConfig
local unloaded = false
local refreshAllESP
local setMatteFPSBoost
local setFreecam
local connections = {}
local function addConn(c) table.insert(connections, c); return c end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "shine_main_gui"; ScreenGui.ResetOnSpawn = false; ScreenGui.IgnoreGuiInset = true; ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; ScreenGui.Parent = parentGui

local logoFileName = "shine_watermark_logo.png"
local logoRawUrl = "https://raw.githubusercontent.com/shinecheats/shine-universal/main/watermark.png"
local customLogoAsset = ""

local logoLabels = {}
local function registerLogoImage(imgLabel)
    local fallbackText = Instance.new("TextLabel")
    fallbackText.Name = "FallbackS"; fallbackText.Size = UDim2.fromScale(1, 1); fallbackText.BackgroundTransparency = 1
    fallbackText.Text = "S"; fallbackText.Font = Enum.Font.GothamBlack; fallbackText.TextSize = math.max(14, math.floor(imgLabel.Size.Y.Offset * 0.75))
    fallbackText.TextColor3 = Color3.fromRGB(235, 242, 255); fallbackText.ZIndex = imgLabel.ZIndex + 1; fallbackText.Parent = imgLabel
    local grad = Instance.new("UIGradient"); grad.Rotation = 90
    grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(160, 195, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 145, 255)) })
    grad.Parent = fallbackText
    if customLogoAsset ~= "" then imgLabel.Image = customLogoAsset; fallbackText.Visible = false end
    table.insert(logoLabels, { Img = imgLabel, Fallback = fallbackText })
end

task.spawn(function()
    if typeof(isfile) == "function" and typeof(writefile) == "function" and typeof(getcustomasset) == "function" then
        if not isfile(logoFileName) then pcall(function() writefile(logoFileName, game:HttpGet(logoRawUrl)) end) end
        local ok, asset = pcall(function() return getcustomasset(logoFileName) end)
        if ok and asset and asset ~= "" then
            customLogoAsset = asset
            for _, item in ipairs(logoLabels) do
                if item.Img and item.Img.Parent then item.Img.Image = customLogoAsset; if item.Fallback then item.Fallback.Visible = false end end
            end
        end
    end
end)


local Watermark = Instance.new("Frame")
Watermark.Size = UDim2.fromOffset(156, 28); Watermark.Position = UDim2.new(1, -168, 0, 18)
Watermark.BackgroundColor3 = Color3.fromRGB(12, 15, 22); Watermark.BackgroundTransparency = 0.15; Watermark.BorderSizePixel = 0; Watermark.Parent = ScreenGui
Instance.new("UICorner", Watermark).CornerRadius = UDim.new(0, 8)
local wmStroke = Instance.new("UIStroke", Watermark); wmStroke.Color = Color3.fromRGB(56, 152, 255); wmStroke.Thickness = 1

local wmLogo = Instance.new("ImageLabel")
wmLogo.Size = UDim2.fromOffset(22, 22); wmLogo.Position = UDim2.new(0, 8, 0.5, -11); wmLogo.BackgroundTransparency = 1; wmLogo.ScaleType = Enum.ScaleType.Fit; wmLogo.Parent = Watermark
registerLogoImage(wmLogo)

local wmLabel = Instance.new("TextLabel")
wmLabel.Size = UDim2.new(1, -40, 1, 0); wmLabel.Position = UDim2.fromOffset(32, 0); wmLabel.BackgroundTransparency = 1
wmLabel.Text = "-- FPS | -- ms"; wmLabel.TextColor3 = Color3.fromRGB(210, 218, 235); wmLabel.Font = Enum.Font.RobotoMono; wmLabel.TextSize = 10; wmLabel.TextXAlignment = Enum.TextXAlignment.Right; wmLabel.Parent = Watermark

local frameCounter, lastTime = 0, tick()
addConn(RunService.RenderStepped:Connect(function()
    frameCounter += 1; local now = tick()
    if now - lastTime >= 1 then
        local fps = math.floor(frameCounter / (now - lastTime)); frameCounter = 0; lastTime = now
        local ping = "N/A"; local ok, val = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        if ok and val then ping = tostring(math.floor(val)) .. "ms" end
        wmLabel.Text = string.format("%d FPS | %s", fps, ping)
    end
end))
local THEME = {
    MainBg = Color3.fromRGB(10, 12, 18), PanelBg = Color3.fromRGB(15, 18, 26), CardBg = Color3.fromRGB(22, 26, 36),
    CardHover = Color3.fromRGB(28, 33, 46), CardActiveLeft = Color3.fromRGB(22, 78, 220), CardActiveRight = Color3.fromRGB(16, 28, 58),
    NeonBlue = Color3.fromRGB(56, 152, 255), NeonGlow = Color3.fromRGB(28, 105, 240), Text = Color3.fromRGB(240, 244, 252),
    MutedText = Color3.fromRGB(142, 152, 175), StrokeDark = Color3.fromRGB(36, 44, 62),
}
local TWEEN_FAST = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_SMOOTH = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local neonRefs = { { Obj = wmStroke, Prop = "Color" } }

local function drawExactPoly(parent, pts, thickness, color, glowColor, zIndex, isNeon)
    for i = 1, #pts do
        local p1, p2 = pts[i], pts[(i % #pts) + 1]
        local dx, dy = p2.X - p1.X, p2.Y - p1.Y
        local dist = math.sqrt(dx * dx + dy * dy)
        local midX, midY = (p1.X + p2.X) * 0.5, (p1.Y + p2.Y) * 0.5
        local angle = math.deg(math.atan2(dy, dx))
        if glowColor then
            local glow = Instance.new("Frame"); glow.Size = UDim2.fromOffset(math.ceil(dist + 2), thickness + 4)
            glow.Position = UDim2.fromOffset(midX, midY); glow.AnchorPoint = Vector2.new(0.5, 0.5); glow.Rotation = angle
            glow.BackgroundColor3 = glowColor; glow.BackgroundTransparency = 0.78; glow.BorderSizePixel = 0; glow.ZIndex = zIndex; glow.Parent = parent
            Instance.new("UICorner", glow).CornerRadius = UDim.new(1, 0)
            if isNeon then table.insert(neonRefs, { Obj = glow, Prop = "BackgroundColor3", IsGlow = true }) end
        end
        local line = Instance.new("Frame"); line.Size = UDim2.fromOffset(math.ceil(dist), thickness)
        line.Position = UDim2.fromOffset(midX, midY); line.AnchorPoint = Vector2.new(0.5, 0.5); line.Rotation = angle; line.BackgroundColor3 = color; line.BorderSizePixel = 0; line.ZIndex = zIndex + 1
        line.Parent = parent
        if isNeon then table.insert(neonRefs, { Obj = line, Prop = "BackgroundColor3" }) end
        local joint = Instance.new("Frame"); joint.Size = UDim2.fromOffset(thickness + 0.5, thickness + 0.5)
        joint.Position = UDim2.fromOffset(p1.X, p1.Y); joint.AnchorPoint = Vector2.new(0.5, 0.5); joint.BackgroundColor3 = color; joint.BorderSizePixel = 0; joint.ZIndex = zIndex + 1
        joint.Parent = parent; Instance.new("UICorner", joint).CornerRadius = UDim.new(1, 0)
        if isNeon then table.insert(neonRefs, { Obj = joint, Prop = "BackgroundColor3" }) end
    end
end

local function fillTriangle(parent, a, b, c, color, zIndex)
    local edges = { { a, b, c }, { b, c, a }, { c, a, b } }
    table.sort(edges, function(e1, e2) return (e1[1] - e1[2]).Magnitude > (e2[1] - e2[2]).Magnitude end)
    local p1, p2, p3 = edges[1][1], edges[1][2], edges[1][3]
    local baseVec = p2 - p1; local baseLen = baseVec.Magnitude; if baseLen < 0.5 then return end
    local dir = baseVec / baseLen; local foot = p1 + dir * (p3 - p1):Dot(dir)
    local steps = math.max(1, math.ceil((p3 - foot).Magnitude)); local angle = math.deg(math.atan2(baseVec.Y, baseVec.X))
    for i = 0, steps do
        local alpha = i / steps; local s, e = p1:Lerp(p3, alpha), p2:Lerp(p3, alpha)
        local segLen = (e - s).Magnitude
        if segLen > 0.2 then
            local mid = (s + e) * 0.5; local slice = Instance.new("Frame")
            slice.Size = UDim2.fromOffset(math.ceil(segLen + 1), 2); slice.Position = UDim2.fromOffset(mid.X, mid.Y)
            slice.AnchorPoint = Vector2.new(0.5, 0.5); slice.Rotation = angle; slice.BackgroundColor3 = color; slice.BorderSizePixel = 0; slice.ZIndex = zIndex; slice.Parent = parent
        end
    end
end

local function buildVectorIcon(parent, iconType, color, zIndex)
    local holder = Instance.new("Frame"); holder.Size = UDim2.fromOffset(20, 20); holder.Position = UDim2.fromScale(0.5, 0.5)
    holder.AnchorPoint = Vector2.new(0.5, 0.5); holder.BackgroundTransparency = 1; holder.ZIndex = zIndex; holder.Parent = parent
    local function part(w, h, x, y, rot, round)
        local f = Instance.new("Frame"); f.Size = UDim2.fromOffset(w, h); f.Position = UDim2.fromOffset(x, y)
        f.AnchorPoint = Vector2.new(0.5, 0.5); f.Rotation = rot or 0; f.BackgroundColor3 = color; f.BorderSizePixel = 0; f.ZIndex = zIndex; f.Parent = holder
        if round then Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0) end
        return f
    end
    local function ring(size, strokeW)
        local r = Instance.new("Frame"); r.Size = UDim2.fromOffset(size, size); r.Position = UDim2.fromScale(0.5, 0.5)
        r.AnchorPoint = Vector2.new(0.5, 0.5); r.BackgroundTransparency = 1; r.ZIndex = zIndex; r.Parent = holder
        Instance.new("UICorner", r).CornerRadius = UDim.new(1, 0)
        local s = Instance.new("UIStroke"); s.Color = color; s.Thickness = strokeW; s.Parent = r
        return r
    end
    if iconType == "aim" then part(14, 2, 10, 10, -45, true); part(4, 4, 5, 15, 0, true); part(4, 4, 15, 5, 0, true)
    elseif iconType == "eye" then ring(14, 1.8); part(5, 5, 10, 10, 0, true)
    elseif iconType == "user" then part(6, 6, 10, 6, 0, true); part(12, 6, 10, 14, 0, true)
    elseif iconType == "car" then part(14, 5, 10, 12, 0, true); part(9, 4, 10, 8, 0, true); part(3, 3, 6, 15, 0, true); part(3, 3, 14, 15, 0, true)
    elseif iconType == "group" then part(5, 5, 7, 7, 0, true); part(5, 5, 13, 7, 0, true); part(8, 5, 7, 14, 0, true); part(8, 5, 13, 14, 0, true)
    elseif iconType == "console" then part(6, 2, 6, 8, 35, true); part(6, 2, 6, 12, -35, true); part(6, 2, 14, 14, 0, true)
    elseif iconType == "bolt" then part(9, 2.5, 11, 6, -55, true); part(8, 2.5, 10, 10, 0, true); part(9, 2.5, 9, 14, -55, true)
    elseif iconType == "gear" then
        for deg = 0, 135, 45 do local tooth = part(3, 16, 10, 10, deg, false); tooth.ZIndex = zIndex end
        local body = part(12, 12, 10, 10, 0, true); body.ZIndex = zIndex + 1
        local hole = part(5, 5, 10, 10, 0, true); hole.Name = "GearHole"
        hole.BackgroundColor3 = (parent:IsA("TextButton") and parent.BackgroundTransparency < 0.5) and parent.BackgroundColor3 or THEME.PanelBg
        hole.ZIndex = zIndex + 2
    end
    return holder
end
local W, H = 660, 560
local root = Instance.new("Frame")
root.Name = "RootWindow"; root.Size = UDim2.fromOffset(W, H); root.Position = UDim2.fromScale(0.5, 0.5)
root.AnchorPoint = Vector2.new(0.5, 0.5); root.BackgroundTransparency = 1; root.Visible = false; root.Parent = ScreenGui

local uiScale = Instance.new("UIScale"); uiScale.Scale = 1; uiScale.Parent = root

local outerPoints = {
    Vector2.new(18, 10), Vector2.new(124, 10), Vector2.new(138, 24),
    Vector2.new(522, 24), Vector2.new(536, 10), Vector2.new(W - 22, 10),
    Vector2.new(W - 10, 22), Vector2.new(W - 10, H - 22), Vector2.new(W - 22, H - 10),
    Vector2.new(536, H - 10), Vector2.new(522, H - 24), Vector2.new(138, H - 24),
    Vector2.new(124, H - 10), Vector2.new(18, H - 10), Vector2.new(6, H - 22),
    Vector2.new(6, H - 184), Vector2.new(20, H - 198), Vector2.new(20, 198),
    Vector2.new(6, 184), Vector2.new(6, 22),
}

local function makeBgBox(w, h, x, y)
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(w, h); f.Position = UDim2.fromOffset(x, y)
    f.BackgroundColor3 = THEME.MainBg; f.BorderSizePixel = 0; f.ZIndex = 1; f.Parent = root
    return f
end
makeBgBox(W - 30, H - 48, 20, 24); makeBgBox(106, 14, 18, 10); makeBgBox(102, 14, 536, 10)
makeBgBox(106, 14, 18, H - 24); makeBgBox(102, 14, 536, H - 24); makeBgBox(14, 162, 6, 22); makeBgBox(14, 162, 6, H - 184)

local cornerFillLayer = Instance.new("Frame")
cornerFillLayer.Size = UDim2.fromScale(1, 1); cornerFillLayer.BackgroundTransparency = 1; cornerFillLayer.ZIndex = 1; cornerFillLayer.Parent = root
fillTriangle(cornerFillLayer, Vector2.new(18, 10), Vector2.new(6, 22), Vector2.new(18, 22), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(W - 22, 10), Vector2.new(W - 10, 22), Vector2.new(W - 22, 22), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(W - 10, H - 22), Vector2.new(W - 22, H - 10), Vector2.new(W - 22, H - 22), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(18, H - 10), Vector2.new(6, H - 22), Vector2.new(18, H - 22), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(124, 10), Vector2.new(138, 24), Vector2.new(124, 24), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(536, 10), Vector2.new(522, 24), Vector2.new(536, 24), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(124, H - 10), Vector2.new(138, H - 24), Vector2.new(124, H - 24), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(536, H - 10), Vector2.new(522, H - 24), Vector2.new(536, H - 24), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(6, 184), Vector2.new(20, 198), Vector2.new(20, 184), THEME.MainBg, 1)
fillTriangle(cornerFillLayer, Vector2.new(6, H - 184), Vector2.new(20, H - 198), Vector2.new(20, H - 184), THEME.MainBg, 1)

local borderLayer = Instance.new("Frame")
borderLayer.Size = UDim2.fromScale(1, 1); borderLayer.BackgroundTransparency = 1; borderLayer.ZIndex = 6; borderLayer.Parent = root
drawExactPoly(borderLayer, outerPoints, 1.6, THEME.NeonBlue, THEME.NeonGlow, 6, true)
drawExactPoly(borderLayer, { Vector2.new(18, 22), Vector2.new(84, 22), Vector2.new(84, 186), Vector2.new(30, 186), Vector2.new(18, 174) }, 1, THEME.StrokeDark, nil, 4, false)
drawExactPoly(borderLayer, { Vector2.new(30, 198), Vector2.new(84, 198), Vector2.new(84, 362), Vector2.new(30, 362) }, 1, THEME.StrokeDark, nil, 4, false)
drawExactPoly(borderLayer, { Vector2.new(30, 374), Vector2.new(84, 374), Vector2.new(84, H - 22), Vector2.new(18, H - 22), Vector2.new(18, 386) }, 1, THEME.StrokeDark, nil, 4, false)

local dragging, dragStart, startPos = false, nil, nil
addConn(root.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 and input.Position.Y - root.AbsolutePosition.Y <= 55 then dragging, dragStart, startPos = true, input.Position, root.Position end end))
addConn(UserInputService.InputChanged:Connect(function(input) if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then local delta = input.Position - dragStart; TweenService:Create(root, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) }):Play() end end))
addConn(UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end))

local logo = Instance.new("ImageLabel")
logo.Size = UDim2.fromOffset(34, 34); logo.Position = UDim2.fromOffset(54, 48); logo.AnchorPoint = Vector2.new(0.5, 0.5); logo.BackgroundTransparency = 1; logo.ScaleType = Enum.ScaleType.Fit; logo.ZIndex = 5; logo.Parent = root
registerLogoImage(logo)

local activeSideBtn = nil
local fpsPage, accentGrid
local function applyAccentColor(newColor)
    if typeof(newColor) ~= "Color3" then return end
    local oldPalette = {
        NeonBlue = THEME.NeonBlue,
        NeonGlow = THEME.NeonGlow,
        CardActiveLeft = THEME.CardActiveLeft,
        CardActiveRight = THEME.CardActiveRight,
    }
    local newPalette = {
        NeonBlue = newColor,
        NeonGlow = Color3.new(newColor.R * 0.65, newColor.G * 0.65, newColor.B * 0.65),
        CardActiveLeft = Color3.new(newColor.R * 0.75, newColor.G * 0.75, newColor.B * 0.85),
        CardActiveRight = Color3.new(newColor.R * 0.22, newColor.G * 0.22, newColor.B * 0.30),
    }
    THEME.NeonBlue = newPalette.NeonBlue
    THEME.NeonGlow = newPalette.NeonGlow
    THEME.CardActiveLeft = newPalette.CardActiveLeft
    THEME.CardActiveRight = newPalette.CardActiveRight

    local function remap(color)
        for key, oldColor in pairs(oldPalette) do
            if color == oldColor then return newPalette[key] end
        end
        return color
    end
    local function excluded(obj)
        return (fpsPage and (obj == fpsPage or obj:IsDescendantOf(fpsPage)))
            or (accentGrid and (obj == accentGrid or obj:IsDescendantOf(accentGrid)))
    end
    for _, obj in ipairs(root:GetDescendants()) do
        if not excluded(obj) then
            local changes = {}
            if obj:IsA("GuiObject") then
                local bg = remap(obj.BackgroundColor3)
                if bg ~= obj.BackgroundColor3 then changes.BackgroundColor3 = bg end
                if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                    local tc = remap(obj.TextColor3)
                    if tc ~= obj.TextColor3 then changes.TextColor3 = tc end
                end
                if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    local ic = remap(obj.ImageColor3)
                    if ic ~= obj.ImageColor3 then changes.ImageColor3 = ic end
                end
            end
            if obj:IsA("UIStroke") then
                local strokeColor = remap(obj.Color)
                if strokeColor ~= obj.Color then changes.Color = strokeColor end
            elseif obj:IsA("UIGradient") then
                local points = obj.Color.Keypoints
                local mapped = table.create(#points)
                local changed = false
                for i, point in ipairs(points) do
                    local c = remap(point.Value)
                    if c ~= point.Value then changed = true end
                    mapped[i] = ColorSequenceKeypoint.new(point.Time, c)
                end
                if changed then changes.Color = ColorSequence.new(mapped) end
            end
            if next(changes) then TweenService:Create(obj, TWEEN_FAST, changes):Play() end
        end
    end
    for _, ref in ipairs(neonRefs) do
        if ref.Obj and ref.Obj.Parent and not excluded(ref.Obj) then
            TweenService:Create(ref.Obj, TWEEN_FAST, { [ref.Prop] = ref.IsGlow and THEME.NeonGlow or THEME.NeonBlue }):Play()
        end
    end
    if activeSideBtn then
        TweenService:Create(activeSideBtn, TWEEN_FAST, { BackgroundColor3 = THEME.NeonBlue }):Play()
        local gearHole = activeSideBtn:FindFirstChild("GearHole", true)
        if gearHole then TweenService:Create(gearHole, TWEEN_FAST, { BackgroundColor3 = THEME.NeonBlue }):Play() end
    end
end

local function playClickSound()
    if state.clickSoundEnabled == false then return end
    local sound = Instance.new("Sound"); sound.SoundId = "rbxassetid://6895079853"; sound.Volume = 0.4; sound.Parent = SoundService; sound:Play(); Debris:AddItem(sound, 1)
end

-- Плашка в длину (Wraps = false)
local activeListFrame = Instance.new("Frame")
activeListFrame.Name = "ActiveModulesHUD"
activeListFrame.Size = UDim2.new(0, 0, 0, 26)
activeListFrame.AutomaticSize = Enum.AutomaticSize.X
activeListFrame.Position = UDim2.new(0.5, 0, 1, -6)
activeListFrame.AnchorPoint = Vector2.new(0.5, 1)
activeListFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 22)
activeListFrame.BackgroundTransparency = 0.15
activeListFrame.BorderSizePixel = 0
activeListFrame.Parent = ScreenGui
Instance.new("UICorner", activeListFrame).CornerRadius = UDim.new(0, 8)

local alStroke = Instance.new("UIStroke", activeListFrame)
alStroke.Color = THEME.NeonBlue
alStroke.Thickness = 1
table.insert(neonRefs, { Obj = alStroke, Prop = "Color" })

local alPadding = Instance.new("UIPadding")
alPadding.PaddingTop = UDim.new(0, 4)
alPadding.PaddingBottom = UDim.new(0, 4)
alPadding.PaddingLeft = UDim.new(0, 6)
alPadding.PaddingRight = UDim.new(0, 6)
alPadding.Parent = activeListFrame

local tagsWrapContainer = Instance.new("Frame")
tagsWrapContainer.Size = UDim2.new(0, 0, 0, 18)
tagsWrapContainer.AutomaticSize = Enum.AutomaticSize.X
tagsWrapContainer.BackgroundTransparency = 1
tagsWrapContainer.Parent = activeListFrame

local tagsFlow = Instance.new("UIListLayout")
tagsFlow.FillDirection = Enum.FillDirection.Horizontal
tagsFlow.HorizontalAlignment = Enum.HorizontalAlignment.Left
tagsFlow.VerticalAlignment = Enum.VerticalAlignment.Center
tagsFlow.Wraps = false -- Отключаем перенос
tagsFlow.Padding = UDim.new(0, 4)
tagsFlow.Parent = tagsWrapContainer

local activeItems = {}; local activeOrder = 0
local function setModuleHUD(name, isEnabled)
    if isEnabled then
        if activeItems[name] then return end
        activeOrder += 1
        local tag = Instance.new("Frame"); tag.LayoutOrder = activeOrder; tag.Size = UDim2.fromOffset(0, 18); tag.AutomaticSize = Enum.AutomaticSize.X; tag.BackgroundColor3 = Color3.fromRGB(20, 26, 38); tag.BorderSizePixel = 0; tag.Parent = tagsWrapContainer
        Instance.new("UICorner", tag).CornerRadius = UDim.new(0, 4)
        local tagStroke = Instance.new("UIStroke", tag); tagStroke.Color = THEME.NeonBlue; tagStroke.Transparency = 0.55; tagStroke.Thickness = 1; table.insert(neonRefs, { Obj = tagStroke, Prop = "Color" })
        local txt = Instance.new("TextLabel"); txt.Size = UDim2.fromOffset(0, 18); txt.AutomaticSize = Enum.AutomaticSize.X; txt.BackgroundTransparency = 1; txt.Text = "  " .. name .. "  "; txt.Font = Enum.Font.GothamMedium; txt.TextSize = 9; txt.TextColor3 = THEME.Text; txt.Parent = tag
        activeItems[name] = tag
    else
        if activeItems[name] then activeItems[name]:Destroy(); activeItems[name] = nil end
    end
end

-- Правая зона
local rightArea = Instance.new("Frame"); rightArea.Size = UDim2.new(1, -114, 1, -68); rightArea.Position = UDim2.fromOffset(94, 34); rightArea.BackgroundTransparency = 1; rightArea.ZIndex = 3; rightArea.Parent = root
local topTabsBar = Instance.new("Frame"); topTabsBar.Size = UDim2.new(1, 0, 0, 42); topTabsBar.BackgroundTransparency = 1; topTabsBar.Visible = false; topTabsBar.ZIndex = 3; topTabsBar.Parent = rightArea
local topTabsLayout = Instance.new("UIListLayout"); topTabsLayout.FillDirection = Enum.FillDirection.Horizontal; topTabsLayout.Padding = UDim.new(0, 8); topTabsLayout.Parent = topTabsBar
local sectionHeaderBar = Instance.new("Frame"); sectionHeaderBar.Size = UDim2.new(1, 0, 0, 42); sectionHeaderBar.BackgroundColor3 = THEME.CardBg; sectionHeaderBar.Visible = false; sectionHeaderBar.ZIndex = 4; sectionHeaderBar.Parent = rightArea
Instance.new("UICorner", sectionHeaderBar).CornerRadius = UDim.new(0, 12)
local shStroke = Instance.new("UIStroke"); shStroke.Color = THEME.NeonBlue; shStroke.Thickness = 1; shStroke.Parent = sectionHeaderBar; table.insert(neonRefs, { Obj = shStroke, Prop = "Color" })
local shTitle = Instance.new("TextLabel"); shTitle.Size = UDim2.new(1, -24, 1, 0); shTitle.Position = UDim2.fromOffset(14, 0); shTitle.BackgroundTransparency = 1
shTitle.Text = "Section"; shTitle.Font = Enum.Font.GothamBold; shTitle.TextSize = 13; shTitle.TextColor3 = THEME.Text; shTitle.TextXAlignment = Enum.TextXAlignment.Left; shTitle.ZIndex = 5; shTitle.Parent = sectionHeaderBar
local contentBox = Instance.new("Frame"); contentBox.Size = UDim2.new(1, 0, 1, -48); contentBox.Position = UDim2.fromOffset(0, 48); contentBox.BackgroundColor3 = THEME.PanelBg; contentBox.BorderSizePixel = 0; contentBox.ZIndex = 3; contentBox.Parent = rightArea
Instance.new("UICorner", contentBox).CornerRadius = UDim.new(0, 14)
local contentStroke = Instance.new("UIStroke"); contentStroke.Color = THEME.StrokeDark; contentStroke.Thickness = 1; contentStroke.Parent = contentBox

-- Система вкладок и страниц
local allPages = {}
local orderCounter = 0
local function nextOrder() orderCounter += 1; return orderCounter end
local function createScrollPage(visibleByDefault)
    local scroll = Instance.new("ScrollingFrame"); scroll.Size = UDim2.fromScale(1, 1); scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 2; scroll.BorderSizePixel = 0
    scroll.Visible = visibleByDefault or false; scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; scroll.CanvasSize = UDim2.new(0, 0, 0, 0); scroll.ZIndex = 4; scroll.Parent = contentBox
    local list = Instance.new("UIListLayout"); list.SortOrder = Enum.SortOrder.LayoutOrder; list.Padding = UDim.new(0, 9); list.Parent = scroll
    local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 12); pad.PaddingBottom = UDim.new(0, 12); pad.PaddingLeft = UDim.new(0, 12); pad.PaddingRight = UDim.new(0, 12); pad.Parent = scroll
    table.insert(allPages, scroll); return scroll
end
local function hideAllPages() for _, p in ipairs(allPages) do p.Visible = false end end

-- Компоненты UI
local function addMasterSwitch(parent, labelText, defaultOn, cb)
    local switchState = defaultOn or false
    local card = Instance.new("Frame"); card.LayoutOrder = nextOrder(); card.Size = UDim2.new(1, 0, 0, 42); card.BackgroundColor3 = Color3.fromRGB(255, 255, 255); card.BorderSizePixel = 0; card.ZIndex = 4; card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
    local grad = Instance.new("UIGradient"); grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, switchState and THEME.CardActiveLeft or THEME.CardBg), ColorSequenceKeypoint.new(1, switchState and THEME.CardActiveRight or THEME.CardBg) }); grad.Parent = card
    local stroke = Instance.new("UIStroke"); stroke.Color = switchState and THEME.NeonBlue or THEME.StrokeDark; stroke.Thickness = 1; stroke.Parent = card
    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -110, 1, 0); lbl.Position = UDim2.fromOffset(14, 0); lbl.BackgroundTransparency = 1; lbl.Text = labelText; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 13; lbl.TextColor3 = THEME.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 5; lbl.Parent = card
    local switch = Instance.new("TextButton"); switch.Size = UDim2.fromOffset(44, 22); switch.Position = UDim2.new(1, -54, 0.5, -11); switch.BackgroundColor3 = switchState and THEME.NeonBlue or THEME.StrokeDark; switch.Text = ""; switch.AutoButtonColor = false; switch.ZIndex = 5; switch.Parent = card
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)
    local dot = Instance.new("Frame"); dot.Size = UDim2.fromOffset(16, 16); dot.Position = switchState and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3); dot.BackgroundColor3 = THEME.Text; dot.BorderSizePixel = 0; dot.ZIndex = 6; dot.Parent = switch
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    setModuleHUD(labelText, switchState)
    switch.MouseButton1Click:Connect(function()
        playClickSound(); switchState = not switchState
        grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, switchState and THEME.CardActiveLeft or THEME.CardBg), ColorSequenceKeypoint.new(1, switchState and THEME.CardActiveRight or THEME.CardBg) })
        TweenService:Create(stroke, TWEEN_FAST, { Color = switchState and THEME.NeonBlue or THEME.StrokeDark }):Play()
        TweenService:Create(switch, TWEEN_FAST, { BackgroundColor3 = switchState and THEME.NeonBlue or THEME.StrokeDark }):Play()
        TweenService:Create(dot, TWEEN_FAST, { Position = switchState and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3) }):Play()
        setModuleHUD(labelText, switchState)
        if cb then cb(switchState) end
    end)
    return function(value)
        value = not not value
        if switchState == value then return end
        switchState = value
        grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, switchState and THEME.CardActiveLeft or THEME.CardBg), ColorSequenceKeypoint.new(1, switchState and THEME.CardActiveRight or THEME.CardBg) })
        stroke.Color = switchState and THEME.NeonBlue or THEME.StrokeDark
        switch.BackgroundColor3 = switchState and THEME.NeonBlue or THEME.StrokeDark
        dot.Position = switchState and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
        setModuleHUD(labelText, switchState)
        if cb then cb(switchState) end
    end
end

local function addSectionHeader(parent, title)
    local lbl = Instance.new("TextLabel"); lbl.LayoutOrder = nextOrder(); lbl.Size = UDim2.new(1, 0, 0, 20); lbl.BackgroundTransparency = 1; lbl.Text = "  " .. title; lbl.Font = Enum.Font.GothamSemibold; lbl.TextSize = 12; lbl.TextColor3 = THEME.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 4; lbl.Parent = parent
end

local function createTwoColumnGrid(parent)
    local grid = Instance.new("Frame"); grid.LayoutOrder = nextOrder(); grid.Size = UDim2.new(1, 0, 0, 0); grid.AutomaticSize = Enum.AutomaticSize.Y; grid.BackgroundTransparency = 1; grid.ZIndex = 4; grid.Parent = parent
    local layout = Instance.new("UIGridLayout"); layout.CellSize = UDim2.new(0.5, -5, 0, 38); layout.CellPadding = UDim2.fromOffset(10, 8); layout.Parent = grid
    return grid
end

local function addCapsuleToggle(gridParent, text, defaultOn, cb, trackInHud, bindName)
    local pillState = defaultOn or false
    local pill = Instance.new("TextButton"); pill.BackgroundColor3 = Color3.fromRGB(255, 255, 255); pill.Text = ""; pill.AutoButtonColor = false; pill.ZIndex = 4; pill.Parent = gridParent
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 12)
    local grad = Instance.new("UIGradient"); grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, pillState and THEME.CardActiveLeft or THEME.CardBg), ColorSequenceKeypoint.new(1, pillState and THEME.CardActiveRight or THEME.CardBg) }); grad.Parent = pill
    local stroke = Instance.new("UIStroke"); stroke.Color = pillState and THEME.NeonBlue or THEME.StrokeDark; stroke.Thickness = 1; stroke.Parent = pill
    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, bindName and -104 or -24, 1, 0); lbl.Position = UDim2.fromOffset(12, 0); lbl.BackgroundTransparency = 1; lbl.Text = text; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextColor3 = THEME.Text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 5; lbl.Parent = pill
    local bindButton
    if bindName then
        bindButton = Instance.new("TextButton")
        bindButton.Name = "Keybind_" .. bindName
        bindButton.Size = UDim2.new(0, 84, 0, 26)
        bindButton.Position = UDim2.new(1, -92, 0.5, -13)
        bindButton.BackgroundColor3 = THEME.MainBg
        bindButton.TextColor3 = THEME.MutedText or THEME.Text
        bindButton.Font = Enum.Font.GothamBold
        bindButton.TextSize = 9
        bindButton.Text = "NONE"
        bindButton.AutoButtonColor = false
        bindButton.ZIndex = 7
        bindButton.Parent = pill
        Instance.new("UICorner", bindButton).CornerRadius = UDim.new(0, 7)
        local bindStroke = Instance.new("UIStroke", bindButton); bindStroke.Color = THEME.StrokeDark; bindStroke.Thickness = 1
        local currentKey = state.playerBinds[bindName]
        bindButton.Text = currentKey ~= Enum.KeyCode.None and string.upper(currentKey.Name) or "NONE"
        bindButton.MouseButton1Click:Connect(function()
            playClickSound()
            state.waitingPlayerBind = bindName
            bindButton.Text = "PRESS KEY"
            bindStroke.Color = THEME.NeonBlue
        end)
    end
    if trackInHud ~= false then setModuleHUD(text, pillState) end
    local function setToggle(value)
        value = not not value
        if pillState == value then return end
        pillState = value
        grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, pillState and THEME.CardActiveLeft or THEME.CardBg), ColorSequenceKeypoint.new(1, pillState and THEME.CardActiveRight or THEME.CardBg) })
        stroke.Color = pillState and THEME.NeonBlue or THEME.StrokeDark
        if trackInHud ~= false then setModuleHUD(text, pillState) end
        if cb then cb(pillState) end
    end
    pill.MouseButton1Click:Connect(function()
        playClickSound()
        setToggle(not pillState)
    end)
    return setToggle, bindButton
end

local function addSlider(gridParent, name, minVal, maxVal, defaultVal, suffix, onChanged)
    local span = math.max(0.0001, maxVal - minVal)
    local initial = math.clamp(defaultVal, minVal, maxVal)
    local box = Instance.new("Frame")
    box.Name = "Slider_" .. tostring(name):gsub("[^%w]", "")
    box.LayoutOrder = nextOrder()
    box.Size = UDim2.new(1, 0, 0, 44)
    box.BackgroundColor3 = THEME.CardBg
    box.BorderSizePixel = 0
    box.ZIndex = 4
    box.Parent = gridParent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)
    local outline = Instance.new("UIStroke", box)
    outline.Color = THEME.StrokeDark
    outline.Thickness = 1

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.68, -12, 0, 20)
    title.Position = UDim2.fromOffset(12, 3)
    title.BackgroundTransparency = 1
    title.Text = name
    title.Font = Enum.Font.GothamMedium
    title.TextSize = 12
    title.TextColor3 = THEME.Text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 6
    title.Parent = box

    local valLabel = Instance.new("TextLabel")
    valLabel.Size = UDim2.new(0.32, -12, 0, 20)
    valLabel.Position = UDim2.new(0.68, 0, 0, 3)
    valLabel.BackgroundTransparency = 1
    valLabel.Text = string.format("%.2f%s", initial, suffix or "")
    valLabel.Font = Enum.Font.GothamSemibold
    valLabel.TextSize = 11
    valLabel.TextColor3 = THEME.NeonBlue
    valLabel.TextXAlignment = Enum.TextXAlignment.Right
    valLabel.ZIndex = 6
    valLabel.Parent = box

    local track = Instance.new("Frame")
    track.Name = "Track"
    track.Position = UDim2.new(0, 12, 0, 29)
    track.Size = UDim2.new(1, -24, 0, 5)
    track.BackgroundColor3 = THEME.MainBg
    track.BorderSizePixel = 0
    track.ZIndex = 5
    track.Parent = box
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.new((initial - minVal) / span, 0, 1, 0)
    fill.BackgroundColor3 = THEME.NeonBlue
    fill.BorderSizePixel = 0
    fill.ZIndex = 6
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    table.insert(neonRefs, { Obj = fill, Prop = "BackgroundColor3" })

    local dragging = false
    local function update(inputX)
        local width = math.max(1, track.AbsoluteSize.X)
        local rel = math.clamp((inputX - track.AbsolutePosition.X) / width, 0, 1)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        local value = minVal + span * rel
        valLabel.Text = string.format("%.2f%s", value, suffix or "")
        if onChanged then onChanged(value) end
    end
    box.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input.Position.X)
        end
    end)
    addConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input.Position.X)
        end
    end))
    addConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))
end
-- RGB controls in the same simple R / G / B slider layout.
local function addRGBControls(parent, title, initialColor, callback)
    addSectionHeader(parent, title .. " — RGB")
    local preview = Instance.new("Frame")
    preview.LayoutOrder = nextOrder(); preview.Size = UDim2.new(1, 0, 0, 24)
    preview.BackgroundColor3 = initialColor; preview.BorderSizePixel = 0; preview.Parent = parent
    Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 7)
    local previewStroke = Instance.new("UIStroke", preview); previewStroke.Color = THEME.StrokeDark; previewStroke.Thickness = 1
    local r = math.floor(initialColor.R * 255 + 0.5)
    local g = math.floor(initialColor.G * 255 + 0.5)
    local b = math.floor(initialColor.B * 255 + 0.5)
    local grid = createTwoColumnGrid(parent)
    local function publish()
        local color = Color3.fromRGB(r, g, b)
        preview.BackgroundColor3 = color
        if callback then callback(color) end
    end
    addSlider(grid, "R", 0, 255, r, "", function(v) r = math.clamp(math.floor(v + 0.5), 0, 255); publish() end)
    addSlider(grid, "G", 0, 255, g, "", function(v) g = math.clamp(math.floor(v + 0.5), 0, 255); publish() end)
    addSlider(grid, "B", 0, 255, b, "", function(v) b = math.clamp(math.floor(v + 0.5), 0, 255); publish() end)
end

local function addColorPicker(tab, title, default, cb)
    local card = Instance.new("Frame")
    card.BackgroundColor3 = THEME.CardBg
    card.LayoutOrder = nextOrder()
    card.Size = UDim2.new(1, 0, 0, 66)
    card.BorderSizePixel = 0
    card.ZIndex = 4
    card.Parent = tab
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.55, -18, 1, 0)
    lbl.Position = UDim2.fromOffset(14, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = THEME.Text
    lbl.ZIndex = 5
    lbl.Parent = card

    local preview = Instance.new("Frame")
    preview.Size = UDim2.fromOffset(22, 22)
    preview.Position = UDim2.new(1, -30, 0, 7)
    preview.BackgroundColor3 = default
    preview.BorderSizePixel = 0
    preview.ZIndex = 5
    preview.Parent = card
    Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 5)

    -- Простые отдельные цветные плашки R / G / B вместо цветового колеса.
    local swatches = {
        {Name = "R", Color = Color3.fromRGB(235, 55, 65)},
        {Name = "G", Color = Color3.fromRGB(45, 205, 115)},
        {Name = "B", Color = Color3.fromRGB(55, 135, 255)}
    }
    local buttons = {}
    for i, item in ipairs(swatches) do
        local button = Instance.new("TextButton")
        button.Name = "RGB_" .. item.Name
        button.Size = UDim2.fromOffset(31, 28)
        button.Position = UDim2.new(1, -112 + (i - 1) * 36, 0, 32)
        button.BackgroundColor3 = item.Color
        button.BorderSizePixel = 0
        button.Text = item.Name
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.GothamBold
        button.TextSize = 12
        button.AutoButtonColor = false
        button.ZIndex = 5
        button.Parent = card
        Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
        local outline = Instance.new("UIStroke")
        outline.Color = Color3.new(1, 1, 1)
        outline.Thickness = 1.5
        outline.Enabled = false
        outline.Parent = button
        buttons[i] = button
        button.MouseButton1Click:Connect(function()
            for j, other in ipairs(buttons) do
                local stroke = other:FindFirstChildOfClass("UIStroke")
                if stroke then stroke.Enabled = (j == i) end
            end
            preview.BackgroundColor3 = item.Color
            if cb then cb(item.Color) end
            playClickSound()
        end)
    end
end

local visualsPage = createScrollPage(true)
local espToggleSetters, espBindButtons = {}, {}
sectionHeaderBar.Visible = true
shTitle.Text = "Visuals  //  Настройки отображения"
addMasterSwitch(visualsPage, "Visuals Overlay", state.espEnabled, function(v) state.espEnabled = v; if refreshAllESP then refreshAllESP() end end)
addSectionHeader(visualsPage, "Overlay Elements")
local visGrid = createTwoColumnGrid(visualsPage)
espToggleSetters.ESPBox3D, espBindButtons.ESPBox3D = addCapsuleToggle(visGrid, "Player Boxes (3D)", state.espBox, function(v) state.espBox = v end, true, "ESPBox3D")
espToggleSetters.ESPBox2D, espBindButtons.ESPBox2D = addCapsuleToggle(visGrid, "Player Boxes (2D)", state.espBox2, function(v) state.espBox2 = v end, true, "ESPBox2D")
espToggleSetters.ESPSkeleton, espBindButtons.ESPSkeleton = addCapsuleToggle(visGrid, "Skeleton", state.espSkeleton, function(v) state.espSkeleton = v end, true, "ESPSkeleton")
addCapsuleToggle(visGrid, "Chams", state.espChams, function(v) state.espChams = v; if refreshAllESP then refreshAllESP() end end)
addCapsuleToggle(visGrid, "Names", state.espNames, function(v) state.espNames = v; if refreshAllESP then refreshAllESP() end end)
espToggleSetters.ESPHealth, espBindButtons.ESPHealth = addCapsuleToggle(visGrid, "Health Bar + HP Text", state.espHealth, function(v) state.espHealth = v end, true, "ESPHealth")
addCapsuleToggle(visGrid, "Distance", state.espDistance, function(v) state.espDistance = v; if refreshAllESP then refreshAllESP() end end)
addCapsuleToggle(visGrid, "Armor Bar", state.espArmor, function(v) state.espArmor = v; if refreshAllESP then refreshAllESP() end end)
addCapsuleToggle(visGrid, "RGB / Rainbow Colors", state.espRainbow, function(v) state.espRainbow = v end)
espToggleSetters.ESPTracers, espBindButtons.ESPTracers = addCapsuleToggle(visGrid, "Tracers (Lines)", state.espTracers, function(v) state.espTracers = v end, true, "ESPTracers")
addCapsuleToggle(visGrid, "Box Fill", state.espBoxFill, function(v) state.espBoxFill = v end)
espToggleSetters.ESPRole, espBindButtons.ESPRole = addCapsuleToggle(visGrid, "Player Roles", state.espRoleEnabled, function(v) state.espRoleEnabled = v end, true, "ESPRole")
addRGBControls(visualsPage, "Tracer Color", state.espTracerColor, function(c) state.espTracerColor = c; state.espColorOverrides.espTracerColor = true end)
addRGBControls(visualsPage, "ESP / Name / Chams Color", state.espColor, function(c) state.espColor = c; state.espColorOverrides.espColor = true end)
addRGBControls(visualsPage, "2D Box Color", state.espBox2Color, function(c) state.espBox2Color = c; state.espColorOverrides.espBox2Color = true end)
addRGBControls(visualsPage, "3D Box Color", state.espBoxColor, function(c) state.espBoxColor = c; state.espColorOverrides.espBoxColor = true end)
addRGBControls(visualsPage, "Skeleton Color", state.espSkeletonColor, function(c) state.espSkeletonColor = c; state.espColorOverrides.espSkeletonColor = true end)
addRGBControls(visualsPage, "Murderer Role Color", state.espRoleMurdererColor, function(c) state.espRoleMurdererColor = c end)
addRGBControls(visualsPage, "Sheriff Role Color", state.espRoleSheriffColor, function(c) state.espRoleSheriffColor = c end)
addRGBControls(visualsPage, "Innocent Role Color", state.espRoleInnocentColor, function(c) state.espRoleInnocentColor = c end)

-- Contrast effect with cleanup on unload.
local shineContrastEffect = Instance.new("ColorCorrectionEffect")
shineContrastEffect.Name = "Shine_Contrast"
shineContrastEffect.Contrast = state.contrastValue
shineContrastEffect.Enabled = state.contrastEnabled
shineContrastEffect.Parent = Lighting
addSectionHeader(visualsPage, "Visual Effects")
local contrastGrid = createTwoColumnGrid(visualsPage)
addCapsuleToggle(contrastGrid, "Contrast Boost", state.contrastEnabled, function(v)
    state.contrastEnabled = v
    shineContrastEffect.Enabled = v
end)
addSlider(visualsPage, "Contrast Intensity", -1, 1, state.contrastValue, "", function(v)
    state.contrastValue = math.clamp(v, -1, 1)
    shineContrastEffect.Contrast = state.contrastValue
end)
addSectionHeader(visualsPage, "Hit Feedback")
local hitGrid = createTwoColumnGrid(visualsPage)
addCapsuleToggle(hitGrid, "Hit Feedback Enabled", state.hitEnabled, function(v) state.hitEnabled = v end)
addCapsuleToggle(hitGrid, "Hit Marker", state.hitMarkerEnabled, function(v) state.hitMarkerEnabled = v end)
addCapsuleToggle(hitGrid, "Hit Effect", state.hitEffectEnabled, function(v) state.hitEffectEnabled = v end)
addCapsuleToggle(hitGrid, "Hit Particles", state.hitParticlesEnabled, function(v) state.hitParticlesEnabled = v end)
addSlider(visualsPage, "Hitmarker Size", 4, 40, state.hitMarkerSize, "px", function(v) state.hitMarkerSize = math.clamp(v, 4, 40) end)
addSlider(visualsPage, "Hit Marker Duration", 0.2, 1.5, state.hitMarkerDuration, "s", function(v) state.hitMarkerDuration = v end)
addRGBControls(visualsPage, "Hit Marker Color", state.hitColor, function(c) state.hitColor = c end)

addSectionHeader(visualsPage, "Sound Settings")
local HIT_SOUND_OPTIONS = {
    { name = "Hit Sound 1", id = "130243157994114" },
    { name = "Hit Sound 2", id = "121566025787365" },
    { name = "Sonic Ring", id = "92724290372559" },
    { name = "Futuristic Hit", id = "7147454322" },
    { name = "Clean Bell", id = "140323850218372" },
}
local KILL_SOUND_OPTIONS = {
    { name = "Ultrakill", id = "937885646" },
    { name = "Killpop", id = "124823874897118" },
    { name = "Arthur Morgan Honor Loss", id = "137176923000279" },
    { name = "TSB Kill Sound", id = "139056779819258" },
    { name = "Kill Sound 2", id = "121852269393566" },
    { name = "Kill Sound", id = "122153687786981" },
}
local activeShinePreview
local function playSelectedShineSound(soundId, volume)
    local id = tostring(soundId or ""):gsub("rbxassetid://", ""):gsub("%s", "")
    if not id:match("^%d+$") then return false end

    -- Stop the previous preview so selected sounds never overlap.
    if activeShinePreview then
        pcall(function() activeShinePreview:Stop(); activeShinePreview:Destroy() end)
        activeShinePreview = nil
    end

    local sound = Instance.new("Sound")
    sound.Name = "ShineSoundPreview"
    sound.SoundId = "rbxassetid://" .. id
    sound.Volume = volume or 1
    sound.PlaybackSpeed = 1
    sound.Looped = false
    sound.Parent = SoundService
    activeShinePreview = sound

    local endedConn
    endedConn = sound.Ended:Connect(function()
        if endedConn then endedConn:Disconnect() end
        if activeShinePreview == sound then activeShinePreview = nil end
        if sound.Parent then sound:Destroy() end
    end)

    -- Do not destroy previews after an arbitrary 5 seconds: some assets are longer.
    task.spawn(function()
        local deadline = os.clock() + 10
        while sound.Parent and not sound.IsLoaded and os.clock() < deadline do
            task.wait(0.1)
        end
        if not sound.Parent or not sound.IsLoaded then
            if activeShinePreview == sound then activeShinePreview = nil end
            pcall(function() sound:Destroy() end)
            return
        end
        pcall(function() SoundService:PlayLocalSound(sound) end)
        -- Failsafe cleanup for blocked/invalid assets that never fire Ended.
        task.delay(45, function()
            if sound and sound.Parent then
                if activeShinePreview == sound then activeShinePreview = nil end
                pcall(function() sound:Stop(); sound:Destroy() end)
            end
        end)
    end)
    return true
end
local soundToggleGrid = createTwoColumnGrid(visualsPage)
addCapsuleToggle(soundToggleGrid, "Hit Sound", state.hitSoundEnabled, function(v) state.hitSoundEnabled = v end)
addCapsuleToggle(soundToggleGrid, "Kill Sound", state.killSoundEnabled, function(v) state.killSoundEnabled = v end)
local hitSoundChoiceButton = Instance.new("TextButton")
hitSoundChoiceButton.LayoutOrder = nextOrder()
hitSoundChoiceButton.Size = UDim2.new(1, 0, 0, 38)
hitSoundChoiceButton.BackgroundColor3 = THEME.CardBg
hitSoundChoiceButton.TextColor3 = THEME.Text
hitSoundChoiceButton.Font = Enum.Font.GothamBold
hitSoundChoiceButton.TextSize = 12
hitSoundChoiceButton.AutoButtonColor = false
hitSoundChoiceButton.Text = "HIT SOUND: " .. HIT_SOUND_OPTIONS[state.hitSoundChoice].name
hitSoundChoiceButton.Parent = visualsPage
Instance.new("UICorner", hitSoundChoiceButton).CornerRadius = UDim.new(0, 10)
local hitSoundChoiceStroke = Instance.new("UIStroke", hitSoundChoiceButton)
hitSoundChoiceStroke.Color = THEME.NeonBlue
hitSoundChoiceStroke.Thickness = 1
hitSoundChoiceButton.MouseButton1Click:Connect(function()
    state.hitSoundChoice = (math.floor(tonumber(state.hitSoundChoice) or 1) % #HIT_SOUND_OPTIONS) + 1
    local selected = HIT_SOUND_OPTIONS[state.hitSoundChoice]
    hitSoundChoiceButton.Text = "HIT SOUND: " .. selected.name
    -- Preview the newly selected hit sound immediately so the selection is verifiable.
    playSelectedShineSound(selected.id, 1.5)
end)
local killSoundChoiceButton = Instance.new("TextButton")
killSoundChoiceButton.LayoutOrder = nextOrder()
killSoundChoiceButton.Size = UDim2.new(1, 0, 0, 38)
killSoundChoiceButton.BackgroundColor3 = THEME.CardBg
killSoundChoiceButton.TextColor3 = THEME.Text
killSoundChoiceButton.Font = Enum.Font.GothamBold
killSoundChoiceButton.TextSize = 12
killSoundChoiceButton.AutoButtonColor = false
killSoundChoiceButton.Text = "KILL SOUND: " .. KILL_SOUND_OPTIONS[state.killSoundChoice].name
killSoundChoiceButton.Parent = visualsPage
Instance.new("UICorner", killSoundChoiceButton).CornerRadius = UDim.new(0, 10)
local killSoundChoiceStroke = Instance.new("UIStroke", killSoundChoiceButton)
killSoundChoiceStroke.Color = THEME.NeonBlue
killSoundChoiceStroke.Thickness = 1
killSoundChoiceButton.MouseButton1Click:Connect(function()
    state.killSoundChoice = (math.floor(tonumber(state.killSoundChoice) or 1) % #KILL_SOUND_OPTIONS) + 1
    local selected = KILL_SOUND_OPTIONS[state.killSoundChoice]
    killSoundChoiceButton.Text = "KILL SOUND: " .. selected.name
    playSelectedShineSound(selected.id, 1.2)
end)
local deathSoundButton = Instance.new("TextButton")
deathSoundButton.LayoutOrder = nextOrder()
deathSoundButton.Size = UDim2.new(1, 0, 0, 38)
deathSoundButton.BackgroundColor3 = THEME.CardBg
deathSoundButton.TextColor3 = THEME.Text
deathSoundButton.Font = Enum.Font.GothamBold
deathSoundButton.TextSize = 12
deathSoundButton.AutoButtonColor = false
deathSoundButton.Text = "PREVIEW KILL SOUND"
deathSoundButton.Parent = visualsPage
Instance.new("UICorner", deathSoundButton).CornerRadius = UDim.new(0, 10)
local deathSoundStroke = Instance.new("UIStroke", deathSoundButton)
deathSoundStroke.Color = THEME.NeonBlue
deathSoundStroke.Thickness = 1
deathSoundButton.MouseButton1Click:Connect(function()
    local selected = KILL_SOUND_OPTIONS[state.killSoundChoice]
    if selected then playSelectedShineSound(selected.id, 1.2) end
end)
local meowButton = Instance.new("TextButton")
meowButton.LayoutOrder = nextOrder()
meowButton.Size = UDim2.new(1, 0, 0, 40)
meowButton.BackgroundColor3 = THEME.CardBg
meowButton.TextColor3 = THEME.Text
meowButton.Font = Enum.Font.GothamBold
meowButton.TextSize = 13
meowButton.Text = "Meow🐾"
meowButton.AutoButtonColor = false
meowButton.Parent = visualsPage
Instance.new("UICorner", meowButton).CornerRadius = UDim.new(0, 10)
local meowStroke = Instance.new("UIStroke", meowButton)
meowStroke.Color = THEME.NeonBlue
meowStroke.Thickness = 1
meowButton.MouseButton1Click:Connect(function()
    playSelectedShineSound("134699420140804", 1)
    playClickSound()
end)



local playerPage = createScrollPage(false)
addSectionHeader(playerPage, "Movement & Character")
local plrGrid = createTwoColumnGrid(playerPage)
local playerToggleSetters, playerBindButtons = {}, {}
playerToggleSetters.WalkSpeed, playerBindButtons.WalkSpeed = addCapsuleToggle(plrGrid, "WalkSpeed", state.speedEnabled, function(v) state.speedEnabled = v; if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") then localPlayer.Character.Humanoid.WalkSpeed = v and state.speedValue or 16 end end, true, "WalkSpeed")
playerToggleSetters.JumpPower, playerBindButtons.JumpPower = addCapsuleToggle(plrGrid, "JumpPower", state.jumpEnabled, function(v) state.jumpEnabled = v; if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") then localPlayer.Character.Humanoid.UseJumpPower = true; localPlayer.Character.Humanoid.JumpPower = v and state.jumpValue or 50 end end, true, "JumpPower")
playerToggleSetters.Noclip, playerBindButtons.Noclip = addCapsuleToggle(plrGrid, "Noclip", state.noclipEnabled, function(v) state.noclipEnabled = v end, true, "Noclip")
playerToggleSetters.Flight, playerBindButtons.Flight = addCapsuleToggle(plrGrid, "Flight", state.flyEnabled, function(v) state.flyEnabled = v; if _G.ToggleFly then _G.ToggleFly(v) end end, true, "Flight")
playerToggleSetters.ClickTeleport, playerBindButtons.ClickTeleport = addCapsuleToggle(plrGrid, "Click Teleport", state.clickTpEnabled, function(v) state.clickTpEnabled = v end, true, "ClickTeleport")
playerToggleSetters.LocalInvisibility, playerBindButtons.LocalInvisibility = addCapsuleToggle(plrGrid, "Local Invisibility", state.invisEnabled, function(v) state.invisEnabled = v; local ch = localPlayer.Character; if ch then for _, obj in ipairs(ch:GetDescendants()) do if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then obj.LocalTransparencyModifier = v and 1 or 0 end end end end, true, "LocalInvisibility")
playerToggleSetters.NoFall, playerBindButtons.NoFall = addCapsuleToggle(plrGrid, "No Fall Damage", state.noFallEnabled, function(v) state.noFallEnabled = v end, true, "NoFall")
playerToggleSetters.Freecam, playerBindButtons.Freecam = addCapsuleToggle(plrGrid, "Freecam (RMB to Look)", state.freecamEnabled, function(v) state.freecamEnabled = v; if setFreecam then setFreecam(v) end end, true, "Freecam")
local plrSliders = createTwoColumnGrid(playerPage)
addSlider(plrSliders, "WalkSpeed", 16, 250, state.speedValue, "", function(v) state.speedValue = v; if state.speedEnabled and localPlayer.Character then localPlayer.Character.Humanoid.WalkSpeed = v end end)
addSlider(plrSliders, "JumpPower", 50, 300, state.jumpValue, "", function(v) state.jumpValue = v; if state.jumpEnabled and localPlayer.Character then localPlayer.Character.Humanoid.UseJumpPower = true; localPlayer.Character.Humanoid.JumpPower = v end end)

addSectionHeader(playerPage, "Spin Bot")
local spinGrid = createTwoColumnGrid(playerPage)
local spinToggleSetter = addCapsuleToggle(spinGrid, "Spin Bot", state.spinBotEnabled, function(v) state.spinBotEnabled = v end)
local spinBindButton = Instance.new("TextButton")
spinBindButton.LayoutOrder = nextOrder(); spinBindButton.Size = UDim2.new(1,0,0,36)
spinBindButton.BackgroundColor3 = THEME.CardBg; spinBindButton.TextColor3 = THEME.Text
spinBindButton.Font = Enum.Font.GothamBold; spinBindButton.TextSize = 11
spinBindButton.Text = "SPIN BIND: " .. string.upper(state.spinBotBind.Name); spinBindButton.Parent = playerPage
Instance.new("UICorner", spinBindButton).CornerRadius = UDim.new(0,9)
local spinBindStroke = Instance.new("UIStroke", spinBindButton); spinBindStroke.Color = THEME.NeonBlue
spinBindButton.MouseButton1Click:Connect(function()
    state.waitingSpinBind = true
    spinBindButton.Text = "PRESS ANY KEY..."
end)
addSlider(playerPage, "Spin Speed", 1, 100, state.spinBotSpeed, "%", function(v) state.spinBotSpeed = math.floor(v) end)

addSectionHeader(playerPage, "Radar")
local radarGrid = createTwoColumnGrid(playerPage)
addCapsuleToggle(radarGrid, "Radar", state.radarEnabled, function(v) state.radarEnabled = v end)
addCapsuleToggle(radarGrid, "Radar Team Check", state.radarTeamCheck, function(v) state.radarTeamCheck = v end)
addSlider(playerPage, "Radar Radius", 50, 1000, state.radarRadius, " studs", function(v) state.radarRadius = math.floor(v) end)
addCapsuleToggle(playerPage, "Spectator List", state.spectatorListEnabled, function(v) state.spectatorListEnabled = v end)

addSectionHeader(playerPage, "Camera & World")
local worldGrid = createTwoColumnGrid(playerPage)
addCapsuleToggle(worldGrid, "Custom Camera FOV", state.customFovEnabled, function(v) state.customFovEnabled = v end, true)
addCapsuleToggle(worldGrid, "Custom Time", state.customTimeEnabled, function(v) state.customTimeEnabled = v end, true)
local worldSliders = createTwoColumnGrid(playerPage)
addSlider(worldSliders, "Camera FOV", 40, 120, state.customFov, "°", function(v) state.customFov = v end)
addSlider(worldSliders, "Time of Day", 0, 24, state.customTime, "h", function(v) state.customTime = v end)

local vehiclePage = createScrollPage(false)
addMasterSwitch(vehiclePage, "Vehicle Speed Boost", state.vehSpeedBoost, function(v) state.vehSpeedBoost = v end)
addCapsuleToggle(createTwoColumnGrid(vehiclePage), "Vehicle Fly", state.vehFly, function(v) state.vehFly = v end)
addCapsuleToggle(createTwoColumnGrid(vehiclePage), "Wheel Size", state.vehWheelSize, function(v) state.vehWheelSize = v end)
local vehSliders = createTwoColumnGrid(vehiclePage)
addSlider(vehSliders, "Max Speed", 50, 500, state.vehMaxSpeed, "", function(v) state.vehMaxSpeed = v end)

local playersListPage = createScrollPage(false)
addSectionHeader(playersListPage, "Active Server Players")
local playersGrid = createTwoColumnGrid(playersListPage)
local function refreshPlayerCards()
    for _, child in ipairs(playersGrid:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
    for _, plr in ipairs(Players:GetPlayers()) do addCapsuleToggle(playersGrid, plr.DisplayName .. " (@" .. plr.Name .. ")", false, nil, false) end
end
refreshPlayerCards()
addConn(Players.PlayerAdded:Connect(refreshPlayerCards))
addConn(Players.PlayerRemoving:Connect(refreshPlayerCards))

-- Страница FPS Boost: матовая оптимизация + пять полноценных skybox-пресетов
fpsPage = createScrollPage(false)
local setFpsSwitch = addMasterSwitch(fpsPage, "Matte FPS Boost", state.fpsBoost, function(v)
    state.fpsBoost = v
    if setMatteFPSBoost then setMatteFPSBoost(v) end
end)
addSectionHeader(fpsPage, "Screen Stretch")
local stretchGrid = createTwoColumnGrid(fpsPage)
addCapsuleToggle(stretchGrid, "Stretch Screen", state.stretchEnabled, function(v) state.stretchEnabled = v end, true)
local stretchSliders = createTwoColumnGrid(fpsPage)
addSlider(stretchSliders, "Stretch Amount", 0.3, 1.0, state.stretchY, "", function(v) state.stretchY = v end)
addSectionHeader(fpsPage, "Skybox Themes")
local themeGrid = createTwoColumnGrid(fpsPage)

local SKY_PRESETS = {
    ["Pitch Black"] = { faces = {
        Bk="rbxassetid://12064107", Dn="rbxassetid://12064152", Ft="rbxassetid://12064121",
        Lf="rbxassetid://12063984", Rt="rbxassetid://12064115", Up="rbxassetid://12064131"
    }, moonTex="rbxassetid://6444320592", moonSize=18, hideSun=true },
    ["Neon Purple"] = { faces = {
        Bk="rbxassetid://159454299", Dn="rbxassetid://159454296", Ft="rbxassetid://159454293",
        Lf="rbxassetid://159454286", Rt="rbxassetid://159454300", Up="rbxassetid://159454288"
    } },
    ["Crimson Red"] = { modelId=136055162054954 },
    ["Pure White"] = { modelId=11756106020 },
    ["Toxic Matrix"] = { modelId=348361280 },
    ["Navy Blue Anime Sky"] = { modelId=100463004425072 },
}
local SKY_ACCENTS = {
    ["Pitch Black"] = Color3.fromRGB(235,240,248), ["Crimson Red"] = Color3.fromRGB(240,42,65),
    ["Pure White"] = Color3.fromRGB(245,248,255), ["Neon Purple"] = Color3.fromRGB(155,85,255),
    ["Toxic Matrix"] = Color3.fromRGB(25,210,115),
    ["Navy Blue Anime Sky"] = Color3.fromRGB(56,152,255),
}
local skyCache = {}
local skyOriginal = Lighting:FindFirstChildOfClass("Sky") and Lighting:FindFirstChildOfClass("Sky"):Clone() or nil
local lightingOriginal = {
    Ambient=Lighting.Ambient, OutdoorAmbient=Lighting.OutdoorAmbient, ClockTime=Lighting.ClockTime,
    Brightness=Lighting.Brightness, FogEnd=Lighting.FogEnd, GlobalShadows=Lighting.GlobalShadows,
    EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale,
    EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale,
}
local terrainOriginal = Terrain and {
    WaterReflectance=Terrain.WaterReflectance, WaterWaveSize=Terrain.WaterWaveSize,
    WaterWaveSpeed=Terrain.WaterWaveSpeed, WaterTransparency=Terrain.WaterTransparency
} or nil
local postEffectOriginal = {}
for _, effect in ipairs(Lighting:GetChildren()) do
    if effect:IsA("PostEffect") then postEffectOriginal[effect] = effect.Enabled end
end

local function getSkyFromAsset(assetId)
    if skyCache[assetId] then return skyCache[assetId]:Clone() end
    local loaded
    local ok, objects = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(assetId)) end)
    if ok and objects and objects[1] then loaded = objects[1] end
    if not loaded then
        local ok2, model = pcall(function() return InsertService:LoadAsset(assetId) end)
        if ok2 then loaded = model end
    end
    if not loaded then return nil end
    local found = loaded:IsA("Sky") and loaded or loaded:FindFirstChildWhichIsA("Sky", true)
    if not found then loaded:Destroy(); return nil end
    local cached = found:Clone()
    cached.Name = "ShineSkyCache_" .. tostring(assetId)
    skyCache[assetId] = cached:Clone()
    loaded:Destroy()
    return cached
end

local function applySkyTheme(themeName)
    local preset = SKY_PRESETS[themeName]
    if not preset then return false end
    local newSky
    if preset.faces then
        newSky = Instance.new("Sky")
        newSky.SkyboxBk=preset.faces.Bk; newSky.SkyboxDn=preset.faces.Dn; newSky.SkyboxFt=preset.faces.Ft
        newSky.SkyboxLf=preset.faces.Lf; newSky.SkyboxRt=preset.faces.Rt; newSky.SkyboxUp=preset.faces.Up
        newSky.CelestialBodiesShown=true
        if preset.moonTex then newSky.MoonTextureId=preset.moonTex; newSky.MoonAngularSize=preset.moonSize or 18 end
        if preset.hideSun then newSky.SunAngularSize=0 end
    elseif preset.modelId then
        newSky = getSkyFromAsset(preset.modelId)
        if newSky then newSky.CelestialBodiesShown=true end
    end
    if not newSky then return false end
    for _, child in ipairs(Lighting:GetChildren()) do if child:IsA("Sky") then child:Destroy() end end
    newSky.Name="ShineActiveSky"
    newSky.Parent=Lighting
    local clock = ({["Pitch Black"]=2,["Crimson Red"]=15,["Pure White"]=14,["Neon Purple"]=15,["Toxic Matrix"]=15})[themeName]
    Lighting.ClockTime=clock or Lighting.ClockTime
    Lighting.Brightness=1.25
    Lighting.Ambient=Color3.fromRGB(155,155,160)
    Lighting.OutdoorAmbient=Color3.fromRGB(165,165,170)
    state.skyTheme = themeName
    local themeBySky = {
        ["Navy Blue Anime Sky"]="Midnight Blue", ["Crimson Red"]="Crimson Ascension",
        ["Toxic Matrix"]="Emerald Matrix", ["Neon Purple"]="Midnight Violet",
    }
    state.theme = themeBySky[themeName] or themeName
    local accent = SKY_ACCENTS[themeName]
    if accent then
        local defaults = {"espColor","espBoxColor","espBox2Color","espSkeletonColor","espTracerColor","espArmorColor"}
        for _, key in ipairs(defaults) do
            if not state.espColorOverrides[key] then state[key] = accent end
        end
    end
    applyAccentColor(accent)
    return true
end

-- Сохраняем исходные свойства объектов, включая CastShadow и состояние эффектов.
local matteSaved = {lighting=nil, objects=setmetatable({}, {__mode="k"}), terrain=nil}
local function applyMatteToObject(obj)
    if obj:IsA("BasePart") then
        matteSaved.objects[obj]=matteSaved.objects[obj] or {Material=obj.Material, Reflectance=obj.Reflectance, CastShadow=obj.CastShadow}
        obj.Material=Enum.Material.Plastic; obj.Reflectance=0; obj.CastShadow=false
    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
        matteSaved.objects[obj]=matteSaved.objects[obj] or {Enabled=obj.Enabled}; obj.Enabled=false
    elseif obj:IsA("Light") then
        matteSaved.objects[obj]=matteSaved.objects[obj] or {Enabled=obj.Enabled}; obj.Enabled=false
    end
end
setMatteFPSBoost = function(enabled)
    if enabled then
        if not matteSaved.lighting then
            matteSaved.lighting={GlobalShadows=Lighting.GlobalShadows, EnvironmentSpecularScale=Lighting.EnvironmentSpecularScale,
                EnvironmentDiffuseScale=Lighting.EnvironmentDiffuseScale, ShadowSoftness=Lighting.ShadowSoftness,
                Brightness=Lighting.Brightness, Ambient=Lighting.Ambient, OutdoorAmbient=Lighting.OutdoorAmbient, FogEnd=Lighting.FogEnd}
        end
        Lighting.GlobalShadows=false; Lighting.EnvironmentSpecularScale=0; Lighting.EnvironmentDiffuseScale=0
        Lighting.ShadowSoftness=0; Lighting.Brightness=1.15
        Lighting.Ambient=Color3.fromRGB(150,150,155); Lighting.OutdoorAmbient=Color3.fromRGB(160,160,165); Lighting.FogEnd=100000
        if Terrain and not matteSaved.terrain then
            matteSaved.terrain={WaterReflectance=Terrain.WaterReflectance, WaterWaveSize=Terrain.WaterWaveSize,
                WaterWaveSpeed=Terrain.WaterWaveSpeed, WaterTransparency=Terrain.WaterTransparency}
            Terrain.WaterReflectance=0; Terrain.WaterWaveSize=0; Terrain.WaterWaveSpeed=0; Terrain.WaterTransparency=0
        end
        for _, fx in ipairs(Lighting:GetChildren()) do if fx:IsA("PostEffect") then
            matteSaved.objects[fx]=matteSaved.objects[fx] or {Enabled=fx.Enabled}; fx.Enabled=false
        end end
        for _, obj in ipairs(workspace:GetDescendants()) do applyMatteToObject(obj) end
    else
        if matteSaved.lighting then for k,v in pairs(matteSaved.lighting) do Lighting[k]=v end; matteSaved.lighting=nil end
        if Terrain and matteSaved.terrain then for k,v in pairs(matteSaved.terrain) do Terrain[k]=v end; matteSaved.terrain=nil end
        for obj, props in pairs(matteSaved.objects) do
            if obj and obj.Parent then for k,v in pairs(props) do pcall(function() obj[k]=v end) end end
        end
        table.clear(matteSaved.objects)
    end
end

-- Новые объекты карты также оптимизируются, пока Matte FPS Boost включён.
addConn(workspace.DescendantAdded:Connect(function(obj)
    if state.fpsBoost then task.defer(function() if state.fpsBoost and obj.Parent then applyMatteToObject(obj) end end) end
end))

local function makeSkyButton(name, accent)
    local btn=Instance.new("TextButton")
    btn.BackgroundColor3=Color3.fromRGB(24,28,38); btn.Text=name:upper(); btn.Font=Enum.Font.GothamBold
    btn.TextSize=12; btn.TextColor3=THEME.Text; btn.ZIndex=4; btn.Parent=themeGrid
    Instance.new("UICorner",btn).CornerRadius=UDim.new(0,12)
    local stroke=Instance.new("UIStroke",btn); stroke.Color=accent; stroke.Thickness=1.2
    btn.MouseButton1Click:Connect(function()
        playClickSound()
        local ok=applySkyTheme(name)
        if not ok then btn.Text="LOAD FAILED"; task.delay(1.5,function() if btn.Parent then btn.Text=name:upper() end end) end
    end)
    return btn
end
makeSkyButton("Pitch Black", SKY_ACCENTS["Pitch Black"])
makeSkyButton("Crimson Red", SKY_ACCENTS["Crimson Red"])
makeSkyButton("Pure White", SKY_ACCENTS["Pure White"])
makeSkyButton("Neon Purple", SKY_ACCENTS["Neon Purple"])
makeSkyButton("Toxic Matrix", SKY_ACCENTS["Toxic Matrix"])
makeSkyButton("Navy Blue Anime Sky", SKY_ACCENTS["Navy Blue Anime Sky"])

local resetGraphicsBtn=Instance.new("TextButton")
resetGraphicsBtn.BackgroundColor3=Color3.fromRGB(55,60,72); resetGraphicsBtn.Text="RESET ALL GRAPHICS"
resetGraphicsBtn.Font=Enum.Font.GothamBold; resetGraphicsBtn.TextSize=12; resetGraphicsBtn.TextColor3=THEME.Text
resetGraphicsBtn.ZIndex=4; resetGraphicsBtn.Parent=themeGrid
Instance.new("UICorner",resetGraphicsBtn).CornerRadius=UDim.new(0,12)
resetGraphicsBtn.MouseButton1Click:Connect(function()
    playClickSound()
    if state.fpsBoost then setFpsSwitch(false) end
    for _, child in ipairs(Lighting:GetChildren()) do if child:IsA("Sky") then child:Destroy() end end
    if skyOriginal then skyOriginal:Clone().Parent=Lighting end
    for k,v in pairs(lightingOriginal) do Lighting[k]=v end
    if Terrain and terrainOriginal then for k,v in pairs(terrainOriginal) do Terrain[k]=v end end
    for effect, enabled in pairs(postEffectOriginal) do if effect and effect.Parent then effect.Enabled=enabled end end
    applyAccentColor(THEME.NeonBlue)
end)

-- Дополнительные страницы Shine
local unloadShine
local settingsPage = createScrollPage(false)
addSectionHeader(settingsPage, "Interface & Controls")
local settingsGrid = createTwoColumnGrid(settingsPage)
addCapsuleToggle(settingsGrid, "Click Sounds", true, function(v) state.clickSoundEnabled = v end, false)
addCapsuleToggle(settingsGrid, "System Monitor", state.systemMonitorEnabled, function(v) state.systemMonitorEnabled = v end, false)
addCapsuleToggle(settingsGrid, "Watermark", state.watermarkEnabled, function(v) state.watermarkEnabled = v; Watermark.Visible = v end, false)
addCapsuleToggle(settingsGrid, "Neon Glass", false, function(v)
    state.glassTransparency = v and 0.30 or 0.15
    for _, obj in ipairs(root:GetDescendants()) do
        if obj:IsA("Frame") and obj.BackgroundColor3 == THEME.MainBg then obj.BackgroundTransparency = state.glassTransparency end
    end
end, false)
addSlider(settingsPage, "Menu Scale", 0.75, 1.25, state.menuScale, "x", function(v) state.menuScale = v; uiScale.Scale = v end)
addSlider(settingsPage, "Watermark Scale", 0.7, 1.5, state.watermarkScale, "x", function(v)
    state.watermarkScale = v
    Watermark.Size = UDim2.fromOffset(156*v,28*v)
end)
addSectionHeader(settingsPage, "Menu Key")
local menuBindButton = Instance.new("TextButton"); menuBindButton.LayoutOrder = nextOrder(); menuBindButton.Size = UDim2.new(1,0,0,38); menuBindButton.BackgroundColor3 = THEME.CardBg; menuBindButton.TextColor3 = THEME.Text; menuBindButton.Font = Enum.Font.GothamBold; menuBindButton.TextSize = 12; menuBindButton.Text = "MENU KEY: LEFTALT (CLICK TO REBIND)"; menuBindButton.Parent = settingsPage
Instance.new("UICorner", menuBindButton).CornerRadius = UDim.new(0, 10)
menuBindButton.MouseButton1Click:Connect(function() state.waitingMenuBind = true; menuBindButton.Text = "PRESS ANY KEY..." end)
local invisBindButton = Instance.new("TextButton"); invisBindButton.LayoutOrder = nextOrder(); invisBindButton.Size = UDim2.new(1,0,0,38); invisBindButton.BackgroundColor3 = THEME.CardBg; invisBindButton.TextColor3 = THEME.Text; invisBindButton.Font = Enum.Font.GothamBold; invisBindButton.TextSize = 12; invisBindButton.Text = "INVISIBILITY KEY: NONE"; invisBindButton.Parent = settingsPage
Instance.new("UICorner", invisBindButton).CornerRadius = UDim.new(0, 10)
invisBindButton.MouseButton1Click:Connect(function() state.waitingInvisBind = true; invisBindButton.Text = "PRESS ANY KEY..." end)
addSectionHeader(settingsPage, "Shine Accent Themes")
accentGrid = createTwoColumnGrid(settingsPage)
local accentThemes = {
    {"Midnight Blue", Color3.fromRGB(56,152,255)},
    {"Crimson Ascension", Color3.fromRGB(230,45,65)},
    {"Emerald Matrix", Color3.fromRGB(35,210,130)},
    {"Midnight Violet", Color3.fromRGB(155,85,255)}
}
for _, themeInfo in ipairs(accentThemes) do
    local themeButton = Instance.new("TextButton"); themeButton.BackgroundColor3 = themeInfo[2]; themeButton.Text = themeInfo[1]; themeButton.TextColor3 = Color3.fromRGB(245,248,255); themeButton.Font = Enum.Font.GothamBold; themeButton.TextSize = 10; themeButton.ZIndex = 4; themeButton.Parent = accentGrid
    Instance.new("UICorner", themeButton).CornerRadius = UDim.new(0, 10)
    themeButton.MouseButton1Click:Connect(function()
        state.theme = themeInfo[1]
        local skyByTheme = {
            ["Midnight Blue"]="Navy Blue Anime Sky", ["Crimson Ascension"]="Crimson Red",
            ["Emerald Matrix"]="Toxic Matrix", ["Midnight Violet"]="Neon Purple",
        }
        local skyName = skyByTheme[themeInfo[1]]
        if skyName then
            local ok = applySkyTheme(skyName)
            if not ok then applyAccentColor(themeInfo[2]) end
        else
            applyAccentColor(themeInfo[2])
        end
    end)
end
addSectionHeader(settingsPage, "Config Manager")
local configNameBox = Instance.new("TextBox")
configNameBox.LayoutOrder = nextOrder(); configNameBox.Size = UDim2.new(1,0,0,36)
configNameBox.BackgroundColor3 = THEME.CardBg; configNameBox.TextColor3 = THEME.Text
configNameBox.PlaceholderColor3 = THEME.MutedText; configNameBox.PlaceholderText = "Config name"
configNameBox.Text = "default"; configNameBox.ClearTextOnFocus = false
configNameBox.Font = Enum.Font.Gotham; configNameBox.TextSize = 12; configNameBox.Parent = settingsPage
Instance.new("UICorner", configNameBox).CornerRadius = UDim.new(0,8)
local configStatus = Instance.new("TextLabel")
configStatus.LayoutOrder = nextOrder(); configStatus.Size = UDim2.new(1,0,0,22)
configStatus.BackgroundTransparency = 1; configStatus.Text = "Configs: shine/configs"
configStatus.TextColor3 = THEME.MutedText; configStatus.Font = Enum.Font.Gotham; configStatus.TextSize = 10
configStatus.Parent = settingsPage
local function makeConfigAction(label, callback)
    local b = Instance.new("TextButton"); b.LayoutOrder = nextOrder(); b.Size = UDim2.new(1,0,0,34)
    b.BackgroundColor3 = THEME.CardBg; b.TextColor3 = THEME.Text; b.Font = Enum.Font.GothamBold
    b.TextSize = 11; b.Text = label; b.Parent = settingsPage
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    local st = Instance.new("UIStroke",b); st.Color = THEME.NeonBlue
    b.MouseButton1Click:Connect(function()
        selectedConfigName = configNameBox.Text
        local ok, message = callback(selectedConfigName)
        configStatus.Text = message
    end)
end
makeConfigAction("SAVE CONFIG", function(name) return saveConfig(name) end)
makeConfigAction("LOAD CONFIG", function(name) return loadConfig(name) end)
makeConfigAction("CREATE / OVERWRITE CONFIG", function(name) return saveConfig(name) end)
makeConfigAction("DELETE CONFIG", function(name)
    if not ensureConfigFolder() then return false,"File API unavailable" end
    name = tostring(name or ""):gsub("[^%w_%-]","")
    local path = configFolder .. "/" .. name .. ".json"
    if name == "" or not isfile(path) or type(delfile) ~= "function" then return false,"Delete unavailable / config missing" end
    local ok = pcall(delfile,path)
    return ok, ok and "Deleted" or "Delete failed"
end)
makeConfigAction("REFRESH CONFIG LIST", function()
    if not ensureConfigFolder() then return false,"File API unavailable" end
    if type(listfiles) ~= "function" then return false,"List API unavailable" end
    local ok, files = pcall(listfiles,configFolder)
    if not ok then return false,"Refresh failed" end
    local names = {}
    for _, path in ipairs(files) do
        local name = tostring(path):match("([^/\\\\]+)%.json$")
        if name then table.insert(names,name) end
    end
    table.sort(names)
    return true, #names > 0 and ("Configs: " .. table.concat(names,", ")) or "No configs"
end)
local autoLoadToggle = addCapsuleToggle(settingsPage, "Auto Load Default Config", false, function(enabled)
    state.autoLoadConfig = enabled
    if ensureConfigFolder() then
        if enabled and type(writefile) == "function" then pcall(writefile,"shine/autoload.txt","1")
        elseif type(delfile) == "function" and type(isfile) == "function" and isfile("shine/autoload.txt") then pcall(delfile,"shine/autoload.txt") end
    end
    if enabled and loadConfig then
        local ok, message = loadConfig("default")
        state.autoLoadConfig = true
        configStatus.Text = message
    end
end, false)
addSectionHeader(settingsPage, "Danger Zone")
local unloadButton = Instance.new("TextButton")
unloadButton.Name = "ShineUnloadButton"
unloadButton.LayoutOrder = nextOrder()
unloadButton.Size = UDim2.new(1, 0, 0, 44)
unloadButton.BackgroundColor3 = Color3.fromRGB(105, 28, 42)
unloadButton.Text = "UNLOAD SHINE"
unloadButton.TextColor3 = Color3.fromRGB(255, 235, 238)
unloadButton.Font = Enum.Font.GothamBlack
unloadButton.TextSize = 13
unloadButton.AutoButtonColor = false
unloadButton.ZIndex = 5
unloadButton.Parent = settingsPage
Instance.new("UICorner", unloadButton).CornerRadius = UDim.new(0, 10)
local unloadStroke = Instance.new("UIStroke", unloadButton)
unloadStroke.Color = Color3.fromRGB(235, 65, 85)
unloadStroke.Thickness = 1.3
unloadButton.MouseButton1Click:Connect(function()
    if unloadShine then unloadShine() end
end)

local communityPage = createScrollPage(false)
addSectionHeader(communityPage, "Shine Community")
local communityCard = Instance.new("Frame"); communityCard.LayoutOrder = nextOrder(); communityCard.Size = UDim2.new(1,0,0,86); communityCard.BackgroundColor3 = THEME.CardBg; communityCard.Parent = communityPage
Instance.new("UICorner", communityCard).CornerRadius = UDim.new(0, 10)
local communityText = Instance.new("TextLabel"); communityText.Size = UDim2.new(1,-20,0,32); communityText.Position = UDim2.fromOffset(10,4); communityText.BackgroundTransparency = 1; communityText.Text = "discord.gg/Y8vExTwwQ"; communityText.TextColor3 = THEME.NeonBlue; communityText.Font = Enum.Font.RobotoMono; communityText.TextSize = 14; communityText.Parent = communityCard
local copyCommunity = Instance.new("TextButton"); copyCommunity.Size = UDim2.new(1,-20,0,32); copyCommunity.Position = UDim2.fromOffset(10,44); copyCommunity.BackgroundColor3 = THEME.NeonBlue; copyCommunity.TextColor3 = THEME.Text; copyCommunity.Font = Enum.Font.GothamBold; copyCommunity.TextSize = 11; copyCommunity.Text = "COPY DISCORD INVITE"; copyCommunity.Parent = communityCard
Instance.new("UICorner", copyCommunity).CornerRadius = UDim.new(0, 8)
copyCommunity.MouseButton1Click:Connect(function() if typeof(setclipboard)=="function" then pcall(setclipboard,"https://discord.gg/Y8vExTwwQ"); copyCommunity.Text = "COPIED" else copyCommunity.Text = "CLIPBOARD UNAVAILABLE" end end)

-- Aim pages: same pill controls and card styling as the current script.lua.
local silentAimBindButton
local aimPage = createScrollPage(false)
addSectionHeader(aimPage, "Combat // Aim")
local aimMainGrid = createTwoColumnGrid(aimPage)
addCapsuleToggle(aimMainGrid, "Vector Aim", state.vectorAimEnabled, function(v) state.vectorAimEnabled = v end, false)
addCapsuleToggle(aimMainGrid, "Silent Aim", state.silentAimEnabled, function(v) state.silentAimEnabled = v end, false)

addSectionHeader(aimPage, "Vector Aim // Targeting")
local vectorGrid = createTwoColumnGrid(aimPage)
addCapsuleToggle(vectorGrid, "Show FOV", state.vectorAimFovVisible, function(v) state.vectorAimFovVisible = v end, false)
addCapsuleToggle(vectorGrid, "Hold RMB", state.vectorAimHoldRmb, function(v) state.vectorAimHoldRmb = v end, false)
addCapsuleToggle(vectorGrid, "Sticky Lock", state.vectorAimStickyLock, function(v) state.vectorAimStickyLock = v end, false)
addSlider(aimPage, "Vector FOV Radius", 10, 400, state.vectorAimRadius, "px", function(v) state.vectorAimRadius = v end)
addSlider(aimPage, "Vector Smoothness", 1, 100, state.vectorAimSmooth * 100, "%", function(v) state.vectorAimSmooth = v / 100 end)
local vectorBoneOptions = {"Head", "UpperTorso", "HumanoidRootPart", "LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg"}
local vectorBoneIndex = 1
local vectorBoneButton = Instance.new("TextButton")
vectorBoneButton.LayoutOrder = nextOrder(); vectorBoneButton.Size = UDim2.new(1,0,0,36)
vectorBoneButton.BackgroundColor3 = THEME.CardBg; vectorBoneButton.TextColor3 = THEME.Text
vectorBoneButton.Font = Enum.Font.GothamBold; vectorBoneButton.TextSize = 12
vectorBoneButton.Text = "VECTOR TARGET BONE: HEAD"; vectorBoneButton.Parent = aimPage
Instance.new("UICorner", vectorBoneButton).CornerRadius = UDim.new(0,10)
vectorBoneButton.MouseButton1Click:Connect(function()
    vectorBoneIndex = vectorBoneIndex % #vectorBoneOptions + 1
    state.vectorAimBone = vectorBoneOptions[vectorBoneIndex]
    vectorBoneButton.Text = "VECTOR TARGET BONE: " .. string.upper(state.vectorAimBone)
    playClickSound()
end)

addSectionHeader(aimPage, "Silent Aim // Targeting")
local silentAimGrid = createTwoColumnGrid(aimPage)
addCapsuleToggle(silentAimGrid, "Team Check", state.silentAimTeamCheck, function(v) state.silentAimTeamCheck = v end, false)
addCapsuleToggle(silentAimGrid, "Visible Check", state.silentAimWallCheck, function(v) state.silentAimWallCheck = v end, false)
addCapsuleToggle(silentAimGrid, "Click Only", state.silentAimClickOnly, function(v) state.silentAimClickOnly = v end, false)
addCapsuleToggle(silentAimGrid, "FOV Circle", state.silentAimFovCircle, function(v) state.silentAimFovCircle = v end, false)
addCapsuleToggle(silentAimGrid, "Snapline", state.silentAimSnapline, function(v) state.silentAimSnapline = v end, false)
addSlider(aimPage, "Silent FOV Radius", 10, 500, state.silentAimFov, "px", function(v) state.silentAimFov = math.floor(v + 0.5) end)
addSlider(aimPage, "Silent Hit Chance", 0, 100, state.silentAimChance, "%", function(v) state.silentAimChance = math.floor(v + 0.5) end)
addSlider(aimPage, "Silent Prediction", 0, 2, state.silentAimPrediction, "s", function(v) state.silentAimPrediction = v end)
local silentPartOptions = {"Head", "UpperTorso", "Torso", "HumanoidRootPart", "Random", "Nearest"}
local silentPartIndex = 1
local silentPartButton = Instance.new("TextButton")
silentPartButton.LayoutOrder = nextOrder(); silentPartButton.Size = UDim2.new(1,0,0,36)
silentPartButton.BackgroundColor3 = THEME.CardBg; silentPartButton.TextColor3 = THEME.Text
silentPartButton.Font = Enum.Font.GothamBold; silentPartButton.TextSize = 12
silentPartButton.Text = "SILENT TARGET PART: HEAD"; silentPartButton.Parent = aimPage
Instance.new("UICorner", silentPartButton).CornerRadius = UDim.new(0,10)
silentPartButton.MouseButton1Click:Connect(function()
    silentPartIndex = silentPartIndex % #silentPartOptions + 1
    state.silentAimPart = silentPartOptions[silentPartIndex]
    silentPartButton.Text = "SILENT TARGET PART: " .. string.upper(state.silentAimPart)
    playClickSound()
end)
local silentMethodButton = Instance.new("TextButton")
silentMethodButton.LayoutOrder = nextOrder(); silentMethodButton.Size = UDim2.new(1,0,0,36)
silentMethodButton.BackgroundColor3 = THEME.CardBg; silentMethodButton.TextColor3 = THEME.Text
silentMethodButton.Font = Enum.Font.GothamBold; silentMethodButton.TextSize = 11
silentMethodButton.Text = "SILENT MODE: " .. string.upper(state.silentAimMethod); silentMethodButton.Parent = aimPage
Instance.new("UICorner", silentMethodButton).CornerRadius = UDim.new(0,10)
silentMethodButton.MouseButton1Click:Connect(function()
    state.silentAimMethod = state.silentAimMethod == "hook" and "camera" or "hook"
    silentMethodButton.Text = "SILENT MODE: " .. string.upper(state.silentAimMethod)
    playClickSound()
end)
silentAimBindButton = Instance.new("TextButton")
silentAimBindButton.LayoutOrder = nextOrder(); silentAimBindButton.Size = UDim2.new(1,0,0,36)
silentAimBindButton.BackgroundColor3 = THEME.CardBg; silentAimBindButton.TextColor3 = THEME.Text
silentAimBindButton.Font = Enum.Font.GothamBold; silentAimBindButton.TextSize = 11
silentAimBindButton.Text = "SILENT AIM KEY (HOLD): NONE"; silentAimBindButton.Parent = aimPage
Instance.new("UICorner", silentAimBindButton).CornerRadius = UDim.new(0,10)
silentAimBindButton.MouseButton1Click:Connect(function()
    state.waitingSilentAimBind = true
    silentAimBindButton.Text = "PRESS ANY KEY..."
    playClickSound()
end)

-- Навигация по кнопкам
local sideItemsData = {
    { icon = "eye",     x = 56, y = 102, title = "Visuals  //  Настройки отображения" },
    { icon = "aim",     x = 56, y = 166, title = "Combat  //  Aim Settings" },
    { icon = "user",    x = 57, y = 230, title = "Player  //  Параметры персонажа" },
    { icon = "car",     x = 57, y = 280, title = "Vehicle  //  Транспорт" },
    { icon = "group",   x = 57, y = 330, title = "Players  //  Список игроков сервера" },
    { icon = "bolt",    x = 57, y = 406, title = "FPS Boost  //  Оптимизация и скайбоксы" },
    { icon = "console", x = 57, y = 456, title = "Console  //  Системный журнал" },
    { icon = "gear",    x = 57, y = 506, title = "Menu Settings  //  Настройки интерфейса" },
}
local sideButtons = {}
for i, itemData in ipairs(sideItemsData) do
    local btn = Instance.new("TextButton"); btn.Size = UDim2.fromOffset(38, 38); btn.Position = UDim2.fromOffset(itemData.x, itemData.y); btn.AnchorPoint = Vector2.new(0.5, 0.5)
    btn.BackgroundColor3 = THEME.NeonBlue; btn.BackgroundTransparency = (i == 1) and 0 or 1; btn.Text = ""; btn.AutoButtonColor = false; btn.ZIndex = 5; btn.Parent = root
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    if i == 1 then activeSideBtn = btn end
    local vec = buildVectorIcon(btn, itemData.icon, (i == 1) and THEME.Text or THEME.MutedText, 6)
    table.insert(sideButtons, { Btn = btn, Icon = vec, Active = (i == 1), Data = itemData })
    btn.MouseButton1Click:Connect(function()
        playClickSound()
        for _, item in ipairs(sideButtons) do
            item.Active = false; TweenService:Create(item.Btn, TWEEN_FAST, { BackgroundTransparency = 1 }):Play()
            for _, child in ipairs(item.Icon:GetChildren()) do
                if child.Name == "GearHole" then TweenService:Create(child, TWEEN_FAST, { BackgroundColor3 = THEME.PanelBg }):Play()
                elseif child:IsA("Frame") and child.BackgroundTransparency < 1 then TweenService:Create(child, TWEEN_FAST, { BackgroundColor3 = THEME.MutedText }):Play() end
                local st = child:FindFirstChildOfClass("UIStroke"); if st then TweenService:Create(st, TWEEN_FAST, { Color = THEME.MutedText }):Play() end
            end
        end
        sideButtons[i].Active = true; activeSideBtn = btn; btn.BackgroundColor3 = THEME.NeonBlue; TweenService:Create(btn, TWEEN_FAST, { BackgroundTransparency = 0 }):Play()
        for _, child in ipairs(vec:GetChildren()) do
            if child.Name == "GearHole" then TweenService:Create(child, TWEEN_FAST, { BackgroundColor3 = THEME.NeonBlue }):Play()
            elseif child:IsA("Frame") and child.BackgroundTransparency < 1 then TweenService:Create(child, TWEEN_FAST, { BackgroundColor3 = THEME.Text }):Play() end
            local st = child:FindFirstChildOfClass("UIStroke"); if st then TweenService:Create(st, TWEEN_FAST, { Color = THEME.Text }):Play() end
        end
        hideAllPages()
        sectionHeaderBar.Visible = true; topTabsBar.Visible = false; shTitle.Text = itemData.title; if itemData.title == "Visuals  //  Настройки отображения" then visualsPage.Visible = true elseif itemData.title == "Combat  //  Aim Settings" then aimPage.Visible = true elseif itemData.title == "Player  //  Параметры персонажа" then playerPage.Visible = true elseif itemData.title == "Vehicle  //  Транспорт" then vehiclePage.Visible = true elseif itemData.title == "Players  //  Список игроков сервера" then playersListPage.Visible = true elseif itemData.title == "FPS Boost  //  Оптимизация и скайбоксы" then fpsPage.Visible = true elseif itemData.title == "Console  //  Системный журнал" then communityPage.Visible = true elseif itemData.title == "Menu Settings  //  Настройки интерфейса" then settingsPage.Visible = true end
    end)
end

-- Hit feedback system. Uses confirmed replicated health loss after a local click.
local HIT_SOUND_OPTIONS_RUNTIME = {
    "130243157994114", "121566025787365", "92724290372559",
    "7147454322", "140323850218372",
}
local KILL_SOUND_OPTIONS_RUNTIME = {
    "937885646", "124823874897118", "137176923000279",
    "139056779819258", "121852269393566", "122153687786981",
}
local ContentProvider = game:GetService("ContentProvider")
local preloadedFeedbackSounds = {}
for _, assetId in ipairs({
    "130243157994114", "121566025787365", "92724290372559", "7147454322", "140323850218372",
    "124823874897118", "937885646", "137176923000279", "139056779819258",
    "121852269393566", "122153687786981", "134699420140804",
}) do
    local preload = Instance.new("Sound")
    preload.SoundId = "rbxassetid://" .. assetId
    preloadedFeedbackSounds[#preloadedFeedbackSounds + 1] = preload
end
task.spawn(function() pcall(function() ContentProvider:PreloadAsync(preloadedFeedbackSounds) end) end)
local lastLocalShotAt = -10
local hitMarkerTime, hitMarkerKill = -10, false
local hitWatched = setmetatable({}, {__mode="k"})
local hitLastHealth = setmetatable({}, {__mode="k"})
local hitMarkerGui = Instance.new("Frame")
hitMarkerGui.Name = "ShineHitMarker"
hitMarkerGui.AnchorPoint = Vector2.new(0.5, 0.5)
hitMarkerGui.Position = UDim2.fromScale(0.5, 0.5)
hitMarkerGui.Size = UDim2.fromOffset(1, 1)
hitMarkerGui.BackgroundTransparency = 1
hitMarkerGui.Visible = false
hitMarkerGui.ZIndex = 200
hitMarkerGui.Parent = ScreenGui
local hitMarkerArms = {
    {x = -1, y = -1, rotation = 45},
    {x =  1, y = -1, rotation = -45},
    {x = -1, y =  1, rotation = -45},
    {x =  1, y =  1, rotation = 45},
}
local hitMarkerStrokes = {}
local hitMarkerTweens = {}
local hitMarkerSerial = 0
for i, arm in ipairs(hitMarkerArms) do
    local stroke = Instance.new("Frame")
    stroke.Name = "HitMarkerArm" .. i
    stroke.AnchorPoint = Vector2.new(0.5, 0.5)
    stroke.Size = UDim2.fromOffset(7, 2)
    stroke.Position = UDim2.fromOffset(arm.x * 7, arm.y * 7)
    stroke.Rotation = arm.rotation
    stroke.BackgroundColor3 = state.hitColor
    stroke.BorderSizePixel = 0
    stroke.Visible = false
    stroke.ZIndex = 201
    stroke.Parent = hitMarkerGui
    Instance.new("UICorner", stroke).CornerRadius = UDim.new(1, 0)
    hitMarkerStrokes[i] = stroke
end
local function showShineHitMarker(isKill)
    if not state.hitMarkerEnabled then return end
    hitMarkerSerial += 1
    local serial = hitMarkerSerial
    for _, tween in ipairs(hitMarkerTweens) do pcall(function() tween:Cancel() end) end
    table.clear(hitMarkerTweens)
    local color = isKill and Color3.fromRGB(255, 45, 58) or state.hitColor
    local radius = math.clamp(state.hitMarkerSize, 4, 40)
    local armLength = math.max(4, radius * 0.62)
    local spread = radius * 0.62
    hitMarkerGui.Visible = true
    for i, stroke in ipairs(hitMarkerStrokes) do
        local arm = hitMarkerArms[i]
        stroke.Visible = true
        stroke.BackgroundColor3 = color
        stroke.BackgroundTransparency = 0
        stroke.Size = UDim2.fromOffset(armLength, 2)
        stroke.Position = UDim2.fromOffset(arm.x * spread, arm.y * spread)
        local tween = TweenService:Create(stroke, TweenInfo.new(math.max(0.12, state.hitMarkerDuration), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(arm.x * (spread + 3), arm.y * (spread + 3)),
            Size = UDim2.fromOffset(math.max(2, armLength * 0.72), 1.5)
        })
        table.insert(hitMarkerTweens, tween)
        tween:Play()
    end
    task.delay(math.max(0.12, state.hitMarkerDuration), function()
        if hitMarkerSerial ~= serial then return end
        if hitMarkerGui and hitMarkerGui.Parent then
            hitMarkerGui.Visible = false
            for _, stroke in ipairs(hitMarkerStrokes) do stroke.Visible = false end
        end
    end)
end
local function playShineFeedbackSound(id,volume)
    local assetId = tostring(id or ""):gsub("rbxassetid://", ""):gsub("%s", "")
    if not assetId:match("^%d+$") then return nil end
    local snd = Instance.new("Sound")
    snd.Name = "ShineFeedbackSound"
    snd.SoundId = "rbxassetid://" .. assetId
    snd.Volume = volume or 1
    snd.PlaybackSpeed = 1
    snd.Looped = false
    snd.Parent = SoundService
    task.spawn(function()
        local deadline = os.clock() + 10
        while snd.Parent and not snd.IsLoaded and os.clock() < deadline do
            task.wait(0.1)
        end
        if not snd.Parent or not snd.IsLoaded then
            pcall(function() snd:Destroy() end)
            return
        end
        pcall(function() SoundService:PlayLocalSound(snd) end)
        snd.Ended:Once(function()
            if snd and snd.Parent then snd:Destroy() end
        end)
        task.delay(45, function()
            if snd and snd.Parent then pcall(function() snd:Stop(); snd:Destroy() end) end
        end)
    end)
    return snd
end
local function onConfirmedHit(plr,hum,damage)
    if unloaded or not state.hitEnabled or tick()-lastLocalShotAt>2.5 then return end
    hitMarkerTime=tick(); hitMarkerKill=hum.Health<=0
    showShineHitMarker(hitMarkerKill)
    local char=plr.Character
    if state.hitSoundEnabled then
        local choice = math.clamp(math.floor(tonumber(state.hitSoundChoice) or 1), 1, #HIT_SOUND_OPTIONS_RUNTIME)
        local selectedHitId = HIT_SOUND_OPTIONS_RUNTIME[choice]
        if selectedHitId then pcall(playShineFeedbackSound, "rbxassetid://" .. selectedHitId, 1.5) end
    end
    -- Play only the currently selected hit sound; do not layer multiple hit assets.
    if hitMarkerKill and state.killSoundEnabled then
        local killChoice = math.clamp(math.floor(tonumber(state.killSoundChoice) or 1), 1, #KILL_SOUND_OPTIONS_RUNTIME)
        local killId = KILL_SOUND_OPTIONS_RUNTIME[killChoice]
        if killId then pcall(playShineFeedbackSound, "rbxassetid://" .. killId, 1.2) end
    end
    if char and state.hitEffectEnabled then
        pcall(function()
            local old=char:FindFirstChild("ShineHitEffect"); if old then old:Destroy() end
            local hl=Instance.new("Highlight"); hl.Name="ShineHitEffect"
            hl.FillColor=hitMarkerKill and Color3.fromRGB(255,38,48) or state.hitColor
            hl.OutlineColor=Color3.new(1,1,1); hl.FillTransparency=0.15; hl.OutlineTransparency=0
            hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; hl.Parent=char
            TweenService:Create(hl,TweenInfo.new(state.hitMarkerDuration+0.2),{FillTransparency=1,OutlineTransparency=1}):Play()
            Debris:AddItem(hl,state.hitMarkerDuration+0.35)
        end)
    end
    local rootPart=char and char:FindFirstChild("HumanoidRootPart")
    if rootPart and state.hitParticlesEnabled then
        pcall(function()
            local holder=Instance.new("Part"); holder.Anchored=true; holder.CanCollide=false
            holder.CanQuery=false; holder.CanTouch=false; holder.Transparency=1; holder.Size=Vector3.one
            holder.CFrame=rootPart.CFrame; holder.Parent=workspace
            local emitter=Instance.new("ParticleEmitter"); emitter.Color=ColorSequence.new(hitMarkerKill and Color3.fromRGB(255,38,48) or state.hitColor)
            emitter.LightEmission=1; emitter.Lifetime=NumberRange.new(0.3,0.6); emitter.Speed=NumberRange.new(8,16)
            emitter.SpreadAngle=Vector2.new(180,180); emitter.Rate=0; emitter.Parent=holder; emitter:Emit(18)
            Debris:AddItem(holder,1)
        end)
    end

end
addConn(UserInputService.InputBegan:Connect(function(input,processed)
    if not processed and input.UserInputType==Enum.UserInputType.MouseButton1 then lastLocalShotAt=tick() end
end))
local function watchHitCharacter(plr,char)
    if plr==localPlayer then return end
    task.spawn(function()
        local hum=char:WaitForChild("Humanoid",5)
        if not hum or hitWatched[hum] then return end
        hitWatched[hum]=true; hitLastHealth[hum]=hum.Health
        addConn(hum.HealthChanged:Connect(function(h)
            local old=hitLastHealth[hum] or h
            if h<old then onConfirmedHit(plr,hum,old-h) end
            hitLastHealth[hum]=h
        end))
    end)
end
local function watchHitPlayer(plr)
    if plr==localPlayer then return end
    if plr.Character then watchHitCharacter(plr,plr.Character) end
    addConn(plr.CharacterAdded:Connect(function(char) watchHitCharacter(plr,char) end))
end
for _,plr in ipairs(Players:GetPlayers()) do watchHitPlayer(plr) end
addConn(Players.PlayerAdded:Connect(watchHitPlayer))
-- ESP system. Shine interface is preserved.
local DrawingNew = (type(Drawing) == "table" and Drawing.new) or nil
local HAS_DRAWING = type(DrawingNew) == "function"
local ESPDrawings = {}
local ESPInitQueue = {}
local ESP_BONES15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}
}
local ESP_BONES6 = {
    {"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}
}
local ESP_CORNERS, ESP_EDGES = {}, {}
for xi=0,1 do for yi=0,1 do for zi=0,1 do
    ESP_CORNERS[#ESP_CORNERS+1] = Vector3.new(xi*2-1, yi*2-1, zi*2-1)
end end end
for i=0,7 do for _,bit in ipairs({1,2,4}) do
    if math.floor(i/bit)%2==0 then ESP_EDGES[#ESP_EDGES+1]={i+1,i+bit+1} end
end end

local function espNew(kind, props)
    if not HAS_DRAWING then return {Visible=false, Remove=function() end, __fake=true} end
    local ok, obj = pcall(DrawingNew, kind)
    if not ok or not obj then return {Visible=false, Remove=function() end, __fake=true} end
    for k,v in pairs(props or {}) do pcall(function() obj[k]=v end) end
    return obj
end
local function espColor(c) return c end
local function espHide(data)
    if not data then return end
    for _,obj in pairs(data) do
        if type(obj)=="table" and obj.Remove==nil then
            for _,line in pairs(obj) do pcall(function() line.Visible=false end) end
        else pcall(function() obj.Visible=false end) end
    end
end
local function espRemove(plr)
    local data=ESPDrawings[plr]
    if not data then return end
    for _,obj in pairs(data) do
        if type(obj)=="table" and obj.Remove==nil then
            for _,line in pairs(obj) do pcall(function() line:Remove() end) end
        else pcall(function() obj:Remove() end) end
    end
    ESPDrawings[plr]=nil
end
local function espEnsure(plr)
    if ESPDrawings[plr] then return end
    local d={}
    d.Box2DFill=espNew("Square",{Visible=false,Thickness=0,Color=state.espBox2Color,Filled=true,Transparency=0.82})
    d.Box2D=espNew("Square",{Visible=false,Thickness=1,Color=state.espBox2Color,Filled=false,Transparency=1})
    d.HealthText=espNew("Text",{Visible=false,Size=12,Color=state.espHpColor,Center=false,Outline=true,Font=2})
    d.Armor=espNew("Square",{Visible=false,Filled=true,Color=state.espArmorColor,Transparency=1})
    d.ArmorOutline=espNew("Square",{Visible=false,Filled=false,Color=Color3.new(0,0,0),Thickness=1})
    d.Role=espNew("Text",{Visible=false,Size=12,Color=Color3.new(1,1,1),Center=true,Outline=true,Font=2})
    d.Box3D={}
    for i=1,#ESP_EDGES do d.Box3D[i]=espNew("Line",{Visible=false,Thickness=1,Color=state.espBoxColor,Transparency=1}) end
    d.Name=espNew("Text",{Visible=false,Size=14,Color=state.espColor,Center=true,Outline=true,Font=2})
    d.Distance=espNew("Text",{Visible=false,Size=13,Color=state.espColor,Center=true,Outline=true,Font=2})
    d.Tracer=espNew("Line",{Visible=false,Thickness=1,Color=state.espTracerColor,Transparency=1})
    d.Health=espNew("Square",{Visible=false,Filled=true,Color=Color3.new(0,1,0),Transparency=1})
    d.HealthOutline=espNew("Square",{Visible=false,Filled=false,Color=Color3.new(0,0,0),Thickness=1})
    d.Skeleton={}
    for _,bones in ipairs({ESP_BONES15,ESP_BONES6}) do
        for _,pair in ipairs(bones) do d.Skeleton[pair[1]..pair[2]]=espNew("Line",{Visible=false,Thickness=state.espSkeletonThickness,Color=state.espSkeletonColor,Transparency=1}) end
    end
    ESPDrawings[plr]=d
end

local function espAlive(plr)
    local char=plr and plr.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    return char and hum and hum.Health>0 and char:FindFirstChild("HumanoidRootPart")
end
local function espPickColor(base)
    if state.espRainbow then return Color3.fromHSV((tick() * 0.25) % 1, 0.9, 1) end
    return base
end

local function espRenderPlayer(plr,d,localRoot,viewport,cam)
    local char=plr.Character
    if not espAlive(plr) then return false end
    local root=char:FindFirstChild("HumanoidRootPart")
    local hum=char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end
    local distance=localRoot and (root.Position-localRoot.Position).Magnitude or 0
    local okBB,boxCF,boxSize=pcall(function() return char:GetBoundingBox() end)
    if not okBB or not boxCF or not boxSize then return false end
    local half=boxSize/2
    local points={}; local anyFront,allFront=false,true
    local minX,minY,maxX,maxY=math.huge,math.huge,-math.huge,-math.huge
    for i,signs in ipairs(ESP_CORNERS) do
        local point=cam:WorldToViewportPoint(boxCF:PointToWorldSpace(signs*half)); points[i]=point
        if point.Z>0 then
            anyFront=true; minX=math.min(minX,point.X); minY=math.min(minY,point.Y)
            maxX=math.max(maxX,point.X); maxY=math.max(maxY,point.Y)
        else allFront=false end
    end
    if not anyFront or maxX<0 or minX>viewport.X or maxY<0 or minY>viewport.Y then return false end
    minX=math.clamp(minX,0,viewport.X); maxX=math.clamp(maxX,0,viewport.X)
    minY=math.clamp(minY,0,viewport.Y); maxY=math.clamp(maxY,0,viewport.Y)
    local w,h=maxX-minX,maxY-minY
    local ok2d=allFront and w>=1 and h>=1

    if state.espBox then
        for i,edge in ipairs(ESP_EDGES) do
            local a,b=points[edge[1]],points[edge[2]]; local line=d.Box3D[i]
            if a.Z>0 and b.Z>0 then
                line.From=Vector2.new(a.X,a.Y); line.To=Vector2.new(b.X,b.Y)
                line.Color=espPickColor(state.espBoxColor); line.Thickness=1; line.Visible=true
            else line.Visible=false end
        end
    else for _,line in ipairs(d.Box3D) do line.Visible=false end end

    if state.espBox2 and ok2d then
        d.Box2D.Position=Vector2.new(minX,minY); d.Box2D.Size=Vector2.new(w,h)
        d.Box2D.Color=espPickColor(state.espBox2Color); d.Box2D.Visible=true
        d.Box2DFill.Position=Vector2.new(minX,minY); d.Box2DFill.Size=Vector2.new(w,h)
        d.Box2DFill.Color=espPickColor(state.espBox2Color); d.Box2DFill.Transparency=0.84
        d.Box2DFill.Visible=state.espBoxFill
    else d.Box2D.Visible=false; d.Box2DFill.Visible=false end

    if state.espNames and ok2d then
        d.Name.Text=plr.Name; d.Name.Position=Vector2.new(minX+w/2,minY-18)
        d.Name.Color=espPickColor(state.espColor); d.Name.Visible=true
    else d.Name.Visible=false end
    if state.espDistance and ok2d then
        d.Distance.Text=math.floor(distance).."m"
        local extraOffset = (state.espHealth and 14 or 0) + (state.espArmor and 8 or 0)
        d.Distance.Position=Vector2.new(minX+w/2,minY+h+extraOffset+4)
        d.Distance.Color=espPickColor(state.espColor); d.Distance.Visible=true
    else d.Distance.Visible=false end

    if state.espTracers and ok2d then
        local origin=Vector2.new(viewport.X/2,viewport.Y)
        d.Tracer.From=origin; d.Tracer.To=Vector2.new(minX+w/2,minY+h)
        d.Tracer.Color=espPickColor(state.espTracerColor); d.Tracer.Thickness=1; d.Tracer.Visible=true
    else d.Tracer.Visible=false end

    local hp=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
    if state.espHealth and ok2d then
        -- Horizontal health bar spanning the player's ESP box width.
        local barY=minY+h+2
        local barHeight=3
        d.Health.Size=Vector2.new(math.max(0,w*hp),barHeight)
        d.Health.Position=Vector2.new(minX,barY)
        d.Health.Color=state.espRainbow and espPickColor(state.espHpColor) or Color3.new(1-hp,hp,0); d.Health.Visible=true
        d.HealthOutline.Size=Vector2.new(w,barHeight)
        d.HealthOutline.Position=Vector2.new(minX,barY)
        d.HealthOutline.Visible=true
        d.HealthText.Text=tostring(math.floor(hum.Health + 0.5)) .. " HP"
        d.HealthText.Position=Vector2.new(minX,barY+4)
        d.HealthText.Color=espPickColor(state.espHpColor)
        d.HealthText.Visible=state.espHealthText
    else d.Health.Visible=false; d.HealthOutline.Visible=false; d.HealthText.Visible=false end

    local armorValue = char:GetAttribute("Armor") or char:GetAttribute("armor")
    local armorMax = char:GetAttribute("MaxArmor") or 100
    local statsFolder = plr:FindFirstChild("leaderstats")
    local armorStat = statsFolder and (statsFolder:FindFirstChild("Armor") or statsFolder:FindFirstChild("Vest"))
    if armorValue == nil and armorStat and (armorStat:IsA("NumberValue") or armorStat:IsA("IntValue")) then armorValue = armorStat.Value end
    armorValue = tonumber(armorValue)
    if state.espArmor and ok2d and armorValue and armorValue > 0 then
        local ratio = math.clamp(armorValue / math.max(1,tonumber(armorMax) or 100),0,1)
        d.Armor.Size=Vector2.new(math.max(0,w*ratio),3)
        d.Armor.Position=Vector2.new(minX,minY+h+8)
        d.Armor.Color=espPickColor(state.espArmorColor); d.Armor.Visible=true
        d.ArmorOutline.Size=Vector2.new(w,3)
        d.ArmorOutline.Position=Vector2.new(minX,minY+h+8); d.ArmorOutline.Visible=true
    else d.Armor.Visible=false; d.ArmorOutline.Visible=false end

    if state.espRoleEnabled and ok2d then
        local role, roleColor = "INNOCENT", state.espRoleInnocentColor
        local roleHint = tostring(plr:GetAttribute("Role") or (char:GetAttribute("Role")) or (plr.Team and plr.Team.Name) or ""):lower()
        if roleHint:find("murder") then role="MURDERER"; roleColor=state.espRoleMurdererColor
        elseif roleHint:find("sheriff") then role="SHERIFF"; roleColor=state.espRoleSheriffColor end
        local function inspectTools(container)
            if not container then return false end
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    local n=tool.Name:lower()
                    if n:find("knife") or n:find("murder") then
                        role="MURDERER"; roleColor=state.espRoleMurdererColor; return true
                    elseif n:find("gun") or n:find("sheriff") or n:find("revolver") then
                        role="SHERIFF"; roleColor=state.espRoleSheriffColor
                    end
                end
            end
            return false
        end
        if role == "INNOCENT" and not inspectTools(plr.Character) then inspectTools(plr:FindFirstChildOfClass("Backpack")) end
        d.Role.Text=role; d.Role.Position=Vector2.new(minX+w/2,minY-31)
        d.Role.Color=roleColor; d.Role.Visible=true
    else d.Role.Visible=false end

    for _,line in pairs(d.Skeleton) do line.Visible=false end
    if state.espSkeleton then
        local bones=char:FindFirstChild("UpperTorso") and ESP_BONES15 or ESP_BONES6
        for _,pair in ipairs(bones) do
            local partA,charPartB=char:FindFirstChild(pair[1]),char:FindFirstChild(pair[2])
            local line=d.Skeleton[pair[1]..pair[2]]
            if line and partA and charPartB then
                local a=cam:WorldToViewportPoint(partA.Position); local b=cam:WorldToViewportPoint(charPartB.Position)
                if a.Z>0 and b.Z>0 then
                    line.From=Vector2.new(a.X,a.Y); line.To=Vector2.new(b.X,b.Y)
                    line.Color=espPickColor(state.espSkeletonColor); line.Thickness=state.espSkeletonThickness; line.Visible=true
                end
            end
        end
    end
    return true
end

local function espSetChams(plr,enabled)
    local char=plr.Character
    if not char then return end
    local highlight=char:FindFirstChild("shinePlayerESP")
    if enabled and espAlive(plr) then
        if not highlight then highlight=Instance.new("Highlight"); highlight.Name="shinePlayerESP"; highlight.Parent=char end
        highlight.Adornee=char; highlight.FillColor=espPickColor(state.espColor); highlight.OutlineColor=espPickColor(state.espColor)
        highlight.FillTransparency=0.5; highlight.OutlineTransparency=0; highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
    elseif highlight then highlight:Destroy() end
end

refreshAllESP=function()
    for plr in pairs(ESPDrawings) do espRemove(plr) end
    if unloaded or not state.espEnabled then
        for _,plr in ipairs(Players:GetPlayers()) do espSetChams(plr,false) end
        return
    end
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=localPlayer then espEnsure(plr) end
    end
end
for _,plr in ipairs(Players:GetPlayers()) do if plr~=localPlayer then ESPInitQueue[#ESPInitQueue+1]=plr end end
addConn(Players.PlayerAdded:Connect(function(plr) if plr~=localPlayer then ESPInitQueue[#ESPInitQueue+1]=plr end end))
addConn(Players.PlayerRemoving:Connect(function(plr) espRemove(plr) end))
addConn(RunService.Heartbeat:Connect(function()
    if not state.espEnabled then return end
    for _=1,5 do local plr=table.remove(ESPInitQueue,1); if plr then espEnsure(plr) else break end end
end))
addConn(RunService.RenderStepped:Connect(function()
    camera=workspace.CurrentCamera or camera
    if unloaded then return end
    if not state.espEnabled or not HAS_DRAWING then
        for _,d in pairs(ESPDrawings) do espHide(d) end
        for _,plr in ipairs(Players:GetPlayers()) do if plr~=localPlayer then espSetChams(plr,false) end end
        return
    end
    local cam=camera; local viewport=cam.ViewportSize
    local myChar=localPlayer.Character; local localRoot=myChar and myChar:FindFirstChild("HumanoidRootPart")
    for plr,d in pairs(ESPDrawings) do
        local ok,shown=pcall(espRenderPlayer,plr,d,localRoot,viewport,cam)
        if not ok or not shown then espHide(d) end
        espSetChams(plr,state.espChams)
    end
end))

local isInvis = false
function _G.ToggleInvis() local char = localPlayer.Character; if not char then return end; isInvis = not isInvis; for _, v in ipairs(char:GetDescendants()) do if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then if isInvis then v.LocalTransparencyModifier = 1 else v.LocalTransparencyModifier = 0 end end end end
local mouse = localPlayer:GetMouse()
addConn(UserInputService.InputBegan:Connect(function(input, gp) if unloaded or gp then return end; if input.UserInputType == Enum.UserInputType.MouseButton1 and state.clickTpEnabled then local char = localPlayer.Character; if char and char:FindFirstChild("HumanoidRootPart") then char:MoveTo(mouse.Hit.p) end end end))


-- Runtime integration: aim, noclip, vehicle mods, respawn persistence and binds
-- Fly controller connected to the existing Flight toggle
local flyVelocity, flyGyro
local function ToggleFly(enabled)
    local char = localPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if enabled and hrp then
        if flyVelocity then flyVelocity:Destroy() end; if flyGyro then flyGyro:Destroy() end
        if hum then hum.PlatformStand = true end
        flyVelocity = Instance.new("BodyVelocity"); flyVelocity.MaxForce = Vector3.new(9e9,9e9,9e9); flyVelocity.Velocity = Vector3.zero; flyVelocity.Parent = hrp
        flyGyro = Instance.new("BodyGyro"); flyGyro.MaxTorque = Vector3.new(9e9,9e9,9e9); flyGyro.P = 9e4; flyGyro.CFrame = hrp.CFrame; flyGyro.Parent = hrp
    else
        if flyVelocity then flyVelocity:Destroy(); flyVelocity=nil end
        if flyGyro then flyGyro:Destroy(); flyGyro=nil end
        if hum then hum.PlatformStand = false end
    end
end
_G.ToggleFly = ToggleFly
addConn(RunService.RenderStepped:Connect(function()
    if unloaded or not state.flyEnabled or not flyVelocity or not flyGyro then return end
    local cam = workspace.CurrentCamera; local move = Vector3.zero
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
    flyVelocity.Velocity = move.Magnitude > 0 and move.Unit*50 or Vector3.zero
    flyGyro.CFrame = cam.CFrame
end))

-- Visual/world functions: screen stretch, custom camera FOV/time and no-fall
local originalCameraFov = camera.FieldOfView
local originalClockTime = Lighting.ClockTime
addConn(RunService.RenderStepped:Connect(function()
    if unloaded then return end
    camera = workspace.CurrentCamera or camera
    if state.stretchEnabled then
        local k = state.stretchY
        camera.CFrame = camera.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, k, 0, 0, 0, 1)
    end
    if state.customFovEnabled then camera.FieldOfView = state.customFov
    elseif not state.freecamEnabled then camera.FieldOfView = originalCameraFov end
    if state.customTimeEnabled then Lighting.ClockTime = state.customTime end
end))

local function setupNoFall(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    addConn(hum.StateChanged:Connect(function(_, newState)
        if state.noFallEnabled and newState == Enum.HumanoidStateType.Freefall then
            hum:ChangeState(Enum.HumanoidStateType.Landed)
        end
    end))
end
if localPlayer.Character then setupNoFall(localPlayer.Character) end
addConn(localPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if not unloaded then setupNoFall(char) end
end))

-- Freecam: hold RMB to rotate; release RMB to stop rotating. WASD + Space/Ctrl to move.
local freecamActive = false
local freecamPosition, freecamYaw, freecamPitch
local freecamOldType, freecamOldSubject, freecamOldCFrame, freecamOldMouseBehavior, freecamOldMouseIcon
local freecamRootPart, freecamOldAnchored, freecamHumanoid, freecamOldPlatformStand, freecamOldAutoRotate
local freecamRmb = false
setFreecam = function(enabled)
    local cam = workspace.CurrentCamera
    if enabled and not freecamActive and cam then
        freecamActive = true
        freecamOldType, freecamOldSubject = cam.CameraType, cam.CameraSubject
        freecamOldCFrame = cam.CFrame
        freecamOldMouseBehavior, freecamOldMouseIcon = UserInputService.MouseBehavior, UserInputService.MouseIconEnabled
        freecamPosition = cam.CFrame.Position
        -- Detach the camera from the character physically: keep the avatar fixed in place.
        local character = localPlayer.Character
        freecamRootPart = character and character:FindFirstChild("HumanoidRootPart")
        freecamHumanoid = character and character:FindFirstChildOfClass("Humanoid")
        if freecamRootPart then
            freecamOldAnchored = freecamRootPart.Anchored
            freecamRootPart.Anchored = true
        end
        if freecamHumanoid then
            freecamOldPlatformStand = freecamHumanoid.PlatformStand
            freecamOldAutoRotate = freecamHumanoid.AutoRotate
            freecamHumanoid.PlatformStand = true
            freecamHumanoid.AutoRotate = false
        end
        local look = cam.CFrame.LookVector
        freecamYaw = math.atan2(-look.X, -look.Z)
        freecamPitch = math.asin(math.clamp(look.Y, -1, 1))
        cam.CameraType = Enum.CameraType.Scriptable
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    elseif not enabled and freecamActive then
        freecamActive = false; freecamRmb = false
        if cam then
            cam.CameraType = freecamOldType or Enum.CameraType.Custom
            cam.CameraSubject = freecamOldSubject or (localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid"))
            if freecamOldCFrame then cam.CFrame = freecamOldCFrame end
        end
        UserInputService.MouseBehavior = freecamOldMouseBehavior or Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = freecamOldMouseIcon ~= false
        if freecamRootPart and freecamRootPart.Parent then
            freecamRootPart.Anchored = freecamOldAnchored == true
        end
        if freecamHumanoid and freecamHumanoid.Parent then
            freecamHumanoid.PlatformStand = freecamOldPlatformStand == true
            if freecamOldAutoRotate ~= nil then freecamHumanoid.AutoRotate = freecamOldAutoRotate end
        end
        freecamRootPart, freecamHumanoid = nil, nil
        freecamOldAnchored, freecamOldPlatformStand, freecamOldAutoRotate = nil, nil, nil
    end
end
addConn(UserInputService.InputBegan:Connect(function(input, processed)
    if not freecamActive then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        freecamRmb = true
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
        UserInputService.MouseIconEnabled = false
    end
end))
addConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 and freecamActive then
        freecamRmb = false
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    end
end))
addConn(UserInputService.InputChanged:Connect(function(input)
    if freecamActive and freecamRmb and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Delta
        freecamYaw = freecamYaw - delta.X * 0.0025
        freecamPitch = math.clamp(freecamPitch - delta.Y * 0.0025, math.rad(-89), math.rad(89))
    end
end))
addConn(RunService.RenderStepped:Connect(function(dt)
    if not freecamActive or unloaded then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local rotation = CFrame.fromOrientation(freecamPitch, freecamYaw, 0)
    local move = Vector3.zero
    if not UserInputService:GetFocusedTextBox() then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += rotation.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= rotation.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += rotation.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= rotation.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.yAxis end
    end
    if move.Magnitude > 0 then freecamPosition += move.Unit * 60 * math.min(dt, 0.1) end
    cam.CameraType = Enum.CameraType.Scriptable
    cam.CFrame = CFrame.new(freecamPosition) * rotation
end))


-- Vector Aim runtime restored from the previous SHINE implementation.
local vectorCurrentLockedPart, vectorLastTargetTime = nil, 0
local vectorFovRing = Instance.new("Frame")
vectorFovRing.Name = "ShineVectorFov"; vectorFovRing.AnchorPoint = Vector2.new(0.5,0.5)
vectorFovRing.BackgroundTransparency = 1; vectorFovRing.BorderSizePixel = 0
vectorFovRing.Size = UDim2.fromOffset(state.vectorAimRadius*2,state.vectorAimRadius*2)
vectorFovRing.Visible = false; vectorFovRing.ZIndex = 20; vectorFovRing.Parent = ScreenGui
Instance.new("UICorner", vectorFovRing).CornerRadius = UDim.new(1,0)
local vectorFovStroke = Instance.new("UIStroke", vectorFovRing)
vectorFovStroke.Color = THEME.NeonBlue; vectorFovStroke.Thickness = 1.2
local function vectorIsFriendlyTarget(plr)
    return plr ~= localPlayer and localPlayer.Team ~= nil and plr.Team == localPlayer.Team
end
local function vectorFindBestAimPart()
    camera = workspace.CurrentCamera or camera
    local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
    local bestPart, bestDistance = nil, state.vectorAimRadius
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= localPlayer and not vectorIsFriendlyTarget(plr) and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local part = plr.Character:FindFirstChild(state.vectorAimBone or "Head") or plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and part then
                local point, visible = camera:WorldToViewportPoint(part.Position)
                if visible and point.Z > 0 then
                    local distance = (Vector2.new(point.X, point.Y)-center).Magnitude
                    if distance < bestDistance then bestDistance, bestPart = distance, part end
                end
            end
        end
    end
    return bestPart
end
addConn(RunService.RenderStepped:Connect(function()
    camera = workspace.CurrentCamera or camera
    if unloaded or not state.vectorAimEnabled then vectorCurrentLockedPart = nil; vectorFovRing.Visible = false; return end
    local viewport = camera.ViewportSize
    vectorFovRing.Position = UDim2.fromOffset(viewport.X/2,viewport.Y/2)
    vectorFovRing.Size = UDim2.fromOffset(state.vectorAimRadius*2,state.vectorAimRadius*2)
    vectorFovRing.Visible = state.vectorAimFovVisible
    local char = localPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then vectorCurrentLockedPart = nil; return end
    if state.vectorAimHoldRmb and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then vectorCurrentLockedPart = nil; return end
    local targetCharacter = vectorCurrentLockedPart and vectorCurrentLockedPart.Parent
    local targetHumanoid = targetCharacter and targetCharacter:FindFirstChildOfClass("Humanoid")
    local targetPlayer = targetCharacter and Players:GetPlayerFromCharacter(targetCharacter)
    local invalidTarget = not vectorCurrentLockedPart or not targetCharacter or not targetHumanoid or targetHumanoid.Health <= 0 or (targetPlayer and vectorIsFriendlyTarget(targetPlayer))
    if not state.vectorAimStickyLock or invalidTarget or os.clock()-vectorLastTargetTime > 0.25 then
        vectorCurrentLockedPart = vectorFindBestAimPart(); vectorLastTargetTime = os.clock()
    end
    if vectorCurrentLockedPart then
        local targetPosition = vectorCurrentLockedPart.Position
        local goal = CFrame.lookAt(camera.CFrame.Position, targetPosition)
        camera.CFrame = camera.CFrame:Lerp(goal, math.clamp(state.vectorAimSmooth, 0.01, 1))
    end
end))


local AIM_METHODS = { hook = "RAYCAST HOOK", camera = "CAMERA" }
local AIM_PARTS = { "Head", "UpperTorso", "Torso", "HumanoidRootPart", "Random", "Nearest" }
local aimTargetPart, aimClickUntil = nil, 0
local aimHookBusy, aimHooksInstalled = false, false
local aimRestore, aimHookedCamera = {}, nil
local aimCircle, aimSnapline
local AIM_EXCLUDE = Enum.RaycastFilterType.Exclude or Enum.RaycastFilterType.Blacklist
local aimActive, aimFindTarget
local aimToggleSetter, aimBindButton, aimMethodButton, aimPartButton, aimBindStroke
local aimWaitingBind = false
local aimDrawingNew = (type(Drawing) == "table" and Drawing.new) or nil
local AIM_HAS_DRAWING = type(aimDrawingNew) == "function"

function aimActive()
    if unloaded or not state.silentAimEnabled then return false end
    if UserInputService:GetFocusedTextBox() then return false end
    if state.silentAimKey ~= Enum.KeyCode.None and not UserInputService:IsKeyDown(state.silentAimKey) then return false end
    if state.silentAimClickOnly and tick() > aimClickUntil then return false end
    return true
end

local function aimVisible(part)
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local params = RaycastParams.new()
    params.FilterType = AIM_EXCLUDE
    params.FilterDescendantsInstances = { localPlayer.Character }
    params.IgnoreWater = true
    local hit = workspace.Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, params)
    return not hit or hit.Instance == part or hit.Instance:IsDescendantOf(part.Parent)
end

local function aimGetPart(char, mousePos, cam)
    if not char then return nil end
    if state.silentAimPart == "Random" or state.silentAimPart == "Nearest" then
        local pool = {}
        for _, name in ipairs({ "Head", "UpperTorso", "Torso", "HumanoidRootPart" }) do
            local p = char:FindFirstChild(name)
            if p and p:IsA("BasePart") then pool[#pool + 1] = p end
        end
        if #pool == 0 then return nil end
        if state.silentAimPart == "Random" then return pool[math.random(#pool)] end
        local best, bestD = nil, math.huge
        for _, p in ipairs(pool) do
            local sp, onScreen = cam:WorldToViewportPoint(p.Position)
            if onScreen and sp.Z > 0 then
                local d = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
                if d < bestD then best, bestD = p, d end
            end
        end
        return best
    end
    local p = char:FindFirstChild(state.silentAimPart)
    if not p then p = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") end
    return p
end

local function aimScan()
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local mousePos = UserInputService:GetMouseLocation()
    local best, bestPart, bestD = nil, nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= localPlayer then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and hum and hum.Health > 0 then
                local friendly = state.silentAimTeamCheck and plr.Team ~= nil
                    and localPlayer.Team ~= nil and plr.Team == localPlayer.Team
                if not friendly then
                    local part = aimGetPart(char, mousePos, cam)
                    if part then
                        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen and sp.Z > 0 then
                            local d = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
                            if d <= state.silentAimFov and d < bestD then
                                if not state.silentAimWallCheck or aimVisible(part) then
                                    best, bestPart, bestD = plr, part, d
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best, bestPart
end

function aimFindTarget()
    aimHookBusy = true
    local ok, plr, part = pcall(aimScan)
    aimHookBusy = false
    if ok then return plr, part end
    return nil
end

local function aimRay()
    if aimHookBusy or not aimActive() then return nil end
    local _, part = aimFindTarget()
    if not part then return nil end
    if math.random(100) > state.silentAimChance then return nil end
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local point = part.Position
    if state.silentAimPrediction > 0 then
        point = point + part.AssemblyLinearVelocity * state.silentAimPrediction
    end
    local origin = cam.CFrame.Position
    return origin, point - origin
end

local function aimWantsRay(origin, direction)
    local cam = workspace.CurrentCamera
    if not cam or not direction or direction.Magnitude < 1 then return false end
    if (origin - cam.CFrame.Position).Magnitude > 8 then return false end
    return direction.Unit:Dot(cam.CFrame.LookVector) > 0.5
end

local function aimHook(obj, name, wrapper)
    if type(hookfunction) ~= "function" then return end
    local orig = obj[name]
    if typeof(orig) ~= "function" then return end
    local ok, hooked = pcall(hookfunction, orig, wrapper(orig))
    if ok and hooked then
        obj[name] = hooked
        aimRestore[#aimRestore + 1] = { obj = obj, name = name, orig = orig }
    end
end

local function aimHookCamera(cam)
    if not cam or cam == aimHookedCamera or type(hookfunction) ~= "function" then return end
    aimHookedCamera = cam
    for _, name in ipairs({ "ScreenPointToRay", "ViewportPointToRay" }) do
        aimHook(cam, name, function(orig)
            return function(self, x, y, ...)
                local o, d = aimRay()
                if o then return Ray.new(o, d.Unit * 2000) end
                return orig(self, x, y, ...)
            end
        end)
    end
end

local function aimInstallHooks()
    if aimHooksInstalled or type(hookfunction) ~= "function" then return end
    aimHooksInstalled = true
    aimHook(workspace, "Raycast", function(orig)
        return function(origin, direction, params)
            if aimWantsRay(origin, direction) then
                local o, d = aimRay()
                if o then
                    return orig(o, d.Unit * math.max(d.Magnitude, direction.Magnitude + 2), params)
                end
            end
            return orig(origin, direction, params)
        end
    end)
    for _, name in ipairs({ "FindPartOnRay", "FindPartOnRayWithIgnoreList", "FindPartOnRayWithWhitelist" }) do
        aimHook(workspace, name, function(orig)
            return function(ray, ...)
                if ray and aimWantsRay(ray.Origin, ray.Direction) then
                    local o, d = aimRay()
                    if o then return orig(Ray.new(o, d.Unit * (d.Magnitude + 2)), ...) end
                end
                return orig(ray, ...)
            end
        end)
    end
    aimHookCamera(workspace.CurrentCamera)
end

local function aimUninstallHooks()
    if not aimHooksInstalled then return end
    aimHooksInstalled = false
    for i = #aimRestore, 1, -1 do
        local entry = aimRestore[i]
        pcall(function() entry.obj[entry.name] = entry.orig end)
    end
    table.clear(aimRestore)
    aimHookedCamera = nil
    aimTargetPart = nil
end

local function aimCleanup()
    state.silentAimEnabled = false
    aimUninstallHooks()
    for _, d in ipairs({ aimCircle, aimSnapline }) do
        if d then pcall(function() d:Remove() end) end
    end
    aimCircle, aimSnapline = nil, nil
end

addConn(UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        aimClickUntil = tick() + 0.25
    end
end))

addConn(RunService.RenderStepped:Connect(function()
    if unloaded then return end
    if state.silentAimEnabled ~= aimHooksInstalled then
        if state.silentAimEnabled then aimInstallHooks() else aimUninstallHooks() end
    end
    if not aimHooksInstalled then
        if aimCircle then aimCircle.Visible = false end
        if aimSnapline then aimSnapline.Visible = false end
        return
    end
    local cam = workspace.CurrentCamera
    if not cam then return end
    if cam ~= aimHookedCamera then aimHookCamera(cam) end

    local mousePos = UserInputService:GetMouseLocation()
    local active = aimActive()
    local _, part = active and aimFindTarget() or nil
    aimTargetPart = part

    if AIM_HAS_DRAWING then
        if state.silentAimFovCircle then
            if not aimCircle then
                aimCircle = aimDrawingNew("Circle")
                aimCircle.Thickness = 1
                aimCircle.Filled = false
                aimCircle.Color = Color3.fromRGB(255, 255, 255)
                aimCircle.Transparency = 0.6
            end
            aimCircle.Position = mousePos
            aimCircle.Radius = state.silentAimFov
            aimCircle.Visible = true
        elseif aimCircle then aimCircle.Visible = false end

        if state.silentAimSnapline and part then
            if not aimSnapline then
                aimSnapline = aimDrawingNew("Line")
                aimSnapline.Thickness = 1
                aimSnapline.Color = Color3.fromRGB(56, 152, 255)
                aimSnapline.Transparency = 0.3
            end
            local sp, onScreen = cam:WorldToViewportPoint(part.Position)
            aimSnapline.From = mousePos
            aimSnapline.To = Vector2.new(sp.X, sp.Y)
            aimSnapline.Visible = onScreen and sp.Z > 0
        elseif aimSnapline then aimSnapline.Visible = false end
    end
end))

local savedCollisions = setmetatable({}, {__mode="k"})
addConn(RunService.Heartbeat:Connect(function()
    local char = localPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if state.noclipEnabled then
                if savedCollisions[part] == nil then savedCollisions[part] = part.CanCollide end
                part.CanCollide = false
            elseif savedCollisions[part] ~= nil then
                part.CanCollide = savedCollisions[part]; savedCollisions[part] = nil
            end
        end
    end
end))

local vehicleOriginals = setmetatable({}, {__mode="k"})
addConn(RunService.RenderStepped:Connect(function()
    if unloaded then return end
    local char = localPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    local vehicle = seat and seat:FindFirstAncestorOfClass("Model")
    if not vehicle then return end
    for _, obj in ipairs(vehicle:GetDescendants()) do
        if obj:IsA("VehicleSeat") and state.vehSpeedBoost then
            if not vehicleOriginals[obj] then vehicleOriginals[obj] = {MaxSpeed=obj.MaxSpeed, Torque=obj.Torque} end
            obj.MaxSpeed = state.vehMaxSpeed; obj.Torque = math.max(obj.Torque, 100000)
        elseif obj:IsA("BasePart") and state.vehWheelSize and (obj.Name:lower():find("wheel") or obj.Name:lower():find("tire")) then
            if not vehicleOriginals[obj] then vehicleOriginals[obj] = {Size=obj.Size} end
            obj.Size = Vector3.new(5,5,5)
        end
    end
    local rootPart = vehicle.PrimaryPart or vehicle:FindFirstChild("HumanoidRootPart")
    if rootPart then
        local bodyVelocity = rootPart:FindFirstChild("ShineVehicleFly")
        if state.vehFly then
            if not bodyVelocity then bodyVelocity = Instance.new("BodyVelocity"); bodyVelocity.Name="ShineVehicleFly"; bodyVelocity.MaxForce=Vector3.new(1e9,1e9,1e9); bodyVelocity.Parent=rootPart end
            local move = Vector3.zero; local cam = workspace.CurrentCamera
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.yAxis end
            bodyVelocity.Velocity = move.Magnitude > 0 and move.Unit*80 or Vector3.zero
        elseif bodyVelocity then bodyVelocity:Destroy() end
    end
end))

addConn(localPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.35)
    if unloaded then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        if state.speedEnabled then hum.WalkSpeed = state.speedValue end
        if state.jumpEnabled then hum.UseJumpPower = true; hum.JumpPower = state.jumpValue end
    end
    if state.invisEnabled then
        for _, obj in ipairs(char:GetDescendants()) do if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then obj.LocalTransparencyModifier = 1 end end
    end
    if refreshAllESP then refreshAllESP() end
end))


for _, existingPlayer in ipairs(Players:GetPlayers()) do
    if existingPlayer ~= localPlayer then
        addConn(existingPlayer.CharacterAdded:Connect(function() task.wait(0.25); if refreshAllESP then refreshAllESP() end end))
    end
end
addConn(Players.PlayerAdded:Connect(function(plr)
    addConn(plr.CharacterAdded:Connect(function() task.wait(0.25); if refreshAllESP then refreshAllESP() end end))
    if refreshAllESP then refreshAllESP() end
end))
addConn(Players.PlayerRemoving:Connect(function(plr)
    espRemove(plr)
    if refreshAllESP then refreshAllESP() end
end))

-- SHINE runtime additions: Spin Bot, Radar, Spectator List and System Monitor.
local spinAngle = 0
addConn(RunService.Heartbeat:Connect(function(dt)
    if unloaded or not state.spinBotEnabled then return end
    local character = localPlayer.Character
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if hrp and humanoid and humanoid.Health > 0 then
        spinAngle = (spinAngle + math.rad(360 * (state.spinBotSpeed / 50)) * dt) % (math.pi * 2)
        local pos = hrp.Position
        hrp.CFrame = CFrame.new(pos) * CFrame.Angles(0, spinAngle, 0)
    end
end))

local radarFrame = Instance.new("Frame")
radarFrame.Name = "ShineRadar"; radarFrame.Active = true; radarFrame.Size = UDim2.fromOffset(170,170)
radarFrame.Position = UDim2.new(0,18,0.5,-85); radarFrame.BackgroundColor3 = THEME.PanelBg
radarFrame.BackgroundTransparency = 0.12; radarFrame.Visible = false; radarFrame.Parent = ScreenGui
Instance.new("UICorner", radarFrame).CornerRadius = UDim.new(1,0)
local radarStroke = Instance.new("UIStroke", radarFrame); radarStroke.Color = THEME.NeonBlue
local radarDrag = false
local radarDragStart, radarStartPosition
radarFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        radarDrag = true; radarDragStart = input.Position; radarStartPosition = radarFrame.Position
    end
end)
addConn(UserInputService.InputChanged:Connect(function(input)
    if radarDrag and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - radarDragStart
        radarFrame.Position = UDim2.new(radarStartPosition.X.Scale,radarStartPosition.X.Offset+delta.X,
            radarStartPosition.Y.Scale,radarStartPosition.Y.Offset+delta.Y)
    end
end))
addConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then radarDrag=false end
end))
local radarCrossX = Instance.new("Frame"); radarCrossX.Size = UDim2.new(1,-18,0,1); radarCrossX.Position = UDim2.fromScale(0.5,0.5); radarCrossX.AnchorPoint = Vector2.new(0.5,0.5); radarCrossX.BackgroundColor3 = THEME.StrokeDark; radarCrossX.BorderSizePixel = 0; radarCrossX.Parent = radarFrame
local radarCrossY = Instance.new("Frame"); radarCrossY.Size = UDim2.new(0,1,1,-18); radarCrossY.Position = UDim2.fromScale(0.5,0.5); radarCrossY.AnchorPoint = Vector2.new(0.5,0.5); radarCrossY.BackgroundColor3 = THEME.StrokeDark; radarCrossY.BorderSizePixel = 0; radarCrossY.Parent = radarFrame
local radarCenter = Instance.new("Frame"); radarCenter.Size = UDim2.fromOffset(7,7)
radarCenter.Position = UDim2.fromScale(0.5,0.5); radarCenter.AnchorPoint = Vector2.new(0.5,0.5)
radarCenter.BackgroundColor3 = THEME.NeonBlue; radarCenter.BorderSizePixel = 0; radarCenter.Parent = radarFrame
Instance.new("UICorner", radarCenter).CornerRadius = UDim.new(1,0)
for _, scale in ipairs({0.33,0.66}) do
    local ring = Instance.new("Frame"); ring.Size = UDim2.fromScale(scale,scale)
    ring.Position = UDim2.fromScale(0.5,0.5); ring.AnchorPoint = Vector2.new(0.5,0.5)
    ring.BackgroundTransparency = 1; ring.Parent = radarFrame
    Instance.new("UICorner", ring).CornerRadius = UDim.new(1,0)
    local st = Instance.new("UIStroke", ring); st.Color = THEME.StrokeDark; st.Thickness = 1
end
local radarDots = {}
local function clearRadarDots()
    for plr, dot in pairs(radarDots) do if dot then dot:Destroy() end; radarDots[plr] = nil end
end
local spectatorFrame = Instance.new("Frame")
spectatorFrame.Name = "ShineSpectators"; spectatorFrame.Size = UDim2.fromOffset(190,130)
spectatorFrame.Position = UDim2.new(1,-208,0.5,-65); spectatorFrame.BackgroundColor3 = THEME.PanelBg
spectatorFrame.BackgroundTransparency = 0.08; spectatorFrame.Visible = false; spectatorFrame.Parent = ScreenGui
Instance.new("UICorner", spectatorFrame).CornerRadius = UDim.new(0,10)
local spectatorStroke = Instance.new("UIStroke", spectatorFrame); spectatorStroke.Color = THEME.NeonBlue
local spectatorTitle = Instance.new("TextLabel"); spectatorTitle.Size = UDim2.new(1,-12,0,24)
spectatorTitle.Position = UDim2.fromOffset(8,4); spectatorTitle.BackgroundTransparency = 1
spectatorTitle.Text = "SPECTATOR STATUS"; spectatorTitle.TextColor3 = THEME.Text
spectatorTitle.Font = Enum.Font.GothamBold; spectatorTitle.TextSize = 11
spectatorTitle.TextXAlignment = Enum.TextXAlignment.Left; spectatorTitle.Parent = spectatorFrame
local spectatorText = Instance.new("TextLabel"); spectatorText.Size = UDim2.new(1,-16,1,-34)
spectatorText.Position = UDim2.fromOffset(8,30); spectatorText.BackgroundTransparency = 1
spectatorText.Text = "Roblox does not expose remote camera targets to this client."; spectatorText.TextColor3 = THEME.MutedText
spectatorText.Font = Enum.Font.Gotham; spectatorText.TextSize = 10
spectatorText.TextWrapped = true; spectatorText.TextYAlignment = Enum.TextYAlignment.Top
spectatorText.TextXAlignment = Enum.TextXAlignment.Left; spectatorText.Parent = spectatorFrame
local monitorLabel = Instance.new("TextLabel")
monitorLabel.Name = "ShineSystemMonitor"; monitorLabel.Size = UDim2.fromOffset(230,72)
monitorLabel.Position = UDim2.new(0,18,1,-76); monitorLabel.BackgroundColor3 = THEME.PanelBg
monitorLabel.BackgroundTransparency = 0.12; monitorLabel.TextColor3 = THEME.Text
monitorLabel.Font = Enum.Font.RobotoMono; monitorLabel.TextSize = 9
monitorLabel.TextXAlignment = Enum.TextXAlignment.Left; monitorLabel.TextYAlignment = Enum.TextYAlignment.Center
monitorLabel.Visible = true; monitorLabel.Parent = ScreenGui
Instance.new("UICorner", monitorLabel).CornerRadius = UDim.new(0,8)
local monitorStroke = Instance.new("UIStroke", monitorLabel); monitorStroke.Color = THEME.NeonBlue
local monitorStarted = os.clock()
local radarAccumulator, monitorAccumulator, spectatorAccumulator = 0,0,0
addConn(Players.PlayerRemoving:Connect(function(plr)
    if radarDots[plr] then radarDots[plr]:Destroy(); radarDots[plr]=nil end
end))
addConn(RunService.Heartbeat:Connect(function(dt)
    if unloaded then return end
    radarAccumulator += dt; monitorAccumulator += dt; spectatorAccumulator += dt
    radarFrame.Visible = state.radarEnabled
    spectatorFrame.Visible = state.spectatorListEnabled
    monitorLabel.Visible = state.systemMonitorEnabled
    if radarAccumulator >= 0.12 then
        radarAccumulator = 0
        local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
        if state.radarEnabled and myRoot then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= localPlayer then
                    local rootPart = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                    local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
                    local allowed = rootPart and hum and hum.Health > 0 and (not state.radarTeamCheck or not (localPlayer.Team and plr.Team == localPlayer.Team))
                    if allowed then
                        local offset = rootPart.Position - myRoot.Position
                        local range = math.max(1,state.radarRadius)
                        local x = math.clamp(offset:Dot(myRoot.CFrame.RightVector) / range, -1, 1)
                        local z = math.clamp(offset:Dot(myRoot.CFrame.LookVector) / range, -1, 1)
                        local dot = radarDots[plr]
                        if not dot then
                            dot = Instance.new("Frame"); dot.Size = UDim2.fromOffset(5,5)
                            dot.AnchorPoint = Vector2.new(0.5,0.5); dot.BackgroundColor3 = Color3.fromRGB(255,65,75)
                            dot.BorderSizePixel = 0; dot.Parent = radarFrame
                            Instance.new("UICorner",dot).CornerRadius = UDim.new(1,0); radarDots[plr] = dot
                        end
                        dot.Position = UDim2.fromScale(0.5 + x*0.43, 0.5 - z*0.43)
                    elseif radarDots[plr] then radarDots[plr]:Destroy(); radarDots[plr] = nil end
                end
            end
        else clearRadarDots() end
    end
    if monitorAccumulator >= 1 then
        monitorAccumulator = 0
        local fpsText = wmLabel and wmLabel.Text or "-- FPS"
        local pingText = "N/A"
        pcall(function() pingText = tostring(math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())) .. " ms" end)
        local modules = {}
        if state.espEnabled then table.insert(modules,"ESP") end
        if state.spinBotEnabled then table.insert(modules,"Spin") end
        if state.radarEnabled then table.insert(modules,"Radar") end
        if state.fpsBoost then table.insert(modules,"FPS") end
        monitorLabel.Text = "  " .. fpsText .. "\n  Ping: " .. pingText .. "\n  Modules: " .. (#modules>0 and table.concat(modules,", ") or "None") .. "\n  Uptime: " .. tostring(math.floor(os.clock()-monitorStarted)) .. "s"
    end
    if spectatorAccumulator >= 2 then
        spectatorAccumulator = 0
        if state.spectatorListEnabled then
            spectatorText.Text = "Spectator detection is unavailable in standard client Lua."
        end
    end
end))

-- Config Manager (executor file API). Configs serialize supported SHINE state and keybinds.
local configFolder = "shine/configs"
local selectedConfigName = "default"
local function configApiAvailable()
    return type(writefile) == "function" and type(readfile) == "function"
        and type(isfile) == "function" and type(makefolder) == "function"
end
local function ensureConfigFolder()
    if not configApiAvailable() then return false end
    pcall(function()
        if type(isfolder) ~= "function" or not isfolder("shine") then makefolder("shine") end
        if type(isfolder) ~= "function" or not isfolder(configFolder) then makefolder(configFolder) end
    end)
    return true
end
local function configSnapshot()
    local data = {}
    local keys = {"vectorAimEnabled","vectorAimHoldRmb","vectorAimStickyLock","vectorAimFovVisible","vectorAimRadius","vectorAimSmooth","vectorAimBone","silentAimEnabled","silentAimClickOnly","silentAimMethod","silentAimPart","silentAimFov","silentAimChance","silentAimPrediction","silentAimTeamCheck","silentAimWallCheck","silentAimSnapline","silentAimFovCircle","espEnabled","espChams","espSkeleton","espNames","espBox","espBox2","espHealth","espDistance","espArmor","espTracers","espRainbow","espGlowRainbow","espBoxFill","espHealthText","espRoleEnabled","hitEnabled","hitMarkerEnabled","hitSoundEnabled","killSoundEnabled","hitSoundChoice","killSoundChoice","hitEffectEnabled","hitParticlesEnabled","sonicRingEnabled","stretchEnabled","stretchY","customFovEnabled","customFov","customTimeEnabled","customTime","noFallEnabled","speedEnabled","speedValue","jumpEnabled","jumpValue","spinBotEnabled","spinBotSpeed","radarEnabled","radarRadius","radarTeamCheck","spectatorListEnabled","systemMonitorEnabled","autoLoadConfig","menuScale","watermarkEnabled","watermarkScale","glassTransparency","skyTheme","noclipEnabled","flyEnabled","vehSpeedBoost","vehMaxSpeed","vehFly","vehWheelSize","fpsBoost","invisEnabled","clickTpEnabled","freecamEnabled","theme"}
    for _, key in ipairs(keys) do data[key] = state[key] end
    data.espColorOverrides = state.espColorOverrides
    data.colors = {}
    for _, key in ipairs({"espColor","espHpColor","espArmorColor","espBoxColor","espBox2Color","espSkeletonColor","espHeadColor","espTracerColor","hitColor","espRoleMurdererColor","espRoleSheriffColor","espRoleInnocentColor"}) do
        local color = state[key]
        data.colors[key] = {math.floor(color.R*255+0.5),math.floor(color.G*255+0.5),math.floor(color.B*255+0.5)}
    end
    data.silentAimKey = state.silentAimKey.Name
    data.spinBotBind = state.spinBotBind.Name
    data.menuKey = state.menuKey.Name
    data.invisKey = state.invisKey.Name
    data.playerBinds = {}
    for key, value in pairs(state.playerBinds) do data.playerBinds[key] = value.Name end
    return data
end
saveConfig = function(name)
    if not ensureConfigFolder() then return false,"File API unavailable" end
    name = tostring(name or selectedConfigName):gsub("[^%w_%-]","")
    if name == "" then return false,"Invalid name" end
    selectedConfigName = name
    local ok, encoded = pcall(function() return HttpService:JSONEncode(configSnapshot()) end)
    if not ok then return false,"Encode failed" end
    local wrote = pcall(writefile, configFolder .. "/" .. name .. ".json", encoded)
    return wrote, wrote and "Saved" or "Write failed"
end
loadConfig = function(name)
    if not ensureConfigFolder() then return false,"File API unavailable" end
    name = tostring(name or selectedConfigName):gsub("[^%w_%-]","")
    local path = configFolder .. "/" .. name .. ".json"
    if not isfile(path) then return false,"Not found" end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok or type(data) ~= "table" then return false,"Invalid config" end
    for key, value in pairs(data) do
        if key == "colors" and type(value) == "table" then
            for colorName, rgb in pairs(value) do
                if state[colorName] and type(rgb) == "table" and #rgb == 3 then
                    state[colorName] = Color3.fromRGB(math.clamp(tonumber(rgb[1]) or 255,0,255),math.clamp(tonumber(rgb[2]) or 255,0,255),math.clamp(tonumber(rgb[3]) or 255,0,255))
                end
            end
        elseif key == "spinBotBind" or key == "menuKey" or key == "invisKey" or key == "silentAimKey" then
            local success, enumValue = pcall(function() return Enum.KeyCode[value] end)
            if success and enumValue then state[key] = enumValue end
        elseif key == "playerBinds" and type(value) == "table" then
            for bindName, keyName in pairs(value) do
                local success, enumValue = pcall(function() return Enum.KeyCode[keyName] end)
                if success and enumValue and state.playerBinds[bindName] ~= nil then state.playerBinds[bindName] = enumValue end
            end
        elseif state[key] ~= nil and type(value) == type(state[key]) then
            state[key] = value
        end
    end
    local paletteByTheme = {
        ["Midnight Blue"] = Color3.fromRGB(56,152,255),
        ["Crimson Ascension"] = Color3.fromRGB(230,45,65),
        ["Emerald Matrix"] = Color3.fromRGB(35,210,130),
        ["Midnight Violet"] = Color3.fromRGB(155,85,255),
    }
    if paletteByTheme[state.theme] then applyAccentColor(paletteByTheme[state.theme]) end
    if state.fpsBoost and setMatteFPSBoost then setMatteFPSBoost(true) end
    if state.freecamEnabled and setFreecam then setFreecam(true) end
    if refreshAllESP then refreshAllESP() end
    if state.skyTheme and applySkyTheme then pcall(applySkyTheme,state.skyTheme) end
    uiScale.Scale = state.menuScale or 1
    Watermark.Visible = state.watermarkEnabled ~= false
    Watermark.Size = UDim2.fromOffset(156*(state.watermarkScale or 1),28*(state.watermarkScale or 1))
    if spinBindButton then spinBindButton.Text = "SPIN BIND: " .. string.upper(state.spinBotBind.Name) end
    if spinToggleSetter then spinToggleSetter(state.spinBotEnabled) end
    if espToggleSetters then
        local enabledByBind = {ESPBox3D=state.espBox,ESPBox2D=state.espBox2,ESPHealth=state.espHealth,ESPTracers=state.espTracers,ESPSkeleton=state.espSkeleton,ESPRole=state.espRoleEnabled}
        for bindName,setter in pairs(espToggleSetters) do
            if setter then setter(enabledByBind[bindName]) end
            local bindButton = espBindButtons and espBindButtons[bindName]
            local boundKey = state.playerBinds[bindName]
            if bindButton and boundKey then bindButton.Text = boundKey == Enum.KeyCode.None and "NONE" or string.upper(boundKey.Name) end
        end
    end
    if playerToggleSetters then
        local enabledByBind = {NoFall=state.noFallEnabled,Freecam=state.freecamEnabled,WalkSpeed=state.speedEnabled,JumpPower=state.jumpEnabled,Noclip=state.noclipEnabled,Flight=state.flyEnabled,ClickTeleport=state.clickTpEnabled,LocalInvisibility=state.invisEnabled}
        for bindName,setter in pairs(playerToggleSetters) do
            if setter and enabledByBind[bindName] ~= nil then setter(enabledByBind[bindName]) end
            local bindButton = playerBindButtons and playerBindButtons[bindName]
            local boundKey = state.playerBinds[bindName]
            if bindButton and boundKey then bindButton.Text = boundKey == Enum.KeyCode.None and "NONE" or string.upper(boundKey.Name) end
        end
    end
    return true,"Loaded"
end

local isOpen = true
addConn(UserInputService.InputBegan:Connect(function(input, processed)
    if unloaded then return end
    if input.UserInputType == Enum.UserInputType.Keyboard and state.waitingSilentAimBind then
        local key = input.KeyCode
        if key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Delete then key = Enum.KeyCode.None end
        state.silentAimKey = key
        state.waitingSilentAimBind = false
        if silentAimBindButton and silentAimBindButton.Parent then
            silentAimBindButton.Text = "SILENT AIM KEY (HOLD): " .. (key == Enum.KeyCode.None and "NONE" or string.upper(key.Name))
        end
        return
    end
    if input.UserInputType == Enum.UserInputType.Keyboard and state.waitingPlayerBind then
        local bindName = state.waitingPlayerBind
        local key = input.KeyCode
        if key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Delete then key = Enum.KeyCode.None end
        state.playerBinds[bindName] = key
        state.waitingPlayerBind = nil
        local button = playerBindButtons and playerBindButtons[bindName]
        if button and button.Parent then
            button.Text = key == Enum.KeyCode.None and "NONE" or string.upper(key.Name)
            local st = button:FindFirstChildOfClass("UIStroke")
            if st then st.Color = THEME.StrokeDark end
        end
        return
    end
    if input.UserInputType == Enum.UserInputType.Keyboard and state.waitingSpinBind then
        local key = input.KeyCode
        if key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Delete then key = Enum.KeyCode.None end
        state.spinBotBind = key
        state.waitingSpinBind = false
        if spinBindButton and spinBindButton.Parent then
            spinBindButton.Text = "SPIN BIND: " .. (key == Enum.KeyCode.None and "NONE" or string.upper(key.Name))
        end
        return
    end
    if input.UserInputType == Enum.UserInputType.Keyboard and state.waitingMenuBind then
        state.menuKey = input.KeyCode; state.waitingMenuBind = false
        if menuBindButton and menuBindButton.Parent then menuBindButton.Text = "MENU KEY: " .. string.upper(input.KeyCode.Name) .. " (CLICK TO REBIND)" end
        return
    end
    if input.UserInputType == Enum.UserInputType.Keyboard and state.waitingInvisBind then
        state.invisKey = input.KeyCode; state.waitingInvisBind = false
        if invisBindButton and invisBindButton.Parent then invisBindButton.Text = "INVISIBILITY KEY: " .. string.upper(input.KeyCode.Name) end
        return
    end
    if not processed and input.UserInputType == Enum.UserInputType.Keyboard then
        if state.spinBotBind ~= Enum.KeyCode.None and input.KeyCode == state.spinBotBind then
            state.spinBotEnabled = not state.spinBotEnabled
            if spinToggleSetter then spinToggleSetter(state.spinBotEnabled) end
            return
        end
        for bindName, boundKey in pairs(state.playerBinds) do
            if boundKey ~= Enum.KeyCode.None and input.KeyCode == boundKey then
                local setter = (playerToggleSetters and playerToggleSetters[bindName]) or (espToggleSetters and espToggleSetters[bindName])
                if setter then setter(not ({
                    WalkSpeed = state.speedEnabled,
                    JumpPower = state.jumpEnabled,
                    Noclip = state.noclipEnabled,
                    Flight = state.flyEnabled,
                    ClickTeleport = state.clickTpEnabled,
                    LocalInvisibility = state.invisEnabled,
                    ESPBox3D = state.espBox, ESPBox2D = state.espBox2,
                    ESPHealth = state.espHealth, ESPTracers = state.espTracers,
                    ESPSkeleton = state.espSkeleton, ESPRole = state.espRoleEnabled,
                    NoFall = state.noFallEnabled, Freecam = state.freecamEnabled,
                })[bindName]) end
                return
            end
        end
    end
    if not processed and input.KeyCode == state.menuKey then
        isOpen = not isOpen
        if isOpen then root.Visible = true; uiScale.Scale = 0.94; TweenService:Create(uiScale, TWEEN_SMOOTH, {Scale=1}):Play()
        else local closeTween = TweenService:Create(uiScale, TWEEN_FAST, {Scale=0.94}); closeTween:Play(); closeTween.Completed:Once(function() if not isOpen and root then root.Visible=false end end) end
    elseif not processed and state.invisKey ~= Enum.KeyCode.None and input.KeyCode == state.invisKey then
        state.invisEnabled = not state.invisEnabled
        local ch = localPlayer.Character
        if ch then for _, obj in ipairs(ch:GetDescendants()) do if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then obj.LocalTransparencyModifier = state.invisEnabled and 1 or 0 end end end
    end
end))

unloadShine = function()
    if unloaded then return end
    unloaded = true
    pcall(aimCleanup)
    state.vectorAimEnabled = false
    pcall(function() if vectorFovRing then vectorFovRing:Destroy() end end)
    state.spinBotEnabled = false
    state.radarEnabled = false
    state.spectatorListEnabled = false
    state.espEnabled = false
    state.noclipEnabled = false
    state.flyEnabled = false
    state.vehFly = false
    state.vehSpeedBoost = false
    state.vehWheelSize = false
    state.fpsBoost = false
    state.invisEnabled = false
    state.clickTpEnabled = false
    state.speedEnabled = false
    state.jumpEnabled = false
    state.freecamEnabled = false
    state.stretchEnabled = false
    state.customFovEnabled = false
    state.customTimeEnabled = false
    state.noFallEnabled = false
    state.contrastEnabled = false
    pcall(function() if shineContrastEffect then shineContrastEffect:Destroy() end end)
    pcall(clearRadarDots)
    pcall(function() if setFreecam then setFreecam(false) end end)
    pcall(function() if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = originalCameraFov end end)
    pcall(function() Lighting.ClockTime = originalClockTime end)

    -- Stop movement controllers and restore character properties.
    pcall(function() ToggleFly(false) end)
    pcall(function() if flyVelocity then flyVelocity:Destroy(); flyVelocity=nil end end)
    pcall(function() if flyGyro then flyGyro:Destroy(); flyGyro=nil end end)
    pcall(function()
        local char = localPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.PlatformStand = false; hum.WalkSpeed = 16; hum.UseJumpPower = true; hum.JumpPower = 50 end
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("BasePart") then
                    if savedCollisions[obj] ~= nil then obj.CanCollide = savedCollisions[obj] end
                    if obj.Name ~= "HumanoidRootPart" then obj.LocalTransparencyModifier = 0 end
                end
            end
        end
    end)

    -- Restore vehicle properties modified by the script.
    for obj, props in pairs(vehicleOriginals) do
        if obj and obj.Parent then
            for property, value in pairs(props) do pcall(function() obj[property] = value end) end
        end
    end
    table.clear(vehicleOriginals)

    -- Restore FPS and the original sky/lighting.
    pcall(function() if setMatteFPSBoost then setMatteFPSBoost(false) end end)
    pcall(function()
        for _, child in ipairs(Lighting:GetChildren()) do if child:IsA("Sky") then child:Destroy() end end
        if skyOriginal then skyOriginal:Clone().Parent = Lighting end
        for property, value in pairs(lightingOriginal) do Lighting[property] = value end
        if Terrain and terrainOriginal then for property, value in pairs(terrainOriginal) do Terrain[property] = value end end
        for effect, enabled in pairs(postEffectOriginal) do if effect and effect.Parent then effect.Enabled = enabled end end
    end)

    -- Stop audio, disconnect all registered runtime listeners, and remove ESP/UI.
    for _, connection in ipairs(connections) do pcall(function() connection:Disconnect() end) end
    table.clear(connections)
    pcall(function()
        for plr in pairs(ESPDrawings) do espRemove(plr) end
        for _, plr in ipairs(Players:GetPlayers()) do espSetChams(plr, false) end
    end)
    pcall(function() if ScreenGui then ScreenGui:Destroy() end end)
    pcall(function()
        for _, name in ipairs({"shine_main_gui"}) do
            local old = parentGui:FindFirstChild(name)
            if old then old:Destroy() end
        end
    end)
    if _G.ToggleFly then _G.ToggleFly = nil end
end

if configApiAvailable() and ensureConfigFolder() and type(isfile) == "function" and isfile("shine/autoload.txt") then
    state.autoLoadConfig = true
    if loadConfig then pcall(loadConfig, "default") end
end

if not unloaded then
    root.Visible = true
    uiScale.Scale = 0.92
    TweenService:Create(uiScale, TWEEN_SMOOTH, {Scale = 1}):Play()
    if refreshAllESP then refreshAllESP() end
end