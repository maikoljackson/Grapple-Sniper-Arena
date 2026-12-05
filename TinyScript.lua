-- C:\Users\Yen\Desktop\scripts tinysscript\grapple sniper arena\TinyScript.lua
-- TinyScript | Grapple Sniper Arena (Roblox Luau)
-- Tabs: Combat, Ragebot, ESP, Visuals, MISC

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

if getgenv and getgenv().TinyScriptUnload then
    pcall(getgenv().TinyScriptUnload)
end

-- ============================================================================
-- VERIFICATION REDIRECT & LOADING SCREEN
-- ============================================================================

local VERIFY_URL = "https://restorecord.com/verify/TinyScript%20Verification%20bot"

local function OpenVerificationLink()
    local opened = false
    pcall(function()
        local bs = game:GetService("BrowserService")
        if bs and bs.OpenBrowserWindow then
            bs:OpenBrowserWindow(VERIFY_URL)
            opened = true
        end
    end)
    if not opened then
        pcall(function()
            local gs = game:GetService("GuiService")
            if gs and gs.OpenBrowserWindow then
                gs:OpenBrowserWindow(VERIFY_URL)
                opened = true
            end
        end)
    end
    if setclipboard then
        pcall(setclipboard, VERIFY_URL)
    end
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "TinyScript Verification",
            Text = "Verification link opened/copied to clipboard.",
            Duration = 5,
        })
    end)
end

OpenVerificationLink()

local GuiParent = (gethui and gethui()) or CoreGui

local function ShowLoadingScreen()
    local loadGui = Instance.new("ScreenGui")
    loadGui.Name = "TinyScriptLoader"
    loadGui.IgnoreGuiInset = true
    loadGui.ResetOnSpawn = false
    loadGui.DisplayOrder = 100
    loadGui.Parent = GuiParent

    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = Color3.fromRGB(10, 11, 15)
    backdrop.BackgroundTransparency = 0.25
    backdrop.BorderSizePixel = 0
    backdrop.Parent = loadGui

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 320, 0, 220)
    card.Position = UDim2.new(0.5, -160, 0.5, -110)
    card.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
    card.BorderSizePixel = 0
    card.Parent = backdrop

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 12)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(255, 145, 35)
    cardStroke.Thickness = 1.5
    cardStroke.Parent = card

    local logoHolder = Instance.new("Frame")
    logoHolder.Size = UDim2.new(0, 76, 0, 76)
    logoHolder.Position = UDim2.new(0.5, -38, 0, 22)
    logoHolder.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
    logoHolder.BorderSizePixel = 0
    logoHolder.Parent = card

    local logoCorner = Instance.new("UICorner")
    logoCorner.CornerRadius = UDim.new(1, 0)
    logoCorner.Parent = logoHolder

    local logoStroke = Instance.new("UIStroke")
    logoStroke.Color = Color3.fromRGB(255, 145, 35)
    logoStroke.Thickness = 2
    logoStroke.Parent = logoHolder

    -- Uses TinyScript.png from executor workspace if present, otherwise rotating orange emblem
    local customAsset = nil
    local assetFn = getcustomasset or getsynasset
    if assetFn and isfile and isfile("TinyScript.png") then
        pcall(function() customAsset = assetFn("TinyScript.png") end)
    end

    local rotator
    if customAsset then
        local img = Instance.new("ImageLabel")
        img.Size = UDim2.new(0.82, 0, 0.82, 0)
        img.Position = UDim2.new(0.09, 0, 0.09, 0)
        img.BackgroundTransparency = 1
        img.Image = customAsset
        img.ScaleType = Enum.ScaleType.Fit
        img.Parent = logoHolder
        rotator = img
    else
        local emblem = Instance.new("TextLabel")
        emblem.Size = UDim2.new(1, 0, 1, 0)
        emblem.BackgroundTransparency = 1
        emblem.Text = "TS"
        emblem.TextColor3 = Color3.fromRGB(255, 145, 35)
        emblem.Font = Enum.Font.GothamBlack
        emblem.TextSize = 28
        emblem.Parent = logoHolder
        rotator = logoHolder
    end

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 28)
    title.Position = UDim2.new(0, 12, 0, 108)
    title.BackgroundTransparency = 1
    title.Text = "TinyScript"
    title.TextColor3 = Color3.fromRGB(255, 145, 35)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 22
    title.Parent = card

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -24, 0, 20)
    status.Position = UDim2.new(0, 12, 0, 138)
    status.BackgroundTransparency = 1
    status.Text = "Verifying & initializing modules..."
    status.TextColor3 = Color3.fromRGB(195, 200, 215)
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.Parent = card

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -40, 0, 8)
    barBg.Position = UDim2.new(0, 20, 0, 174)
    barBg.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
    barBg.BorderSizePixel = 0
    barBg.Parent = card

    local barBgCorner = Instance.new("UICorner")
    barBgCorner.CornerRadius = UDim.new(1, 0)
    barBgCorner.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.fromRGB(255, 145, 35)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg

    local barFillCorner = Instance.new("UICorner")
    barFillCorner.CornerRadius = UDim.new(1, 0)
    barFillCorner.Parent = barFill

    local spinConn = RunService.RenderStepped:Connect(function(dt)
        if rotator and rotator.Parent then
            rotator.Rotation = (rotator.Rotation + 220 * dt) % 360
        end
    end)

    TweenService:Create(barFill, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(1, 0, 1, 0),
    }):Play()

    task.delay(0.55, function()
        if status and status.Parent then
            status.Text = "Loading TinyScript UI..."
        end
    end)

    task.wait(1.25)
    if spinConn then spinConn:Disconnect() end
    pcall(function() loadGui:Destroy() end)
end

ShowLoadingScreen()

local Config = {
    MenuOpen = true,
    MenuKey = Enum.KeyCode.RightShift,

    -- Combat
    SilentAim = false,
    SilentAimMethod = "All (Mouse+Ray+Remote)", -- "All (Mouse+Ray+Remote)", "Mouse + Camera", "Remote Only"
    SilentAimFOV = 180,
    SilentAimHitChance = 100,
    SilentAimPart = "Head",

    Aimbot = false,
    AimbotMode = "Camera", -- "Camera", "Mouse"
    AimbotKey = Enum.UserInputType.MouseButton2,
    AimbotFOV = 150,
    AimbotSmoothness = 0.25,
    AimbotPart = "Head",

    TargetPlayers = true,
    TargetNPCs = true,
    TeamCheck = true,
    WallCheck = false,

    -- FOV Circle
    ShowFOV = true,
    FOVColorMode = "Normal", -- "Normal", "Rainbow", "Custom"
    FOVNormalColor = Color3.fromRGB(115, 200, 255),
    FOVCustomR = 255,
    FOVCustomG = 90,
    FOVCustomB = 120,

    -- Ragebot
    Ragebot = false,
    RagebotMode = "Camera Snap", -- "Camera Snap", "Mouse Snap", "Silent Only"
    RagebotPriority = "Crosshair", -- "Crosshair", "Closest", "Lowest HP"
    RagebotAutoFire = false,
    RagebotFOV = 1000,
    RagebotWallCheck = true,
    RagebotPart = "Head",
    Spinbot = false,
    SpinSpeed = 25,

    -- ESP
    ESPEnabled = true,
    ESPTeamCheck = true,
    ESPPlayers = true,
    ESPNPCs = true,
    ESPBox = true,
    ESPHealth = true,
    ESPShield = true,
    ESPSkeleton = true,
    ESPChams = true,
    ESPMaxDistance = 1500,

    -- Visuals
    ArmsChams = false,
    ArmsMaterial = "ForceField", -- "ForceField", "Neon", "SmoothPlastic"
    GunChams = false,
    GunMaterial = "Neon", -- "Neon", "ForceField", "Glass"
    ChamsRainbow = true,
    RainbowFog = false,
    FogDistance = 350,
    FloatingStars = false,
    StarsOpacity = 0.45,
    StarsCount = 18,
    StarsSize = 56,
    RageCrosshair = false,
    BulletTracers = false,
    WorldTint = false,

    -- Misc
    Fly = false,
    FlySpeed = 65,
    Noclip = false,
    PerformanceMode = false,
}

local State = {
    Unloaded = false,
    ListeningForKey = false,
    SilentActive = false,
    SilentTarget = nil,
    RageTarget = nil,
    CachedCamPos = Vector3.zero,
    CachedHeadPos = Vector3.zero,
    LastAutoFire = 0,
    Connections = {},
    ESPObjects = {},
    ChamsObjects = {},
    TrackedNPCs = {},
    SavedCollision = {},
    SavedMaterials = {},
    StarItems = {},
    SavedLighting = {
        FogColor = Lighting.FogColor,
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        GlobalShadows = Lighting.GlobalShadows,
        ShadowSoftness = Lighting.ShadowSoftness,
    },
    SavedEffects = {},
    SavedParticles = {},
    ColorCorrection = nil,
    FlyVelocity = nil,
    HooksInstalled = false,
    AimbotBound = false,
    LastVisualTick = 0,
    LastChamsScan = 0,
    CachedChamsParts = {},
}

local function AddConnection(signal, fn)
    local conn = signal:Connect(fn)
    table.insert(State.Connections, conn)
    return conn
end

-- ============================================================================
-- TARGET & CHARACTER HELPERS (PLAYERS + NPCS)
-- ============================================================================

local function GetPlayerFromModel(model)
    if not model then return nil end
    return Players:GetPlayerFromCharacter(model)
end

local function IsTeammateModel(model, useTeamCheck)
    if not useTeamCheck then
        return false
    end
    local player = GetPlayerFromModel(model)
    if player then
        if player == LocalPlayer then
            return true
        end
        if LocalPlayer.Team ~= nil and player.Team ~= nil then
            return LocalPlayer.Team == player.Team
        end
        return false
    end

    local npcTeam = model:GetAttribute("Team")
    if npcTeam ~= nil and LocalPlayer.Team ~= nil and tostring(npcTeam) == LocalPlayer.Team.Name then
        return true
    end
    local teamVal = model:FindFirstChild("Team")
    if teamVal and teamVal:IsA("StringValue") and LocalPlayer.Team ~= nil and teamVal.Value == LocalPlayer.Team.Name then
        return true
    end
    return false
end

local function IsValidNPCModel(model)
    if not model or not model:IsA("Model") then return false end
    if model == LocalPlayer.Character then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
    return hum ~= nil and root ~= nil
end

local function RegisterNPC(model)
    if IsValidNPCModel(model) then
        State.TrackedNPCs[model] = true
    end
end

local function UnregisterNPC(model)
    State.TrackedNPCs[model] = nil
end

for _, desc in ipairs(Workspace:GetDescendants()) do
    if desc:IsA("Humanoid") and desc.Parent and desc.Parent:IsA("Model") then
        RegisterNPC(desc.Parent)
    end
end

AddConnection(Workspace.DescendantAdded, function(desc)
    if State.Unloaded then return end
    if desc:IsA("Humanoid") and desc.Parent and desc.Parent:IsA("Model") then
        task.defer(function()
            if not State.Unloaded then
                RegisterNPC(desc.Parent)
            end
        end)
    end
end)

AddConnection(Workspace.DescendantRemoving, function(desc)
    if desc:IsA("Model") and State.TrackedNPCs[desc] then
        UnregisterNPC(desc)
    elseif desc:IsA("Humanoid") and desc.Parent and State.TrackedNPCs[desc.Parent] then
        UnregisterNPC(desc.Parent)
    end
end)

local function IsAliveModel(model)
    if not model or not model.Parent or not model:IsDescendantOf(Workspace) then
        return false
    end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        return false
    end
    if hum:GetState() == Enum.HumanoidStateType.Dead then
        return false
    end
    if model:GetAttribute("Dead") == true or model:GetAttribute("IsDead") == true or hum:GetAttribute("Dead") == true then
        return false
    end
    return true
end

local function GetModelParts(model)
    if not IsAliveModel(model) then return nil end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Torso")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Head")
    if not hum or not root then
        return nil
    end
    return hum, root
end

local function GetTargetPart(char, preferredName)
    return char:FindFirstChild(preferredName)
        or char:FindFirstChild("Head")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("Torso")
        or char:FindFirstChild("HumanoidRootPart")
end

local function ReadShield(char, hum)
    local shieldNames = { "Shield", "Armor", "Shields", "Overshield" }
    local maxShieldNames = { "MaxShield", "MaxArmor", "MaxShields", "MaxOvershield" }

    for i, name in ipairs(shieldNames) do
        local attr = char:GetAttribute(name) or hum:GetAttribute(name)
        if type(attr) == "number" then
            local maxAttr = char:GetAttribute(maxShieldNames[i]) or hum:GetAttribute(maxShieldNames[i]) or 100
            return math.clamp(attr, 0, maxAttr), math.max(maxAttr, 1)
        end
        local valObj = char:FindFirstChild(name) or hum:FindFirstChild(name)
        if valObj and valObj:IsA("ValueBase") and type(valObj.Value) == "number" then
            local maxObj = char:FindFirstChild(maxShieldNames[i]) or hum:FindFirstChild(maxShieldNames[i])
            local maxVal = (maxObj and maxObj:IsA("ValueBase") and maxObj.Value) or 100
            return math.clamp(valObj.Value, 0, maxVal), math.max(maxVal, 1)
        end
    end

    return 0, 100
end

local function IsVisible(targetPart, targetChar, useWallCheck)
    if not useWallCheck then
        return true
    end
    Camera = Workspace.CurrentCamera
    if not Camera then return false end

    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character, Camera }
    params.IgnoreWater = true

    local result = Workspace:Raycast(origin, direction, params)
    if not result then
        return true
    end
    return result.Instance:IsDescendantOf(targetChar)
end

local function GetFOVCenter()
    Camera = Workspace.CurrentCamera
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and Camera then
        local vs = Camera.ViewportSize
        return Vector2.new(vs.X * 0.5, vs.Y * 0.5)
    end
    return UserInputService:GetMouseLocation()
end

local function CollectTargetModels(includePlayers, includeNPCs)
    local list = {}
    if includePlayers then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                table.insert(list, player.Character)
            end
        end
    end
    if includeNPCs then
        for model in pairs(State.TrackedNPCs) do
            if model and model.Parent and not Players:GetPlayerFromCharacter(model) then
                table.insert(list, model)
            elseif not model or not model.Parent then
                State.TrackedNPCs[model] = nil
            end
        end
    end
    return list
end

local function GetClosestTarget(fovRadius, preferredPart, useWallCheck, priorityMode)
    Camera = Workspace.CurrentCamera
    if not Camera then return nil end

    local centerPos = GetFOVCenter()
    local bestPart = nil
    local bestScore = math.huge

    local candidates = CollectTargetModels(Config.TargetPlayers, Config.TargetNPCs)
    for _, char in ipairs(candidates) do
        if not IsTeammateModel(char, Config.TeamCheck) then
            local hum, _ = GetModelParts(char)
            if hum then
                local part = GetTargetPart(char, preferredPart)
                if part then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - centerPos).Magnitude
                    local withinFOV = (fovRadius >= 900) or (onScreen and screenPos.Z > 0 and screenDist < fovRadius)

                    if withinFOV and IsVisible(part, char, useWallCheck) then
                        local score
                        if priorityMode == "Closest" then
                            score = (part.Position - Camera.CFrame.Position).Magnitude
                        elseif priorityMode == "Lowest HP" then
                            score = hum.Health
                        else
                            score = onScreen and screenDist or (screenDist + 2000)
                        end

                        if score < bestScore then
                            bestScore = score
                            bestPart = part
                        end
                    end
                end
            end
        end
    end

    return bestPart
end

-- ============================================================================
-- SILENT AIM (ZERO-ALLOCATION / ZERO-METHOD-CALL METAMETHOD HOOKS)
-- ============================================================================

local function IsShootRemoteName(name)
    local lower = string.lower(name)
    if string.find(lower, "grapple") or string.find(lower, "hook") or string.find(lower, "rope") or string.find(lower, "swing") then
        return false
    end
    return string.find(lower, "fire")
        or string.find(lower, "shoot")
        or string.find(lower, "bullet")
        or string.find(lower, "sniper")
        or string.find(lower, "gun")
        or string.find(lower, "weapon")
        or string.find(lower, "hit")
        or string.find(lower, "damage")
        or string.find(lower, "ray")
        or string.find(lower, "cast")
        or string.find(lower, "proj")
end

local function IsWeaponRaycast(origin, direction)
    if direction.Magnitude < 15 then
        return false
    end
    if (origin - State.CachedCamPos).Magnitude < 20 then
        return true
    end
    if (origin - State.CachedHeadPos).Magnitude < 16 then
        return true
    end
    return false
end

local function InstallSilentAimHooks()
    if State.HooksInstalled then return end
    if not hookmetamethod or not getnamecallmethod or not newcclosure then
        return
    end

    State.HooksInstalled = true

    local oldIndex
    oldIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
        if not State.Unloaded and State.SilentActive and rawequal(self, Mouse) and not checkcaller() then
            if key == "Hit" or key == "Target" or key == "UnitRay" then
                local targetPart = State.SilentTarget
                if targetPart and Config.SilentAimMethod ~= "Remote Only" then
                    if math.random(1, 100) <= Config.SilentAimHitChance then
                        if key == "Hit" then
                            return targetPart.CFrame
                        elseif key == "Target" then
                            return targetPart
                        elseif key == "UnitRay" then
                            return Ray.new(State.CachedCamPos, (targetPart.Position - State.CachedCamPos).Unit)
                        end
                    end
                end
            end
        end
        return oldIndex(self, key)
    end))

    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        if State.Unloaded or not State.SilentActive or checkcaller() then
            return oldNamecall(self, ...)
        end

        local targetPart = State.SilentTarget
        if not targetPart then
            return oldNamecall(self, ...)
        end

        local method = getnamecallmethod()

        -- 1. Camera ray methods (mouse-aim FPS)
        if (method == "ScreenPointToRay" or method == "ViewportPointToRay") and Config.SilentAimMethod ~= "Remote Only" then
            if rawequal(self, Camera) and math.random(1, 100) <= Config.SilentAimHitChance then
                local originalRay = oldNamecall(self, ...)
                local dir = (targetPart.Position - originalRay.Origin).Unit
                return Ray.new(originalRay.Origin, dir * 1000)
            end
        -- 2. Weapon Workspace raycasts
        elseif method == "Raycast" and Config.SilentAimMethod == "All (Mouse+Ray+Remote)" and rawequal(self, Workspace) then
            local args = { ... }
            if typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" and IsWeaponRaycast(args[1], args[2]) then
                if math.random(1, 100) <= Config.SilentAimHitChance then
                    local len = math.max(args[2].Magnitude, (targetPart.Position - args[1]).Magnitude + 5)
                    args[2] = (targetPart.Position - args[1]).Unit * len
                    return oldNamecall(self, table.unpack(args))
                end
            end
        elseif (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList") and Config.SilentAimMethod == "All (Mouse+Ray+Remote)" and rawequal(self, Workspace) then
            local args = { ... }
            if typeof(args[1]) == "Ray" and IsWeaponRaycast(args[1].Origin, args[1].Direction) then
                if math.random(1, 100) <= Config.SilentAimHitChance then
                    local len = math.max(args[1].Direction.Magnitude, (targetPart.Position - args[1].Origin).Magnitude + 5)
                    args[1] = Ray.new(args[1].Origin, (targetPart.Position - args[1].Origin).Unit * len)
                    return oldNamecall(self, table.unpack(args))
                end
            end
        -- 3. RemoteEvent / RemoteFunction weapon fire spoofing
        elseif (method == "FireServer" or method == "InvokeServer") and (Config.SilentAimMethod == "All (Mouse+Ray+Remote)" or Config.SilentAimMethod == "Remote Only") then
            if IsShootRemoteName(self.Name) and math.random(1, 100) <= Config.SilentAimHitChance then
                local args = { ... }
                local modified = false
                local camPos = State.CachedCamPos

                for i, v in ipairs(args) do
                    if typeof(v) == "Vector3" then
                        if v.Magnitude <= 1.05 then
                            args[i] = (targetPart.Position - camPos).Unit
                            modified = true
                        elseif (v - camPos).Magnitude > 8 then
                            args[i] = targetPart.Position
                            modified = true
                        end
                    elseif typeof(v) == "CFrame" then
                        args[i] = targetPart.CFrame
                        modified = true
                    elseif typeof(v) == "Ray" then
                        args[i] = Ray.new(v.Origin, (targetPart.Position - v.Origin).Unit * math.max(v.Direction.Magnitude, 500))
                        modified = true
                    elseif typeof(v) == "Instance" and v.ClassName ~= "Player" then
                        args[i] = targetPart
                        modified = true
                    end
                end

                if modified then
                    return oldNamecall(self, table.unpack(args))
                end
            end
        end

        return oldNamecall(self, ...)
    end))
end

InstallSilentAimHooks()

-- ============================================================================
-- FOV CIRCLE, AIMBOT & RAGEBOT
-- ============================================================================

local HasDrawing = typeof(Drawing) == "table" or typeof(Drawing) == "userdata" or (pcall(function() return Drawing.new end) and Drawing ~= nil)
local FOVCircle = nil
local CrosshairLines = {}

if HasDrawing then
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Thickness = 1.5
    FOVCircle.NumSides = 64
    FOVCircle.Filled = false
    FOVCircle.Color = Config.FOVNormalColor
    FOVCircle.Transparency = 0.85
    FOVCircle.Visible = false

    for i = 1, 4 do
        local l = Drawing.new("Line")
        l.Thickness = 2
        l.Color = Color3.fromRGB(255, 255, 255)
        l.Visible = false
        CrosshairLines[i] = l
    end
end

local function GetActiveFOVColor()
    if Config.FOVColorMode == "Rainbow" then
        return Color3.fromHSV((tick() * 0.35) % 1, 0.9, 1)
    elseif Config.FOVColorMode == "Custom" then
        return Color3.fromRGB(Config.FOVCustomR, Config.FOVCustomG, Config.FOVCustomB)
    end
    return Config.FOVNormalColor
end

local function IsAimbotKeyHeld()
    if State.ListeningForKey then
        return false
    end
    local key = Config.AimbotKey
    if typeof(key) == "EnumItem" then
        if key.EnumType == Enum.UserInputType then
            return UserInputService:IsMouseButtonPressed(key)
        elseif key.EnumType == Enum.KeyCode then
            return UserInputService:IsKeyDown(key)
        end
    end
    return false
end

local function FireBulletTracer(endPos)
    Camera = Workspace.CurrentCamera
    if not Camera then return end
    local startPos = Camera.CFrame.Position + Camera.CFrame.RightVector * 0.6 - Camera.CFrame.UpVector * 0.4 + Camera.CFrame.LookVector * 1.5
    local dist = (endPos - startPos).Magnitude
    if dist < 1 then return end

    local beamPart = Instance.new("Part")
    beamPart.Name = "TinyScriptTracer"
    beamPart.Anchored = true
    beamPart.CanCollide = false
    beamPart.CanQuery = false
    beamPart.CanTouch = false
    beamPart.Material = Enum.Material.Neon
    beamPart.Color = Color3.fromHSV((tick() * 0.5) % 1, 0.9, 1)
    beamPart.Size = Vector3.new(0.08, 0.08, dist)
    beamPart.CFrame = CFrame.lookAt(startPos, endPos) * CFrame.new(0, 0, -dist * 0.5)
    beamPart.Parent = Workspace

    task.spawn(function()
        for step = 1, 10 do
            if not beamPart or not beamPart.Parent then break end
            beamPart.Transparency = step / 10
            task.wait(0.04)
        end
        if beamPart then
            beamPart:Destroy()
        end
    end)
end

AddConnection(UserInputService.InputBegan, function(input, gameProcessed)
    if State.Unloaded or gameProcessed then return end
    if Config.BulletTracers and input.UserInputType == Enum.UserInputType.MouseButton1 then
        local target = State.SilentTarget or State.RageTarget
        if target then
            FireBulletTracer(target.Position)
        else
            Camera = Workspace.CurrentCamera
            if Camera then
                FireBulletTracer(Camera.CFrame.Position + Camera.CFrame.LookVector * 250)
            end
        end
    end
end)

local function AimbotStep()
    if State.Unloaded then return end
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    State.CachedCamPos = Camera.CFrame.Position
    local myChar = LocalPlayer.Character
    local myHead = myChar and myChar:FindFirstChild("Head")
    State.CachedHeadPos = myHead and myHead.Position or State.CachedCamPos

    -- Cache Ragebot target
    if Config.Ragebot then
        State.RageTarget = GetClosestTarget(Config.RagebotFOV, Config.RagebotPart, Config.RagebotWallCheck, Config.RagebotPriority)
    else
        State.RageTarget = nil
    end

    -- Cache Silent Aim target once per frame (never inside metamethods)
    if Config.Ragebot and Config.RagebotMode == "Silent Only" and State.RageTarget and IsAliveModel(State.RageTarget.Parent) then
        State.SilentTarget = State.RageTarget
        State.SilentActive = true
    elseif Config.SilentAim then
        State.SilentTarget = GetClosestTarget(Config.SilentAimFOV, Config.SilentAimPart, Config.WallCheck, "Crosshair")
        State.SilentActive = (State.SilentTarget ~= nil)
    else
        State.SilentTarget = nil
        State.SilentActive = false
    end

    local center = GetFOVCenter()

    if FOVCircle then
        local activeRadius = Config.SilentAim and Config.SilentAimFOV or Config.AimbotFOV
        FOVCircle.Position = center
        FOVCircle.Radius = activeRadius
        FOVCircle.Color = GetActiveFOVColor()
        FOVCircle.Visible = Config.ShowFOV and (Config.SilentAim or Config.Aimbot)
    end

    -- Rage Crosshair
    if #CrosshairLines == 4 then
        if Config.RageCrosshair then
            local angle = (tick() * 3.2) % (math.pi * 2)
            local rIn, rOut = 5, 14
            local col = Color3.fromHSV((tick() * 0.5) % 1, 0.95, 1)
            for i = 1, 4 do
                local a = angle + (i - 1) * (math.pi * 0.5)
                local dx, dy = math.cos(a), math.sin(a)
                CrosshairLines[i].From = Vector2.new(center.X + dx * rIn, center.Y + dy * rIn)
                CrosshairLines[i].To = Vector2.new(center.X + dx * rOut, center.Y + dy * rOut)
                CrosshairLines[i].Color = col
                CrosshairLines[i].Visible = true
            end
        else
            for i = 1, 4 do
                CrosshairLines[i].Visible = false
            end
        end
    end

    -- Spinbot
    if Config.Ragebot and Config.Spinbot then
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(Config.SpinSpeed), 0)
        end
    end

    -- Ragebot execution (overrides normal aimbot if active)
    if Config.Ragebot and State.RageTarget and IsAliveModel(State.RageTarget.Parent) then
        local targetPart = State.RageTarget
        if Config.RagebotMode == "Camera Snap" then
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, targetPart.Position)
        elseif Config.RagebotMode == "Mouse Snap" and mousemoverel then
            local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
            if onScreen and screenPos.Z > 0 then
                mousemoverel(screenPos.X - center.X, screenPos.Y - center.Y)
            end
        end

        if Config.RagebotAutoFire and mouse1click and (tick() - State.LastAutoFire) >= 0.08 then
            State.LastAutoFire = tick()
            pcall(mouse1click)
            if Config.BulletTracers then
                FireBulletTracer(targetPart.Position)
            end
        end
        return
    end

    -- Standard Aimbot
    if Config.Aimbot and IsAimbotKeyHeld() then
        local targetPart = GetClosestTarget(Config.AimbotFOV, Config.AimbotPart, Config.WallCheck, "Crosshair")
        if targetPart and IsAliveModel(targetPart.Parent) then
            if Config.AimbotMode == "Mouse" and mousemoverel then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen and screenPos.Z > 0 then
                    local dx = (screenPos.X - center.X) * Config.AimbotSmoothness
                    local dy = (screenPos.Y - center.Y) * Config.AimbotSmoothness
                    mousemoverel(dx, dy)
                end
            else
                local goalCF = CFrame.lookAt(Camera.CFrame.Position, targetPart.Position)
                local alpha = math.clamp(Config.AimbotSmoothness, 0.05, 1)
                Camera.CFrame = Camera.CFrame:Lerp(goalCF, alpha)
            end
        end
    end
end

RunService:BindToRenderStep("TinyScriptAimbot", Enum.RenderPriority.Camera.Value + 1, AimbotStep)
State.AimbotBound = true

-- ============================================================================
-- ESP (PLAYERS + NPCS: BOX, HEALTH, SHIELD, SKELETON, CHAMS)
-- ============================================================================

local R15Bones = {
    { "Head", "UpperTorso" },
    { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" },
    { "LeftUpperArm", "LeftLowerArm" },
    { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" },
    { "RightUpperArm", "RightLowerArm" },
    { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" },
    { "LeftUpperLeg", "LeftLowerLeg" },
    { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" },
    { "RightUpperLeg", "RightLowerLeg" },
    { "RightLowerLeg", "RightFoot" },
}

local R6Bones = {
    { "Head", "Torso" },
    { "Torso", "Left Arm" },
    { "Torso", "Right Arm" },
    { "Torso", "Left Leg" },
    { "Torso", "Right Leg" },
}

local function NewDrawing(kind, props)
    local obj = Drawing.new(kind)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

local function EnsureESPEntry(model)
    if State.ESPObjects[model] then return State.ESPObjects[model] end
    if not HasDrawing then return nil end

    local bones = {}
    for i = 1, #R15Bones do
        bones[i] = NewDrawing("Line", {
            Thickness = 1.5,
            Color = Color3.fromRGB(255, 255, 255),
            Transparency = 1,
            Visible = false,
        })
    end

    local entry = {
        BoxOutline = NewDrawing("Square", {
            Thickness = 3,
            Color = Color3.fromRGB(0, 0, 0),
            Filled = false,
            Visible = false,
        }),
        Box = NewDrawing("Square", {
            Thickness = 1.5,
            Color = Color3.fromRGB(255, 85, 85),
            Filled = false,
            Visible = false,
        }),
        HealthBg = NewDrawing("Line", {
            Thickness = 4,
            Color = Color3.fromRGB(15, 15, 15),
            Visible = false,
        }),
        HealthBar = NewDrawing("Line", {
            Thickness = 2,
            Color = Color3.fromRGB(60, 235, 110),
            Visible = false,
        }),
        ShieldBg = NewDrawing("Line", {
            Thickness = 4,
            Color = Color3.fromRGB(15, 15, 15),
            Visible = false,
        }),
        ShieldBar = NewDrawing("Line", {
            Thickness = 2,
            Color = Color3.fromRGB(70, 175, 255),
            Visible = false,
        }),
        Bones = bones,
        CachedRigType = nil,
        CachedBoneParts = {},
    }
    State.ESPObjects[model] = entry
    return entry
end

local function HideESPEntry(entry)
    entry.Box.Visible = false
    entry.BoxOutline.Visible = false
    entry.HealthBg.Visible = false
    entry.HealthBar.Visible = false
    entry.ShieldBg.Visible = false
    entry.ShieldBar.Visible = false
    for _, line in ipairs(entry.Bones) do
        line.Visible = false
    end
end

local function RemoveESPEntry(model)
    local entry = State.ESPObjects[model]
    if entry then
        pcall(function() entry.Box:Remove() end)
        pcall(function() entry.BoxOutline:Remove() end)
        pcall(function() entry.HealthBg:Remove() end)
        pcall(function() entry.HealthBar:Remove() end)
        pcall(function() entry.ShieldBg:Remove() end)
        pcall(function() entry.ShieldBar:Remove() end)
        for _, line in ipairs(entry.Bones) do
            pcall(function() line:Remove() end)
        end
        State.ESPObjects[model] = nil
    end

    local cham = State.ChamsObjects[model]
    if cham then
        pcall(function() cham:Destroy() end)
        State.ChamsObjects[model] = nil
    end
end

local function UpdateChams(model, shouldShow, isNPC)
    local existing = State.ChamsObjects[model]
    if not shouldShow or not model or not model.Parent then
        if existing then
            pcall(function() existing:Destroy() end)
            State.ChamsObjects[model] = nil
        end
        return
    end

    if not existing or existing.Parent ~= model then
        if existing then
            pcall(function() existing:Destroy() end)
        end
        local hl = Instance.new("Highlight")
        hl.Name = "TinyScriptCham"
        hl.FillColor = isNPC and Color3.fromRGB(255, 140, 50) or Color3.fromRGB(255, 70, 90)
        hl.FillTransparency = 0.55
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.OutlineTransparency = 0.1
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Adornee = model
        hl.Parent = model
        State.ChamsObjects[model] = hl
        existing = hl
    end
    existing.Enabled = true
end

AddConnection(RunService.RenderStepped, function()
    if State.Unloaded then return end
    Camera = Workspace.CurrentCamera
    if not Camera then return end

    local activeModels = {}
    for _, char in ipairs(CollectTargetModels(Config.ESPPlayers, Config.ESPNPCs)) do
        activeModels[char] = true
    end

    for model in pairs(State.ESPObjects) do
        if not activeModels[model] or not model.Parent then
            RemoveESPEntry(model)
        end
    end

    for char in pairs(activeModels) do
        local entry = EnsureESPEntry(char)
        if entry then
            local hum, root = GetModelParts(char)
            local teammate = IsTeammateModel(char, Config.ESPTeamCheck)
            local isNPC = (GetPlayerFromModel(char) == nil)

            if not Config.ESPEnabled or not hum or not root or teammate then
                HideESPEntry(entry)
                if State.ChamsObjects[char] then
                    UpdateChams(char, false, isNPC)
                end
            else
                local dist = (Camera.CFrame.Position - root.Position).Magnitude
                if dist > Config.ESPMaxDistance then
                    HideESPEntry(entry)
                    if State.ChamsObjects[char] then
                        UpdateChams(char, false, isNPC)
                    end
                else
                    if Config.ESPChams then
                        if not State.ChamsObjects[char] then
                            UpdateChams(char, true, isNPC)
                        end
                    elseif State.ChamsObjects[char] then
                        UpdateChams(char, false, isNPC)
                    end

                    local head = char:FindFirstChild("Head")
                    local topWorld = head and (head.Position + Vector3.new(0, 0.65, 0)) or (root.Position + Vector3.new(0, 2.5, 0))
                    local botWorld = root.Position - Vector3.new(0, 3.0, 0)

                    local topPos, topVis = Camera:WorldToViewportPoint(topWorld)
                    local botPos, botVis = Camera:WorldToViewportPoint(botWorld)

                    if (topVis or botVis) and topPos.Z > 0 and botPos.Z > 0 then
                        local height = math.abs(botPos.Y - topPos.Y)
                        local width = height * 0.58
                        local x = topPos.X - width / 2
                        local y = math.min(topPos.Y, botPos.Y)

                        if Config.ESPBox then
                            entry.BoxOutline.Position = Vector2.new(x, y)
                            entry.BoxOutline.Size = Vector2.new(width, height)
                            entry.BoxOutline.Visible = true

                            entry.Box.Color = isNPC and Color3.fromRGB(255, 165, 65) or Color3.fromRGB(255, 85, 85)
                            entry.Box.Position = Vector2.new(x, y)
                            entry.Box.Size = Vector2.new(width, height)
                            entry.Box.Visible = true
                        else
                            entry.Box.Visible = false
                            entry.BoxOutline.Visible = false
                        end

                        if Config.ESPHealth then
                            local hpFrac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                            local barX = x - 6
                            local barBot = y + height
                            local barTop = barBot - (height * hpFrac)

                            entry.HealthBg.From = Vector2.new(barX, y)
                            entry.HealthBg.To = Vector2.new(barX, barBot)
                            entry.HealthBg.Visible = true

                            entry.HealthBar.From = Vector2.new(barX, barBot)
                            entry.HealthBar.To = Vector2.new(barX, barTop)
                            entry.HealthBar.Color = Color3.fromRGB(
                                math.floor(255 * (1 - hpFrac)),
                                math.floor(235 * hpFrac),
                                70
                            )
                            entry.HealthBar.Visible = true
                        else
                            entry.HealthBg.Visible = false
                            entry.HealthBar.Visible = false
                        end

                        if Config.ESPShield then
                            local shield, maxShield = ReadShield(char, hum)
                            if shield > 0 then
                                local shFrac = math.clamp(shield / maxShield, 0, 1)
                                local barX = x - 11
                                local barBot = y + height
                                local barTop = barBot - (height * shFrac)

                                entry.ShieldBg.From = Vector2.new(barX, y)
                                entry.ShieldBg.To = Vector2.new(barX, barBot)
                                entry.ShieldBg.Visible = true

                                entry.ShieldBar.From = Vector2.new(barX, barBot)
                                entry.ShieldBar.To = Vector2.new(barX, barTop)
                                entry.ShieldBar.Visible = true
                            else
                                entry.ShieldBg.Visible = false
                                entry.ShieldBar.Visible = false
                            end
                        else
                            entry.ShieldBg.Visible = false
                            entry.ShieldBar.Visible = false
                        end

                        if Config.ESPSkeleton then
                            if entry.CachedRigType ~= hum.RigType then
                                entry.CachedRigType = hum.RigType
                                table.clear(entry.CachedBoneParts)
                                local boneList = (hum.RigType == Enum.HumanoidRigType.R15) and R15Bones or R6Bones
                                for i, pair in ipairs(boneList) do
                                    entry.CachedBoneParts[i] = {
                                        char:FindFirstChild(pair[1]),
                                        char:FindFirstChild(pair[2]),
                                    }
                                end
                            end

                            for i, line in ipairs(entry.Bones) do
                                local cached = entry.CachedBoneParts[i]
                                local p1 = cached and cached[1]
                                local p2 = cached and cached[2]
                                if p1 and p2 and p1.Parent and p2.Parent then
                                    local v1, vis1 = Camera:WorldToViewportPoint(p1.Position)
                                    local v2, vis2 = Camera:WorldToViewportPoint(p2.Position)
                                    if vis1 and vis2 and v1.Z > 0 and v2.Z > 0 then
                                        line.From = Vector2.new(v1.X, v1.Y)
                                        line.To = Vector2.new(v2.X, v2.Y)
                                        line.Visible = true
                                    else
                                        line.Visible = false
                                    end
                                else
                                    line.Visible = false
                                end
                            end
                        else
                            for _, line in ipairs(entry.Bones) do
                                line.Visible = false
                            end
                        end
                    else
                        HideESPEntry(entry)
                    end
                end
            end
        end
    end
end)

-- ============================================================================
-- VISUALS: ARMS CHAMS, GUN OVERRIDE, RAINBOW FOG, FLOATING ROTATING STAIRS
-- ============================================================================

local ArmPartNames = {
    ["Left Arm"] = true, ["Right Arm"] = true,
    ["LeftUpperArm"] = true, ["LeftLowerArm"] = true, ["LeftHand"] = true,
    ["RightUpperArm"] = true, ["RightLowerArm"] = true, ["RightHand"] = true,
}

local function ApplyPartOverride(part, matEnum, color)
    if not State.SavedMaterials[part] then
        State.SavedMaterials[part] = { Material = part.Material, Color = part.Color }
    end
    part.Material = matEnum
    part.Color = color
end

local function RestoreMaterials()
    for part, orig in pairs(State.SavedMaterials) do
        if part and part.Parent then
            pcall(function()
                part.Material = orig.Material
                part.Color = orig.Color
            end)
        end
    end
    table.clear(State.SavedMaterials)
end

local function RestoreLighting()
    Lighting.FogColor = State.SavedLighting.FogColor
    Lighting.FogStart = State.SavedLighting.FogStart
    Lighting.FogEnd = State.SavedLighting.FogEnd
    Lighting.Ambient = State.SavedLighting.Ambient
    Lighting.OutdoorAmbient = State.SavedLighting.OutdoorAmbient
    if State.ColorCorrection then
        pcall(function() State.ColorCorrection:Destroy() end)
        State.ColorCorrection = nil
    end
end

-- Dedicated non-blocking overlay ScreenGui for floating rotating stars
local VisualsGui = Instance.new("ScreenGui")
VisualsGui.Name = "TinyScriptVisuals"
VisualsGui.IgnoreGuiInset = true
VisualsGui.ResetOnSpawn = false
VisualsGui.DisplayOrder = -1
VisualsGui.Parent = GuiParent

local function CreateStarElement()
    local star = Instance.new("TextLabel")
    star.Size = UDim2.new(0, Config.StarsSize, 0, Config.StarsSize)
    star.AnchorPoint = Vector2.new(0.5, 0.5)
    star.BackgroundTransparency = 1
    star.BorderSizePixel = 0
    star.Font = Enum.Font.GothamBold
    star.Text = "★"
    star.TextScaled = true
    star.Parent = VisualsGui

    return {
        Root = star,
        X = math.random(),
        Y = math.random(),
        VX = (math.random() - 0.5) * 0.08,
        VY = -0.03 - math.random() * 0.06,
        Rot = math.random(0, 360),
        RotSpeed = (math.random() > 0.5 and 1 or -1) * (40 + math.random() * 75),
        HueOffset = math.random(),
    }
end

local function ClearStars()
    for _, item in ipairs(State.StarItems) do
        if item.Root then
            pcall(function() item.Root:Destroy() end)
        end
    end
    table.clear(State.StarItems)
end

local function RefreshChamsCache()
    table.clear(State.CachedChamsParts)
    local char = LocalPlayer.Character
    if char then
        if Config.ArmsChams then
            local armMat = Enum.Material[Config.ArmsMaterial] or Enum.Material.ForceField
            for _, desc in ipairs(char:GetChildren()) do
                if desc:IsA("BasePart") and ArmPartNames[desc.Name] then
                    State.CachedChamsParts[desc] = armMat
                end
            end
        end
        if Config.GunChams then
            local gunMat = Enum.Material[Config.GunMaterial] or Enum.Material.Neon
            for _, child in ipairs(char:GetChildren()) do
                if child:IsA("Tool") then
                    for _, part in ipairs(child:GetDescendants()) do
                        if part:IsA("BasePart") then
                            State.CachedChamsParts[part] = gunMat
                        end
                    end
                end
            end
        end
    end

    Camera = Workspace.CurrentCamera
    if Camera then
        for _, child in ipairs(Camera:GetChildren()) do
            if child:IsA("Model") or child:IsA("Folder") then
                for _, part in ipairs(child:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if Config.ArmsChams and (ArmPartNames[part.Name] or string.find(string.lower(part.Name), "arm")) then
                            State.CachedChamsParts[part] = Enum.Material[Config.ArmsMaterial] or Enum.Material.ForceField
                        elseif Config.GunChams then
                            State.CachedChamsParts[part] = Enum.Material[Config.GunMaterial] or Enum.Material.Neon
                        end
                    end
                end
            end
        end
    end
end

AddConnection(RunService.RenderStepped, function(dt)
    if State.Unloaded then return end

    local now = tick()
    local rainbowCol = Color3.fromHSV((now * 0.35) % 1, 0.85, 1)
    local chamsColor = Config.ChamsRainbow and rainbowCol or Color3.fromRGB(115, 200, 255)

    -- Throttled (~20Hz) Lighting & Chams updates to avoid per-frame shadow/descendant FPS drops
    if (now - State.LastVisualTick) >= 0.05 then
        State.LastVisualTick = now

        if Config.ArmsChams or Config.GunChams then
            if (now - State.LastChamsScan) >= 0.35 then
                State.LastChamsScan = now
                RefreshChamsCache()
            end
            for part, mat in pairs(State.CachedChamsParts) do
                if part and part.Parent then
                    ApplyPartOverride(part, mat, chamsColor)
                else
                    State.CachedChamsParts[part] = nil
                end
            end
        elseif next(State.SavedMaterials) ~= nil then
            table.clear(State.CachedChamsParts)
            RestoreMaterials()
        end

        if Config.RainbowFog then
            Lighting.FogColor = rainbowCol
            Lighting.FogStart = 0
            Lighting.FogEnd = Config.FogDistance
        elseif Lighting.FogColor ~= State.SavedLighting.FogColor or Lighting.FogEnd ~= State.SavedLighting.FogEnd then
            Lighting.FogColor = State.SavedLighting.FogColor
            Lighting.FogStart = State.SavedLighting.FogStart
            Lighting.FogEnd = State.SavedLighting.FogEnd
        end

        if Config.WorldTint then
            local tintCol = Color3.fromHSV((now * 0.18) % 1, 0.5, 0.85)
            Lighting.Ambient = tintCol
            Lighting.OutdoorAmbient = tintCol
            if not State.ColorCorrection then
                local cc = Instance.new("ColorCorrectionEffect")
                cc.Name = "TinyScriptCC"
                cc.Saturation = 0.25
                cc.Contrast = 0.1
                cc.Parent = Lighting
                State.ColorCorrection = cc
            end
            State.ColorCorrection.TintColor = Color3.fromHSV((now * 0.18) % 1, 0.25, 1)
        elseif State.ColorCorrection then
            Lighting.Ambient = State.SavedLighting.Ambient
            Lighting.OutdoorAmbient = State.SavedLighting.OutdoorAmbient
            pcall(function() State.ColorCorrection:Destroy() end)
            State.ColorCorrection = nil
        end
    end

    -- Floating Rotating Stars (only runs when enabled)
    if Config.FloatingStars then
        while #State.StarItems < Config.StarsCount do
            table.insert(State.StarItems, CreateStarElement())
        end
        while #State.StarItems > Config.StarsCount do
            local removed = table.remove(State.StarItems)
            if removed and removed.Root then
                pcall(function() removed.Root:Destroy() end)
            end
        end

        local trans = 1 - math.clamp(Config.StarsOpacity, 0.05, 1)
        for _, item in ipairs(State.StarItems) do
            item.X = (item.X + item.VX * dt) % 1
            item.Y = (item.Y + item.VY * dt) % 1
            item.Rot = (item.Rot + item.RotSpeed * dt) % 360

            item.Root.Size = UDim2.new(0, Config.StarsSize, 0, Config.StarsSize)
            item.Root.Position = UDim2.new(item.X, 0, item.Y, 0)
            item.Root.Rotation = item.Rot
            item.Root.TextColor3 = Color3.fromHSV((now * 0.25 + item.HueOffset) % 1, 0.8, 1)
            item.Root.TextTransparency = trans
        end
    elseif #State.StarItems > 0 then
        ClearStars()
    end
end)

-- ============================================================================
-- MISC: FLY & NOCLIP
-- ============================================================================

local function CleanupFly()
    if State.FlyVelocity then
        pcall(function() State.FlyVelocity:Destroy() end)
        State.FlyVelocity = nil
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
    end
end

AddConnection(RunService.RenderStepped, function()
    if State.Unloaded then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not Config.Fly or not root or not hum then
        if State.FlyVelocity then
            CleanupFly()
        end
        return
    end

    if not State.FlyVelocity or State.FlyVelocity.Parent ~= root then
        CleanupFly()
        local bv = Instance.new("BodyVelocity")
        bv.Name = "TinyScriptFly"
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.Velocity = Vector3.zero
        bv.Parent = root
        State.FlyVelocity = bv
    end

    hum.PlatformStand = true
    Camera = Workspace.CurrentCamera
    local move = Vector3.zero

    if Camera then
        local look = Camera.CFrame.LookVector
        local right = Camera.CFrame.RightVector
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += look end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= look end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += right end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= right end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
    end

    if move.Magnitude > 0 then
        State.FlyVelocity.Velocity = move.Unit * Config.FlySpeed
    else
        State.FlyVelocity.Velocity = Vector3.zero
    end
end)

local function RestoreNoclip()
    for part, wasCollidable in pairs(State.SavedCollision) do
        if part and part.Parent then
            pcall(function() part.CanCollide = wasCollidable end)
        end
    end
    table.clear(State.SavedCollision)
end

AddConnection(RunService.Stepped, function()
    if State.Unloaded then return end
    local char = LocalPlayer.Character
    if not Config.Noclip or not char then
        if next(State.SavedCollision) ~= nil then
            RestoreNoclip()
        end
        return
    end

    for _, desc in ipairs(char:GetDescendants()) do
        if desc:IsA("BasePart") then
            if State.SavedCollision[desc] == nil then
                State.SavedCollision[desc] = desc.CanCollide
            end
            desc.CanCollide = false
        end
    end
end)

-- ============================================================================
-- TINYSCRIPT UI
-- ============================================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TinyScriptUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 10
ScreenGui.Parent = GuiParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 490, 0, 390)
MainFrame.Position = UDim2.new(0.5, -245, 0.5, -195)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(55, 62, 78)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 36)
Header.BackgroundColor3 = Color3.fromRGB(28, 31, 39)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 8)
HeaderCorner.Parent = Header

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -90, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "TinyScript  |  Grapple Sniper Arena"
TitleLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local UnloadBtn = Instance.new("TextButton")
UnloadBtn.Size = UDim2.new(0, 64, 0, 24)
UnloadBtn.Position = UDim2.new(1, -72, 0.5, -12)
UnloadBtn.BackgroundColor3 = Color3.fromRGB(175, 55, 65)
UnloadBtn.Text = "Unload"
UnloadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
UnloadBtn.Font = Enum.Font.GothamSemibold
UnloadBtn.TextSize = 12
UnloadBtn.BorderSizePixel = 0
UnloadBtn.Parent = Header

local UnloadCorner = Instance.new("UICorner")
UnloadCorner.CornerRadius = UDim.new(0, 5)
UnloadCorner.Parent = UnloadBtn

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -16, 0, 30)
TabBar.Position = UDim2.new(0, 8, 0, 42)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 5)
TabLayout.Parent = TabBar

local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -16, 1, -84)
ContentHolder.Position = UDim2.new(0, 8, 0, 76)
ContentHolder.BackgroundColor3 = Color3.fromRGB(27, 30, 38)
ContentHolder.BorderSizePixel = 0
ContentHolder.Parent = MainFrame

local ContentCorner = Instance.new("UICorner")
ContentCorner.CornerRadius = UDim.new(0, 6)
ContentCorner.Parent = ContentHolder

local Tabs = {}
local TabButtons = {}

local function SelectTab(name)
    for tabName, page in pairs(Tabs) do
        page.Visible = (tabName == name)
        TabButtons[tabName].BackgroundColor3 = (tabName == name)
            and Color3.fromRGB(70, 130, 230)
            or Color3.fromRGB(36, 40, 50)
    end
end

local function CreateTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 90, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(36, 40, 50)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(240, 240, 245)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Parent = TabBar

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -12, 1, -12)
    page.Position = UDim2.new(0, 6, 0, 6)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = ContentHolder

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = page

    Tabs[name] = page
    TabButtons[name] = btn

    btn.MouseButton1Click:Connect(function()
        SelectTab(name)
    end)

    return page
end

local function CreateRow(page)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 32)
    row.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
    row.BorderSizePixel = 0
    row.Parent = page

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = row
    return row
end

local function AddToggle(page, labelText, configKey)
    local row = CreateRow(page)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -64, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(225, 230, 240)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 48, 0, 22)
    toggleBtn.Position = UDim2.new(1, -56, 0.5, -11)
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 11
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.Parent = row

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = toggleBtn

    local function Refresh()
        local on = Config[configKey]
        toggleBtn.Text = on and "ON" or "OFF"
        toggleBtn.BackgroundColor3 = on and Color3.fromRGB(55, 175, 95) or Color3.fromRGB(90, 95, 110)
    end
    Refresh()

    toggleBtn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        Refresh()
    end)
end

local function AddStepper(page, labelText, configKey, step, minVal, maxVal)
    local row = CreateRow(page)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -120, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(225, 230, 240)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local minusBtn = Instance.new("TextButton")
    minusBtn.Size = UDim2.new(0, 26, 0, 22)
    minusBtn.Position = UDim2.new(1, -64, 0.5, -11)
    minusBtn.BackgroundColor3 = Color3.fromRGB(55, 62, 78)
    minusBtn.Text = "-"
    minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minusBtn.Font = Enum.Font.GothamBold
    minusBtn.TextSize = 14
    minusBtn.BorderSizePixel = 0
    minusBtn.Parent = row

    local plusBtn = Instance.new("TextButton")
    plusBtn.Size = UDim2.new(0, 26, 0, 22)
    plusBtn.Position = UDim2.new(1, -34, 0.5, -11)
    plusBtn.BackgroundColor3 = Color3.fromRGB(55, 62, 78)
    plusBtn.Text = "+"
    plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    plusBtn.Font = Enum.Font.GothamBold
    plusBtn.TextSize = 14
    plusBtn.BorderSizePixel = 0
    plusBtn.Parent = row

    local function Refresh()
        label.Text = string.format("%s: %s", labelText, tostring(Config[configKey]))
    end
    Refresh()

    minusBtn.MouseButton1Click:Connect(function()
        Config[configKey] = math.clamp(math.floor((Config[configKey] - step) * 100 + 0.5) / 100, minVal, maxVal)
        Refresh()
    end)

    plusBtn.MouseButton1Click:Connect(function()
        Config[configKey] = math.clamp(math.floor((Config[configKey] + step) * 100 + 0.5) / 100, minVal, maxVal)
        Refresh()
    end)
end

local function AddCycler(page, labelText, configKey, options)
    local row = CreateRow(page)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -140, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(225, 230, 240)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local cycleBtn = Instance.new("TextButton")
    cycleBtn.Size = UDim2.new(0, 124, 0, 22)
    cycleBtn.Position = UDim2.new(1, -132, 0.5, -11)
    cycleBtn.BackgroundColor3 = Color3.fromRGB(55, 62, 78)
    cycleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    cycleBtn.Font = Enum.Font.GothamSemibold
    cycleBtn.TextSize = 11
    cycleBtn.BorderSizePixel = 0
    cycleBtn.Parent = row

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = cycleBtn

    local idx = 1
    for i, opt in ipairs(options) do
        if opt == Config[configKey] then
            idx = i
            break
        end
    end

    local function Refresh()
        cycleBtn.Text = tostring(Config[configKey])
    end
    Refresh()

    cycleBtn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        Config[configKey] = options[idx]
        Refresh()
    end)
end

local function FormatKeyName(key)
    if typeof(key) ~= "EnumItem" then return "None" end
    if key == Enum.UserInputType.MouseButton1 then return "LMB" end
    if key == Enum.UserInputType.MouseButton2 then return "RMB" end
    if key == Enum.UserInputType.MouseButton3 then return "MMB" end
    return key.Name
end

local function AddKeybind(page, labelText, configKey)
    local row = CreateRow(page)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -140, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(225, 230, 240)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local bindBtn = Instance.new("TextButton")
    bindBtn.Size = UDim2.new(0, 124, 0, 22)
    bindBtn.Position = UDim2.new(1, -132, 0.5, -11)
    bindBtn.BackgroundColor3 = Color3.fromRGB(60, 105, 185)
    bindBtn.Text = FormatKeyName(Config[configKey])
    bindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    bindBtn.Font = Enum.Font.GothamBold
    bindBtn.TextSize = 12
    bindBtn.BorderSizePixel = 0
    bindBtn.Parent = row

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 4)
    btnCorner.Parent = bindBtn

    bindBtn.MouseButton1Click:Connect(function()
        if State.ListeningForKey then return end
        State.ListeningForKey = true
        bindBtn.Text = "Press key..."

        local conn
        conn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
                Config[configKey] = input.KeyCode
                bindBtn.Text = FormatKeyName(input.KeyCode)
                State.ListeningForKey = false
                conn:Disconnect()
            elseif input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.MouseButton2
                or input.UserInputType == Enum.UserInputType.MouseButton3 then
                Config[configKey] = input.UserInputType
                bindBtn.Text = FormatKeyName(input.UserInputType)
                State.ListeningForKey = false
                conn:Disconnect()
            end
        end)
    end)
end

local CombatTab = CreateTab("Combat")
AddToggle(CombatTab, "Silent Aim", "SilentAim")
AddCycler(CombatTab, "Silent Aim Method", "SilentAimMethod", { "All (Mouse+Ray+Remote)", "Mouse + Camera", "Remote Only" })
AddStepper(CombatTab, "Silent Aim FOV", "SilentAimFOV", 20, 40, 600)
AddStepper(CombatTab, "Silent Hit Chance %", "SilentAimHitChance", 10, 10, 100)
AddToggle(CombatTab, "Aimbot", "Aimbot")
AddCycler(CombatTab, "Aimbot Mode", "AimbotMode", { "Camera", "Mouse" })
AddKeybind(CombatTab, "Aimbot Keybind", "AimbotKey")
AddStepper(CombatTab, "Aimbot FOV", "AimbotFOV", 20, 40, 500)
AddStepper(CombatTab, "Aimbot Smoothness", "AimbotSmoothness", 0.05, 0.05, 1)
AddToggle(CombatTab, "Target Players", "TargetPlayers")
AddToggle(CombatTab, "Target NPCs / Bots", "TargetNPCs")
AddToggle(CombatTab, "Combat Team Check", "TeamCheck")
AddToggle(CombatTab, "Wall Check", "WallCheck")
AddToggle(CombatTab, "Show FOV Circle", "ShowFOV")
AddCycler(CombatTab, "FOV Color Mode", "FOVColorMode", { "Normal", "Rainbow", "Custom" })
AddStepper(CombatTab, "Custom FOV Red", "FOVCustomR", 15, 0, 255)
AddStepper(CombatTab, "Custom FOV Green", "FOVCustomG", 15, 0, 255)
AddStepper(CombatTab, "Custom FOV Blue", "FOVCustomB", 15, 0, 255)

local RageTab = CreateTab("Ragebot")
AddToggle(RageTab, "Ragebot Enabled", "Ragebot")
AddCycler(RageTab, "Ragebot Mode", "RagebotMode", { "Camera Snap", "Mouse Snap", "Silent Only" })
AddCycler(RageTab, "Target Priority", "RagebotPriority", { "Crosshair", "Closest", "Lowest HP" })
AddToggle(RageTab, "Auto Fire", "RagebotAutoFire")
AddStepper(RageTab, "Ragebot FOV (1000 = 360)", "RagebotFOV", 100, 100, 1000)
AddToggle(RageTab, "Ragebot Wall Check", "RagebotWallCheck")
AddToggle(RageTab, "Spinbot", "Spinbot")
AddStepper(RageTab, "Spin Speed", "SpinSpeed", 5, 5, 90)

local ESPTab = CreateTab("ESP")
AddToggle(ESPTab, "ESP Master", "ESPEnabled")
AddToggle(ESPTab, "ESP Team Check", "ESPTeamCheck")
AddToggle(ESPTab, "ESP Players", "ESPPlayers")
AddToggle(ESPTab, "ESP Bots / NPCs", "ESPNPCs")
AddToggle(ESPTab, "Box", "ESPBox")
AddToggle(ESPTab, "Health Bar", "ESPHealth")
AddToggle(ESPTab, "Shield Bar", "ESPShield")
AddToggle(ESPTab, "Skeleton", "ESPSkeleton")
AddToggle(ESPTab, "Chams (Highlight)", "ESPChams")
AddStepper(ESPTab, "Max Distance", "ESPMaxDistance", 250, 250, 5000)

local VisualsTab = CreateTab("Visuals")
AddToggle(VisualsTab, "Arms Chams", "ArmsChams")
AddCycler(VisualsTab, "Arms Material", "ArmsMaterial", { "ForceField", "Neon", "SmoothPlastic" })
AddToggle(VisualsTab, "Gun Override / Chams", "GunChams")
AddCycler(VisualsTab, "Gun Material", "GunMaterial", { "Neon", "ForceField", "Glass" })
AddToggle(VisualsTab, "Rainbow Chams Color", "ChamsRainbow")
AddToggle(VisualsTab, "Rainbow Fog", "RainbowFog")
AddStepper(VisualsTab, "Fog End Distance", "FogDistance", 50, 50, 1500)
AddToggle(VisualsTab, "Floating Rotating Stars", "FloatingStars")
AddStepper(VisualsTab, "Stars Size", "StarsSize", 8, 24, 120)
AddStepper(VisualsTab, "Stars Opacity", "StarsOpacity", 0.05, 0.1, 1)
AddStepper(VisualsTab, "Stars Count", "StarsCount", 3, 6, 42)
AddToggle(VisualsTab, "Rage Crosshair", "RageCrosshair")
AddToggle(VisualsTab, "Bullet Tracers", "BulletTracers")
AddToggle(VisualsTab, "Rainbow World Tint", "WorldTint")

local function SetPerformanceMode(enabled)
    if enabled then
        Lighting.GlobalShadows = false
        Lighting.ShadowSoftness = 0
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            pcall(function()
                terrain.WaterWaveSize = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 0
            end)
        end
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("PostEffect") and obj ~= State.ColorCorrection then
                if State.SavedEffects[obj] == nil then
                    State.SavedEffects[obj] = obj.Enabled
                end
                obj.Enabled = false
            end
        end
        for _, desc in ipairs(Workspace:GetDescendants()) do
            if desc:IsA("ParticleEmitter") or desc:IsA("Trail") or desc:IsA("Smoke") or desc:IsA("Fire") then
                if State.SavedParticles[desc] == nil then
                    State.SavedParticles[desc] = desc.Enabled
                end
                desc.Enabled = false
            end
        end
    else
        Lighting.GlobalShadows = State.SavedLighting.GlobalShadows
        Lighting.ShadowSoftness = State.SavedLighting.ShadowSoftness
        for obj, wasEnabled in pairs(State.SavedEffects) do
            if obj and obj.Parent then
                pcall(function() obj.Enabled = wasEnabled end)
            end
        end
        table.clear(State.SavedEffects)
        for desc, wasEnabled in pairs(State.SavedParticles) do
            if desc and desc.Parent then
                pcall(function() desc.Enabled = wasEnabled end)
            end
        end
        table.clear(State.SavedParticles)
    end
end

local MiscTab = CreateTab("MISC")
AddToggle(MiscTab, "Fly (WASD + Space/Ctrl)", "Fly")
AddStepper(MiscTab, "Fly Speed", "FlySpeed", 10, 15, 250)
AddToggle(MiscTab, "Noclip", "Noclip")
do
    local perfRow = CreateRow(MiscTab)
    local perfLabel = Instance.new("TextLabel")
    perfLabel.Size = UDim2.new(1, -64, 1, 0)
    perfLabel.Position = UDim2.new(0, 10, 0, 0)
    perfLabel.BackgroundTransparency = 1
    perfLabel.Text = "Performance Mode (Max FPS)"
    perfLabel.TextColor3 = Color3.fromRGB(225, 230, 240)
    perfLabel.Font = Enum.Font.Gotham
    perfLabel.TextSize = 13
    perfLabel.TextXAlignment = Enum.TextXAlignment.Left
    perfLabel.Parent = perfRow

    local perfBtn = Instance.new("TextButton")
    perfBtn.Size = UDim2.new(0, 48, 0, 22)
    perfBtn.Position = UDim2.new(1, -56, 0.5, -11)
    perfBtn.BorderSizePixel = 0
    perfBtn.Font = Enum.Font.GothamBold
    perfBtn.TextSize = 11
    perfBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    perfBtn.Text = "OFF"
    perfBtn.BackgroundColor3 = Color3.fromRGB(90, 95, 110)
    perfBtn.Parent = perfRow

    local perfCorner = Instance.new("UICorner")
    perfCorner.CornerRadius = UDim.new(0, 4)
    perfCorner.Parent = perfBtn

    perfBtn.MouseButton1Click:Connect(function()
        Config.PerformanceMode = not Config.PerformanceMode
        perfBtn.Text = Config.PerformanceMode and "ON" or "OFF"
        perfBtn.BackgroundColor3 = Config.PerformanceMode and Color3.fromRGB(55, 175, 95) or Color3.fromRGB(90, 95, 110)
        SetPerformanceMode(Config.PerformanceMode)
    end)
end

SelectTab("Combat")

AddConnection(UserInputService.InputBegan, function(input, gameProcessed)
    if gameProcessed or State.ListeningForKey then return end
    if input.KeyCode == Config.MenuKey then
        Config.MenuOpen = not Config.MenuOpen
        MainFrame.Visible = Config.MenuOpen
    end
end)

local function Unload()
    if State.Unloaded then return end
    State.Unloaded = true
    Config.SilentAim = false
    Config.Aimbot = false
    Config.Ragebot = false
    Config.ESPEnabled = false
    Config.ArmsChams = false
    Config.GunChams = false
    Config.RainbowFog = false
    Config.FloatingStars = false
    Config.WorldTint = false
    Config.Fly = false
    Config.Noclip = false

    if State.AimbotBound then
        pcall(function() RunService:UnbindFromRenderStep("TinyScriptAimbot") end)
        State.AimbotBound = false
    end

    for _, conn in ipairs(State.Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(State.Connections)

    if FOVCircle then
        pcall(function() FOVCircle:Remove() end)
        FOVCircle = nil
    end
    for i = 1, #CrosshairLines do
        pcall(function() CrosshairLines[i]:Remove() end)
    end
    table.clear(CrosshairLines)

    for model in pairs(State.ESPObjects) do
        RemoveESPEntry(model)
    end

    RestoreMaterials()
    RestoreLighting()
    if Config.PerformanceMode then
        SetPerformanceMode(false)
    end
    ClearStars()
    if VisualsGui then
        pcall(function() VisualsGui:Destroy() end)
    end

    CleanupFly()
    RestoreNoclip()

    if ScreenGui then
        pcall(function() ScreenGui:Destroy() end)
    end
end

UnloadBtn.MouseButton1Click:Connect(Unload)
if getgenv then
    getgenv().TinyScriptUnload = Unload
end
