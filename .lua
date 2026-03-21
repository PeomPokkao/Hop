--// SERVICES
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local PlaceID = game.PlaceId

repeat task.wait() until game:IsLoaded()

if game.Players.LocalPlayer.Team == nil then
    local args = {
        [1] = "Marines"
    }

    game:GetService("ReplicatedStorage")
        :WaitForChild("Remotes")
        :WaitForChild("CommF_")
        :InvokeServer(unpack(args))
end

--// GUI
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "IdleHopUI"

local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 170, 0, 80)
Frame.Position = UDim2.new(1, -180, 0, 10)
Frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
Frame.BorderSizePixel = 0

local ToggleBtn = Instance.new("TextButton", Frame)
ToggleBtn.Size = UDim2.new(1, -10, 0, 30)
ToggleBtn.Position = UDim2.new(0, 5, 0, 5)
ToggleBtn.Text = "IdleHop: ON"
ToggleBtn.TextColor3 = Color3.new(1,1,1)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
ToggleBtn.TextScaled = true

local TimeLabel = Instance.new("TextLabel", Frame)
TimeLabel.Size = UDim2.new(1, -10, 0, 30)
TimeLabel.Position = UDim2.new(0, 5, 0, 40)
TimeLabel.Text = "Idle: 0 / 90"
TimeLabel.TextColor3 = Color3.new(0,1,0) -- เริ่มเขียว
TimeLabel.BackgroundTransparency = 1
TimeLabel.TextScaled = true

--// SETTINGS
local IdleTime = 90
local WarnTime = 80 -- 🔔 เตือนก่อน hop
local CheckInterval = 1

--// SYSTEM
local Enabled = true
local LastPosition = nil
local IdleCounter = 0
local TriedServers = {}
local Warned = false

-- ดึง server
local function GetServers()
    local success, result = pcall(function()
        return HttpService:JSONDecode(
            game:HttpGet("https://games.roblox.com/v1/games/"..PlaceID.."/servers/Public?sortOrder=Asc&limit=100")
        )
    end)

    if success and result and result.data then
        return result.data
    end

    return {}
end

-- Hop รัว
local function UltraHop()
    while Enabled do
        local servers = GetServers()

        for _,v in ipairs(servers) do
            if not Enabled then break end

            if v.playing < v.maxPlayers and not TriedServers[v.id] then
                TriedServers[v.id] = true

                pcall(function()
                    TeleportService:TeleportToPlaceInstance(PlaceID, v.id, player)
                end)

                task.wait(0.2)
            end
        end

        task.wait(0.1)
    end
end

-- แจ้งเตือน
local function Notify(text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "IdleHop",
            Text = text,
            Duration = 3
        })
    end)
end

-- ตรวจจับยืนนิ่ง + UI
task.spawn(function()
    while task.wait(CheckInterval) do
        if not Enabled then 
            TimeLabel.Text = "Idle: OFF"
            continue 
        end

        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if root then
            local currentPos = root.Position

            if LastPosition then
                local distance = (currentPos - LastPosition).Magnitude

                if distance < 1 then
                    IdleCounter += CheckInterval
                else
                    IdleCounter = 0
                    Warned = false
                end
            end

            LastPosition = currentPos

            -- 🎨 เปลี่ยนสีตามเวลา
            local percent = IdleCounter / IdleTime
            local r = math.clamp(percent * 2, 0, 1)
            local g = math.clamp(2 - percent * 2, 0, 1)
            TimeLabel.TextColor3 = Color3.new(r, g, 0)

            -- อัปเดตข้อความ
            TimeLabel.Text = "Idle: "..IdleCounter.." / "..IdleTime

            -- 🔔 แจ้งเตือนก่อน hop
            if IdleCounter >= WarnTime and not Warned then
                Warned = true
                Notify("ใกล้จะ Hop แล้ว!")
            end

            -- 🚀 เริ่ม Hop
            if IdleCounter >= IdleTime then
                TriedServers = {}
                TimeLabel.Text = "HOPPING..."
                Notify("กำลัง Hop Server!")
                task.spawn(UltraHop)
                break
            end
        end
    end
end)

--// TOGGLE
ToggleBtn.MouseButton1Click:Connect(function()
    Enabled = not Enabled
    ToggleBtn.Text = Enabled and "IdleHop: ON" or "IdleHop: OFF"

    if Enabled then
        IdleCounter = 0
        TriedServers = {}
        Warned = false
    else
        TimeLabel.Text = "Idle: OFF"
    end
end)
