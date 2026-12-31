local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/carlin747/TemasUI/main/Temas.lua"))()
local Fluent = Library.Fluent() -- com ícone: Library.Fluent({ Icon = 123456789 })

local Window = Fluent:CreateWindow({
    Title = "Meu Hub",
    SubTitle = "discord.gg/seulink",
    -- Settings = false, -- tire o "--" para desativar a aba Settings
})

local Main = Window:AddTab({ Title = "Main" })
local Exemplo = Main:AddSection("Exemplo", "Left")

Exemplo:AddToggle("MeuToggle", {
    Title = "Meu Toggle",
    Default = false,
    Callback = function(ligado)
        print("Toggle:", ligado)
    end,
})

Exemplo:AddDropdown("MinhaSelecao", {
    Title = "Selecionar",
    Values = { "Opção 1", "Opção 2", "Opção 3" },
    Callback = function(escolha)
        print("Selecionado:", escolha)
    end,
})
