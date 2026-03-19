--// SERVICES
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local PlaceID = game.PlaceId

--// GUI
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "UltraHopUI"

local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 130, 0, 50)
Frame.Position = UDim2.new(1, -140, 0, 10)
Frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
Frame.BorderSizePixel = 0

local ToggleBtn = Instance.new("TextButton", Frame)
ToggleBtn.Size = UDim2.new(1, -10, 1, -10)
ToggleBtn.Position = UDim2.new(0, 5, 0, 5)
ToggleBtn.Text = "Hop: OFF"
ToggleBtn.TextColor3 = Color3.new(1,1,1)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(45,45,45)
ToggleBtn.TextScaled = true

--// SYSTEM
local HopEnabled = false
local TriedServers = {}

-- ดึง server ใหม่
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

-- Hop เร็วพิเศษ
local function UltraHop()
    while HopEnabled do
        local servers = GetServers()

        for _,v in ipairs(servers) do
            if not HopEnabled then break end

            if v.playing < v.maxPlayers and not TriedServers[v.id] then
                TriedServers[v.id] = true

                pcall(function()
                    TeleportService:TeleportToPlaceInstance(PlaceID, v.id, player)
                end)

                task.wait(0.2) -- ⚡ เร็วพิเศษ (0.2 วิ)
            end
        end

        task.wait(0.1) -- กันค้าง / รีโหลด list
    end
end

--// TOGGLE
ToggleBtn.MouseButton1Click:Connect(function()
    HopEnabled = not HopEnabled
    ToggleBtn.Text = HopEnabled and "Hop: ON" or "Hop: OFF"

    if HopEnabled then
        TriedServers = {}
        task.spawn(UltraHop)
    end
end)
