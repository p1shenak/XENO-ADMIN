--[[
    XENO ADMIN V3.1 // REBORN
    - FIXED: TextChatService Support (No more 'not a valid member' error)
    - FIXED: Secure Item Pickup (Get Guns)
    - FIXED: Super Overload Crash
    - IMAGE ID: 11318961749
]]

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RS = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local UIS = game:GetService("UserInputService")
local pg = LP:WaitForChild("PlayerGui")

-- Удаление старых копий
if pg:FindFirstChild("Xeno_V3_1") then pg.Xeno_V2_5:Destroy() end

--------------------------------------------------
-- [ 1. ЯДРО ФУНКЦИЙ ]
--------------------------------------------------

-- Глобальный аннонс (Авто-детект системы чата)
local function SendXenoMessage(text)
    local formatted = "[XENO]: " .. text
    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        local channel = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
        if channel then 
            channel:SendAsync(formatted) 
        end
    else
        local remote = ReplicatedStorage:FindFirstChild("SayMessageRequest", true)
        if remote then
            remote:FireServer(formatted, "All")
        end
    end
end

-- Выдача оружия (Обход проверки ItemHandler)
local function GetGuns()
    local handler = workspace:FindFirstChild("Remote") and workspace.Remote:FindFirstChild("ItemHandler")
    if handler then
        local items = {"AK-47", "Remington 870", "M9"}
        for _, name in pairs(items) do
            local giver = workspace.Prison_ITEMS.giver:FindFirstChild(name)
            if giver then
                handler:InvokeServer(giver.ITEMPICKUP)
            end
        end
    end
end

-- Краш сервера (Метод перегрузки пакетов)
local function CrashServer()
    _G.Crashing = not _G.Crashing
    task.spawn(function()
        while _G.Crashing do
            for i = 1, 100 do
                -- Комбинированный спам
                ReplicatedStorage.MainEvent:FireServer("SetTeam", "Neutral")
                local m9 = workspace.Prison_ITEMS.giver:FindFirstChild("M9")
                if m9 then
                    workspace.Remote.ItemHandler:InvokeServer(m9.ITEMPICKUP)
                end
            end
            task.wait(0.05)
        end
    end)
end

--------------------------------------------------
-- [ 2. ИНТЕРФЕЙС ]
--------------------------------------------------

local sg = Instance.new("ScreenGui", pg); sg.Name = "Xeno_V3_1"; sg.ResetOnSpawn = false
local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 350, 0, 420); main.Position = UDim2.new(0.5, -175, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(15, 5, 30); main.Active = true; main.Draggable = true
Instance.new("UICorner", main)
Instance.new("UIStroke", main).Color = Color3.fromRGB(130, 70, 255)

-- Картинка Xeno
local imgFrame = Instance.new("Frame", main)
imgFrame.Size = UDim2.new(0, 90, 0, 90); imgFrame.Position = UDim2.new(1, 10, 0, 0)
imgFrame.BackgroundColor3 = Color3.fromRGB(15, 5, 30); Instance.new("UICorner", imgFrame)
Instance.new("UIStroke", imgFrame).Color = Color3.fromRGB(130, 70, 255)

local img = Instance.new("ImageLabel", imgFrame)
img.Size = UDim2.new(1, 0, 1, 0); img.BackgroundTransparency = 1
img.Image = "rbxassetid://11318961749"; img.ScaleType = Enum.ScaleType.Fit

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 50); title.Text = "XENO GLOBAL V3.1"; title.TextColor3 = Color3.new(1,1,1)
title.Font = "GothamBold"; title.TextSize = 18; title.BackgroundTransparency = 1

-- Ввод для Announce
local input = Instance.new("TextBox", main)
input.Size = UDim2.new(0.9, 0, 0, 45); input.Position = UDim2.new(0.05, 0, 0, 60)
input.PlaceholderText = "Введите сообщение..."; input.Text = ""
input.BackgroundColor3 = Color3.fromRGB(30, 20, 50); input.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", input)

local send = Instance.new("TextButton", main)
send.Size = UDim2.new(0.9, 0, 0, 35); send.Position = UDim2.new(0.05, 0, 0, 110)
send.Text = "ОТПРАВИТЬ ANNOUNCE"; send.BackgroundColor3 = Color3.fromRGB(130, 70, 255)
send.TextColor3 = Color3.new(1,1,1); send.Font = "GothamBold"; Instance.new("UICorner", send)

send.MouseButton1Click:Connect(function()
    if input.Text ~= "" then SendXenoMessage(input.Text); input.Text = "" end
end)

-- Кнопки действий
local function AddControl(txt, func, pos)
    local b = Instance.new("TextButton", main)
    b.Size = UDim2.new(0.9, 0, 0, 40); b.Position = UDim2.new(0.05, 0, 0, pos)
    b.Text = txt; b.BackgroundColor3 = Color3.fromRGB(40, 30, 70); b.TextColor3 = Color3.new(1,1,1)
    b.Font = "GothamSemibold"; Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(func)
end

AddControl("GET ALL GUNS", GetGuns, 165)
AddControl("KILL ALL (NEED GUN)", function()
    local gun = LP.Character:FindFirstChildOfClass("Tool")
    if not gun then warn("Возьмите оружие!") return end
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("Head") then
            ReplicatedStorage.ShootEvent:FireServer({{["RayObject"] = Ray.new(Vector3.new(), Vector3.new()), ["Distance"] = 0, ["CFrame"] = v.Character.Head.CFrame, ["Hit"] = v.Character.Head}}, gun)
        end
    end
end, 215)
AddControl("BRING ALL (TP TO ME)", function()
    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            v.Character.HumanoidRootPart.CFrame = root.CFrame
        end
    end
end, 265)
AddControl("CRASH SERVER", CrashServer, 315)
AddControl("LOOP KILL (TOGGLE)", function()
    _G.Loop = not _G.Loop
    task.spawn(function()
        while _G.Loop do
            local gun = LP.Character:FindFirstChildOfClass("Tool")
            if gun then
                for _, v in pairs(Players:GetPlayers()) do
                    if v ~= LP and v.Character and v.Character:FindFirstChild("Head") then
                        ReplicatedStorage.ShootEvent:FireServer({{["RayObject"] = Ray.new(Vector3.new(), Vector3.new()), ["Distance"] = 0, ["CFrame"] = v.Character.Head.CFrame, ["Hit"] = v.Character.Head}}, gun)
                    end
                end
            end
            task.wait(1.5)
        end
    end)
end, 365)

-- Скрыть/Показать на Insert
UIS.InputBegan:Connect(function(k, m)
    if not m and k.KeyCode == Enum.KeyCode.Insert then sg.Enabled = not sg.Enabled end
end)
