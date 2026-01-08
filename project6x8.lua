--// Project6x8 Hub | Tora Library

local library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/liebertsx/Tora-Library/main/src/librarynew",
    true
))()

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

--// Window
local tab = library:CreateWindow("Project6x8 Hub")
local folder = tab:AddFolder("Main")

--// Vars
local flying = false
local flySpeed = 50
local flyBV, flyBG
local flyConn

local noclip = false
local noclipConn

local walkspeedEnabled = false
local walkSpeedValue = 16
local defaultWalkSpeed = 16

local espEnabled = false
local espObjects = {}

--// Character helper
local function getChar()
    return player.Character or player.CharacterAdded:Wait()
end

--// ================= FLY =================
local function startFly()
    local hrp = getChar():FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(9e9,9e9,9e9)
    flyBV.Parent = hrp

    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(9e9,9e9,9e9)
    flyBG.Parent = hrp

    flyConn = RunService.RenderStepped:Connect(function()
        flyBG.CFrame = camera.CFrame
        flyBV.Velocity = camera.CFrame.LookVector * flySpeed
    end)
end

local function stopFly()
    if flyConn then flyConn:Disconnect() end
    if flyBV then flyBV:Destroy() end
    if flyBG then flyBG:Destroy() end
end

folder:AddToggle({
    text = "Fly",
    callback = function(v)
        flying = v
        if v then startFly() else stopFly() end
    end
})

folder:AddSlider({
    text = "Fly Speed",
    min = 50,
    max = 250,
    dual = false,
    callback = function(v)
        flySpeed = v
    end
})

--// ================= NOCLIP =================
folder:AddToggle({
    text = "Noclip",
    callback = function(v)
        noclip = v
        if noclipConn then noclipConn:Disconnect() end
        if v then
            noclipConn = RunService.Stepped:Connect(function()
                for _,p in ipairs(getChar():GetDescendants()) do
                    if p:IsA("BasePart") then
                        p.CanCollide = false
                    end
                end
            end)
        end
    end
})

--// ================= WALKSPEED =================
folder:AddToggle({
    text = "Enable WalkSpeed",
    callback = function(v)
        walkspeedEnabled = v
        local hum = getChar():FindFirstChildOfClass("Humanoid")
        if hum then
            if v then
                hum.WalkSpeed = walkSpeedValue
            else
                hum.WalkSpeed = defaultWalkSpeed
            end
        end
    end
})

folder:AddSlider({
    text = "WalkSpeed Value",
    min = 16,
    max = 300,
    dual = false,
    callback = function(v)
        walkSpeedValue = v
        if walkspeedEnabled then
            local hum = getChar():FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = v end
        end
    end
})

--// ================= FAKE JUMP =================
folder:AddButton({
    text = "Fake Jump",
    callback = function()
        local hrp = getChar():FindFirstChild("HumanoidRootPart")
        if not hrp then return end

        local up = TweenService:Create(
            hrp,
            TweenInfo.new(0.15, Enum.EasingStyle.Quad),
            {CFrame = hrp.CFrame + Vector3.new(0,4,0)}
        )

        local down = TweenService:Create(
            hrp,
            TweenInfo.new(0.15, Enum.EasingStyle.Quad),
            {CFrame = hrp.CFrame}
        )

        up:Play()
        up.Completed:Wait()
        down:Play()
    end
})

--// ================= ESP =================
local function clearESP()
    for _,v in pairs(espObjects) do
        if v then v:Destroy() end
    end
    espObjects = {}
end

local function createESP(plr)
    if plr == player then return end
    local char = plr.Character
    if not char then return end

    local highlight = Instance.new("Highlight")
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.Parent = char

    espObjects[plr] = highlight
end

folder:AddToggle({
    text = "ESP",
    callback = function(v)
        espEnabled = v
        clearESP()

        if v then
            for _,plr in ipairs(Players:GetPlayers()) do
                createESP(plr)
            end
        end
    end
})

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        if espEnabled then
            task.wait(1)
            createESP(plr)
        end
    end)
end)

--// Init
library:Init()
