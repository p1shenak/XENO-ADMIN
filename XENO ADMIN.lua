--[[
    XENO ULTIMATE ADMIN v2.5 // PRISON LIFE
    - Глобальный чат-аннонс (с вводом текста)
    - Исправленный Kill All (через ShootEvent)
    - Работающий Crash Server (Item Spam)
    - Картинка Xeno (ID: 11318961749)
]]

local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RS = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local pg = LP:WaitForChild("PlayerGui")

-- Очистка старых версий
if pg:FindFirstChild("Xeno_V2_5") then pg.Xeno_V2_5:Destroy() end

--------------------------------------------------
-- [ 1. ЛОГИКА ФУНКЦИЙ ]
--------------------------------------------------

-- Убить всех (Требуется оружие в руках)
local function KillAll()
    local char = LP.Character
    local gun = char:FindFirstChildOfClass("Tool") or LP.Backpack:FindFirstChild("AK-47") or LP.Backpack:FindFirstChild("Remington 870")
    
    if not gun then 
        warn("Сначала возьмите оружие (кнопка GET GUNS)!") 
        return 
    end

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("Head") then
            local args = {
                [1] = {
                    [1] = {
                        ["RayObject"] = Ray.new(Vector3.new(), Vector3.new()), 
                        ["Distance"] = 0, 
                        ["CFrame"] = v.Character.Head.CFrame, 
                        ["Hit"] = v.Character.Head
                    }
                },
                [2] = gun
            }
            ReplicatedStorage.ShootEvent:FireServer(unpack(args))
        end
    end
end

-- Краш сервера
local function CrashServer()
    _G.Crashing = not _G.Crashing
    task.spawn(function()
        while _G.Crashing do
            for i = 1, 100 do
                -- Спам запросом на получение пистолета M9
                workspace.Remote.ItemHandler:InvokeServer(workspace.Prison_ITEMS.giver["M9"].ITEMPICKUP)
            end
            task.wait()
        end
    end)
end

--------------------------------------------------
-- [ 2. ИНТЕРФЕЙС ]
--------------------------------------------------

local sg = Instance.new("ScreenGui", pg); sg.Name = "Xeno_V2_5"; sg.ResetOnSpawn = false
local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 350, 0, 420); main.Position = UDim2.new(0.5, -175, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(20, 10, 35); main.Active = true; main.Draggable = true
Instance.new("UICorner", main)
Instance.new("UIStroke", main).Color = Color3.fromRGB(120, 60, 255)

-- Картинка Xeno
local imgHolder = Instance.new("Frame", main)
imgHolder.Size = UDim2.new(0, 100, 0, 100); imgHolder.Position = UDim2.new(1, 10, 0, 0)
imgHolder.BackgroundColor3 = Color3.fromRGB(20, 10, 35); Instance.new("UICorner", imgHolder)
Instance.new("UIStroke", imgHolder).Color = Color3.fromRGB(120, 60, 255)

local img = Instance.new("ImageLabel", imgHolder)
img.Size = UDim2.new(0.9, 0, 0.9, 0); img.Position = UDim2.new(0.05, 0, 0.05, 0)
img.BackgroundTransparency = 1; img.Image = "rbxassetid://11318961749"; img.ScaleType = Enum.ScaleType.Fit

local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 50); title.Text = "XENO GLOBAL ADMIN V2.5"; title.TextColor3 = Color3.new(1,1,1)
title.Font = "GothamBold"; title.TextSize = 18; title.BackgroundTransparency = 1

-- СЕКЦИЯ ANNOUNCE
local announceInput = Instance.new("TextBox", main)
announceInput.Size = UDim2.new(0.9, 0, 0, 40); announceInput.Position = UDim2.new(0.05, 0, 0, 60)
announceInput.PlaceholderText = "Введите текст для всех..."; announceInput.Text = ""
announceInput.BackgroundColor3 = Color3.fromRGB(35, 20, 60); announceInput.TextColor3 = Color3.new(1,1,1)
announceInput.Font = "Gotham"; announceInput.TextSize = 14; Instance.new("UICorner", announceInput)

local sendBtn = Instance.new("TextButton", main)
sendBtn.Size = UDim2.new(0.9, 0, 0, 35); sendBtn.Position = UDim2.new(0.05, 0, 0, 105)
sendBtn.Text = "ОТПРАВИТЬ ОБЪЯВЛЕНИЕ"; sendBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 255)
sendBtn.TextColor3 = Color3.new(1,1,1); sendBtn.Font = "GothamBold"; Instance.new("UICorner", sendBtn)

sendBtn.MouseButton1Click:Connect(function()
    if announceInput.Text ~= "" then
        local msg = " [XENO]: " .. announceInput.Text
        ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All")
        announceInput.Text = "" -- Очистка после отправки
    end
end)

-- КНОПКИ ФУНКЦИЙ
local function AddBtn(txt, func, pos)
    local b = Instance.new("TextButton", main)
    b.Size = UDim2.new(0.9, 0, 0, 40); b.Position = UDim2.new(0.05, 0, 0, pos)
    b.Text = txt; b.BackgroundColor3 = Color3.fromRGB(45, 30, 75); b.TextColor3 = Color3.new(1,1,1)
    b.Font = "GothamSemibold"; Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(func)
end

AddBtn("KILL ALL (НУЖНО ОРУЖИЕ)", KillAll, 160)
AddBtn("BRING ALL (ТП ВСЕХ К СЕБЕ)", function()
    local myCFrame = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") and LP.Character.HumanoidRootPart.CFrame
    if not myCFrame then return end
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LP and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            v.Character.HumanoidRootPart.CFrame = myCFrame
        end
    end
end, 210)

AddBtn("CRASH SERVER (ITEM SPAM)", CrashServer, 260)
AddBtn("GET GUNS (AK-47 + M9)", function()
    workspace.Remote.ItemHandler:InvokeServer(workspace.Prison_ITEMS.giver["AK-47"].ITEMPICKUP)
    workspace.Remote.ItemHandler:InvokeServer(workspace.Prison_ITEMS.giver["M9"].ITEMPICKUP)
end, 310)

AddBtn("LOOP KILL (УБИВАТЬ ПРИ СПАВНЕ)", function()
    _G.LoopKill = not _G.LoopKill
    task.spawn(function()
        while _G.LoopKill do
            KillAll()
            task.wait(1)
        end
    end)
end, 360)

-- Управление видимостью (Insert)
UIS.InputBegan:Connect(function(key, chat)
    if not chat and key.KeyCode == Enum.KeyCode.Insert then
        sg.Enabled = not sg.Enabled
    end
end)

print("Xeno Admin v2.5 Loaded. Press Insert to Toggle.")
