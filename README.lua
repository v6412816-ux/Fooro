-- Причина кика: "Технические работы. Эвент отменяется."
-- Загружает Chilli.lua

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TimeCheckGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 320, 0, 100)
frame.Position = UDim2.new(0.5, -160, 0.5, -50)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -20, 1, -20)
label.Position = UDim2.new(0, 10, 0, 10)
label.BackgroundTransparency = 1
label.Text = "Подождите, проверка..."
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextScaled = true
label.Font = Enum.Font.GothamBold
label.Parent = frame

local function getEuropeTime()
    local now = os.time()
    local utc = os.date("!*t", now)
    local year, month, day, hour, minute, second = utc.year, utc.month, utc.day, utc.hour, utc.min, utc.sec

    local isSummer = false
    if month > 3 and month < 10 then
        isSummer = true
    elseif month == 3 then
        local lastSunday = 31
        for d = 31, 25, -1 do
            local t = os.date("!*t", os.time({year=year, month=3, day=d, hour=12}))
            if t.wday == 1 then lastSunday = d; break end
        end
        if day > lastSunday then isSummer = true end
        if day == lastSunday and hour >= 1 then isSummer = true end
    elseif month == 10 then
        local lastSunday = 31
        for d = 31, 25, -1 do
            local t = os.date("!*t", os.time({year=year, month=10, day=d, hour=12}))
            if t.wday == 1 then lastSunday = d; break end
        end
        if day < lastSunday then isSummer = true end
        if day == lastSunday and hour < 1 then isSummer = true end
    end

    local offset = isSummer and 2 or 1
    local europeHour = (utc.hour + offset) % 24
    return europeHour, minute, second
end

local function isBlocked()
    local h = getEuropeTime()
    return h == 16
end

local function kickLoop()
    label.Text = "ERROR: Технические работы\nЭвент отменяется"
    label.TextColor3 = Color3.fromRGB(255, 80, 80)
    task.wait(0.5)
    while isBlocked() do
        pcall(function()
            player:Kick("Технические работы. Эвент отменяется.")
        end)
        task.wait(0.5)
    end
    print("[TimeCheck] 17:00 наступило — блокировка снята")
end

local function watchForever()
    while true do
        local h, m, s = getEuropeTime()
        print(string.format("[TimeCheck] Europe time: %02d:%02d:%02d", h, m, s))
        if h == 16 then
            kickLoop()
        end
        task.wait(1)
    end
end

task.wait(0.5)

local h, m, s = getEuropeTime()
print(string.format("[TimeCheck] Старт. Europe time: %02d:%02d:%02d", h, m, s))

if isBlocked() then
    kickLoop()
end

label.Text = "Проверка пройдена! Загрузка..."
task.wait(0.5)
screenGui:Destroy()

task.spawn(watchForever)

loadstring(game:HttpGet("https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"))()
