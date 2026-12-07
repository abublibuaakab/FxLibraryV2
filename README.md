# Fx Library v2

Biblioteca de GUI em Luau para Roblox com identidade propria: cantos retos, losangos dourados, titulos serifados e paineis separados. Funciona em PC e celular, com icones Lucide.

## Carregar

```lua
local Fx = loadstring(game:HttpGet("https://raw.githubusercontent.com/abublibuaakab/FxLibraryV2/main/Source.lua"))()
```

O Source.lua baixa as partes da pasta parts e junta tudo.

## Janela

```lua
local Window = Fx:CreateWindow({Title = "Fx Hub", Subtitle = "Luxury", Icon = "gem", Size = Vector2.new(660, 440), ToggleKey = Enum.KeyCode.RightShift, Accent = Color3.fromRGB(201, 168, 106), ConfigFolder = "FxHub", Font = "Gotham", TitleFont = "Merriweather", Density = "Compact", Background = 123456789, Discord = "https://discord.gg/FZNKhzZGY6", CompactTabs = false, TabPosition = "Left", Particles = false, Blur = 0, Cursor = false, Pill = false, Tutorial = true})
local Tab = Window:AddTab({Title = "Principal", Icon = "house", Group = "Geral", Badge = "Novo"})
Window:AddSettingsTab()
```

Metodos da janela: SetBackground, SetBackgroundOpacity, SetBackgroundFit, SelectTab, SetSearch, SetSidebar, SetCompactTabs, SetTabPosition, SetFullscreen, Toggle, SetTitle, SetToggleKey, SetParticles, SetParticleAmount, SetBlur, SetPill, SetSplit, OpenPalette, AddCommand, Tutorial, Destroy.

- Abas compactas: `CompactTabs = true` ou `Window:SetCompactTabs(true)` mostra so os icones
- Lugar das abas: `TabPosition = "Left"`, `"Right"`, `"Top"` ou `"Bottom"`, ou `Window:SetTabPosition(nome)`
- Paleta de comandos: `Ctrl+K` busca qualquer opcao, aba ou comando. Adicione os seus com `Window:AddCommand("Titulo", "icone", function() end)`
- Clique direito (ou segurar no celular) numa opcao: favoritar (vai para a aba Favoritos e fica salvo) ou soltar na tela como widget flutuante
- Clique direito numa aba: abrir ao lado (janela dividida)
- Particulas: `Window:SetParticles(true)` e `Window:SetParticleAmount(5 a 40)`
- Blur do jogo atras da janela: `Window:SetBlur(0 a 30)`
- Mini janela: `Window:SetPill(true)` vira uma pilula com FPS ao esconder
- Tutorial guiado: `Tutorial = true` mostra uma vez, ou `Window:Tutorial()`
- Modo atmosfera: `Window:SetAtmosphere(true)` liga particulas e paineis translucidos
- Abas pequenas viram so icones sozinhas em telas estreitas
- Busca sem resultado mostra a mensagem Nada encontrado
- Ajustes vem em tres abas: Ajustes, Comportamento e Sistema

## Componentes

AddSection, AddDivider, AddLabel, AddParagraph, AddButton, AddToggle, AddSlider, AddProgress, AddInput, AddTextArea, AddKeybind, AddColorPicker, AddDropdown, AddList, AddImage, AddGroup, AddSegmented, AddStat, AddPreview, AddGraph, AddMinimap, AddConsole.

Qualquer componente aceita `Symbol = "icone"` para mostrar um icone Lucide ao lado do titulo.

Todo componente aceita Title, Description, Tooltip, Badge, Flag e Callback. Toggles aceitam `toggle:AddKeybind{}` e `toggle:AddColorPicker{}`.

### Preview de imagem e modelo 3D

```lua
local preview = Tab:AddPreview({Title = "Preview", Height = 170, Image = 123456789, Model = "Player", Spin = true})
preview:SetImage("gem")
preview:SetModel(workspace.Model)
preview:SetSpin(false)
```

- Image aceita numero do asset, rbxassetid, link ou nome de icone Lucide
- Model aceita uma Instance, `"Player"` ou o numero de um asset (precisa de `game:GetObjects` no executor)

### Grafico, minimapa e registro

```lua
local graph = Tab:AddGraph({Title = "FPS", Height = 80, Samples = 40, Suffix = " fps", Getter = function() return workspace:GetRealPhysicsFPS() end})
graph:Push(60)
Tab:AddMinimap({Title = "Jogadores", Height = 150, Range = 120})
Tab:AddConsole({Title = "Registro", Height = 140})
Fx:Log("mensagem", "Success")
```

O console mostra tambem todos os avisos de `Fx:Notify`.

## Biblioteca

- Temas: Champagne, Obsidian, Platinum, RoseGold, Emerald, Onyx, Bordeaux, Light, Ivory via `Fx:SetTheme(nome)` e `Fx:SetAccent(cor)`. A troca de tema faz uma onda de cor (`Fx.Transition = false` desliga)
- Tema pela imagem: `Fx:ThemeFromImage(id)` tira a cor de destaque de uma imagem. Precisa de EditableImage no executor, retorna true ou false
- Fonte: `Fx:SetFont(texto, titulos)` com Gotham, Montserrat, Ubuntu, Nunito, Roboto, Merriweather, Oswald, Code, Arimo ou SourceSans
- Estilo: `Fx:SetStyle("Density", "Compact" ou "Normal" ou "Wide")`, `Fx:SetStyle("Scale", 80 a 120)`, `Fx:SetStyle("Panel", 0 a 90)`, `Fx:SetStyle("Slider", "Diamond" ou "Circle" ou "Square" ou "Pill" ou "Bar")`, `Fx:SetStyle("Switch", "Square" ou "Pill" ou "Check")`
- Presets: `Fx:SetPreset("Luxo" ou "Minimal" ou "Neon")`
- Gradiente nos acentos: `Fx:SetGradient(true)` ou `false`
- Perfis visuais: `Fx:SaveProfile(nome)`, `Fx:LoadProfile(nome)`, `Fx:ListProfiles()`
- Restaurar padrao: `Fx:ResetAll()` volta todas as opcoes ao valor inicial
- Demo pronta: `Fx:Demo()` abre uma janela de exemplo com tudo
- Sons: `Fx.Sound = false` desliga os cliques da interface
- Cursor: `Fx:Cursor(true)` troca o cursor por um losango com rastro (so PC)
- Blur: `Fx:Blur(0 a 56)`
- Desfazer e refazer: `Ctrl+Z`, `Ctrl+Y`, ou `Fx:Undo()` e `Fx:Redo()`
- Tela de chave: `Fx:KeyGate{Title, Note, Validate = function(chave) return true end, Callback, Wait = true}`
- Avisos: `Fx:Notify{Title, Content, Type, Duration}`
- Dialogo: `Fx:Dialog{Title, Content, Confirm, Cancel, Callback}`
- HUD: `Fx:Overlay{Title, Fps, Ping, Memory, Players, Time}` e `overlay:AddItem("zap", function() return "texto" end)`
- Configs: SaveConfig, LoadConfig, DeleteConfig, ListConfigs, ExportConfig, ImportConfig, SetAutoload
- `Fx:OnChange(function(flag, value) end)` e `Fx:Unload()`

## Mobile

Alvos de toque maiores, botao flutuante arrastavel, tela cheia e coluna unica em telas estreitas.

## Comunidade

Entre no Discord: https://discord.gg/FZNKhzZGY6
