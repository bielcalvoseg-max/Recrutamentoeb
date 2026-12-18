-- ============================================================
-- LOADER — EB DO CAXIAS
-- Funciona em PC e Mobile (executores com loadstring + HttpGet)
-- ============================================================

-- URL do script principal (edite se o nome do arquivo for outro)
local URL = "https://raw.githubusercontent.com/bielcalvoseg-max/Recrutamentoeb/refs/heads/main/Script.lua"

local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local IS_MOBILE = UIS.TouchEnabled and not UIS.KeyboardEnabled

print("[Loader] Plataforma:", IS_MOBILE and "Mobile" or "PC")

-- ============================================================
-- LOADING UI (funciona em PC e Mobile)
-- ============================================================
local parent = (gethui and gethui()) or game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local old = parent:FindFirstChild("EBLoader")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "EBLoader"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local bg = Instance.new("Frame", gui)
bg.Size = UDim2.new(1, 0, 1, 0)
bg.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
bg.BorderSizePixel = 0

local box = Instance.new("Frame", bg)
box.Size = IS_MOBILE and UDim2.new(0, 280, 0, 140) or UDim2.new(0, 360, 0, 160)
box.Position = UDim2.new(0.5, 0, 0.5, 0)
box.AnchorPoint = Vector2.new(0.5, 0.5)
box.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
box.BorderSizePixel = 0

Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", box)
stroke.Color = Color3.fromRGB(96, 165, 250)
stroke.Thickness = 1.5

local title = Instance.new("TextLabel", box)
title.Size = UDim2.new(1, 0, 0, 40)
title.Position = UDim2.new(0, 0, 0, 10)
title.BackgroundTransparency = 1
title.Text = "EB DO CAXIAS"
title.TextColor3 = Color3.fromRGB(232, 232, 242)
title.Font = Enum.Font.GothamBold
title.TextSize = IS_MOBILE and 20 or 24

local sub = Instance.new("TextLabel", box)
sub.Size = UDim2.new(1, 0, 0, 20)
sub.Position = UDim2.new(0, 0, 0, 46)
sub.BackgroundTransparency = 1
sub.Text = "Carregando painel..."
sub.TextColor3 = Color3.fromRGB(150, 150, 170)
sub.Font = Enum.Font.Gotham
sub.TextSize = 12

local barBg = Instance.new("Frame", box)
barBg.Size = UDim2.new(1, -40, 0, 8)
barBg.Position = UDim2.new(0, 20, 1, -40)
barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
barBg.BorderSizePixel = 0
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local bar = Instance.new("Frame", barBg)
bar.Size = UDim2.new(0, 0, 1, 0)
bar.BackgroundColor3 = Color3.fromRGB(96, 165, 250)
bar.BorderSizePixel = 0
Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

local status = Instance.new("TextLabel", box)
status.Size = UDim2.new(1, -40, 0, 20)
status.Position = UDim2.new(0, 20, 1, -28)
status.BackgroundTransparency = 1
status.Text = "Iniciando..."
status.TextColor3 = Color3.fromRGB(150, 150, 170)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left

local function setProgress(p, txt)
    pcall(function()
        Tween:Create(bar, TweenInfo.new(0.25), {Size = UDim2.new(p, 0, 1, 0)}):Play()
        if txt then status.Text = txt end
    end)
end

local function cleanup()
    task.wait(0.4)
    pcall(function() gui:Destroy() end)
end

-- ============================================================
-- FETCH + EXECUTE
-- ============================================================
setProgress(0.15, "Conectando ao servidor...")
task.wait(0.3)

local ok, response = pcall(function()
    return game:HttpGet(URL, true)
end)

if not ok or not response or #response < 50 then
    setProgress(1, "Erro ao baixar o script")
    sub.Text = "Verifique a URL ou a internet"
    task.wait(3)
    cleanup()
    warn("[Loader] Falha ao baixar: " .. tostring(response))
    return
end

setProgress(0.45, "Script baixado. Preparando...")
task.wait(0.3)

local fn, compileErr = loadstring(response)
if not fn then
    setProgress(1, "Erro ao compilar")
    sub.Text = tostring(compileErr)
    task.wait(3)
    cleanup()
    warn("[Loader] Erro de compilação: " .. tostring(compileErr))
    return
end

setProgress(0.75, "Iniciando painel...")
task.wait(0.3)

local execOk, execErr = pcall(fn)
if not execOk then
    setProgress(1, "Erro na execução")
    sub.Text = tostring(execErr)
    task.wait(3)
    cleanup()
    warn("[Loader] Erro de execução: " .. tostring(execErr))
    return
end

setProgress(1, "Carregado!")
task.wait(0.5)
cleanup()

print("[Loader] EB do Caxias carregado. MinimizeKey: RightShift")
