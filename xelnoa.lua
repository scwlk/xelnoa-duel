--[[
    XELNOA DUEL - V21.6 CUSTOM FULL
    - TACTICAL: 88-STUD SIDE / 9-STUD FORWARD
    - RECOVERY: SPEED 29 RETURN
    - BOT AIM: AUTO-FOLLOW (59 SPEED)
    - FEATURES: Auto Steal, Anti-Knockback, Auto Bat
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- --- ★ UI Cleanup & Setup ---
for _, v in pairs(CoreGui:GetChildren()) do
    if v.Name:find("Xelnoa") then v:Destroy() end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "XelnoaDuel_V21_6_Full"; screenGui.ResetOnSpawn = false
pcall(function() screenGui.Parent = CoreGui end)

local rainbowElements = {}
local function addRainbow(inst, isText, isBeam)
    table.insert(rainbowElements, {instance = inst, isText = isText, isBeam = isBeam})
end

-- --- ★ Visual Beams ---
local function createBeam(name)
    local part = Instance.new("Part")
    part.Name = "XelnoaBeamPart_"..name
    part.Transparency = 1; part.Anchored = true; part.CanCollide = false; part.Parent = workspace
    local att = Instance.new("Attachment", part)
    local beam = Instance.new("Beam")
    beam.Name = "Beam"; beam.Texture = "rbxassetid://406088267"; beam.TextureMode = Enum.TextureMode.Wrap; beam.TextureSpeed = 2
    beam.Width0 = 1.2; beam.Width1 = 1.2; beam.LightEmission = 1; beam.FaceCamera = true; beam.Attachment0 = att; beam.Enabled = false; beam.Parent = part
    addRainbow(beam, false, true)
    return part
end

local beamR, beamL, beamHome = createBeam("Right"), createBeam("Left"), createBeam("Home")

-- --- ★ Auto Steal Meter ---
local asGui = Instance.new("Frame")
asGui.Size = UDim2.new(0, 110, 0, 240); asGui.Position = UDim2.new(0.5, 185, 0.5, -120)
asGui.BackgroundColor3 = Color3.fromRGB(15, 15, 15); asGui.Visible = false; asGui.Parent = screenGui
Instance.new("UICorner", asGui).CornerRadius = UDim.new(0, 15)
local asStroke = Instance.new("UIStroke"); asStroke.Thickness = 4; asStroke.Parent = asGui; addRainbow(asStroke)

local asLabel = Instance.new("TextLabel")
asLabel.Size = UDim2.new(1, 0, 0, 45); asLabel.BackgroundTransparency = 1; asLabel.Text = "AUTO\nSTEAL"; asLabel.Font = Enum.Font.GothamBold; asLabel.TextSize = 13; asLabel.Parent = asGui; addRainbow(asLabel, true)

local meterBack = Instance.new("Frame")
meterBack.Size = UDim2.new(0, 30, 0, 160); meterBack.Position = UDim2.new(0.5, -15, 0, 65); meterBack.BackgroundColor3 = Color3.fromRGB(30, 30, 30); meterBack.Parent = asGui; Instance.new("UICorner", meterBack)
local meterFill = Instance.new("Frame")
meterFill.Size = UDim2.new(1, 0, 0, 0); meterFill.Position = UDim2.new(0, 0, 1, 0); meterFill.Parent = meterBack; addRainbow(meterFill); Instance.new("UICorner", meterFill)

-- --- ★ Tactical Logic (Modified) ---
local tacticalConfig = { origin = nil, forward = nil, targetR = nil, targetL = nil, isMoving = false, currentTaskID = 0 }

local function runTacticalCombo(targetPos)
    tacticalConfig.isMoving = true
    local thisTaskID = tick(); tacticalConfig.currentTaskID = thisTaskID
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then tacticalConfig.isMoving = false; return end

    local function shouldAbort() return not tacticalConfig.isMoving or tacticalConfig.currentTaskID ~= thisTaskID end

    -- Phase 1: 59 Speed Rush to Side Target
    while not shouldAbort() and (root.Position - targetPos).Magnitude > 3 do
        task.wait()
        local dir = (targetPos - root.Position).Unit
        root.AssemblyLinearVelocity = Vector3.new(dir.X * 59, root.AssemblyLinearVelocity.Y, dir.Z * 59)
    end
    
    -- Phase 2: 8.5 Stud Forward Strike
    local strikeStartPos = root.Position
    while not shouldAbort() and (root.Position - strikeStartPos).Magnitude < 8.5 do
        task.wait()
        root.AssemblyLinearVelocity = Vector3.new(tacticalConfig.forward.X * 59, root.AssemblyLinearVelocity.Y, tacticalConfig.forward.Z * 59)
    end

    -- Phase 3: Retreat Backwards
    local retreatStartPos = root.Position
    local retreatDir = -tacticalConfig.forward
    local t2 = tick()
    while not shouldAbort() and (root.Position - retreatStartPos).Magnitude < 5 and (tick() - t2 < 0.4) do
        task.wait()
        root.AssemblyLinearVelocity = Vector3.new(retreatDir.X * 48, root.AssemblyLinearVelocity.Y, retreatDir.Z * 48)
    end

    -- Phase 4: Return to Home (Speed 29)
    local finalPos = tacticalConfig.origin + (tacticalConfig.forward * 9)
    while not shouldAbort() and (root.Position - finalPos).Magnitude > 2 do
        task.wait()
        local dir = (finalPos - root.Position).Unit
        root.AssemblyLinearVelocity = Vector3.new(dir.X * 29, root.AssemblyLinearVelocity.Y, dir.Z * 29)
    end
    
    root.AssemblyLinearVelocity = Vector3.zero; tacticalConfig.isMoving = false
end

-- --- ★ Control Buttons ---
local function createMiniBtn(name, posX, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 80, 0, 30); btn.Position = UDim2.new(0.5, posX, 0.85, 0)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30); btn.Text = name; btn.TextColor3 = Color3.new(1, 1, 1); btn.Font = Enum.Font.GothamBold; btn.TextSize = 10; btn.Visible = false; btn.Parent = screenGui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local s = Instance.new("UIStroke"); s.Thickness = 2; s.Color = color; s.Parent = btn
    return btn
end

local mLock1 = createMiniBtn("LOCK 1", -210, Color3.new(0, 1, 0))
local mLock2 = createMiniBtn("BOT FOLLOW", -125, Color3.new(1, 0, 0))
local mSpin = createMiniBtn("SPIN", -40, Color3.new(1, 1, 0))
local tLeft = createMiniBtn("LEFT", 45, Color3.fromRGB(255, 50, 50))
local tRight = createMiniBtn("RIGHT", 130, Color3.fromRGB(50, 255, 50))
local tStop = createMiniBtn("STOP", 215, Color3.fromRGB(255, 255, 255))

local lock1Active, lock2Active, spinActive = false, false, false
mLock1.MouseButton1Click:Connect(function() lock1Active = not lock1Active; mLock1.BackgroundColor3 = lock1Active and Color3.new(0,0.6,0) or Color3.fromRGB(30,30,30) end)
mLock2.MouseButton1Click:Connect(function() lock2Active = not lock2Active; mLock2.BackgroundColor3 = lock2Active and Color3.new(0.6,0,0) or Color3.fromRGB(30,30,30) end)
mSpin.MouseButton1Click:Connect(function() spinActive = not spinActive; mSpin.BackgroundColor3 = spinActive and Color3.new(0.6,0.6,0) or Color3.fromRGB(30,30,30) end)
tLeft.MouseButton1Click:Connect(function() task.spawn(function() runTacticalCombo(tacticalConfig.targetL) end) end)
tRight.MouseButton1Click:Connect(function() task.spawn(function() runTacticalCombo(tacticalConfig.targetR) end) end)
tStop.MouseButton1Click:Connect(function() tacticalConfig.isMoving = false; tacticalConfig.currentTaskID = 0; if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then player.Character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero end end)

-- --- ★ Main GUI Panel ---
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 340, 0, 350); mainFrame.Position = UDim2.new(0.5, -170, 0.5, -175)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10); mainFrame.Active = true; mainFrame.Draggable = true; mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke"); mainStroke.Thickness = 3; mainStroke.Parent = mainFrame; addRainbow(mainStroke)

local mainTitle = Instance.new("TextLabel")
mainTitle.Size = UDim2.new(1, 0, 0, 50); mainTitle.BackgroundTransparency = 1; mainTitle.Text = "XELNOA DUEL V21.6 FULL"; mainTitle.Font = Enum.Font.GothamBold; mainTitle.TextSize = 18; mainTitle.Parent = mainFrame; addRainbow(mainTitle, true)

local featCount = 0
local function createSwitch(name)
    local col, row = featCount % 2, math.floor(featCount / 2); featCount = featCount + 1
    local base = Instance.new("Frame"); base.Size = UDim2.new(0, 155, 0, 42); base.Position = UDim2.new(0, 10 + (col * 165), 0, 55 + (row * 46)); base.BackgroundColor3 = Color3.fromRGB(20, 20, 20); base.Parent = mainFrame
    Instance.new("UICorner", base).CornerRadius = UDim.new(0, 8)
    local s = Instance.new("UIStroke"); s.Thickness = 2; s.Parent = base; addRainbow(s)
    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(0.6, 0, 1, 0); lbl.Position = UDim2.new(0.05, 0, 0, 0); lbl.BackgroundTransparency = 1; lbl.Text = name; lbl.TextColor3 = Color3.new(1,1,1); lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 9; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = base
    local toggleBtn = Instance.new("TextButton"); toggleBtn.Size = UDim2.new(0, 34, 0, 18); toggleBtn.Position = UDim2.new(0.72, 0, 0.5, -9); toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50); toggleBtn.Text = ""; toggleBtn.Parent = base
    Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)
    local knob = Instance.new("Frame"); knob.Size = UDim2.new(0, 14, 0, 14); knob.Position = UDim2.new(0, 2, 0.5, -7); knob.BackgroundColor3 = Color3.new(1, 1, 1); knob.Parent = toggleBtn; Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    
    local enabled = false
    toggleBtn.MouseButton1Click:Connect(function()
        enabled = not enabled
        TweenService:Create(knob, TweenInfo.new(0.2), {Position = UDim2.new(enabled and 1 or 0, enabled and -16 or 2, 0.5, -7)}):Play()
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = enabled and Color3.fromRGB(0, 220, 100) or Color3.fromRGB(50, 50, 50)}):Play()
        if name == "AUTO STEAL" then asGui.Visible = enabled end
        if name == "AUTO AIM" then mLock1.Visible = enabled end
        if name == "BOT AIM" then mLock2.Visible = enabled end
        if name == "SPIN BOT" then mSpin.Visible = enabled end
        if name == "AUTO TACTICAL" then
            tLeft.Visible = enabled; tRight.Visible = enabled; tStop.Visible = enabled
            beamR.Beam.Enabled = enabled; beamL.Beam.Enabled = enabled; beamHome.Beam.Enabled = enabled
            if enabled then
                local r = player.Character.HumanoidRootPart
                tacticalConfig.origin = r.Position; tacticalConfig.forward = r.CFrame.LookVector
                local s = r.CFrame.RightVector
                tacticalConfig.targetR = tacticalConfig.origin + (tacticalConfig.forward * 9) + (s * 88)
                tacticalConfig.targetL = tacticalConfig.origin + (tacticalConfig.forward * 9) + (s * -88)
                beamR.Position = tacticalConfig.targetR; beamL.Position = tacticalConfig.targetL; beamHome.Position = tacticalConfig.origin + (tacticalConfig.forward * 9)
            end
        end
    end)
    return {getEnabled = function() return enabled end}
end

local speed = createSwitch("SPEED")
local stealSpeed = createSwitch("STEAL SPEED")
local autoSteal = createSwitch("AUTO STEAL")
local autoTactical = createSwitch("AUTO TACTICAL")
local infJump = createSwitch("INFINITY JUMP")
local antiRagdoll = createSwitch("ANTI RAGDOLL")
local antiKnockback = createSwitch("ANTI KNOCKBACK")
local unwalk = createSwitch("UNWALK")
local spinBot = createSwitch("SPIN BOT")
local autoAim = createSwitch("AUTO AIM")
local botAim = createSwitch("BOT AIM")
local autoBat = createSwitch("AUTO BAT")

-- --- ★ Runtime Loops ---
local currentPrompt = nil
ProximityPromptService.PromptShown:Connect(function(p)
    local t = (p.ObjectText .. p.ActionText):lower()
    if t:find("steal") or t:find("盗む") or t:find("og") or t:find("take") then currentPrompt = p end
end)

task.spawn(function()
    while true do
        task.wait(0.01)
        if autoSteal.getEnabled() and currentPrompt and currentPrompt.Parent then
            for i = 1, 10 do
                if not currentPrompt or not currentPrompt.Parent or not autoSteal.getEnabled() then break end
                meterFill.Size = UDim2.new(1, 0, (i/10), 0); meterFill.Position = UDim2.new(0, 0, 1 - (i/10), 0)
                if i == 10 then fireproximityprompt(currentPrompt); task.wait(0.05); currentPrompt = nil end
                task.wait(0.02)
            end
        else meterFill.Size = UDim2.new(1, 0, 0, 0); meterFill.Position = UDim2.new(0, 0, 1, 0) end
    end
end)

RunService.Heartbeat:Connect(function()
    local char = player.Character; local root = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChild("Humanoid")
    if not root or not hum then return end

    local color = Color3.fromHSV(tick() % 4 / 4, 0.8, 1)
    for _, item in pairs(rainbowElements) do
        if item.instance:IsA("UIStroke") then item.instance.Color = color
        elseif item.isText then item.instance.TextColor3 = color
        elseif item.isBeam then 
            item.instance.Color = ColorSequence.new(color)
            item.instance.Attachment1 = root:FindFirstChild("RootAttachment") or root:FindFirstChild("AssemblyAttachment") or Instance.new("Attachment", root)
        else item.instance.BackgroundColor3 = color end
    end

    local target = nil; local dist = 1000
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (root.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < dist then dist = d; target = p.Character end
        end
    end

    if lock1Active and target then camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, target.HumanoidRootPart.Position + Vector3.new(0, 1.5, 0)), 0.3) end
    
    local moveDir = hum.MoveDirection
    local botAimActiveNow = false
    if lock2Active and target then
        moveDir = (target.HumanoidRootPart.Position - root.Position).Unit
        botAimActiveNow = true
    end

    if not tacticalConfig.isMoving then
        local currentVel = 0
        if botAimActiveNow then
            currentVel = 59 -- BOT AIM中は強制59速
        elseif moveDir.Magnitude > 0 then
            currentVel = speed.getEnabled() and 59 or (stealSpeed.getEnabled() and 29 or 0)
        end

        if currentVel > 0 then
            root.AssemblyLinearVelocity = Vector3.new(moveDir.X * currentVel, root.AssemblyLinearVelocity.Y, moveDir.Z * currentVel)
        end
    end

    if spinActive then root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(60), 0) end
    if unwalk.getEnabled() then for _, v in pairs(hum:GetPlayingAnimationTracks()) do v:Stop() end end
    
    if antiRagdoll.getEnabled() then 
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        if hum:GetState() == Enum.HumanoidStateType.Ragdoll then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
    if antiKnockback.getEnabled() and moveDir.Magnitude == 0 and not tacticalConfig.isMoving and not botAimActiveNow then
        if root.AssemblyLinearVelocity.Magnitude > 5 then
            root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
        end
    end
end)

UserInputService.JumpRequest:Connect(function() if infJump.getEnabled() and player.Character then player.Character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(player.Character.HumanoidRootPart.AssemblyLinearVelocity.X, 55, player.Character.HumanoidRootPart.AssemblyLinearVelocity.Z) end end)

task.spawn(function()
    while true do
        RunService.RenderStepped:Wait()
        if autoBat.getEnabled() then
            local t = player.Character and player.Character:FindFirstChildOfClass("Tool")
            if t then t:Activate() end
        end
    end
end)
