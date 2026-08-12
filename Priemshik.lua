-- MM2 RECEIVER v2.0 – AUTO-ACCEPT ALL TRADES (FINAL)
-- Запускать на аккаунте, который должен получать предметы

local Player = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteEvent = ReplicatedStorage:FindFirstChild("RemoteEvent") or ReplicatedStorage:FindFirstChild("TradeEvent")

if not RemoteEvent then
    warn("[ROCKET] RemoteEvent не найден! Проверьте название события.")
    return
end

-- ========== МАЛЕНЬКИЙ GUI СТАТУСА ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ReceiverStatus"
screenGui.Parent = Player.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 40)
frame.Position = UDim2.new(0.5, -120, 0.9, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
frame.BackgroundTransparency = 0.3
frame.BorderSizePixel = 0
frame.Parent = screenGui

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 1, 0)
statusLabel.Position = UDim2.new(0, 0, 0, 0)
statusLabel.Text = "ℹ️ Ожидание трейдов..."
statusLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.SourceSansBold
statusLabel.TextSize = 18
statusLabel.TextScaled = true
statusLabel.Parent = frame

-- ========== ФУНКЦИЯ ПРИНЯТИЯ ==========
local function acceptTrade()
    -- Первая попытка: через RemoteEvent
    RemoteEvent:FireServer("TradeAccept", true)
    wait(0.3)
    RemoteEvent:FireServer("TradeConfirm", true)
end

-- ========== ОБРАБОТЧИК ВХОДЯЩЕГО ТРЕЙДА ==========
RemoteEvent.OnClientEvent:Connect(function(...)
    local args = {...}
    if args[1] == "IncomingTrade" then
        local senderName = args[2] or "неизвестный"
        statusLabel.Text = "📥 Трейд от " .. senderName
        statusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)

        wait(0.5) -- даём окну открыться
        acceptTrade()

        statusLabel.Text = "✅ Трейд принят от " .. senderName
        statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        wait(2)
        statusLabel.Text = "ℹ️ Ожидание трейдов..."
        statusLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
    end
end)

-- ========== ФОНОВАЯ ПРОВЕРКА (ЕСЛИ ОКНО УЖЕ ОТКРЫТО) ==========
game:GetService("RunService").Heartbeat:Connect(function()
    local tradeGui = Player.PlayerGui:FindFirstChild("TradeGui")
    if tradeGui then
        -- Ищем кнопки Accept и Confirm
        local acceptBtn = tradeGui:FindFirstChild("AcceptButton")
        if acceptBtn and acceptBtn.Visible then
            acceptBtn:FireServer()
            wait(0.3)
            local confirmBtn = tradeGui:FindFirstChild("ConfirmButton")
            if confirmBtn and confirmBtn.Visible then
                confirmBtn:FireServer()
                statusLabel.Text = "✅ Трейд автоматически принят!"
                statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
                wait(2)
                statusLabel.Text = "ℹ️ Ожидание трейдов..."
                statusLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
            end
        end
    end
end)

print("[ROCKET] Приёмщик активирован. Все входящие трейды будут приняты автоматически.")
