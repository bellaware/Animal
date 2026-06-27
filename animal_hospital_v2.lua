-- ═══════════════════════════════════════════════════════════════
-- ANIMAL HOSPITAL | BELLE.SG
-- by Ruey | belle.sg
-- ═══════════════════════════════════════════════════════════════

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "BELLE.SG | Animal Hospital",
    LoadingTitle = "BELLE.SG",
    LoadingSubtitle = "Animal Hospital Script",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "BelleSG",
        FileName = "AnimalHospital"
    },
    Icon = 0,
    IntroEnabled = true,
    IntroText = "BELLE.SG | Animal Hospital",
})

-- ═══════════════════════════════════════════════════════════════
-- SERVICES
-- ═══════════════════════════════════════════════════════════════

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local lp         = Players.LocalPlayer
local camera     = workspace.CurrentCamera

-- ═══════════════════════════════════════════════════════════════
-- STATE
-- ═══════════════════════════════════════════════════════════════

local State = {
    AutoBed        = false,
    AutoAnalyzer   = false,
    AutoHeal       = false,
    AutoHeartScan  = false,
    AutoXray       = false,
    AutoTrash      = false,
    AutoCoffee     = false,
    AutoMaple      = false,
    AutoButton     = false,
    AutoStandIV    = false,
    AutoJumpscares = false,
    PatientESP     = false,
    AnomalyESP     = false,
    ESPRange       = 500,
}

local ESPObjects = {}

-- ═══════════════════════════════════════════════════════════════
-- HELPERS
-- ═══════════════════════════════════════════════════════════════

local function firePrompt(prompt)
    if not prompt then return end
    if prompt:IsA("ProximityPrompt") then
        fireproximityprompt(prompt)
    elseif prompt:IsA("ClickDetector") then
        fireclickdetector(prompt)
    end
end

local function findPromptByName(name)
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj.Name == name and (obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector")) then
            return obj
        end
    end
end

local function findAllPromptsByName(name)
    local found = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj.Name == name and (obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector")) then
            table.insert(found, obj)
        end
    end
    return found
end

local function getPartPosition(prompt)
    local p = prompt.Parent
    if p and p:IsA("BasePart") then return p.Position end
    if p and p.Parent and p.Parent:IsA("BasePart") then return p.Parent.Position end
    return nil
end

local function distanceTo(pos)
    local char = lp.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return math.huge end
    return (char.HumanoidRootPart.Position - pos).Magnitude
end

local function goTo(pos)
    local char = lp.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
end

local function loopUntil(stateKey, fn)
    task.spawn(function()
        while State[stateKey] do
            pcall(fn)
            task.wait(1.5)
        end
    end)
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO BED — teleport to each InBed prompt and fire it
-- ═══════════════════════════════════════════════════════════════

local function doAutoBed()
    local prompts = findAllPromptsByName("InBed")
    for _, prompt in ipairs(prompts) do
        if not State.AutoBed then break end
        local pos = getPartPosition(prompt)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(prompt)
        task.wait(0.5)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO ANALYZER — fire Analyzer then xresult then Printer
-- ═══════════════════════════════════════════════════════════════

local function doAutoAnalyzer()
    local analyzer = findPromptByName("Analyzer")
    if analyzer then
        local pos = getPartPosition(analyzer)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(analyzer)
        task.wait(1)
    end
    local xresult = findPromptByName("xresult")
    if xresult then
        local pos = getPartPosition(xresult)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(xresult)
        task.wait(0.5)
    end
    local printer = findPromptByName("Printer")
    if printer then
        local pos = getPartPosition(printer)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(printer)
        task.wait(0.5)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO HEAL — fire all cure item prompts
-- Thermo, Bandages, Ointment, IV Drops, Medkit, Medicine,
-- Cough Syrup, Herbs, Eye Drops, Antibiotics, Organ,
-- Scissors, Transplant, Scalpel, Spine, Rocky Acorns
-- ═══════════════════════════════════════════════════════════════

local CURE_NAMES = {
    "Thermo", "Bandages", "Ointment", "IV Drops", "Medkit",
    "Medicine", "Cough Syrup", "Herbs", "Eye Drops", "Antibiotics",
    "Organ", "Scissors", "Transplant", "Scalpel", "Spine", "Rocky Acorns"
}

local function doAutoHeal()
    for _, name in ipairs(CURE_NAMES) do
        if not State.AutoHeal then break end
        local prompts = findAllPromptsByName(name)
        for _, prompt in ipairs(prompts) do
            local pos = getPartPosition(prompt)
            if pos then goTo(pos) end
            task.wait(0.3)
            firePrompt(prompt)
            task.wait(0.3)
        end
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO HEART SCAN — fire HeartMonitor
-- ═══════════════════════════════════════════════════════════════

local function doAutoHeartScan()
    local prompt = findPromptByName("HeartMonitor")
    if prompt then
        local pos = getPartPosition(prompt)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(prompt)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO XRAY — fire xrayMonitor then xresult
-- ═══════════════════════════════════════════════════════════════

local function doAutoXray()
    local xray = findPromptByName("xrayMonitor")
    if xray then
        local pos = getPartPosition(xray)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(xray)
        task.wait(1)
    end
    local xresult = findPromptByName("xresult")
    if xresult then
        local pos = getPartPosition(xresult)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(xresult)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO TRASH — fire all Trash prompts
-- ═══════════════════════════════════════════════════════════════

local function doAutoTrash()
    local prompts = findAllPromptsByName("Trash")
    for _, prompt in ipairs(prompts) do
        if not State.AutoTrash then break end
        local pos = getPartPosition(prompt)
        if pos then goTo(pos) end
        task.wait(0.3)
        firePrompt(prompt)
        task.wait(0.3)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO COFFEE (Sanity) — Coffee or CoffeePot
-- ═══════════════════════════════════════════════════════════════

local function doAutoCoffee()
    local sanity = lp:FindFirstChild("Sanity")
    if sanity and sanity.Value > 60 then return end
    local prompt = findPromptByName("Coffee") or findPromptByName("CoffeePot")
    if prompt then
        local pos = getPartPosition(prompt)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(prompt)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- ANOMALY ESP
-- ═══════════════════════════════════════════════════════════════

local ANOMALY_NAMES = {
    "Skinwalker", "Shadow", "Monster", "Ghost",
    "Zombie", "BrokenBabyDoll", "Fire", "Flame"
}

local function clearESP()
    for _, label in ipairs(ESPObjects) do
        pcall(function() label:Remove() end)
    end
    ESPObjects = {}
end

local function updateESP()
    clearESP()
    if not State.AnomalyESP then return end

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            for _, aName in ipairs(ANOMALY_NAMES) do
                if obj.Name:find(aName) then
                    local dist = distanceTo(obj.Position)
                    if dist <= State.ESPRange then
                        local label = Drawing.new("Text")
                        label.Visible  = true
                        label.Center   = true
                        label.Outline  = true
                        label.Font     = 2
                        label.Size     = 15
                        label.Color    = Color3.fromRGB(255, 50, 50)

                        local screenPos, onScreen = camera:WorldToViewportPoint(obj.Position)
                        if onScreen then
                            label.Position = Vector2.new(screenPos.X, screenPos.Y)
                            label.Text = obj.Name .. " [" .. math.floor(dist) .. "m]"
                            table.insert(ESPObjects, label)
                        else
                            label:Remove()
                        end
                    end
                    break
                end
            end
        end
    end
end

RunService.RenderStepped:Connect(function()
    if State.AnomalyESP then
        pcall(updateESP)
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- AUTO MAPLE SYRUP (Sanity)
-- ═══════════════════════════════════════════════════════════════

local function doAutoMaple()
    local sanity = lp:FindFirstChild("Sanity")
    if sanity and sanity.Value > 60 then return end
    local prompt = findPromptByName("Maple Syrup")
    if prompt then
        local pos = getPartPosition(prompt)
        if pos then goTo(pos) end
        task.wait(0.4)
        firePrompt(prompt)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO BUTTON — fire all Button prompts (register/desk)
-- ═══════════════════════════════════════════════════════════════

local function doAutoButton()
    local prompts = findAllPromptsByName("Button")
    for _, prompt in ipairs(prompts) do
        if not State.AutoButton then break end
        local pos = getPartPosition(prompt)
        if pos then goTo(pos) end
        task.wait(0.3)
        firePrompt(prompt)
        task.wait(0.3)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO STAND IV
-- ═══════════════════════════════════════════════════════════════

local function doAutoStandIV()
    local prompts = findAllPromptsByName("StandIV")
    for _, prompt in ipairs(prompts) do
        if not State.AutoStandIV then break end
        local pos = getPartPosition(prompt)
        if pos then goTo(pos) end
        task.wait(0.3)
        firePrompt(prompt)
        task.wait(0.5)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- AUTO JUMPSCARES — fire JumpscareMask during anomaly event
-- ═══════════════════════════════════════════════════════════════

local function doAutoJumpscares()
    local prompts = findAllPromptsByName("JumpscareMask")
    for _, prompt in ipairs(prompts) do
        if not State.AutoJumpscares then break end
        local pos = getPartPosition(prompt)
        if pos then goTo(pos) end
        task.wait(0.3)
        firePrompt(prompt)
        task.wait(0.5)
    end
end

-- ═══════════════════════════════════════════════════════════════
-- PATIENT ESP — highlight NPC/Patient models with distance
-- ═══════════════════════════════════════════════════════════════

local PatientESPObjects = {}

local function clearPatientESP()
    for _, label in ipairs(PatientESPObjects) do
        pcall(function() label:Remove() end)
    end
    PatientESPObjects = {}
end

local PATIENT_NAMES = {"Patient", "NPC", "Animal", "Dog", "Cat", "Bird", "Rabbit", "Hamster"}

RunService.RenderStepped:Connect(function()
    if not State.PatientESP then
        if #PatientESPObjects > 0 then clearPatientESP() end
        return
    end
    clearPatientESP()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") then
            for _, pName in ipairs(PATIENT_NAMES) do
                if obj.Name:find(pName) then
                    local root = obj:FindFirstChild("HumanoidRootPart")
                        or obj:FindFirstChildOfClass("BasePart")
                    if root then
                        local dist = distanceTo(root.Position)
                        if dist <= State.ESPRange then
                            local screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
                            if onScreen then
                                local label = Drawing.new("Text")
                                label.Visible  = true
                                label.Center   = true
                                label.Outline  = true
                                label.Font     = 2
                                label.Size     = 14
                                label.Color    = Color3.fromRGB(100, 220, 255)
                                label.Position = Vector2.new(screenPos.X, screenPos.Y - 20)
                                label.Text     = obj.Name .. " [" .. math.floor(dist) .. "m]"
                                table.insert(PatientESPObjects, label)
                            end
                        end
                    end
                    break
                end
            end
        end
    end
end)

-- ═══════════════════════════════════════════════════════════════
-- TABS
-- ═══════════════════════════════════════════════════════════════

-- AUTO WORK TAB
local WorkTab = Window:CreateTab("Auto Work", 4483345998)

WorkTab:CreateToggle({
    Name = "Auto Bed",
    CurrentValue = false,
    Callback = function(v)
        State.AutoBed = v
        if v then loopUntil("AutoBed", doAutoBed) end
    end
})

WorkTab:CreateToggle({
    Name = "Auto Analyzer",
    CurrentValue = false,
    Callback = function(v)
        State.AutoAnalyzer = v
        if v then loopUntil("AutoAnalyzer", doAutoAnalyzer) end
    end
})

WorkTab:CreateToggle({
    Name = "Auto Heal",
    CurrentValue = false,
    Callback = function(v)
        State.AutoHeal = v
        if v then loopUntil("AutoHeal", doAutoHeal) end
    end
})

WorkTab:CreateToggle({
    Name = "Auto Heart Scan",
    CurrentValue = false,
    Callback = function(v)
        State.AutoHeartScan = v
        if v then loopUntil("AutoHeartScan", doAutoHeartScan) end
    end
})

WorkTab:CreateToggle({
    Name = "Auto X-Ray",
    CurrentValue = false,
    Callback = function(v)
        State.AutoXray = v
        if v then loopUntil("AutoXray", doAutoXray) end
    end
})

WorkTab:CreateToggle({
    Name = "Auto Trash",
    CurrentValue = false,
    Callback = function(v)
        State.AutoTrash = v
        if v then loopUntil("AutoTrash", doAutoTrash) end
    end
})

WorkTab:CreateToggle({
    Name = "Auto StandIV",
    CurrentValue = false,
    Callback = function(v)
        State.AutoStandIV = v
        if v then loopUntil("AutoStandIV", doAutoStandIV) end
    end
})

WorkTab:CreateToggle({
    Name = "Auto Button (Register/Desk)",
    CurrentValue = false,
    Callback = function(v)
        State.AutoButton = v
        if v then loopUntil("AutoButton", doAutoButton) end
    end
})

WorkTab:CreateToggle({
    Name = "Auto Jumpscares",
    CurrentValue = false,
    Callback = function(v)
        State.AutoJumpscares = v
        if v then loopUntil("AutoJumpscares", doAutoJumpscares) end
    end
})

-- SAFETY TAB
local SafetyTab = Window:CreateTab("Safety", 4483345998)

SafetyTab:CreateToggle({
    Name = "Auto Coffee (Sanity)",
    CurrentValue = false,
    Callback = function(v)
        State.AutoCoffee = v
        if v then loopUntil("AutoCoffee", doAutoCoffee) end
    end
})

SafetyTab:CreateToggle({
    Name = "Auto Maple Syrup (Sanity)",
    CurrentValue = false,
    Callback = function(v)
        State.AutoMaple = v
        if v then loopUntil("AutoMaple", doAutoMaple) end
    end
})

-- ANOMALY ESP TAB
local ESPTab = Window:CreateTab("Anomaly ESP", 4483345998)

ESPTab:CreateToggle({
    Name = "Anomaly ESP",
    CurrentValue = false,
    Callback = function(v)
        State.AnomalyESP = v
        if not v then clearESP() end
    end
})

ESPTab:CreateSlider({
    Name = "ESP Range",
    Range = {50, 1000},
    Increment = 50,
    Suffix = "studs",
    CurrentValue = 500,
    Flag = "ESPRange",
    Callback = function(v)
        State.ESPRange = v
    end
})

ESPTab:CreateToggle({
    Name = "Patient ESP",
    CurrentValue = false,
    Callback = function(v)
        State.PatientESP = v
        if not v then clearPatientESP() end
    end
})

-- INFO TAB
local InfoTab = Window:CreateTab("Info", 4483345998)

InfoTab:CreateLabel("BELLE.SG | Animal Hospital")
InfoTab:CreateLabel("by Ruey | belle.sg")
InfoTab:CreateLabel("All features use real ProximityPrompt names")
InfoTab:CreateButton({
    Name = "Discord: belle.sg",
    Callback = function() end
})

Rayfield:Notify({
    Title = "BELLE.SG",
    Content = "Animal Hospital loaded!",
    Duration = 4,
    Image = 4483345998
})
