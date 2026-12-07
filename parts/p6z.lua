function Library:Demo(options)
	options = options or {}
	local window = Library:CreateWindow({
		Title = options.Title or "Fx Library",
		Subtitle = "Demonstracao",
		Icon = "gem",
		Size = Vector2.new(700, 460),
		ConfigFolder = "FxDemo",
		Discord = options.Discord,
		Particles = true,
		Tutorial = options.Tutorial,
	})
	local home = window:AddTab({Title = "Inicio", Icon = "house", Group = "Geral"})
	local visual = window:AddTab({Title = "Preview", Icon = "image", Group = "Geral", Badge = "Novo"})
	local data = window:AddTab({Title = "Dados", Icon = "activity", Group = "Extras"})
	home:AddSection("Componentes")
	home:AddParagraph({
		Title = "Fx Library",
		Content = "Tudo o que a biblioteca tem, funcionando. Clique com o botao direito numa opcao para favoritar e aperte Ctrl+K para buscar.",
	})
	home:AddButton({
		Title = "Notificar",
		Description = "Mostra um aviso com barra de tempo",
		Icon = "bell",
		Callback = function()
			Library:Notify({Title = "Fx Library", Content = "Tudo funcionando", Type = "Success", Duration = 4})
		end,
	})
	home:AddToggle({Title = "Interruptor", Description = "Troque o formato nos Ajustes", Default = true, Flag = "DemoToggle"})
	home:AddSlider({Title = "Controle", Min = 0, Max = 100, Default = 40, Suffix = "%", Flag = "DemoSlider"})
	home:AddSegmented({Title = "Modo", Values = {"Suave", "Normal", "Forte"}, Default = "Normal", Flag = "DemoMode"})
	home:AddDropdown({Title = "Lista", Values = {"Ouro", "Prata", "Bronze"}, Default = "Ouro", Flag = "DemoList"})
	home:AddColorPicker({Title = "Cor", Default = Color3.fromRGB(201, 168, 106), Flag = "DemoColor"})
	home:AddInput({Title = "Campo", Placeholder = "Digite aqui", Flag = "DemoInput"})
	home:AddKeybind({Title = "Atalho", Default = Enum.KeyCode.F, Flag = "DemoKey"})
	home:AddProgress({Title = "Progresso", Default = 65, Flag = "DemoProgress"})
	home:AddStat({Title = "Versao", Value = Library.Version})
	visual:AddSection("Imagem e modelo 3D")
	visual:AddPreview({Title = "Seu personagem", Height = 190, Model = "Player", Image = "gem", Spin = true})
	visual:AddPreview({Title = "So imagem", Height = 110, Image = "sparkles"})
	data:AddSection("Ao vivo")
	data:AddGraph({
		Title = "FPS",
		Height = 80,
		Suffix = " fps",
		Getter = function()
			return workspace:GetRealPhysicsFPS()
		end,
	})
	data:AddMinimap({Title = "Jogadores perto", Height = 150, Range = 150})
	data:AddConsole({Title = "Registro", Height = 120})
	window:AddSettingsTab()
	return window
end
