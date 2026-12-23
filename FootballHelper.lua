-- Football Pack Helper (PlaceId: 139883944647479)
if not game:IsLoaded() then
    game.Loaded:Wait()
end

if game.PlaceId ~= 139883944647479 then
    return
end

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")
local playerScripts = player:WaitForChild("PlayerScripts")

-- Clean up old instance if re-executed
local parentGui = pcall(function() return CoreGui.Name end) and CoreGui or playerGui
local oldUI = parentGui:FindFirstChild("FootballHelperUI")
if oldUI then
    oldUI:Destroy()
end

-- Safe module loaders
local function safeRequire(inst)
    if not inst then return nil end
    local ok, res = pcall(require, inst)
    return ok and res or nil
end

local uiFolder = playerScripts:WaitForChild("UI", 10)
local screensFolder = uiFolder and uiFolder:WaitForChild("Screens", 10)
local controllersFolder = playerScripts:WaitForChild("Controllers", 10)

local MatchModule = safeRequire(screensFolder and screensFolder:FindFirstChild("Match"))
local UIController = safeRequire(controllersFolder and controllersFolder:FindFirstChild("UIController"))

-- State
local running = true
local minimized = false
local activeTab = "Pack"
local DEFAULT_SPEED = 16

local state = {
    autoOpen = false,
    fastSkip = false,
    autoSellDupes = false,
    autoMatch = false,
    autoMode = false,
    autoMatchSpeed = false,
    autoContinue = false,
    speedEnabled = false,
    walkSpeed = 50,
    antiAfk = true,
    showMouse = true,
}

local cooldowns = {}
local function canTrigger(key, delaySec)
    local now = os.clock()
    if cooldowns[key] and (now - cooldowns[key]) < delaySec then
        return false
    end
    cooldowns[key] = now
    return true
end

local function isActuallyVisible(obj)
    if not obj or not obj.Parent then return false end
    if obj:IsA("GuiObject") then
        if not obj.Visible then return false end
        if obj.AbsoluteSize.X <= 1 or obj.AbsoluteSize.Y <= 1 then return false end
    end
    local cur = obj.Parent
    while cur and cur ~= playerGui and cur ~= CoreGui do
        if cur:IsA("ScreenGui") then
            if not cur.Enabled then return false end
            return true
        elseif cur:IsA("GuiObject") then
            if not cur.Visible then return false end
        end
        cur = cur.Parent
    end
    return true
end

local function fireBtn(btn, ignoreVis)
    if not btn then return false end
    if not ignoreVis and not isActuallyVisible(btn) then return false end
    if typeof(firesignal) == "function" then
        pcall(firesignal, btn.Activated)
        return true
    end
    return false
end

local function getBtnText(btn)
    if not btn then return "" end
    local lbl = btn:FindFirstChild("Label", true)
    if lbl and lbl:IsA("TextLabel") then
        return lbl.Text or ""
    end
    if btn:IsA("TextButton") then
        return btn.Text or ""
    end
    return ""
end

-- Create ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FootballHelperUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = parentGui

local modalAnchor = Instance.new("TextButton")
modalAnchor.Name = "ModalAnchor"
modalAnchor.Size = UDim2.new(0, 0, 0, 0)
modalAnchor.BackgroundTransparency = 1
modalAnchor.Text = ""
modalAnchor.Modal = true
modalAnchor.Visible = state.showMouse
modalAnchor.Parent = screenGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 340)
mainFrame.Position = UDim2.new(0, 20, 0.5, -170)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 25, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(60, 64, 82)
mainStroke.Thickness = 1.2
mainStroke.Parent = mainFrame

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundColor3 = Color3.fromRGB(33, 35, 45)
header.BorderSizePixel = 0
header.Parent = mainFrame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -106, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "⚽ Football Pack Helper"
title.TextColor3 = Color3.fromRGB(245, 246, 250)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local mouseHeaderBtn = Instance.new("TextButton")
mouseHeaderBtn.Size = UDim2.new(0, 26, 0, 24)
mouseHeaderBtn.Position = UDim2.new(1, -90, 0, 6)
mouseHeaderBtn.BackgroundColor3 = Color3.fromRGB(46, 165, 92)
mouseHeaderBtn.Text = "🖱️"
mouseHeaderBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
mouseHeaderBtn.Font = Enum.Font.GothamBold
mouseHeaderBtn.TextSize = 12
mouseHeaderBtn.BorderSizePixel = 0
mouseHeaderBtn.Parent = header
Instance.new("UICorner", mouseHeaderBtn).CornerRadius = UDim.new(0, 6)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 24)
minBtn.Position = UDim2.new(1, -60, 0, 6)
minBtn.BackgroundColor3 = Color3.fromRGB(65, 68, 86)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.BorderSizePixel = 0
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 62, 62)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.BorderSizePixel = 0
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 32)
tabBar.Position = UDim2.new(0, 10, 0, 44)
tabBar.BackgroundColor3 = Color3.fromRGB(18, 19, 25)
tabBar.BorderSizePixel = 0
tabBar.Parent = mainFrame
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Parent = tabBar

local contentContainer = Instance.new("Frame")
contentContainer.Size = UDim2.new(1, -20, 1, -88)
contentContainer.Position = UDim2.new(0, 10, 0, 82)
contentContainer.BackgroundTransparency = 1
contentContainer.Parent = mainFrame

local pages = {}
local tabButtons = {}

local function createPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = (name == activeTab)
    page.Parent = contentContainer

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    pages[name] = page
    return page
end

local function selectTab(name)
    activeTab = name
    for k, page in pairs(pages) do
        page.Visible = (k == name)
    end
    for k, btn in pairs(tabButtons) do
        if k == name then
            btn.BackgroundColor3 = Color3.fromRGB(54, 128, 224)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            btn.BackgroundColor3 = Color3.fromRGB(32, 34, 44)
            btn.TextColor3 = Color3.fromRGB(175, 180, 195)
        end
    end
end

local tabDefs = {
    { id = "Pack", label = "📦 เปิดแพ็ค" },
    { id = "Match", label = "🏆 แข่งขัน" },
    { id = "Misc", label = "⚙️ อื่นๆ" },
}

for _, def in ipairs(tabDefs) do
    createPage(def.id)
    local tBtn = Instance.new("TextButton")
    tBtn.Size = UDim2.new(0.32, 0, 0, 26)
    tBtn.Text = def.label
    tBtn.Font = Enum.Font.GothamBold
    tBtn.TextSize = 12
    tBtn.BorderSizePixel = 0
    tBtn.Parent = tabBar
    Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 6)
    tBtn.MouseButton1Click:Connect(function()
        selectTab(def.id)
    end)
    tabButtons[def.id] = tBtn
end
selectTab("Pack")

-- UI Builders
local function addSectionLabel(page, text, order)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 18)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(150, 158, 178)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = order
    lbl.Parent = page
end

local toggleRefreshers = {}
local function addToggle(page, labelText, stateKey, order, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(34, 36, 46)
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = page
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -68, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(235, 237, 245)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 52, 0, 24)
    btn.Position = UDim2.new(1, -60, 0.5, -12)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.BorderSizePixel = 0
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local function refresh()
        if state[stateKey] then
            btn.BackgroundColor3 = Color3.fromRGB(46, 165, 92)
            btn.Text = "ON"
        else
            btn.BackgroundColor3 = Color3.fromRGB(95, 98, 114)
            btn.Text = "OFF"
        end
    end

    btn.MouseButton1Click:Connect(function()
        state[stateKey] = not state[stateKey]
        refresh()
        if onChange then onChange(state[stateKey]) end
    end)

    toggleRefreshers[stateKey] = refresh
    refresh()
end

-- Populate Tab 1: Pack
addSectionLabel(pages.Pack, "ระบบเปิดแพ็คการ์ดอัตโนมัติ", 1)
addToggle(pages.Pack, "เปิดแพ็คทั้งหมดอัตโนมัติ (Auto Open)", "autoOpen", 2)
addToggle(pages.Pack, "ข้ามแอนิเมชันไว (Fast Skip)", "fastSkip", 3)
addToggle(pages.Pack, "ขายการ์ดซ้ำอัตโนมัติ (Sell Dupes)", "autoSellDupes", 4)

-- Populate Tab 2: Match
addSectionLabel(pages.Match, "ระบบแข่งขันอัตโนมัติ", 1)
addToggle(pages.Match, "เริ่มแข่งใหม่อัตโนมัติ (Auto Match)", "autoMatch", 2)
addToggle(pages.Match, "กด Continue / Next Match อัตโนมัติ", "autoContinue", 3)
addToggle(pages.Match, "เลือกโหมด Auto ในแมตช์", "autoMode", 4)
addToggle(pages.Match, "เร่งความเร็วแมตช์ (Auto 2x Speed)", "autoMatchSpeed", 5)

-- Populate Tab 3: Misc
local function applyWalkSpeed()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = state.speedEnabled and state.walkSpeed or DEFAULT_SPEED
    end
end

local function updateMouseState()
    modalAnchor.Visible = state.showMouse
    mouseHeaderBtn.BackgroundColor3 = state.showMouse and Color3.fromRGB(46, 165, 92) or Color3.fromRGB(95, 98, 114)
    if state.showMouse then
        UserInputService.MouseIconEnabled = true
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end
    if toggleRefreshers.showMouse then
        toggleRefreshers.showMouse()
    end
end

addSectionLabel(pages.Misc, "ตัวละครและระบบเสริม", 1)
addToggle(pages.Misc, "แสดงเมาส์ตลอด (Show Mouse)", "showMouse", 2, function()
    updateMouseState()
end)
addToggle(pages.Misc, "วิ่งเร็ว (Speed Boost)", "speedEnabled", 3, function()
    applyWalkSpeed()
end)

local speedRow = Instance.new("Frame")
speedRow.Size = UDim2.new(1, 0, 0, 36)
speedRow.BackgroundColor3 = Color3.fromRGB(34, 36, 46)
speedRow.BorderSizePixel = 0
speedRow.LayoutOrder = 4
speedRow.Parent = pages.Misc
Instance.new("UICorner", speedRow).CornerRadius = UDim.new(0, 8)

local minusSpeed = Instance.new("TextButton")
minusSpeed.Size = UDim2.new(0, 44, 0, 26)
minusSpeed.Position = UDim2.new(0, 6, 0.5, -13)
minusSpeed.BackgroundColor3 = Color3.fromRGB(54, 57, 72)
minusSpeed.Text = "-5"
minusSpeed.TextColor3 = Color3.fromRGB(255, 255, 255)
minusSpeed.Font = Enum.Font.GothamBold
minusSpeed.TextSize = 12
minusSpeed.BorderSizePixel = 0
minusSpeed.Parent = speedRow
Instance.new("UICorner", minusSpeed).CornerRadius = UDim.new(0, 6)

local speedValLbl = Instance.new("TextLabel")
speedValLbl.Size = UDim2.new(1, -108, 1, 0)
speedValLbl.Position = UDim2.new(0, 54, 0, 0)
speedValLbl.BackgroundTransparency = 1
speedValLbl.Text = "ความเร็ว: " .. tostring(state.walkSpeed)
speedValLbl.TextColor3 = Color3.fromRGB(235, 237, 245)
speedValLbl.Font = Enum.Font.GothamSemibold
speedValLbl.TextSize = 12
speedValLbl.Parent = speedRow

local plusSpeed = Instance.new("TextButton")
plusSpeed.Size = UDim2.new(0, 44, 0, 26)
plusSpeed.Position = UDim2.new(1, -50, 0.5, -13)
plusSpeed.BackgroundColor3 = Color3.fromRGB(54, 57, 72)
plusSpeed.Text = "+5"
plusSpeed.TextColor3 = Color3.fromRGB(255, 255, 255)
plusSpeed.Font = Enum.Font.GothamBold
plusSpeed.TextSize = 12
plusSpeed.BorderSizePixel = 0
plusSpeed.Parent = speedRow
Instance.new("UICorner", plusSpeed).CornerRadius = UDim.new(0, 6)

minusSpeed.MouseButton1Click:Connect(function()
    state.walkSpeed = math.max(16, state.walkSpeed - 5)
    speedValLbl.Text = "ความเร็ว: " .. tostring(state.walkSpeed)
    applyWalkSpeed()
end)

plusSpeed.MouseButton1Click:Connect(function()
    state.walkSpeed = math.min(200, state.walkSpeed + 5)
    speedValLbl.Text = "ความเร็ว: " .. tostring(state.walkSpeed)
    applyWalkSpeed()
end)

addToggle(pages.Misc, "กันหลุด AFK (Anti-AFK)", "antiAfk", 5)

mouseHeaderBtn.MouseButton1Click:Connect(function()
    state.showMouse = not state.showMouse
    updateMouseState()
end)

-- Dragging
local dragging, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    tabBar.Visible = not minimized
    contentContainer.Visible = not minimized
    mainFrame.Size = minimized and UDim2.new(0, 300, 0, 36) or UDim2.new(0, 300, 0, 340)
    minBtn.Text = minimized and "+" or "-"
end)

local charConn = player.CharacterAdded:Connect(function()
    task.wait(0.3)
    applyWalkSpeed()
end)

local idleConn = player.Idled:Connect(function()
    if running and state.antiAfk then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

local mouseConn = RunService.RenderStepped:Connect(function()
    if running and state.showMouse then
        if not UserInputService.MouseIconEnabled then
            UserInputService.MouseIconEnabled = true
        end
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    running = false
    state.speedEnabled = false
    applyWalkSpeed()
    if charConn then charConn:Disconnect() end
    if idleConn then idleConn:Disconnect() end
    if mouseConn then mouseConn:Disconnect() end
    screenGui:Destroy()
end)

updateMouseState()

-- Find any visible OpenPill in Shop (packs owned by player)
local function findOwnedOpenPill()
    local shop = playerGui:FindFirstChild("Shop")
    if not shop then return nil end
    for _, v in ipairs(shop:GetDescendants()) do
        if v.Name == "OpenPill" and v:IsA("GuiButton") and v.Visible then
            return v
        end
    end
    return nil
end

-- Main Automation Loop
task.spawn(function()
    while running do
        local packGui = playerGui:FindFirstChild("PackOpen")
        local packOpen = packGui and packGui.Enabled
        local matchGui = playerGui:FindFirstChild("Match")
        local matchOpen = matchGui and matchGui.Enabled
        local careerGui = playerGui:FindFirstChild("Career")
        local careerOpen = careerGui and careerGui.Enabled

        -- 1. PackOpen Automation
        if packOpen then
            local putBack = packGui:FindFirstChild("PutBack", true)
            if state.autoOpen and putBack and isActuallyVisible(putBack) then
                local backdrop = packGui:FindFirstChild("Backdrop", true)
                if backdrop and canTrigger("ripPack", 0.5) then
                    fireBtn(backdrop)
                end
            end

            if state.fastSkip then
                local skipBtn = packGui:FindFirstChild("Skip", true)
                if skipBtn and isActuallyVisible(skipBtn) and canTrigger("skip", 0.25) then
                    fireBtn(skipBtn)
                end
            end

            local doneBtn = packGui:FindFirstChild("Done", true)
            if doneBtn and isActuallyVisible(doneBtn) then
                if state.autoSellDupes then
                    local sellBtn = packGui:FindFirstChild("SellDuplicates", true)
                    if sellBtn and isActuallyVisible(sellBtn) and canTrigger("sellDupes", 0.6) then
                        fireBtn(sellBtn)
                        task.wait(0.15)
                    end
                end

                if state.autoOpen and canTrigger("nextPack", 0.6) then
                    local againBtn = packGui:FindFirstChild("Again", true)
                    local againTxt = string.lower(getBtnText(againBtn))
                    local againLocked = (againTxt == "") or string.find(againTxt, "level") or string.find(againTxt, "reach")
                    if againBtn and isActuallyVisible(againBtn) and not againLocked then
                        fireBtn(againBtn)
                    else
                        fireBtn(doneBtn)
                    end
                end
            end
        elseif state.autoOpen and not matchOpen then
            local pill = findOwnedOpenPill()
            if pill and canTrigger("openPill", 0.9) then
                fireBtn(pill, true)
            end
        end

        -- 2. Match Automation
        if matchOpen then
            if state.autoMode then
                local autoBtn = matchGui:FindFirstChild("Auto", true)
                if autoBtn and isActuallyVisible(autoBtn) and canTrigger("matchAuto", 1.0) then
                    fireBtn(autoBtn)
                end
            end

            if state.autoMatchSpeed then
                local speedBtn = matchGui:FindFirstChild("Speed", true)
                if speedBtn and isActuallyVisible(speedBtn) then
                    local lbl = speedBtn:FindFirstChild("Label", true)
                    if lbl and string.find(lbl.Text, "1x") and canTrigger("matchSpeed", 1.0) then
                        fireBtn(speedBtn)
                    end
                end
            end

            if state.autoContinue then
                local contBtn = matchGui:FindFirstChild("Continue", true)
                if contBtn and isActuallyVisible(contBtn) and canTrigger("matchContinue", 0.7) then
                    fireBtn(contBtn)
                end
            end
        elseif state.autoMatch then
            if careerOpen then
                local ceremony = careerGui:FindFirstChild("Ceremony", true)
                local nextSeasonBtn = ceremony and ceremony:FindFirstChild("NextSeason", true)
                local road = careerGui:FindFirstChild("Road", true)
                local playBtn = road and road:FindFirstChild("Play", true)

                if nextSeasonBtn and isActuallyVisible(nextSeasonBtn) and canTrigger("careerNextSeason", 1.0) then
                    fireBtn(nextSeasonBtn)
                elseif playBtn and isActuallyVisible(playBtn) and canTrigger("careerPlay", 1.0) then
                    fireBtn(playBtn)
                end
            else
                local chipFull = false
                if MatchModule and type(MatchModule.Chip) == "function" then
                    local okChip, chip = pcall(MatchModule.Chip)
                    if okChip and type(chip) == "table" and chip.Full then
                        chipFull = true
                    end
                end

                if chipFull then
                    local hudGui = playerGui:FindFirstChild("Hud")
                    local hudChip = hudGui and hudGui:FindFirstChild("MatchChip", true)
                    local chipBtn = hudChip and hudChip:FindFirstChild("Button", true)
                    if chipBtn and isActuallyVisible(chipBtn) and canTrigger("openChip", 1.0) then
                        fireBtn(chipBtn)
                    end
                elseif MatchModule and type(MatchModule.Busy) == "function" then
                    local okBusy, isBusy = pcall(MatchModule.Busy)
                    if okBusy and not isBusy and canTrigger("playNext", 1.5) then
                        local started = false
                        if type(MatchModule.PlayNext) == "function" then
                            local okNext, res = pcall(MatchModule.PlayNext)
                            started = okNext and res == true
                        end
                        if not started and UIController and type(UIController.Open) == "function" then
                            pcall(UIController.Open, "Career")
                        end
                    end
                end
            end
        end

        task.wait(0.2)
    end
end)
