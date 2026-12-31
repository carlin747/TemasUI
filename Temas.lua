-- Temas.lua | visual escuro translúcido, barra lateral e duas colunas
local Library = {}

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Branco, Cinza = Color3.fromRGB(235, 235, 240), Color3.fromRGB(135, 135, 145)
local Fundo, Item = Color3.fromRGB(22, 22, 26), Color3.fromRGB(40, 40, 46)
local Destaque = Color3.fromRGB(200, 200, 210)

local C = Color3.fromRGB
-- cada tema: fundo, item, texto, texto fraco, destaque
local Temas = {
    Dark = { C(22,22,26), C(40,40,46), C(235,235,240), C(135,135,145), C(200,200,210) },
    AMOLED = { C(0,0,0), C(20,20,20), C(255,255,255), C(145,145,145), C(220,220,221) },
    Crimson = { C(30,12,16), C(55,24,30), C(255,240,242), C(180,135,142), C(220,55,75) },
    Emerald = { C(10,26,20), C(26,52,41), C(235,250,242), C(140,180,158), C(45,205,130) },
    Ocean = { C(10,19,29), C(25,47,65), C(235,249,255), C(140,175,195), C(45,175,220) },
    Amethyst = { C(22,15,34), C(51,35,72), C(248,240,255), C(175,150,195), C(165,105,230) },
    Gold = { C(25,21,12), C(58,47,25), C(255,248,225), C(185,165,120), C(230,180,65) },
    Snow = { C(245,247,250), C(222,228,238), C(28,34,45), C(100,110,125), C(85,115,155) },
}
local Ordem = { "Dark", "AMOLED", "Crimson", "Emerald", "Ocean", "Amethyst", "Gold", "Snow" }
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

    -- controles (usados por abas e seções)
    local function Controles(Obj, Destino)
        local function Linha(Altura)
            local F = Caixa(Destino(), { Size = UDim2.new(1, 0, 0, Altura or 34), BackgroundTransparency = 1 })
            return F
        end
        local function Clique(F)
            return Novo("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "" }, F)
        end

        function Obj:AddToggle(Id, Info)
            local F = Linha()
            local T = Texto(F, Info.Title, UDim2.fromOffset(4, 0), UDim2.new(1, -48, 1, 0), 12)
            local Trilho = Caixa(F, { Position = UDim2.new(1, -34, 0.5, -8), Size = UDim2.fromOffset(30, 16) })
            Canto(Trilho, 8)
            local Bola = Caixa(Trilho, { Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Cinza })
            Canto(Bola, 6)
            local O = { Value = Info.Default == true }
            local function Desenhar()
                Bola.Position = UDim2.fromOffset(O.Value and 16 or 2, 2)
                Bola.BackgroundColor3 = O.Value and Fundo or Cinza
                Trilho.BackgroundColor3 = O.Value and Destaque or Item
            end
            function O:SetValue(V) O.Value = V == true; Desenhar(); Chamar(Info.Callback, O.Value) end
            function O:SetTitle(V) T.Text = V end
            Clique(F).Activated:Connect(function() O:SetValue(not O.Value) end)
            Fluent.Options[Id] = O
            Desenhar()
            if O.Value then Chamar(Info.Callback, true) end
            return O
        end

        function Obj:AddButton(Info)
            local F = Linha()
            local T = Texto(F, Info.Title, UDim2.fromOffset(4, 0), UDim2.new(1, -28, 1, 0), 12)
            Texto(F, ">", UDim2.new(1, -16, 0, 0), UDim2.new(0, 12, 1, 0), 13, Cinza)
            Clique(F).Activated:Connect(function() Chamar(Info.Callback) end)
            return { SetTitle = function(_, V) T.Text = V end }
        end

        function Obj:AddInput(Id, Info)
            local F = Linha(50)
            Texto(F, Info.Title, UDim2.fromOffset(4, 0), UDim2.new(1, -8, 0, 18), 12)
            local B = Novo("TextBox", { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 28), Text = Info.Default or "",
                PlaceholderText = Info.Placeholder or "", BackgroundColor3 = Item, BorderSizePixel = 0, TextColor3 = Branco,
                TextSize = 11, Font = Enum.Font.Gotham, ClearTextOnFocus = false, ClipsDescendants = true }, F)
            Canto(B)
            local O = { Value = B.Text }
            local function Mudar() O.Value = B.Text; Chamar(Info.Callback, B.Text) end
            if Info.Finished then
                B.FocusLost:Connect(Mudar)
            else
                B:GetPropertyChangedSignal("Text"):Connect(Mudar)
            end
            Fluent.Options[Id] = O
            return O
        end

        function Obj:AddDropdown(Id, Info)
            local F = Linha()
            F.AutomaticSize = Enum.AutomaticSize.Y
            Lista(F, 3)
            local Topo = Novo("TextButton", { Size = UDim2.new(1, 0, 0, 34), Text = "", BackgroundColor3 = Item,
                BackgroundTransparency = 0.4, BorderSizePixel = 0 }, F)
            Canto(Topo)
            local T = Texto(Topo, Info.Title, UDim2.fromOffset(10, 0), UDim2.new(1, -36, 1, 0), 12)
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
                    local B = Novo("TextButton", { LayoutOrder = i, Size = UDim2.new(1, -4, 0, 28), BorderSizePixel = 0,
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
                        Desenhar()
                        Chamar(Info.Callback, O.Value)
                    end)
                end
                Menu.Size = UDim2.new(1, 0, 0, math.min(#Valores * 30, 150))
                T.Text = #Escolhidos > 0 and (Info.Title .. ": " .. table.concat(Escolhidos, ", ")) or Info.Title
            end
            function O:SetValue(V) O.Value = Info.Multi and (V or {}) or V; Desenhar(); Chamar(Info.Callback, O.Value) end
            function O:SetValues(V) Valores = V or {}; Desenhar() end
            Topo.Activated:Connect(function() Menu.Visible = not Menu.Visible end)
            Fluent.Options[Id] = O
            Desenhar()
            return O
        end
    end

    function Fluent:CreateWindow(Info)
        local Main = Caixa(Gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(640, 430), BackgroundColor3 = Fundo, BackgroundTransparency = 0.12, Active = true })
        Canto(Main, 10)
        local Tela = workspace.CurrentCamera.ViewportSize
        Novo("UIScale", { Scale = math.min(1, (Tela.X - 20) / 640, (Tela.Y - 20) / 430) }, Main)

        local Lado = Caixa(Main, { Size = UDim2.new(0, 190, 1, 0), BackgroundTransparency = 1 })
        local Alca = Caixa(Main, { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1 })
        Arrastar(Alca, Main, Conexoes)

        local Flutuante = Novo("ImageButton", { Position = UDim2.fromOffset(16, 90), Size = UDim2.fromOffset(46, 46), Visible = false,
            BackgroundColor3 = Fundo, Image = "rbxthumb://type=Asset&id=" .. tostring(Opcoes.Icon or 0) .. "&w=150&h=150" }, Gui)
        Canto(Flutuante, 10)
        local Bolinha = Novo("TextButton", { Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(12, 12), Text = "",
            BackgroundColor3 = Color3.fromRGB(240, 185, 50), BorderSizePixel = 0, ZIndex = 3 }, Main)
        Canto(Bolinha, 6)
        Bolinha.Activated:Connect(function() Main.Visible = false; Flutuante.Visible = true end)
        Flutuante.Activated:Connect(function() Main.Visible = true; Flutuante.Visible = false end)

        Texto(Lado, Info.Title or "", UDim2.fromOffset(16, 30), UDim2.fromOffset(166, 20), 17)
        Texto(Lado, Info.SubTitle or "", UDim2.fromOffset(16, 52), UDim2.fromOffset(166, 14), 10, Cinza)
        Caixa(Main, { Position = UDim2.fromOffset(190, 0), Size = UDim2.new(0, 1, 1, 0) })
        Caixa(Main, { Position = UDim2.fromOffset(0, 74), Size = UDim2.fromOffset(190, 1) })
        local Cabecalho = Texto(Main, "", UDim2.fromOffset(206, 14), UDim2.fromOffset(400, 18), 13)
        local Menu = Caixa(Lado, { Position = UDim2.fromOffset(10, 84), Size = UDim2.new(1, -20, 1, -94), BackgroundTransparency = 1 })
        Lista(Menu, 4)

        local Window, Abas = {}, {}
        function Window:SelectTab(N)
            for i, A in ipairs(Abas) do
                A.Pagina.Visible = i == N
                A.Botao.BackgroundTransparency = i == N and 0.3 or 1
            end
            if Abas[N] then Cabecalho.Text = Abas[N].Nome end
        end

        function Window:AddTab(Dados)
            local N = #Abas + 1
            local Botao = Novo("TextButton", { LayoutOrder = N, Size = UDim2.new(1, 0, 0, 32), Text = "",
                BackgroundColor3 = Item, BackgroundTransparency = 1, BorderSizePixel = 0 }, Menu)
            Canto(Botao)
            local Icone = Caixa(Botao, { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1 })
            Canto(Icone, Dados.Icon == "settings" and 6 or 3)
            Novo("UIStroke", { Color = Branco, Thickness = 1.5 }, Icone)
            Texto(Botao, Dados.Title, UDim2.fromOffset(32, 0), UDim2.new(1, -36, 1, 0), 12)

            local Pagina = Novo("ScrollingFrame", { Position = UDim2.fromOffset(198, 42), Size = UDim2.new(1, -204, 1, -48),
                BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, Main)
            local Colunas = {}
            for i = 1, 2 do
                Colunas[i] = Caixa(Pagina, { Position = UDim2.new(0.5 * (i - 1), (i - 1) * 2, 0, 0),
                    Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
                Lista(Colunas[i], 8)
            end
            Abas[N] = { Pagina = Pagina, Botao = Botao, Nome = Dados.Title }
            Botao.Activated:Connect(function() Window:SelectTab(N) end)

            local Total = 0
            local function Painel(Titulo)
                Total += 1
                local P = Caixa(Colunas[(Total - 1) % 2 + 1], { LayoutOrder = Total, Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 0.65 })
                Canto(P, 8)
                Lista(P, 4)
                Novo("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, P)
                if Titulo then Texto(P, Titulo, UDim2.new(), UDim2.new(1, 0, 0, 22), 13) end
                return P
            end

            local Tab, Solto = {}, nil
            Controles(Tab, function()
                Solto = Solto or Painel(nil)
                return Solto
            end)
            function Tab:AddSection(Titulo)
                local P = Painel(Titulo)
                local Secao = {}
                Controles(Secao, function() return P end)
                return Secao
            end
            if N == 1 then Window:SelectTab(1) end
            return Tab
        end

        -- aba Settings, criada depois das abas do script
        task.defer(function()
            if Fluent.Unloaded then return end
            local Secao = Window:AddTab({ Title = "Settings", Icon = "settings" }):AddSection("Aparência")
            Secao:AddDropdown("TemaGui", {
                Title = "Tema", Values = Ordem, Default = Atual,
                Callback = function(Nome)
                    Aplicar(Nome, Gui)
                    pcall(function() writefile(ARQUIVO, Atual) end)
                end
            })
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
