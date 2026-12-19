-- RECRUTAMENTO & TREINAMENTO FÍSICO — EB DO CAXIAS
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local TCS = game:GetService("TextChatService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local DELAY_RULES = 7

local function send(text)
    if type(text) ~= "string" or #text == 0 then return end
    if #text > 200 then text = text:sub(1, 200) end
    if TCS.ChatVersion == Enum.ChatVersion.TextChatService then
        local ch = TCS:FindFirstChild("TextChannels")
        if ch then
            local g = ch:FindFirstChild("RBXGeneral")
            if g then pcall(function() g:SendAsync(text) end) end
        end
    else
        local ev = RS:FindFirstChild("DefaultChatSystemChatEvents")
        if ev then
            local sr = ev:FindFirstChild("SayMessageRequest")
            if sr then pcall(function() sr:FireServer(text, "All") end) end
        end
    end
end

local function hCmd(text)
    send(";h " .. text)
end

local function getMe()
    return player.Name
end

local function copyClipboard(text)
    if setclipboard then
        pcall(function() setclipboard(text) end)
        Rayfield:Notify({Title = "Copiado", Content = text, Duration = 3})
    else
        Rayfield:Notify({Title = "Erro", Content = "Executor sem setclipboard", Duration = 3})
    end
end

local searchable = {}
local function reg(label, text)
    table.insert(searchable, {label = label, text = text})
end

local function addButtons(tab, list)
    for _, c in ipairs(list) do
        tab:CreateButton({
            Name = c[1],
            Callback = function() send(c[2]) end
        })
        reg(c[1], c[2])
    end
end

local function addHButtons(tab, list)
    for _, c in ipairs(list) do
        tab:CreateButton({
            Name = c[1],
            Callback = function() hCmd(c[2]) end
        })
        reg(c[1], ";h " .. c[2])
    end
end

local Window = Rayfield:CreateWindow({
    Name = "EB do Caxias — Painel de Instrução",
    LoadingTitle = "Carregando painel...",
    LoadingSubtitle = "Recrutamento e Treinamento Físico",
    ConfigurationSaving = {Enabled = false},
    KeySystem = false,
    MinimizeKey = Enum.KeyCode.RightShift
})

local RecTab = Window:CreateTab("Recrutamento", 4483362458)
local TreTab = Window:CreateTab("Treinamento Físico", 4483362458)

-- RECRUTAMENTO — BUSCA
RecTab:CreateSection("🔍 Buscar comando")

local searchDropdown

RecTab:CreateInput({
    Name = "Buscar comando",
    PlaceholderText = "Digite (ex: linha verde, regra, fila...)",
    RemoveTextAfterFocusLost = false,
    Callback = function(text)
        if not text or text == "" then
            pcall(function() searchDropdown:Refresh({"(digite acima)"}, "(digite acima)") end)
            return
        end

        local q = text:lower()
        local matches = {}
        for _, c in ipairs(searchable) do
            if c.label:lower():find(q, 1, true) or c.text:lower():find(q, 1, true) then
                table.insert(matches, c.label)
            end
        end

        if #matches == 0 then
            pcall(function() searchDropdown:Refresh({"Nenhum resultado"}, "Nenhum resultado") end)
            Rayfield:Notify({Title = "Busca", Content = "Nada encontrado para: " .. text, Duration = 3})
        elseif #matches == 1 then
            for _, c in ipairs(searchable) do
                if c.label == matches[1] then
                    send(c.text)
                    Rayfield:Notify({Title = "Enviado", Content = matches[1], Duration = 3})
                    break
                end
            end
            pcall(function() searchDropdown:Refresh(matches, matches[1]) end)
        else
            pcall(function() searchDropdown:Refresh(matches, matches[1]) end)
            Rayfield:Notify({Title = "Busca", Content = #matches .. " resultados — escolha no dropdown", Duration = 3})
        end
    end
})

searchDropdown = RecTab:CreateDropdown({
    Name = "Resultados",
    Options = {"(digite acima)"},
    CurrentOption = {"(digite acima)"},
    MultipleOptions = false,
    Callback = function(opt)
        if type(opt) == "table" then opt = opt[1] end
        if not opt or opt == "Nenhum resultado" or opt == "(digite acima)" then return end
        for _, c in ipairs(searchable) do
            if c.label == opt then
                send(c.text)
                return
            end
        end
    end
})

-- RECRUTAMENTO — APRESENTAÇÃO E REGRAS (7s)
local SECAO3 = {
    "Meu nick é " .. getMe() .. " e serei o instrutor responsável pelo recrutamento.",
    "REGRAS:",
    "1ª — Utilizem a gramática corretamente.",
    "2ª — É proibido utilizar violão ou moto durante o recrutamento.",
    "3ª — Respeitem o instrutor, os graduados e os demais recrutas. Ao falar com um superior, utilizem Senhor ou Senhora.",
    "4ª — Não utilizem abreviações. Escrevam todas as palavras por completo.",
    "5ª — Não interrompam o instrutor. Aguardem autorização para falar ou se movimentar.",
}

RecTab:CreateSection("📋 Apresentação e Regras (7s por frase)")

local secIdx = 1
local autoRun = false
local secStatus = RecTab:CreateLabel("Manual: 0/" .. #SECAO3)

local function setStatus(txt)
    pcall(function() secStatus:Set(txt) end)
end

RecTab:CreateButton({
    Name = "▶ Iniciar AUTO (" .. DELAY_RULES .. "s por frase)",
    Callback = function()
        if autoRun then return end
        autoRun = true
        secIdx = 1
        task.spawn(function()
            for i = 1, #SECAO3 do
                if not autoRun then break end
                send(SECAO3[i])
                secIdx = i + 1
                setStatus(string.format("Auto: %d/%d — próxima em %ds", i, #SECAO3, DELAY_RULES))
                task.wait(DELAY_RULES)
            end
            autoRun = false
            setStatus(string.format("Concluído: %d/%d", #SECAO3, #SECAO3))
        end)
    end
})

RecTab:CreateButton({
    Name = "■ Parar AUTO",
    Callback = function()
        autoRun = false
        setStatus(string.format("Parado em: %d/%d", secIdx - 1, #SECAO3))
    end
})

RecTab:CreateButton({
    Name = "✏ Enviar próxima (manual)",
    Callback = function()
        if autoRun then
            setStatus("Pare o AUTO antes.")
            return
        end
        if secIdx > #SECAO3 then secIdx = 1 end
        send(SECAO3[secIdx])
        secIdx = secIdx + 1
        setStatus(string.format("Manual: %d/%d", secIdx - 1, #SECAO3))
    end
})

RecTab:CreateButton({
    Name = "↺ Reiniciar",
    Callback = function()
        autoRun = false
        secIdx = 1
        setStatus("Manual: 0/" .. #SECAO3)
    end
})

reg("Apresentação — Nick do instrutor", SECAO3[1])
for i = 3, #SECAO3 do
    local ruleText = SECAO3[i]
    local clean = ruleText:match("^%d+ª — (.+)$") or ruleText
    reg("Regra " .. (i - 2) .. " — " .. clean, ruleText)
end

-- RECRUTAMENTO — COMANDOS GERAIS
RecTab:CreateSection("🎯 Comandos Gerais")
addButtons(RecTab, {
    { "🚪 Abrir portão — SENTIDO, RECRUTAS!", "SENTIDO, RECRUTAS!" },
    { "🔴 Seguir linha vermelha", "Assim que o portão abrir, sigam pela linha vermelha." },
    { "📋 Fila única (scanner)", "FILA ÚNICA!" },
    { "🚶 Marchem (scanner)", "MARCHEM!" },
    { "🔍 Scanner individual", "A passagem pelo scanner será individual. Somente o recruta que eu tocar deverá passar. Os demais aguardem na fila." },
    { "💬 PPA!", "PPA!" },
    { "📏 STS!", "STS!" },
    { "📏 STS CENTRAL!", ";h STS CENTRAL!" },
    { "🪖 ;h Ao abrir o portão", ";h Ao abrir o portão, continência a mim. STS a direita." },
    { "🚫 ;h Proibido violão/moto/gracinhas", ";h Não vou aceitar o uso de violão, moto, e não vou tolerar gracinhas." },
    { "⚠️ ;h Falar sem permissão (-0,5)", ";h Se falar sem a minha permissão, vai perder 0,5 pontos." },
})

-- RECRUTAMENTO — FRASES RÁPIDAS
RecTab:CreateSection("💬 Frases Rápidas")
addButtons(RecTab, {
    { "Não atrapalhem o recrutamento", "Não atrapalhem o recrutamento." },
    { "Ninguém tem permissão para falar/acompanhar", "Ninguém tem permissão para falar ou acompanhar o recrutamento." },
    { "Aguarde a sua vez", "Aguarde a sua vez." },
    { "Aguarde a autorização", "Aguarde a autorização para falar ou se movimentar." },
    { "Silêncio, por favor", "Silêncio, por favor." },
    { "Fale somente quando autorizado", "Fale somente quando autorizado." },
    { "Mantenham a formação", "Mantenham a formação." },
    { "Sem conversas paralelas", "Sem conversas paralelas." },
    { "Atenção, recrutas", "Atenção, recrutas!" },
    { "Cumpram as ordens", "Cumpram as ordens sem questionar." },
    { "Permissão negada", "Permissão negada." },
    { "Aguarde o comando", "Aguarde o comando do instrutor." },
    { "Movimento apenas com autorização", "Movimento apenas com autorização." },
    { "Recrutas, em silêncio", "Recrutas, em silêncio!" },
})

-- RECRUTAMENTO — PARKOUR
RecTab:CreateSection("🏃 Parkour")
addButtons(RecTab, {
    { "🏃 Vamos para os parkours", "AGORA VAMOS PARA OS PARKOURS!" },
    { "📋 Fila única (parkour)", "FILA ÚNICA!" },
    { "🚶 Marchem (parkour)", "MARCHEM!" },
    { "🟢 Quem eu tocar linha verde", ";h Quem eu tocar linha verde." },
    { "🟢 Ao meu disparo", ";h Ao meu disparo." },
})

-- RECRUTAMENTO — TUTORIAL E ENCERRAMENTO
RecTab:CreateSection("👥 Tutorial do Grupo")
addButtons(RecTab, {
    { "👥 Acompanhem-me até o local", "Acompanhem-me até o local onde explicarei como entrar no grupo." },
})

RecTab:CreateSection("🏁 Encerramento")
addButtons(RecTab, {
    { "🏁 Fim do recrutamento", "O RECRUTAMENTO CHEGOU AO FIM!" },
    { "✅ DISPENSADOS", "DISPENSADOS!" },
})

-- TREINAMENTO FÍSICO — LISTA DE PLAYERS (MULTI-SELEÇÃO)
TreTab:CreateSection("👤 Selecionar candidatos (servidor)")

local selectedPlayers = {}
local playerDropdown

local function getPlayersList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            table.insert(list, p.Name) -- username, não DisplayName
        end
    end
    if #list == 0 then table.insert(list, "Nenhum jogador") end
    return list
end

playerDropdown = TreTab:CreateDropdown({
    Name = "Players no servidor (selecione 1 ou mais)",
    Options = getPlayersList(),
    CurrentOption = {},
    MultipleOptions = true,
    Callback = function(opt)
        if type(opt) == "table" then
            selectedPlayers = opt
        elseif type(opt) == "string" then
            selectedPlayers = {opt}
        else
            selectedPlayers = {}
        end
    end
})

TreTab:CreateButton({
    Name = "🔄 Atualizar lista de players",
    Callback = function()
        local list = getPlayersList()
        local valid = {}
        for _, name in ipairs(selectedPlayers) do
            local stillThere = false
            for _, p in ipairs(list) do
                if p == name then stillThere = true break end
            end
            if stillThere then table.insert(valid, name) end
        end
        selectedPlayers = valid
        pcall(function() playerDropdown:Refresh(list, valid) end)
    end
})

TreTab:CreateButton({
    Name = "📋 Copiar username dos selecionados",
    Callback = function()
        if #selectedPlayers == 0 then
            Rayfield:Notify({Title = "Erro", Content = "Selecione pelo menos 1 player!", Duration = 3})
            return
        end
        local text = table.concat(selectedPlayers, ", ")
        copyClipboard(text)
    end
})

TreTab:CreateButton({
    Name = "📋 Copiar username de TODOS do servidor",
    Callback = function()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then table.insert(list, p.Name) end
        end
        if #list == 0 then
            Rayfield:Notify({Title = "Erro", Content = "Nenhum outro player no servidor", Duration = 3})
            return
        end
        copyClipboard(table.concat(list, ", "))
    end
})

local copySingleDropdown = TreTab:CreateDropdown({
    Name = "Copiar username individual",
    Options = getPlayersList(),
    CurrentOption = {"Selecione..."},
    MultipleOptions = false,
    Callback = function(opt)
        if type(opt) == "table" then opt = opt[1] end
        if not opt or opt == "Nenhum jogador" or opt == "Selecione..." then return end
        copyClipboard(opt)
    end
})

TreTab:CreateButton({
    Name = "🔄 Atualizar lista (copiar individual)",
    Callback = function()
        local list = getPlayersList()
        pcall(function() copySingleDropdown:Refresh(list, list[1]) end)
    end
})

local function getTargets()
    if #selectedPlayers == 0 then return nil end
    return table.concat(selectedPlayers, ", ")
end

-- TREINAMENTO FÍSICO — CLONE
TreTab:CreateSection("🧍 Clone do Instrutor")

TreTab:CreateButton({
    Name = "➕ Criar clone (;clone)",
    Callback = function() send(";clone") end
})

TreTab:CreateButton({
    Name = "🗑️ Remover clone (;clr)",
    Callback = function() send(";clr") end
})

-- TREINAMENTO FÍSICO — FLUXO
TreTab:CreateSection("📢 Fluxo do Treinamento")

TreTab:CreateButton({
    Name = "1. ;h Vamos começar com JJ's. Ao timer.",
    Callback = function()
        hCmd("Vamos começar com JJ's. Ao timer.")
    end
})

TreTab:CreateButton({
    Name = "2. ;countdown 100",
    Callback = function()
        hCmd("Vamos começar com JJ's. Ao timer.")
        send(";countdown 100")
    end
})

TreTab:CreateButton({
    Name = "2. ;countdown 120",
    Callback = function()
        hCmd("Vamos começar com JJ's. Ao timer.")
        send(";countdown 120")
    end
})

TreTab:CreateButton({
    Name = "2. ;countdown 180",
    Callback = function()
        hCmd("Vamos começar com JJ's. Ao timer.")
        send(";countdown 180")
    end
})

TreTab:CreateButton({
    Name = "3. ;h Assim que terminar o time, faça uma fila atrás do clone.",
    Callback = function()
        hCmd("Assim que terminar o time, faça uma fila atrás do clone.")
    end
})

TreTab:CreateButton({
    Name = "4. ;h STS COBRA!",
    Callback = function()
        hCmd("STS COBRA!")
    end
})

TreTab:CreateButton({
    Name = "5. ;h Quem eu tocar linha verde. Ao timer.",
    Callback = function()
        hCmd("Quem eu tocar linha verde. Ao timer.")
    end
})

for _, sec in ipairs({25, 30, 35, 40, 45}) do
    TreTab:CreateButton({
        Name = "6. ;countdown " .. sec .. "s",
        Callback = function()
            hCmd("Quem eu tocar linha verde. Ao timer.")
            send(";countdown " .. sec)
        end
    })
end

-- TREINAMENTO FÍSICO — TÍTULOS / PONTUAÇÃO (MULTI PLAYER)
TreTab:CreateSection("🏅 Pontuação / Títulos (Multi-player)")

TreTab:CreateButton({
    Name = "🎖 ;titlek (me) Instrutor",
    Callback = function()
        send(";titlek " .. getMe() .. " Instrutor")
    end
})

local function applyTitle(cmd, pts)
    local targets = getTargets()
    if not targets then
        Rayfield:Notify({Title = "Erro", Content = "Selecione pelo menos 1 player na lista!", Duration = 3})
        return
    end
    if pts == "APROVADO!" then
        send(";" .. cmd .. " " .. targets .. " APROVADO!")
    else
        send(";" .. cmd .. " " .. targets .. " " .. tostring(pts))
    end
end

TreTab:CreateButton({
    Name = "🟢 ;titleg — APROVADO!",
    Callback = function() applyTitle("titleg", "APROVADO!") end
})

for _, v in ipairs({"0,5", "1,0", "1,5", "2,0", "2,5"}) do
    TreTab:CreateButton({
        Name = "🔴 ;titler " .. v .. " pts",
        Callback = function() applyTitle("titler", v) end
    })
end

for _, v in ipairs({"3,0", "3,5"}) do
    TreTab:CreateButton({
        Name = "🟠 ;titleo " .. v .. " pts",
        Callback = function() applyTitle("titleo", v) end
    })
end

for _, v in ipairs({"1", "2", "3"}) do
    TreTab:CreateButton({
        Name = "⚪ ;title " .. v .. " pts",
        Callback = function() applyTitle("title", v) end
    })
end

-- TREINAMENTO FÍSICO — TÍTULO DIVA (ROSA)
TreTab:CreateSection("🌸 Título DIVA (Rosa — Multi-player)")

local function applyDiva(pts)
    local targets = getTargets()
    if not targets then
        Rayfield:Notify({Title = "Erro", Content = "Selecione pelo menos 1 player na lista!", Duration = 3})
        return
    end
    send(";titlepk " .. targets .. " DIVA [" .. targets .. "] " .. pts)
end

for _, v in ipairs({"0,5", "1,0", "1,5", "2,0", "2,5", "3,0", "3,5"}) do
    TreTab:CreateButton({
        Name = "🌸 ;titlepk DIVA [" .. v .. "]",
        Callback = function() applyDiva(v) end
    })
end

-- TREINAMENTO FÍSICO — FRASES RÁPIDAS
TreTab:CreateSection("💬 Frases Rápidas")

addButtons(TreTab, {
    { "Diga.", "Diga." },
    { "Não atrapalhe o treinamento.", "Não atrapalhe o treinamento." },
    { "Não atrapalhem o treinamento.", "Não atrapalhem o treinamento." },
    { "Aguarde a sua vez.", "Aguarde a sua vez." },
    { "Aguarde a autorização.", "Aguarde a autorização para falar ou se movimentar." },
    { "Silêncio, por favor.", "Silêncio, por favor." },
    { "Fale somente quando autorizado.", "Fale somente quando autorizado." },
    { "Mantenham a formação.", "Mantenham a formação." },
    { "Sem conversas paralelas.", "Sem conversas paralelas." },
    { "Atenção, recrutas!", "Atenção, recrutas!" },
    { "Cumpram as ordens.", "Cumpram as ordens sem questionar." },
    { "Permissão negada.", "Permissão negada." },
    { "Aguarde o comando do instrutor.", "Aguarde o comando do instrutor." },
    { "Movimento apenas com autorização.", "Movimento apenas com autorização." },
    { "Recrutas, em silêncio!", "Recrutas, em silêncio!" },
    { "Ninguém tem permissão para falar.", "Ninguém tem permissão para falar." },
    { "Parem!", "Parem!" },
    { "Voltem ao STS CENTRAL.", "Voltem ao STS CENTRAL." },
    { "Treinamento encerrado.", "Treinamento encerrado." },
    { "Treinamento concluído. Até a próxima!", "Treinamento concluído. Até a próxima!" },
})

reg(";h Quem eu tocar linha verde. Ao meu disparo.", ";h Quem eu tocar linha verde. Ao meu disparo.")
reg(";h Quem eu tocar linha verde. Ao timer.", ";h Quem eu tocar linha verde. Ao timer.")
reg(";h Vamos começar com JJ's. Ao timer.", ";h Vamos começar com JJ's. Ao timer.")
reg(";h Fila atrás do clone", ";h Assim que terminar o time, faça uma fila atrás do clone.")
reg(";h STS COBRA!", ";h STS COBRA!")
reg(";clone (criar clone)", ";clone")
reg(";clr (remover clone)", ";clr")
reg(";countdown 25", ";countdown 25")
reg(";countdown 30", ";countdown 30")
reg(";countdown 35", ";countdown 35")
reg(";countdown 40", ";countdown 40")
reg(";countdown 45", ";countdown 45")
reg(";countdown 100", ";countdown 100")
reg(";countdown 120", ";countdown 120")
reg(";countdown 180", ";countdown 180")
