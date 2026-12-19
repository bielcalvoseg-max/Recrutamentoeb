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

-- BUSCA (RECRUTAMENTO)
RecTab:CreateSection("🔍 Buscar comando")

local searchDropdown

RecTab:CreateInput({
    Name = "Buscar comando",
    PlaceholderText = "Digite (ex: linha verde, regra, fila, marchar...)",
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

-- APRESENTAÇÃO E REGRAS (7s)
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

-- COMANDOS GERAIS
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

-- FRASES RÁPIDAS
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

-- PARKOUR
RecTab:CreateSection("🏃 Parkour")
addButtons(RecTab, {
    { "🏃 Vamos para os parkours", "AGORA VAMOS PARA OS PARKOURS!" },
    { "📋 Fila única (parkour)", "FILA ÚNICA!" },
    { "🚶 Marchem (parkour)", "MARCHEM!" },
    { "🟢 Instruções — linha verde", ";h Quem eu tocar linha verde." },
    { "⏱ Instruções — ao timer", ";h Ao timer." },
})

-- TUTORIAL
RecTab:CreateSection("👥 Tutorial do Grupo")
addButtons(RecTab, {
    { "👥 Acompanhem-me até o local", "Acompanhem-me até o local onde explicarei como entrar no grupo." },
})

-- ENCERRAMENTO
RecTab:CreateSection("🏁 Encerramento")
addButtons(RecTab, {
    { "🏁 Fim do recrutamento", "O RECRUTAMENTO CHEGOU AO FIM!" },
    { "✅ DISPENSADOS", "DISPENSADOS!" },
})

-- SELEÇÃO DE JOGADOR
TreTab:CreateSection("👤 Selecionar candidato (servidor)")

local selectedPlayer = nil
local manualPlayer = ""
local playerDropdown

local function getPlayersList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            table.insert(list, p.Name)
        end
    end
    if #list == 0 then table.insert(list, "Nenhum jogador") end
    return list
end

local function getTarget()
    if manualPlayer ~= "" then return manualPlayer end
    if selectedPlayer and selectedPlayer ~= "" and selectedPlayer ~= "Nenhum jogador" then
        return selectedPlayer
    end
    return nil
end

playerDropdown = TreTab:CreateDropdown({
    Name = "Jogador no servidor",
    Options = getPlayersList(),
    CurrentOption = {"Nenhum jogador"},
    MultipleOptions = false,
    Callback = function(opt)
        if type(opt) == "table" then opt = opt[1] end
        selectedPlayer = opt
        manualPlayer = ""
    end
})

TreTab:CreateButton({
    Name = "🔄 Atualizar lista de jogadores",
    Callback = function()
        local list = getPlayersList()
        pcall(function() playerDropdown:Refresh(list, selectedPlayer or list[1]) end)
    end
})

TreTab:CreateInput({
    Name = "Ou digitar nick manualmente",
    PlaceholderText = "Digite o nick e aperte Enter (deixe vazio p/ usar dropdown)",
    RemoveTextAfterFocusLost = false,
    Callback = function(text)
        manualPlayer = text or ""
    end
})

-- CLONE
TreTab:CreateSection("🧍 Clone do Instrutor")

TreTab:CreateButton({
    Name = "➕ Criar clone (;clone)",
    Callback = function()
        send(";clone")
    end
})

TreTab:CreateButton({
    Name = "🗑️ Remover clone (;clr)",
    Callback = function()
        send(";clr")
    end
})

-- APRESENTAÇÃO MANUAL (;h)
TreTab:CreateSection("📢 Apresentação e Instruções (via ;h — Manual)")

addHButtons(TreTab, {
    { "1️⃣ ;h Meu nome é... (Apresentação)", "Meu nome é " .. getMe() .. ", vou ser o instrutor de vocês. boa sorte a todos!" },
    { "2️⃣ ;h Vamos começar com JJ's ao timer", "Vamos começar com JJ's ao timer." },
    { "3️⃣ ;h PREPARAR PARA MARCHAR!", "PREPARAR PARA MARCHAR!" },
    { "4️⃣ ;h PREPARAR PRA MACHAR!", "PREPARAR PRA MACHAR!" },
    { "5️⃣ ;h MARCHEM!", "MARCHEM!" },
    { "6️⃣ ;h STS CENTRAL!", "STS CENTRAL!" },
    { "7️⃣ ;h Ao abrir o portão", "Ao abrir o portão, continência a mim. STS a direita." },
    { "8️⃣ ;h Falar sem permissão (-0,5)", "Se falar sem a minha permissão, vai perder 0,5 pontos." },
    { "9️⃣ ;h Proibido violão/moto/gracinhas", "Não vou aceitar o uso de violão, moto, e não vou tolerar gracinhas." },
    { "🔟 ;h Fila atrás do clone", "Assim que terminar o time, faça uma fila atrás do meu clone." },
})

-- TIMER / COUNTDOWN 100, 120, 180
TreTab:CreateSection("⏱ Timer / Countdown")

for _, sec in ipairs({100, 120, 180}) do
    TreTab:CreateButton({
        Name = "⏱ ;countdown " .. sec .. "s",
        Callback = function()
            hCmd("Vamos começar com JJ's ao timer.")
            send(";countdown " .. sec)
        end
    })
end

-- COMANDOS DE MARCHA (;h)
TreTab:CreateSection("🚶 Comandos de Marcha / Formação (via ;h)")

addHButtons(TreTab, {
    { "📋 ;h FILA ÚNICA!", "FILA ÚNICA!" },
    { "⚡ ;h PREPARAR PARA MARCHAR!", "PREPARAR PARA MARCHAR!" },
    { "⚡ ;h PREPARAR PRA MACHAR!", "PREPARAR PRA MACHAR!" },
    { "🚶 ;h MARCHEM!", "MARCHEM!" },
    { "📏 ;h STS CENTRAL!", "STS CENTRAL!" },
    { "📏 ;h STS!", "STS!" },
    { "💬 ;h PPA!", "PPA!" },
    { "🛑 ;h PAREM!", "PAREM!" },
    { "🪖 ;h Ao abrir o portão", "Ao abrir o portão, continência a mim. STS a direita." },
    { "🚫 ;h Proibido violão/moto/gracinhas", "Não vou aceitar o uso de violão, moto, e não vou tolerar gracinhas." },
    { "⚠️ ;h Falar sem permissão (-0,5)", "Se falar sem a minha permissão, vai perder 0,5 pontos." },
})

-- PARKOUR + TEMPOS
TreTab:CreateSection("🏃 Parkour + Comandos de Tempo")

addHButtons(TreTab, {
    { "🏃 ;h Vamos para o parkour", "Vamos para o parkour!" },
    { "📋 ;h FILA ÚNICA (parkour)", "FILA ÚNICA!" },
    { "🚶 ;h MARCHEM (parkour)", "MARCHEM!" },
    { "🟢 ;h Quem eu tocar linha verde", "Quem eu tocar linha verde." },
    { "⏱ ;h Ao timer", "Ao timer." },
})

for _, sec in ipairs({60, 100, 120, 180}) do
    TreTab:CreateButton({
        Name = "⏱ Parkour — ;countdown " .. sec .. "s",
        Callback = function()
            send(";countdown " .. sec)
        end
    })
end

for _, sec in ipairs({60, 120}) do
    TreTab:CreateButton({
        Name = "⏱ Parkour — ;time " .. sec .. "s",
        Callback = function()
            send(";time " .. sec)
        end
    })
end

-- PONTUAÇÃO (TÍTULOS)
TreTab:CreateSection("🏅 Pontuação do candidato (Títulos)")

TreTab:CreateButton({
    Name = "🎖 ;titlek (me) Instrutor",
    Callback = function()
        send(";titlek " .. getMe() .. " Instrutor")
    end
})

local function applyTitle(cmd, pts)
    local target = getTarget()
    if not target then
        Rayfield:Notify({Title = "Erro", Content = "Selecione ou digite um jogador primeiro!", Duration = 3})
        return
    end
    if cmd == "titleg" then
        send(";" .. cmd .. " " .. target .. " " .. tostring(pts) .. " APROVADO!")
    else
        send(";" .. cmd .. " " .. target .. " " .. tostring(pts))
    end
end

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

TreTab:CreateButton({
    Name = "🟢 ;titleg 4 APROVADO!",
    Callback = function() applyTitle("titleg", "4") end
})

-- DIVA (ROSA)
TreTab:CreateSection("🌸 Pontuação DIVA (Título Rosa)")

local function applyDiva(pts)
    local target = getTarget()
    if not target then
        Rayfield:Notify({Title = "Erro", Content = "Selecione ou digite um jogador primeiro!", Duration = 3})
        return
    end
    send(";titlepk " .. target .. " DIVA [" .. target .. "] " .. pts)
end

for _, v in ipairs({"0,5", "1,0", "1,5", "2,0", "2,5", "3,0", "3,5"}) do
    TreTab:CreateButton({
        Name = "🌸 ;titlepk DIVA [" .. v .. "]",
        Callback = function() applyDiva(v) end
    })
end

-- KILL
TreTab:CreateSection("⚔️ Punição / Kill")

TreTab:CreateButton({
    Name = "💀 ;kill (jogador) — Atrapalhou o treinamento",
    Callback = function()
        local target = getTarget()
        if not target then
            Rayfield:Notify({Title = "Erro", Content = "Selecione um jogador primeiro!", Duration = 3})
            return
        end
        send(";kill " .. target .. " Atrapalhou o treinamento.")
    end
})

TreTab:CreateButton({
    Name = "💀 ;kill all — Treinamento encerrado.",
    Callback = function()
        send(";kill all Treinamento encerrado.")
    end
})

TreTab:CreateButton({
    Name = "💀 ;kill all — Treinamento concluído. Até a próxima!",
    Callback = function()
        send(";kill all Treinamento concluído. Até a próxima!")
    end
})

reg(";h Meu nome é instrutor", ";h Meu nome é " .. getMe() .. ", vou ser o instrutor de vocês. boa sorte a todos!")
reg(";h Vamos começar com JJ's ao timer", ";h Vamos começar com JJ's ao timer.")
reg(";h Fila atrás do clone", ";h Assim que terminar o time, faça uma fila atrás do meu clone.")
reg(";h PREPARAR PARA MARCHAR!", ";h PREPARAR PARA MARCHAR!")
reg(";h MARCHEM!", ";h MARCHEM!")
reg(";h STS CENTRAL!", ";h STS CENTRAL!")
reg(";h Ao abrir o portão", ";h Ao abrir o portão, continência a mim. STS a direita.")
reg(";h Proibido violão/moto/gracinhas", ";h Não vou aceitar o uso de violão, moto, e não vou tolerar gracinhas.")
reg(";h Falar sem permissão (-0,5)", ";h Se falar sem a minha permissão, vai perder 0,5 pontos.")
reg(";h Quem eu tocar linha verde", ";h Quem eu tocar linha verde.")
reg(";h Ao timer", ";h Ao timer.")
reg(";clone (criar clone)", ";clone")
reg(";clr (remover clone)", ";clr")
reg(";countdown 100", ";countdown 100")
reg(";countdown 120", ";countdown 120")
reg(";countdown 180", ";countdown 180")
reg(";countdown 60 (parkour)", ";countdown 60")
reg(";time 60 (parkour)", ";time 60")
reg(";time 120 (parkour)", ";time 120")
