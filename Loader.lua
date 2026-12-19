-- ============================================================
-- RECRUTAMENTO & TREINAMENTO FÍSICO — EB DO CAXIAS
-- ============================================================

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local TCS = game:GetService("TextChatService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local DELAY_RULES = 7
local DELAY_OTHER = 10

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

local function hCountdown(text, sec)
    if text and text ~= "" then hCmd(text) end
    send(";countdown " .. tostring(sec))
end

local function hTime(text, sec)
    if text and text ~= "" then hCmd(text) end
    send(";time " .. tostring(sec))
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

-- ============================================================
-- RECRUTAMENTO — BUSCA
-- ============================================================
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

-- ============================================================
-- RECRUTAMENTO — APRESENTAÇÃO E REGRAS (7s)
-- ============================================================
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

-- ============================================================
-- RECRUTAMENTO — COMANDOS GERAIS
-- ============================================================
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
    { "🪖 ;h Ao abrir o portão (continência)", ";h Ao abrir o portão, prestem continência a mim. O brasão fica à direita." },
    { "🚫 ;h Proibido violão/moto/gracinhas", ";h Não vou aceitar pegando o violão, moto, e não vou tolerar gracinhas." },
    { "⚠️ ;h Falar sem permissão (-0,5)", ";h Se falar sem a minha permissão, vai perder 0,5 pontos." },
})

-- ============================================================
-- RECRUTAMENTO — FRASES RÁPIDAS
-- ============================================================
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

-- ============================================================
-- RECRUTAMENTO — PARKOUR
-- ============================================================
RecTab:CreateSection("🏃 Parkour")
addButtons(RecTab, {
    { "🏃 Vamos para os parkours", "AGORA VAMOS PARA OS PARKOURS!" },
    { "📋 Fila única (parkour)", "FILA ÚNICA!" },
    { "🚶 Marchem (parkour)", "MARCHEM!" },
    { "🟢 Instruções — linha verde (60s ao disparo)", "Quem eu tocar na linha verde terá 60 segundos ao meu disparo para começar. Caiu, recomeça." },
})

-- ============================================================
-- RECRUTAMENTO — TUTORIAL E ENCERRAMENTO
-- ============================================================
RecTab:CreateSection("👥 Tutorial do Grupo")
addButtons(RecTab, {
    { "👥 Acompanhem-me até o local", "Acompanhem-me até o local onde explicarei como entrar no grupo." },
})

RecTab:CreateSection("🏁 Encerramento")
addButtons(RecTab, {
    { "🏁 Fim do recrutamento", "O RECRUTAMENTO CHEGOU AO FIM!" },
    { "✅ DISPENSADOS", "DISPENSADOS!" },
})

-- ============================================================
-- TREINAMENTO FÍSICO — SELEÇÃO DE JOGADOR
-- ============================================================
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

-- ============================================================
-- TREINAMENTO FÍSICO — CLONE
-- ============================================================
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

-- ============================================================
-- TREINAMENTO FÍSICO — PROCEDIMENTOS E REGULAMENTO
-- ============================================================
TreTab:CreateSection("📜 Procedimentos do Treinamento")

for _, c in ipairs({
    { "📢 ;h Anunciar treinamento no Discord (T-9 e T-10)", "Anunciem o treinamento físico no Discord, seguindo o regulamento T-9 e T-10." },
    { "🪖 ;h Entrada no jogo / STS CENTRAL + countdown", "Após a entrada no jogo, se redijam ao STS CENTRAL. Em countdown, coloquem a tolerância dita no agendamento; ao terminar, façam o procedimento de entrada." },
    { "🤸 ;h JJ's conforme a categoria", "Façam os JJ's conforme a categoria." },
    { "🏃 ;h Levar ao local do parkour", "Após isso, levem os participantes ao local do parkour." },
    { "🪖 ;h Voltar ao STS CENTRAL", "Depois de todos os percursos, voltem ao STS CENTRAL." },
    { "🎤 ;h Volvers / texto gramatical / perguntas / cunha", "Façam os Volvers, texto gramatical ou perguntas, e por fim façam a cunha com todos os aprovados." },
}) do
    TreTab:CreateButton({
        Name = c[1],
        Callback = function() hCmd(c[2]) end
    })
end

-- ============================================================
-- TREINAMENTO FÍSICO — APRESENTAÇÃO (;h) + AUTO 10s
-- ============================================================
local TRE_APRESENT = {
    "Meu nome é " .. getMe() .. ", vou ser o instrutor do treinamento físico.",
    "Vamos começar com JJ's ao timer.",
    "Assim que terminar o time, faça uma fila atrás do meu clone.",
    "PREPARAR PARA MARCHAR!",
    "MARCHEM!",
    "STS CENTRAL!",
    "Ao abrir o portão, prestem continência a mim. O brasão fica à direita.",
    "Não vou aceitar pegando o violão, moto, e não vou tolerar gracinhas.",
    "Se falar sem a minha permissão, vai perder 0,5 pontos.",
}

TreTab:CreateSection("📢 Apresentação e Instruções (via ;h — 10s)")

local treIdx = 1
local treAuto = false
local treStatus = TreTab:CreateLabel("Manual: 0/" .. #TRE_APRESENT)

local function setTreStatus(txt)
    pcall(function() treStatus:Set(txt) end)
end

TreTab:CreateButton({
    Name = "▶ Iniciar AUTO ;h (" .. DELAY_OTHER .. "s por frase)",
    Callback = function()
        if treAuto then return end
        treAuto = true
        treIdx = 1
        task.spawn(function()
            for i = 1, #TRE_APRESENT do
                if not treAuto then break end
                hCmd(TRE_APRESENT[i])
                treIdx = i + 1
                setTreStatus(string.format("Auto: %d/%d — próxima em %ds", i, #TRE_APRESENT, DELAY_OTHER))
                task.wait(DELAY_OTHER)
            end
            treAuto = false
            setTreStatus(string.format("Concluído: %d/%d", #TRE_APRESENT, #TRE_APRESENT))
        end)
    end
})

TreTab:CreateButton({
    Name = "■ Parar AUTO ;h",
    Callback = function()
        treAuto = false
        setTreStatus(string.format("Parado em: %d/%d", treIdx - 1, #TRE_APRESENT))
    end
})

TreTab:CreateButton({
    Name = "✏ Próxima frase (manual ;h)",
    Callback = function()
        if treAuto then
            setTreStatus("Pare o AUTO antes.")
            return
        end
        if treIdx > #TRE_APRESENT then treIdx = 1 end
        hCmd(TRE_APRESENT[treIdx])
        treIdx = treIdx + 1
        setTreStatus(string.format("Manual: %d/%d", treIdx - 1, #TRE_APRESENT))
    end
})

TreTab:CreateButton({
    Name = "↺ Reiniciar apresentação",
    Callback = function()
        treAuto = false
        treIdx = 1
        setTreStatus("Manual: 0/" .. #TRE_APRESENT)
    end
})

-- ============================================================
-- TREINAMENTO FÍSICO — JJ'S POR CATEGORIA (ATÉ PRAÇAS ESPECIAIS)
-- ============================================================
TreTab:CreateSection("🤸 JJ's / Polichinelos por Categoria")

for _, c in ipairs({
    { "🟢 Praças — 50-75 JJ's (100s)", "Praças: 50 a 75 JJ's.", 100 },
    { "🟢 Graduados — 100-125 JJ's (150s)", "Graduados: 100 a 125 JJ's.", 150 },
    { "🟢 Praças Especiais — 100-130 JJ's (150s)", "Praças Especiais: 100 a 130 JJ's.", 150 },
}) do
    TreTab:CreateButton({
        Name = c[1],
        Callback = function()
            hCountdown(c[2], c[3])
        end
    })
end

-- ============================================================
-- TREINAMENTO FÍSICO — TIMER / COUNTDOWN GERAL
-- ============================================================
TreTab:CreateSection("⏱ Timer / Countdown")

for _, sec in ipairs({100, 120, 150, 180}) do
    TreTab:CreateButton({
        Name = "⏱ ;countdown " .. sec .. "s",
        Callback = function()
            hCmd("Vamos começar com JJ's ao timer.")
            send(";countdown " .. sec)
        end
    })
end

-- ============================================================
-- TREINAMENTO FÍSICO — COMANDOS DE MARCHA (;h)
-- ============================================================
TreTab:CreateSection("🚶 Comandos de Marcha / Formação (via ;h)")

for _, c in ipairs({
    { "📋 ;h FILA ÚNICA!", "FILA ÚNICA!" },
    { "⚡ ;h PREPARAR PARA MARCHAR!", "PREPARAR PARA MARCHAR!" },
    { "⚡ ;h PREPARAR PRA MACHAR!", "PREPARAR PRA MACHAR!" },
    { "🚶 ;h MARCHEM!", "MARCHEM!" },
    { "📏 ;h STS CENTRAL!", "STS CENTRAL!" },
    { "📏 ;h STS!", "STS!" },
    { "💬 ;h PPA!", "PPA!" },
    { "🛑 ;h PAREM!", "PAREM!" },
    { "🪖 ;h Ao abrir o portão (continência)", "Ao abrir o portão, prestem continência a mim. O brasão fica à direita." },
    { "🚫 ;h Proibido violão/moto/gracinhas", "Não vou aceitar pegando o violão, moto, e não vou tolerar gracinhas." },
    { "⚠️ ;h Falar sem permissão (-0,5)", "Se falar sem a minha permissão, vai perder 0,5 pontos." },
}) do
    TreTab:CreateButton({
        Name = c[1],
        Callback = function() hCmd(c[2]) end
    })
end

-- ============================================================
-- TREINAMENTO FÍSICO — PARKOUR POR PERCURSO E CATEGORIA
-- ============================================================
TreTab:CreateSection("🏃 Parkour — 1º ao 5º Percurso (Praças, Graduados, Praças Especiais)")

local percursoData = {
    {
        nome = "1º Percurso",
        aviso = "",
        pracas = {30, 25},
        graduados = {25, 20},
        especiais = {25, 20},
    },
    {
        nome = "2º Percurso",
        aviso = "Aviso: precisa cair pela plataforma com quadrado vermelho.",
        pracas = {35, 30},
        graduados = {30, 25},
        especiais = {30, 25},
    },
    {
        nome = "3º Percurso",
        aviso = "Aviso: precisa cair pela plataforma com quadrado vermelho.",
        pracas = {35, 30},
        graduados = {30, 25},
        especiais = {30, 25},
    },
    {
        nome = "4º Percurso",
        aviso = "",
        pracas = {25, 20},
        graduados = {20, 15},
        especiais = {20, 15},
    },
    {
        nome = "5º Percurso",
        aviso = "",
        pracas = {30, 35},
        graduados = {25, 30},
        especiais = {25, 30},
    },
}

for _, p in ipairs(percursoData) do
    local prefix = p.nome
    if p.aviso ~= "" then
        prefix = prefix .. " (" .. p.aviso .. ")"
    end

    TreTab:CreateButton({
        Name = "🟢 " .. p.nome .. " — Praças (" .. p.pracas[1] .. "s/" .. p.pracas[2] .. "s)",
        Callback = function()
            local txt = p.nome .. " — Praças: " .. p.pracas[1] .. "s a " .. p.pracas[2] .. "s."
            if p.aviso ~= "" then txt = txt .. " " .. p.aviso end
            hCmd(txt)
            send(";countdown " .. tostring(p.pracas[1]))
        end
    })
    TreTab:CreateButton({
        Name = "🟢 " .. p.nome .. " — Graduados (" .. p.graduados[1] .. "s/" .. p.graduados[2] .. "s)",
        Callback = function()
            local txt = p.nome .. " — Graduados: " .. p.graduados[1] .. "s a " .. p.graduados[2] .. "s."
            if p.aviso ~= "" then txt = txt .. " " .. p.aviso end
            hCmd(txt)
            send(";countdown " .. tostring(p.graduados[1]))
        end
    })
    TreTab:CreateButton({
        Name = "🟢 " .. p.nome .. " — Praças Especiais (" .. p.especiais[1] .. "s/" .. p.especiais[2] .. "s)",
        Callback = function()
            local txt = p.nome .. " — Praças Especiais: " .. p.especiais[1] .. "s a " .. p.especiais[2] .. "s."
            if p.aviso ~= "" then txt = txt .. " " .. p.aviso end
            hCmd(txt)
            send(";countdown " .. tostring(p.especiais[1]))
        end
    })
end

TreTab:CreateSection("🏃 Comandos de Parkour + Tempos Avulsos")

for _, c in ipairs({
    { "🏃 ;h Vamos para o parkour", "Vamos para o parkour!" },
    { "📋 ;h FILA ÚNICA (parkour)", "FILA ÚNICA!" },
    { "🚶 ;h MARCHEM (parkour)", "MARCHEM!" },
    { "🟢 ;h Instruções linha verde (60s)", "Quem eu tocar na linha verde terá 60 segundos ao meu disparo para começar. Caiu, recomeça." },
}) do
    TreTab:CreateButton({
        Name = c[1],
        Callback = function() hCmd(c[2]) end
    })
end

for _, sec in ipairs({15, 20, 25, 30, 35, 60, 100, 120, 150, 180}) do
    TreTab:CreateButton({
        Name = "⏱ Parkour — ;countdown " .. sec .. "s",
        Callback = function()
            send(";countdown " .. sec)
        end
    })
end

for _, sec in ipairs({15, 20, 25, 30, 35, 60, 120}) do
    TreTab:CreateButton({
        Name = "⏱ Parkour — ;time " .. sec .. "s",
        Callback = function()
            send(";time " .. sec)
        end
    })
end

-- ============================================================
-- TREINAMENTO FÍSICO — PONTUAÇÕES MÍNIMAS E MÁXIMAS
-- ============================================================
TreTab:CreateSection("🏅 Pontuações Mínimas (Máx: 9)")

for _, c in ipairs({
    { "🟢 Praças — mínimo 3 pts", ";h Pontuação mínima para Praças: 3 pontos (máximo 9)." },
    { "🟢 Graduados — mínimo 4 pts", ";h Pontuação mínima para Graduados: 4 pontos (máximo 9)." },
    { "🟢 Praças Especiais — mínimo 4,5 pts", ";h Pontuação mínima para Praças Especiais: 4,5 pontos (máximo 9)." },
}) do
    TreTab:CreateButton({
        Name = c[1],
        Callback = function() send(c[2]) end
    })
end

-- ============================================================
-- TREINAMENTO FÍSICO — PONTUAÇÃO (TÍTULOS COLORIDOS)
-- ============================================================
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

for _, v in ipairs({"3,0", "3,5", "4,0", "4,5", "5,0"}) do
    TreTab:CreateButton({
        Name = "🟠 ;titleo " .. v .. " pts",
        Callback = function() applyTitle("titleo", v) end
    })
end

for _, v in ipairs({"5,5", "6,0", "6,5", "7,0", "7,5", "8,0", "8,5", "9,0"}) do
    TreTab:CreateButton({
        Name = "🟢 ;titleg " .. v .. " pts",
        Callback = function() applyTitle("titleg", v) end
    })
end

TreTab:CreateButton({
    Name = "🟢 ;titleg 4 APROVADO!",
    Callback = function() applyTitle("titleg", "4") end
})

TreTab:CreateButton({
    Name = "🟢 ;titleg 4,5 APROVADO! (Praças Especiais)",
    Callback = function() applyTitle("titleg", "4,5") end
})

-- Rosa / DIVA
TreTab:CreateSection("🌸 Pontuação DIVA (Título Rosa)")

local function applyDiva(pts)
    local target = getTarget()
    if not target then
        Rayfield:Notify({Title = "Erro", Content = "Selecione ou digite um jogador primeiro!", Duration = 3})
        return
    end
    send(";titlepk " .. target .. " DIVA [" .. target .. "] " .. pts)
end

for _, v in ipairs({"0,5", "1,0", "1,5", "2,0", "2,5", "3,0", "3,5", "4,0", "4,5", "5,0"}) do
    TreTab:CreateButton({
        Name = "🌸 ;titlepk DIVA [" .. v .. "]",
        Callback = function() applyDiva(v) end
    })
end

-- ============================================================
-- TREINAMENTO FÍSICO — KILL / PUNIÇÃO / ALERTAS / REGULAMENTO
-- ============================================================
TreTab:CreateSection("⚔️ Punição / Kill / Alertas e Regulamento")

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

for _, c in ipairs({
    { "⚠️ Alerta IV — Rebaixamento", "Alerta IV: Rebaixamento." },
    { "⚠️ Alerta V — Demissão (Expulsão do Oficialato)", "Alerta V: Demissão (Expulsão do Oficialato)." },
    { "⚠️ Alerta VI — Exílio do grupo/jogo/Discord", "Alerta VI: Exílio do grupo/jogo/Discord." },
    { "📜 T-01 — Sem app de comunicação verificado: Alerta IV", "T-01: Obrigatório ter o aplicativo de comunicação utilizado entre os membros militares (seja verificado) para realizar um treinamento. Descumprimento: Alerta IV (rebaixamento)." },
    { "📜 T-02 — Oficial saiu sem justificativa", "T-02: Caso o Oficial saia sem justificativa." },
    { "📜 Reincidência — Rebaixamento", "Em conclusão, na hipótese de reincidência do instrutor em infração tipificada neste regulamento, a sanção disciplinar será agravada. Rebaixamento." },
}) do
    TreTab:CreateButton({
        Name = c[1],
        Callback = function() hCmd(c[2]) end
    })
end

-- ============================================================
-- REGISTRAR COMANDOS NA BUSCA
-- ============================================================
reg(";h Meu nome é instrutor", TRE_APRESENT[1])
reg(";h Vamos começar com JJ's ao timer", TRE_APRESENT[2])
reg(";h Fila atrás do clone", TRE_APRESENT[3])
reg(";h PREPARAR PARA MARCHAR!", TRE_APRESENT[4])
reg(";h MARCHEM!", TRE_APRESENT[5])
reg(";h STS CENTRAL!", TRE_APRESENT[6])
reg(";h Ao abrir o portão (continência)", TRE_APRESENT[7])
reg(";h Proibido violão/moto/gracinhas", TRE_APRESENT[8])
reg(";h Falar sem permissão (-0,5)", TRE_APRESENT[9])
reg(";clone (criar clone)", ";clone")
reg(";clr (remover clone)", ";clr")
reg(";h Procedimentos do treinamento", "Façam os Volvers, texto gramatical ou perguntas, e por fim façam a cunha com todos os aprovados.")
reg(";h JJ Praças 50-75 (100s)", "Praças: 50 a 75 JJ's.")
reg(";h JJ Graduados 100-125 (150s)", "Graduados: 100 a 125 JJ's.")
reg(";h JJ Praças Especiais 100-130 (150s)", "Praças Especiais: 100 a 130 JJ's.")
reg(";h Pontuação mínima Praças (3)", "Pontuação mínima para Praças: 3 pontos (máximo 9).")
reg(";h Pontuação mínima Graduados (4)", "Pontuação mínima para Graduados: 4 pontos (máximo 9).")
reg(";h Pontuação mínima Praças Especiais (4,5)", "Pontuação mínima para Praças Especiais: 4,5 pontos (máximo 9).")
reg(";h Alerta IV / V / VI", "Alerta IV: Rebaixamento. Alerta V: Demissão. Alerta VI: Exílio.")
reg(";h T-01 / T-02", "T-01: App de comunicação verificado obrigatório. T-02: Saída sem justificativa.")

print("[EB Caxias] Painel carregado com sucesso!")
