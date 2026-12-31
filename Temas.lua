-- Temas.lua | visual escuro translúcido, barra lateral e duas colunas
local Library = {}

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Branco, Cinza = Color3.fromRGB(235, 235, 235), Color3.fromRGB(140, 140, 140)
local Fundo, Item = Color3.fromRGB(26, 26, 26), Color3.fromRGB(48, 48, 48)
local Destaque = Color3.fromRGB(205, 205, 205)

local C = Color3.fromRGB
-- cada tema: fundo, item, texto, texto fraco, destaque
local Temas = {
    Dark = { C(26,26,26), C(48,48,48), C(235,235,235), C(140,140,140), C(205,205,205) },
    AMOLED = { C(0,0,0), C(20,20,20), C(255,255,255), C(145,145,145), C(220,220,221) },
    Crimson = { C(30,12,16), C(55,24,30), C(255,240,242), C(180,135,142), C(220,55,75) },
    Emerald = { C(10,26,20), C(26,52,41), C(235,250,242), C(140,180,158), C(45,205,130) },
    Ocean = { C(10,19,29), C(25,47,65), C(235,249,255), C(140,175,195), C(45,175,220) },
    Amethyst = { C(22,15,34), C(51,35,72), C(248,240,255), C(175,150,195), C(165,105,230) },
    Gold = { C(25,21,12), C(58,47,25), C(255,248,225), C(185,165,120), C(230,180,65) },
    Snow = { C(245,247,250), C(222,228,238), C(28,34,45), C(100,110,125), C(85,115,155) },
    Cyberpunk = { C(13,12,28), C(36,27,58), C(245,240,255), C(165,145,190), C(255,65,190) },
    Sunset = { C(30,16,22), C(65,32,39), C(255,242,235), C(195,150,140), C(255,125,90) },
}
local Ordem = { "Dark", "AMOLED", "Snow", "Crimson", "Emerald", "Ocean", "Amethyst", "Gold",
    "Sunset", "Cyberpunk" }
local ARQUIVO, Atual = "TemasHub_tema.txt", "Dark"

-- troca as cores de tudo que já está na tela
local function Aplicar(Nome, Gui)
    local Novas = Temas[Nome]
    if not Novas then return end
    local Velhas = { Fundo, Item, Branco, Cinza, Destaque }
    for _, O in ipairs(Gui:GetDescendants()) do
        local Props = O:IsA("UIStroke") and { "Color" } or { "BackgroundColor3", "TextColor3" }
        for _, P in ipairs(Props) do
            pcall(function()
                for i, Cor in ipairs(Velhas) do
                    if O[P] == Cor then O[P] = Novas[i] break end
                end
            end)
        end
    end
    Fundo, Item, Branco, Cinza, Destaque = table.unpack(Novas)
    Atual = Nome
end

local function Novo(Classe, Props, Pai)
    local O = Instance.new(Classe)
    for K, V in pairs(Props) do O[K] = V end
    O.Parent = Pai
    return O
end
local function Canto(O, R) Novo("UICorner", { CornerRadius = UDim.new(0, R or 6) }, O) end
local function Texto(Pai, T, Pos, Tam, Px, Cor, Classe)
    return Novo(Classe or "TextLabel", { Text = T, Position = Pos, Size = Tam, TextSize = Px, TextColor3 = Cor or Branco,
        BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd }, Pai)
end
local function Lista(Pai, Espaco)
    Novo("UIListLayout", { Padding = UDim.new(0, Espaco), SortOrder = Enum.SortOrder.LayoutOrder }, Pai)
end
local function Caixa(Pai, Props)
    Props.BorderSizePixel = 0
    Props.BackgroundColor3 = Props.BackgroundColor3 or Item
    return Novo("Frame", Props, Pai)
end
local function Chamar(F, ...) if F then task.spawn(F, ...) end end

local function Barra(Pai, X, Y, L, A, Giro, Cor)
    return Caixa(Pai, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(X, Y),
        Size = UDim2.fromOffset(L, A), Rotation = Giro, BackgroundColor3 = Cor or Branco })
end
local function Aro(Pai, X, Y, L, A)
    local F = Barra(Pai, X, Y, L, A, 0)
    F.BackgroundTransparency = 1
    Canto(F, 20)
    Novo("UIStroke", { Color = Branco, Thickness = 1 }, F)
end
local function IconeImagem(Pai) -- quadrado com "montanha"
    local Q = Barra(Pai, 6, 6, 11, 11, 0)
    Canto(Q, 2)
    Barra(Q, 4, 7, 6, 1, -45, Fundo)
    Barra(Q, 7, 7, 6, 1, 45, Fundo)
end
local function IconeCasa(Pai)
    Barra(Pai, 3, 3, 9, 2, -45) -- telhado
    Barra(Pai, 9, 3, 9, 2, 45)
    Barra(Pai, 6, 8, 8, 7, 0) -- paredes
    Barra(Pai, 6, 10, 2, 4, 0, Fundo) -- porta
end
local function IconeEngrenagem(Pai)
    for i = 0, 3 do Barra(Pai, 6, 6, 12, 3, i * 45) end
    Canto(Barra(Pai, 6, 6, 9, 9, 0), 5)
    Canto(Barra(Pai, 6, 6, 4, 4, 0, Fundo), 2)
end

local function Arrastar(Alca, Alvo, Conexoes)
    local Entrada, Inicio, Origem
    Alca.InputBegan:Connect(function(I)
        if I.UserInputType == Enum.UserInputType.MouseButton1 or I.UserInputType == Enum.UserInputType.Touch then
            Entrada, Inicio, Origem = I, I.Position, Alvo.Position
        end
    end)
    table.insert(Conexoes, UIS.InputChanged:Connect(function(I)
        if Entrada and (I == Entrada or I.UserInputType == Enum.UserInputType.MouseMovement) then
            local D = I.Position - Inicio
            Alvo.Position = UDim2.new(Origem.X.Scale, Origem.X.Offset + D.X, Origem.Y.Scale, Origem.Y.Offset + D.Y)
        end
    end))
    table.insert(Conexoes, UIS.InputEnded:Connect(function(I)
        if Entrada and I.UserInputType == Entrada.UserInputType then Entrada = nil end
    end))
end

function Library.Fluent(Opcoes)
    Opcoes = Opcoes or {}
    local Fluent = { Options = {}, Unloaded = false }
    local Conexoes, AoFechar = {}, {}
    local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    local Antiga = PlayerGui:FindFirstChild("TemasHub")
    if Antiga then Antiga:Destroy() end
    local Gui = Novo("ScreenGui", { Name = "TemasHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, PlayerGui)

    local Avisos = Novo("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -10),
        Size = UDim2.fromOffset(260, 300), BackgroundTransparency = 1, ZIndex = 10 }, Gui)
    Novo("UIListLayout", { Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom }, Avisos)

    function Fluent:Notify(Info)
        local F = Caixa(Avisos, { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Fundo })
        Canto(F, 8)
        Texto(F, Info.Title or "", UDim2.fromOffset(10, 6), UDim2.new(1, -20, 0, 16), 13)
        Texto(F, Info.Content or "", UDim2.fromOffset(10, 25), UDim2.new(1, -20, 0, 16), 11, Cinza)
        task.delay(Info.Duration or 4, function() F:Destroy() end)
    end
    function Fluent:OnUnload(F) table.insert(AoFechar, F) end
    function Fluent:Destroy()
        if Fluent.Unloaded then return end
        Fluent.Unloaded = true
        for _, F in ipairs(AoFechar) do pcall(F) end
        for _, C in ipairs(Conexoes) do C:Disconnect() end
        Gui:Destroy()
    end

    -- auto salvamento: o que você muda na Gui volta igual na próxima vez
    local Salvos, ArquivoCfg = {}, nil
    local function Guardar(Id, Valor, Info)
        if not ArquivoCfg or (Info and Info.Save == false) then return end
        Salvos[Id] = Valor
        pcall(function() writefile(ArquivoCfg, HttpService:JSONEncode(Salvos)) end)
    end
    local function Salvo(Id, Info)
        if Info.Save == false then return nil end
        return Salvos[Id]
    end

    -- controles (usados por abas e seções)
    local function Controles(Obj, Destino)
        local function Linha(Altura)
            local Pai = Destino()
            local F = Caixa(Pai, { LayoutOrder = #Pai:GetChildren(), Size = UDim2.new(1, 0, 0, Altura or 32),
                BackgroundTransparency = 1 })
            return F
        end
        local function Clique(F)
            return Novo("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Text = "" }, F)
        end

        function Obj:AddToggle(Id, Info)
            local F = Linha()
            local T = Texto(F, Info.Title, UDim2.fromOffset(4, 0), UDim2.new(1, -48, 1, 0), 11)
            local Trilho = Caixa(F, { Position = UDim2.new(1, -34, 0.5, -8), Size = UDim2.fromOffset(30, 16) })
            Canto(Trilho, 8)
            local Bola = Caixa(Trilho, { Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Cinza })
            Canto(Bola, 6)
            local O = { Value = Info.Default == true }
            local Antes = Salvo(Id, Info)
            if Antes ~= nil then O.Value = Antes == true end
            local function Desenhar()
                Bola.Position = UDim2.fromOffset(O.Value and 16 or 2, 2)
                Bola.BackgroundColor3 = O.Value and Fundo or Cinza
                Trilho.BackgroundColor3 = O.Value and Destaque or Item
            end
            function O:SetValue(V) O.Value = V == true; Guardar(Id, O.Value, Info); Desenhar(); Chamar(Info.Callback, O.Value) end
            function O:SetTitle(V) T.Text = V end
            function O:Remove() F:Destroy(); Fluent.Options[Id] = nil end
            Clique(F).Activated:Connect(function() O:SetValue(not O.Value) end)
            Fluent.Options[Id] = O
            Desenhar()
            if O.Value or O.Value ~= (Info.Default == true) then Chamar(Info.Callback, O.Value) end
            return O
        end

        function Obj:AddButton(Info)
            local F = Linha()
            local T = Texto(F, Info.Title, UDim2.fromOffset(4, 0), UDim2.new(1, -28, 1, 0), 11)
            Texto(F, ">", UDim2.new(1, -16, 0, 0), UDim2.new(0, 12, 1, 0), 13, Cinza)
            Clique(F).Activated:Connect(function() Chamar(Info.Callback) end)
            return {
                SetTitle = function(_, V) T.Text = V end,
                Remove = function() F:Destroy() end,
            }
        end

        -- subtítulo dentro do mesmo painel (ex.: "Auto Things")
        function Obj:AddHeader(Titulo)
            local T = Texto(Linha(22), Titulo, UDim2.fromOffset(4, 0), UDim2.new(1, -8, 1, 0), 12)
            T.Font = Enum.Font.GothamBold
        end

        function Obj:AddInput(Id, Info)
            local F = Linha(50)
            Texto(F, Info.Title, UDim2.fromOffset(4, 0), UDim2.new(1, -8, 0, 18), 11)
            local B = Novo("TextBox", { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 28), Text = Info.Default or "",
                PlaceholderText = Info.Placeholder or "", BackgroundColor3 = Item, BorderSizePixel = 0, TextColor3 = Branco,
                TextSize = 11, Font = Enum.Font.Gotham, ClearTextOnFocus = false, ClipsDescendants = true }, F)
            Canto(B)
            local Antes = Salvo(Id, Info)
            if Antes ~= nil then B.Text = tostring(Antes) end
            local O = { Value = B.Text }
            local function Mudar() O.Value = B.Text; Guardar(Id, B.Text, Info); Chamar(Info.Callback, B.Text) end
            if Info.Finished then
                B.FocusLost:Connect(Mudar)
            else
                B:GetPropertyChangedSignal("Text"):Connect(Mudar)
            end
            Fluent.Options[Id] = O
            if Antes ~= nil then Chamar(Info.Callback, B.Text) end
            return O
        end

        function Obj:AddDropdown(Id, Info)
            local F = Linha(30)
            F.AutomaticSize = Enum.AutomaticSize.Y
            Lista(F, 3)
            F:FindFirstChildOfClass("UIListLayout").HorizontalAlignment = Enum.HorizontalAlignment.Center
            local Topo = Novo("TextButton", { Size = UDim2.new(1, Info.Plain and 0 or -6, 0, 30), Text = "",
                BackgroundColor3 = Item, BackgroundTransparency = Info.Plain and 1 or 0.55, BorderSizePixel = 0 }, F)
            Canto(Topo)
            local T = Texto(Topo, Info.Title, UDim2.fromOffset(Info.Plain and 4 or 10, 0), UDim2.new(1, -36, 1, 0), 11)
            for i = 0, 8 do -- ícone de grade
                Caixa(Topo, { Position = UDim2.new(1, -20 + (i % 3) * 4, 0.5, -5 + math.floor(i / 3) * 4),
                    Size = UDim2.fromOffset(3, 3), BackgroundColor3 = Branco })
            end
            local Menu = Novo("ScrollingFrame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), Visible = false,
                BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y }, F)
            Lista(Menu, 2)

            local Valores = Info.Values or {}
            local O = { Value = Info.Default }
            if Info.Multi then
                O.Value = {}
                for _, V in ipairs(Info.Default or {}) do O.Value[V] = true end
            end
            local Antes = Salvo(Id, Info)
            if Antes ~= nil then
                if Info.Multi then
                    O.Value = {}
                    for _, V in ipairs(Antes) do O.Value[V] = true end
                else
                    O.Value = Antes
                end
            end
            local function Registrar()
                local Valor = O.Value
                if Info.Multi then
                    Valor = {}
                    for V, Sim in pairs(O.Value) do
                        if Sim then table.insert(Valor, V) end
                    end
                end
                Guardar(Id, Valor, Info)
            end
            local function Marcado(V)
                if Info.Multi then return O.Value[V] == true end
                return O.Value == V
            end
            local function Desenhar()
                local Escolhidos = {}
                for _, B in ipairs(Menu:GetChildren()) do
                    if B:IsA("TextButton") then B:Destroy() end
                end
                for i, V in ipairs(Valores) do
                    if Marcado(V) then table.insert(Escolhidos, tostring(V)) end
                    local B = Novo("TextButton", { LayoutOrder = i, Size = UDim2.new(1, -6, 0, 28), BorderSizePixel = 0,
                        BackgroundColor3 = Item, BackgroundTransparency = Marcado(V) and 0 or 0.7, Text = tostring(V),
                        TextColor3 = Marcado(V) and Branco or Cinza, TextSize = 11, Font = Enum.Font.Gotham }, Menu)
                    Canto(B)
                    B.Activated:Connect(function()
                        if Info.Multi then
                            O.Value[V] = not O.Value[V] or nil
                        else
                            O.Value = V
                            Menu.Visible = false
                        end
                        Registrar()
                        Desenhar()
                        Chamar(Info.Callback, O.Value)
                    end)
                end
                Menu.Size = UDim2.new(1, 0, 0, math.min(#Valores * 30, Info.MaxHeight or 150))
                T.Text = #Escolhidos > 0 and (Info.Title .. ": " .. table.concat(Escolhidos, ", ")) or Info.Title
            end
            function O:SetValue(V) O.Value = Info.Multi and (V or {}) or V; Registrar(); Desenhar(); Chamar(Info.Callback, O.Value) end
            function O:SetValues(V) Valores = V or {}; Desenhar() end
            Topo.Activated:Connect(function() Menu.Visible = not Menu.Visible end)
            Fluent.Options[Id] = O
            Desenhar()
            if Antes ~= nil then Chamar(Info.Callback, O.Value) end
            return O
        end
    end

    function Fluent:CreateWindow(Info)
        ArquivoCfg = "TemasHub_" .. (tostring(Info.Title or "Hub"):gsub("[^%w]", "_")) .. ".json"
        pcall(function()
            local Dados = HttpService:JSONDecode(readfile(ArquivoCfg))
            if type(Dados) == "table" then Salvos = Dados end
        end)
        local Main = Caixa(Gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(642, 482), BackgroundColor3 = Fundo, BackgroundTransparency = 0.12, Active = true })
        Canto(Main, 8)
        local Tela = workspace.CurrentCamera.ViewportSize
        local Cabe = math.min((Tela.X - 20) / 642, (Tela.Y - 20) / 482) -- maior escala que cabe na tela
        local Normal, Grande = math.min(1, Cabe * 0.8), math.min(1.3, Cabe)
        local Escala = Novo("UIScale", { Scale = Normal }, Main)

        local Lado = Caixa(Main, { Size = UDim2.new(0, 208, 1, 0), BackgroundTransparency = 1 })
        local Alca = Caixa(Main, { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1 })
        Arrastar(Alca, Main, Conexoes)

        local Flutuante = Novo("ImageButton", { Position = UDim2.fromOffset(16, 90), Size = UDim2.fromOffset(46, 46), Visible = false,
            BackgroundColor3 = Fundo, Image = Opcoes.Icon and ("rbxthumb://type=Asset&id=" .. tostring(Opcoes.Icon) .. "&w=150&h=150")
                or ("rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150") }, Gui)
        Canto(Flutuante, 10)
        -- botões no canto superior direito, no estilo do Fluent, nas cores do tema
        local function BotaoJanela(Direita, Desenho, Acao)
            local Botao = Novo("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -Direita, 0, 7),
                Size = UDim2.fromOffset(32, 28), Text = "", AutoButtonColor = false, BackgroundColor3 = Item,
                BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 }, Main)
            Canto(Botao, 6)
            Desenho(Botao)
            Botao.MouseEnter:Connect(function() Botao.BackgroundTransparency = 0.2 end)
            Botao.MouseLeave:Connect(function() Botao.BackgroundTransparency = 1 end)
            Botao.MouseButton1Down:Connect(function() Botao.BackgroundTransparency = 0.5 end)
            Botao.MouseButton1Up:Connect(function() Botao.BackgroundTransparency = 0.2 end)
            Botao.Activated:Connect(function()
                Botao.BackgroundTransparency = 1 -- no celular não existe MouseLeave
                Acao()
            end)
        end
        BotaoJanela(72, function(B) -- minimizar
            Barra(B, 16, 14, 11, 1, 0)
        end, function() Main.Visible = false; Flutuante.Visible = true end)
        BotaoJanela(39, function(B) -- aumentar
            local Q = Barra(B, 16, 14, 9, 9, 0)
            Q.BackgroundTransparency = 1
            Canto(Q, 2)
            Novo("UIStroke", { Color = Branco, Thickness = 1 }, Q)
        end, function()
            Escala.Scale = Escala.Scale == Normal and Grande or Normal
            Main.Position = UDim2.fromScale(0.5, 0.5)
        end)
        BotaoJanela(6, function(B) -- fechar
            Barra(B, 16, 14, 13, 1, 45)
            Barra(B, 16, 14, 13, 1, -45)
        end, function() Fluent:Destroy() end)
        if Salvos.AutoMinimizar and Info.Settings ~= false then
            Main.Visible = false
            Flutuante.Visible = true
        end
        Flutuante.Activated:Connect(function() Main.Visible = true; Flutuante.Visible = false end)

        local Titulo = Texto(Lado, Info.Title or "", UDim2.fromOffset(16, 14), UDim2.fromOffset(152, 18), 14)
        Titulo.Font = Enum.Font.GothamBold
        Texto(Lado, Info.SubTitle or "", UDim2.fromOffset(16, 31), UDim2.fromOffset(152, 12), 9, Cinza)

        -- globo: copia o link (Info.Link ou o subtítulo)
        local Globo = Novo("TextButton", { Position = UDim2.fromOffset(176, 18), Size = UDim2.fromOffset(20, 20),
            Text = "", BackgroundColor3 = Item, BackgroundTransparency = 0.3, BorderSizePixel = 0 }, Lado)
        Canto(Globo, 10)
        Aro(Globo, 10, 10, 11, 11)
        Aro(Globo, 10, 10, 5, 11)
        Barra(Globo, 10, 10, 11, 1, 0)
        Globo.Activated:Connect(function()
            local Ok = pcall(function() setclipboard(Info.Link or Info.SubTitle or "") end)
            Fluent:Notify({ Title = Info.Title, Content = Ok and "Link copiado" or "Não foi possível copiar" })
        end)

        local function Divisor(X, Y, L, A)
            Caixa(Main, { Position = UDim2.fromOffset(X, Y), Size = UDim2.new(0, L, A == 0 and 1 or 0, A),
                BackgroundTransparency = 0.3 })
        end
        Divisor(208, 0, 1, 0)   -- vertical
        Divisor(12, 50, 196, 1) -- abaixo do título
        local Cabecalho = Texto(Main, "", UDim2.fromOffset(223, 14), UDim2.fromOffset(300, 18), 11)
        local Menu = Caixa(Lado, { Position = UDim2.fromOffset(14, 61), Size = UDim2.new(1, -26, 1, -71), BackgroundTransparency = 1 })
        Lista(Menu, 4)
        -- linha depois da última aba
        Caixa(Menu, { LayoutOrder = 1000, Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.3 })

        local Window, Abas = {}, {}
        function Window:SelectTab(N)
            for i, A in ipairs(Abas) do
                if not A.Removida then
                    A.Pagina.Visible = i == N
                    A.Botao.BackgroundTransparency = i == N and 0.6 or 1
                end
            end
            if Abas[N] then Cabecalho.Text = Abas[N].Nome end
        end

        function Window:RemoveTab(Nome)
            for _, A in ipairs(Abas) do
                if A.Nome == Nome and not A.Removida then
                    A.Removida = true
                    A.Pagina:Destroy()
                    A.Botao:Destroy()
                    Cabecalho.Text = ""
                    for i, B in ipairs(Abas) do
                        if not B.Removida then Window:SelectTab(i) break end
                    end
                    return
                end
            end
        end

        function Window:AddTab(Dados)
            local N = #Abas + 1
            local Botao = Novo("TextButton", { LayoutOrder = N, Size = UDim2.new(1, 0, 0, 32), Text = "",
                BackgroundColor3 = Item, BackgroundTransparency = 1, BorderSizePixel = 0 }, Menu)
            Canto(Botao)
            local Icone = Caixa(Botao, { Position = UDim2.fromOffset(19, 10), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1 })
            if Dados.Icon == "settings" then
                IconeEngrenagem(Icone)
            elseif Dados.Icon == "home" or Dados.Title == "Main" then
                IconeCasa(Icone)
            else
                IconeImagem(Icone)
            end
            Texto(Botao, Dados.Title, UDim2.fromOffset(36, 0), UDim2.new(1, -40, 1, 0), 11)

            local Pagina = Novo("ScrollingFrame", { Position = UDim2.fromOffset(217, 58), Size = UDim2.new(1, -226, 1, -64),
                BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, Main)
            local Colunas = {}
            for i = 1, 2 do
                Colunas[i] = Caixa(Pagina, { Position = UDim2.new(0.5 * (i - 1), (i - 1) * 5, 0, 0),
                    Size = UDim2.new(0.5, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
                Lista(Colunas[i], 8)
            end
            Abas[N] = { Pagina = Pagina, Botao = Botao, Nome = Dados.Title }
            Botao.Activated:Connect(function() Window:SelectTab(N) end)

            local Total = 0
            local function Painel(Titulo, Lado2)
                Total += 1
                local Coluna = Lado2 == "Left" and 1 or Lado2 == "Right" and 2 or (Total - 1) % 2 + 1
                local P = Caixa(Colunas[Coluna], { LayoutOrder = Total, Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 0.75 })
                Canto(P, 8)
                Lista(P, 3)
                Novo("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, P)
                if Titulo then
                    local Topo = Caixa(P, { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 })
                    Texto(Topo, Titulo, UDim2.fromOffset(4, 0), UDim2.new(1, -8, 1, 0), 12).Font = Enum.Font.GothamBold
                end
                return P
            end

            local Tab, Solto = {}, nil
            Controles(Tab, function()
                Solto = Solto or Painel(nil)
                return Solto
            end)
            function Tab:AddSection(Titulo, Lado2) -- Lado2: "Left" ou "Right" (opcional)
                local P = Painel(Titulo, Lado2)
                local Secao = {}
                Controles(Secao, function() return P end)
                return Secao
            end
            if N == 1 then Window:SelectTab(1) end
            return Tab
        end

        -- aba Settings, criada depois das abas do script
        task.defer(function()
            if Fluent.Unloaded or Info.Settings == false then return end
            local Secao = Window:AddTab({ Title = "Settings", Icon = "settings" }):AddSection("Aparência")
            Secao:AddDropdown("TemaGui", {
                Title = "Tema", Values = Ordem, Default = Atual, MaxHeight = 300, Save = false,
                Callback = function(Nome)
                    Aplicar(Nome, Gui)
                    pcall(function() writefile(ARQUIVO, Atual) end)
                end
            })
            -- com o auto execute ligado, a Gui já abre só com o botão flutuante
            Secao:AddToggle("AutoMinimizar", { Title = "Minimizar ao abrir", Default = false })
        end)

        return Window
    end

    pcall(function()
        local Salvo = readfile(ARQUIVO)
        if Temas[Salvo] then Aplicar(Salvo, Gui) end
    end)

    return Fluent
end

return Library
