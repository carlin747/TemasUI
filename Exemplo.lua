-- Troque SEU_USUARIO pelo seu usuario do GitHub
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/SEU_USUARIO/TemasUI/main/Temas.lua"))()

local Window = Library.CreateWindow({Title = "Meu Menu", SubTitle = "v1",
    -- Tire o "--" e ponha o numero da sua imagem
    -- Home = false,     -- remove a aba Home
    -- Settings = false, -- remove a aba Settings
    -- Icon = 123456789,
    -- Background = 123456789,
})
local Main = Window:AddTab("Main", "layers")

Main:AddToggle({
    Title = "Meu Toggle",
    Description = "Fica salvo ao executar de novo.",
    Default = false,
    Callback = function(ligado)
        print("Toggle:", ligado)
    end,
})

Main:AddButton({
    Title = "Meu Botão",
    Text = "Testar",
    Callback = function()
        Window:Notify("Funcionou!")
    end,
})

Main:AddLabel("Aviso", "Texto informativo.")

-- Alterar e remover
local aviso = Main:AddLabel("Antigo", "Este texto vai mudar.")
aviso:SetTitle("Novo nome")
aviso:SetDescription("Texto alterado.")
-- aviso:Remove()
-- Window:RemoveTab("Main")
-- Window:SetTitle("Outro nome", "v2")
