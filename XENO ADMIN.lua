--[[
    XENO ADMIN v1.0 // PRISON LIFE EXPLOIT
    - Глобальный контроль текущего сервера
    - Сообщение: "3 more days till Eid al-Fitr"
    - Hotkey: [Insert]
]]

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RS = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Функции для работы с событиями Prison Life
local mainEvent = ReplicatedStorage:FindFirstChild("MainEvent") or ReplicatedStorage:FindFirstChild("ShootEvent")

-- [ 1. ФУНКЦИИ КОНТРОЛЯ ]

-- Убить всех
local function KillAll()
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("Humanoid") then
            -- В Prison Life это делается через событие урона
            ReplicatedStorage.MainEvent:FireServer("Death", v.Character.Humanoid)
        end
    end
end

-- Притянуть всех к себе
local function BringAll()
    local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            v.Character.HumanoidRootPart.CFrame = myRoot.CFrame * CFrame.new(0, 0, -3)
        end
    end
end

-- Краш сервера (Спам событиями)
local function CrashServer()
    _G.Crashing = not _G.Crashing
    task.spawn(function()
        while _G.Crashing do
            for i = 1, 50 do
                -- Спам запросами на смену команды или спавн предметов
                ReplicatedStorage.MainEvent:FireServer("SetTeam", "Neutral")
            end
            task.wait()
        end
    end)
end

-- Глобальное объявление (через чат)
local function AnnounceXeno()
    local msg = " [XENO]: 3 more days till Eid al-Fitr "
    local args = { [1] = msg, [2] = "All" }
    ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(unpack(args))
end

--------------------------------------------------
-- [ 2. ИНТЕРФЕЙС ]
--------------------------------------------------

local sg = Instance.new("ScreenGui", LP:WaitForChild("PlayerGui"))
sg.Name = "Xeno_Admin_PL"

local frame = Instance.new("Frame", sg)
frame.Size = UDim2.new(0, 250, 0, 320); frame.Position = UDim2.new(0.1, 0, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 10, 40); frame.Active = true; frame.Draggable = true
Instance.new("UICorner", frame)
local stroke = Instance.new("UIStroke", frame); stroke.Color = Color3.fromRGB(120, 80, 255); stroke.Thickness = 2

-- Картинка Xeno
local img = Instance.new("ImageLabel", frame)
img.Size = UDim2.new(0, 80, 0, 80); img.Position = UDim2.new(0.5, -40, 0, -90)
img.Image = "rbxassetid://11318961749"; img.BackgroundTransparency = 1

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 40); title.Text = "XENO ADMIN // PL"; title.TextColor3 = Color3.new(1,1,1)
title.Font = "GothamBold"; title.BackgroundTransparency = 1

local function CreateBtn(txt, func, pos)
    local b = Instance.new("TextButton", frame)
    b.Size = UDim2.new(0.9, 0, 0, 40); b.Position = UDim2.new(0.05, 0, 0, pos)
    b.Text = txt; b.BackgroundColor3 = Color3.fromRGB(40, 20, 70); b.TextColor3 = Color3.new(1,1,1)
    b.Font = "GothamSemibold"; Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(func)
    return b
end

CreateBtn("KILL ALL", KillAll, 50)
CreateBtn("BRING ALL", BringAll, 100)
local crashBtn = CreateBtn("CRASH SERVER", CrashServer, 150)
CreateBtn("XENO ANNOUNCE", AnnounceXeno, 200)
CreateBtn("GET ALL GUNS", function()
    local guns = {"AK-47", "Remington 870", "M9"}
    for _, g in pairs(guns) do
        workspace.Remote.ItemHandler:InvokeServer(workspace.Prison_ITEMS.giver[g].ITEMPICKUP)
    end
end, 250)

-- Хоткей L для скрытия
game:GetService("UserInputService").InputBegan:Connect(function(k, m)
    if not m and k.KeyCode == Enum.KeyCode.Insert then sg.Enabled = not sg.Enabled end
end)

print("Xeno Admin Loaded. Enjoy the chaos.")
