local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/carlin747/TemasUI/main/Temas.lua"))()
local Fluent = Library.Fluent()

local Window = Fluent:CreateWindow({ Title = "Meu Menu", SubTitle = "v1" })
local Main = Window:AddTab({ Title = "Main" })

Main:AddToggle("MeuToggle", {
    Title = "Meu Toggle",
    Default = false,
    Callback = function(ligado)
        print("Toggle:", ligado)
    end,
})

Main:AddButton({
    Title = "Meu Botão",
    Callback = function()
        Fluent:Notify({ Title = "Meu Menu", Content = "Funcionou!" })
    end,
})
