-- Удаляем всё старое перед запуском
for _, v in pairs(game.CoreGui:GetChildren()) do
    if v.Name == "WordSolver_FINAL_FIX" then v:Destroy() end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WordSolver_FINAL_FIX"
ScreenGui.Parent = game.CoreGui
ScreenGui.DisplayOrder = 9999

local Main = Instance.new("Frame")
Main.Name = "Container"
Main.Parent = ScreenGui
Main.Size = UDim2.new(0, 280, 0, 420)
Main.Position = UDim2.new(0.5, -140, 0.5, -210)
Main.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Main.BorderSizePixel = 2
Main.BorderColor3 = Color3.fromRGB(255, 255, 255)
Main.Active = true
Main.Draggable = true -- Можно таскать за фон

-- КНОПКА ЗАКРЫТИЯ (КРАСНАЯ)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "Close"
CloseBtn.Parent = Main
CloseBtn.Size = UDim2.new(0, 40, 0, 40)
CloseBtn.Position = UDim2.new(1, -40, 0, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.new(1, 1, 1)
CloseBtn.TextSize = 20
CloseBtn.ZIndex = 10
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- ЗАГОЛОВОК
local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1, -40, 0, 40)
Title.Text = "WORD SOLVER V8"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Title.TextSize = 18

-- Функция создания полей (упрощенная)
local function MakeInput(y, label, placeholder)
    local lbl = Instance.new("TextLabel", Main)
    lbl.Text = label
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.Position = UDim2.new(0, 0, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.new(1, 1, 0)
    lbl.TextSize = 14

    local box = Instance.new("TextBox", Main)
    box.Size = UDim2.new(0.9, 0, 0, 40)
    box.Position = UDim2.new(0.05, 0, 0, y + 20)
    box.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.Text = ""
    box.PlaceholderText = placeholder
    box.TextSize = 16
    box.ClearTextOnFocus = false
    box.ZIndex = 5
    return box
end

local MaskInp = MakeInput(50, "МАСКА (напр. _A_P):", "___")
local HasInp = MakeInput(120, "ЕСТЬ БУКВЫ:", "abc")
local NoInp = MakeInput(190, "НЕТ БУКВ:", "xyz")
local LenInp = MakeInput(260, "ДЛИНА:", "4")

local Result = Instance.new("TextLabel", Main)
Result.Size = UDim2.new(0.9, 0, 0, 80)
Result.Position = UDim2.new(0.05, 0, 0, 330)
Result.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Result.TextColor3 = Color3.new(0, 1, 0)
Result.Text = "Загрузка слов..."
Result.TextSize = 16
Result.TextWrapped = true

-- ЛОГИКА
local words = {}
task.spawn(function()
    local s, d = pcall(function() 
        return game:HttpGet("https://raw.githubusercontent.com/first20hours/google-10000-english/master/google-10000-english-usa-no-swears.txt") 
    end)
    if s then
        for w in d:gmatch("%S+") do table.insert(words, w:lower()) end
        Result.Text = "мой тгк @vlex_bab"
    else
        Result.Text = "ОШИБКА СЕТИ"
    end
end)

local function Update()
    local mask = MaskInp.Text:lower()
    local has = HasInp.Text:lower()
    local bad = NoInp.Text:lower()
    local len = tonumber(LenInp.Text) or #mask
    
    local function count(s)
        local t = {}
        for i=1,#s do local c=s:sub(i,i) if c~="_" and c~=" " then t[c]=(t[c] or 0)+1 end end
        return t
    end

    local req = count(mask .. has)
    local found = {}

    for _, w in pairs(words) do
        if len > 0 and #w ~= len then continue end
        local ok = true
        local wCount = count(w)

        if #mask > 0 then
            for i=1,#mask do
                local m = mask:sub(i,i)
                if m ~= "_" and m ~= " " and m ~= w:sub(i,i) then ok = false break end
            end
        end
        if ok then
            for char, num in pairs(req) do
                if (wCount[char] or 0) < num then ok = false break end
            end
        end
        if ok and #bad > 0 then
            for i=1,#bad do
                local b = bad:sub(i,i)
                local limit = req[b] or 0
                if (wCount[b] or 0) > limit then ok = false break end
            end
        end
        if ok then table.insert(found, w) end
    end

    if #found > 0 then
        local t = ""
        for i=1, math.min(4, #found) do t = t .. i .. "." .. found[i]:upper() .. " " end
        Result.Text = t
    else
        Result.Text = "НЕТ ВАРИАНТОВ"
    end
end

MaskInp:GetPropertyChangedSignal("Text"):Connect(Update)
HasInp:GetPropertyChangedSignal("Text"):Connect(Update)
NoInp:GetPropertyChangedSignal("Text"):Connect(Update)
LenInp:GetPropertyChangedSignal("Text"):Connect(Update)
