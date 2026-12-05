local Fx = loadstring(game:HttpGet("https://raw.githubusercontent.com/abublibuaakab/FxLibraryV2/main/Source.lua"))()

local Window = Fx:CreateWindow({
	Title = "Fx Hub",
	Subtitle = "Luxury Minimalism",
	Icon = "gem",
	Size = Vector2.new(660, 440),
	ToggleKey = Enum.KeyCode.RightShift,
	Accent = Color3.fromRGB(201, 168, 106),
	ConfigFolder = "FxHub",
	Font = "Gotham",
	TitleFont = "Merriweather",
	Density = "Normal",
	Discord = "https://discord.gg/FZNKhzZGY6",
})

local Main = Window:AddTab({Title = "Principal", Icon = "house", Group = "Geral"})
local Player = Window:AddTab({Title = "Jogador", Icon = "user", Group = "Geral", Badge = "Novo"})
local Visual = Window:AddTab({Title = "Visual", Icon = "eye", Group = "Extras"})

Main:AddSection("Inicio")

Main:AddParagraph({
	Title = "Bem-vindo",
	Content = "Interface minimalista com suporte a PC e celular.",
})

Main:AddButton({
	Title = "Notificar",
	Description = "Mostra uma notificacao de sucesso",
	Icon = "bell",
	Callback = function()
		Fx:Notify({Title = "Fx Hub", Content = "Tudo funcionando", Type = "Success", Duration = 4})
	end,
})

Main:AddButton({
	Title = "Confirmar",
	Description = "Abre uma janela de confirmacao",
	Icon = "shield-check",
	Callback = function()
		Fx:Dialog({
			Title = "Tem certeza?",
			Content = "Essa acao pode ser desfeita depois.",
			Confirm = "Sim",
			Cancel = "Nao",
			Callback = function(accepted)
				Fx:Notify({Title = "Resposta", Content = accepted and "Confirmado" or "Cancelado", Type = accepted and "Success" or "Warning"})
			end,
		})
	end,
})

local Auto = Main:AddGroup({Title = "Automatico", Icon = "zap"})

local Mode = Auto:AddToggle({
	Title = "Modo automatico",
	Description = "Liga ou desliga a rotina principal",
	Default = false,
	Flag = "AutoMode",
	Tooltip = "Executa a rotina sozinha",
	Callback = function(value)
		print("AutoMode", value)
	end,
})

Mode:AddKeybind({Default = Enum.KeyCode.F, Mode = "Toggle", Flag = "AutoKey"})
Mode:AddColorPicker({Default = Color3.fromRGB(201, 168, 106), Flag = "AutoColor"})

Auto:AddSlider({
	Title = "Intervalo",
	Min = 1,
	Max = 20,
	Default = 5,
	Suffix = " s",
	Flag = "Interval",
})

Player:AddSection("Movimento")

Player:AddSlider({
	Title = "Velocidade",
	Description = "Toque duas vezes para resetar",
	Min = 16,
	Max = 120,
	Default = 16,
	Suffix = " st/s",
	Flag = "WalkSpeed",
	Callback = function(value)
		local character = game.Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = value
		end
	end,
})

Player:AddDropdown({
	Title = "Equipe",
	Values = {"Alpha", "Beta", "Gamma", "Delta", "Omega", "Sigma", "Zeta"},
	Default = "Alpha",
	Flag = "Team",
})

Player:AddDropdown({
	Title = "Alvos",
	Values = {"Jogadores", "NPCs", "Itens"},
	Multi = true,
	Flag = "Targets",
})

Player:AddInput({Title = "Apelido", Placeholder = "Digite aqui", Flag = "Nick"})
Player:AddTextArea({Title = "Notas", Placeholder = "Anotacoes", Height = 80, Flag = "Notes"})

Visual:AddSection("Aparencia")

Visual:AddColorPicker({Title = "Cor de destaque", Default = Color3.fromRGB(201, 168, 106), Flag = "Accent", Callback = function(color)
	Fx:SetAccent(color)
end})

Visual:AddDropdown({
	Title = "Tema",
	Values = Fx.ThemeNames,
	Default = "Champagne",
	Callback = function(name)
		Fx:SetTheme(name)
	end,
})

Visual:AddProgress({Title = "Carregamento", Default = 65})

Visual:AddSegmented({
	Title = "Densidade",
	Values = {"Compacta", "Normal", "Ampla"},
	Default = "Normal",
	Flag = "Density",
	Callback = function(value)
		Fx:SetStyle("Density", value == "Compacta" and "Compact" or value == "Ampla" and "Wide" or "Normal")
	end,
})

Visual:AddStat({Title = "Sessao ativa", Value = "00:42:10"})

Window:AddSettingsTab()

Fx:Overlay({Title = "Fx Hub", Fps = true, Ping = true})
