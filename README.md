# Fx Library v2

Biblioteca de GUI em Luau para Roblox com identidade propria: cantos retos, losangos dourados, titulos serifados e paineis separados. Funciona em PC e celular, com icones Lucide.

## Carregar

```lua
local Fx = loadstring(game:HttpGet("https://raw.githubusercontent.com/abublibuaakab/FxLibraryV2/main/Source.lua"))()
```

O Source.lua baixa as 8 partes da pasta parts e junta tudo.

## Janela

```lua
local Window = Fx:CreateWindow({Title = "Fx Hub", Subtitle = "Luxury", Icon = "gem", Size = Vector2.new(660, 440), ToggleKey = Enum.KeyCode.RightShift, Accent = Color3.fromRGB(201, 168, 106), ConfigFolder = "FxHub", Font = "Gotham", TitleFont = "Merriweather", Density = "Compact", Background = 123456789, Discord = "https://discord.gg/FZNKhzZGY6", CompactTabs = false, TabPosition = "Left"})
local Tab = Window:AddTab({Title = "Principal", Icon = "house", Group = "Geral", Badge = "Novo"})
Window:AddSettingsTab()
```

Metodos da janela: SetBackground, SetBackgroundOpacity, SetBackgroundFit, SelectTab, SetSearch, SetSidebar, SetCompactTabs, SetTabPosition, SetFullscreen, Toggle, SetTitle, SetToggleKey, Destroy.

- Abas compactas: `CompactTabs = true` ou `Window:SetCompactTabs(true)` mostra so os icones, sem o nome
- Lugar das abas: `TabPosition = "Left"`, `"Right"`, `"Top"` ou `"Bottom"`, ou `Window:SetTabPosition(nome)` a qualquer momento. Em Cima e Embaixo as abas viram uma barra horizontal

## Componentes

AddSection, AddDivider, AddLabel, AddParagraph, AddButton, AddToggle, AddSlider, AddProgress, AddInput, AddTextArea, AddKeybind, AddColorPicker, AddDropdown, AddList, AddImage, AddGroup, AddSegmented, AddStat, AddPreview.

Todo componente aceita Title, Description, Tooltip, Badge, Flag e Callback. Toggles aceitam `toggle:AddKeybind{}` e `toggle:AddColorPicker{}`.

### Preview de imagem e modelo 3D

```lua
local preview = Tab:AddPreview({Title = "Preview", Height = 170, Image = 123456789, Model = "Player", Spin = true})
preview:SetImage("gem")
preview:SetModel(workspace.Model)
preview:SetSpin(false)
```

- Image aceita numero do asset, rbxassetid, link ou nome de icone Lucide
- Model aceita uma Instance, `"Player"` para o seu personagem ou o numero de um asset (precisa de `game:GetObjects` no executor)
- Com imagem e modelo juntos, o preview divide ao meio. Arraste para girar o modelo

## Biblioteca

- Temas: Champagne, Obsidian, Platinum, RoseGold, Emerald, Onyx, Bordeaux, Light, Ivory via `Fx:SetTheme(nome)` e `Fx:SetAccent(cor)`
- Fonte: `Fx:SetFont(texto, titulos)` com Gotham, Montserrat, Ubuntu, Nunito, Roboto, Merriweather, Oswald, Code, Arimo ou SourceSans
- Estilo: `Fx:SetStyle("Density", "Compact" ou "Normal" ou "Wide")`, `Fx:SetStyle("Scale", 80 a 120)`, `Fx:SetStyle("Panel", 0 a 90)`, `Fx:SetStyle("Slider", "Diamond" ou "Circle" ou "Square" ou "Pill" ou "Bar")`, `Fx:SetStyle("Switch", "Square" ou "Pill" ou "Check")`
- Presets: `Fx:SetPreset("Luxo" ou "Minimal" ou "Neon")` ajusta tema, fonte, formas e densidade de uma vez
- Sons: `Fx.Sound = false` desliga os cliques da interface
- Fundo: `Background` aceita o numero do asset de imagem ou rbxassetid. Precisa ser Image, nao Decal
- Avisos: `Fx:Notify{Title, Content, Type, Duration}`
- Dialogo: `Fx:Dialog{Title, Content, Confirm, Cancel, Callback}`
- HUD: `Fx:Overlay{Title, Fps, Ping, Memory, Players, Time}` mostra cada dado com seu icone. Para itens proprios use `overlay:AddItem("zap", function() return "texto" end)`
- Configs: SaveConfig, LoadConfig, DeleteConfig, ListConfigs, ExportConfig, ImportConfig, SetAutoload
- `Fx:OnChange(function(flag, value) end)` e `Fx:Unload()`

## Mobile

Alvos de toque maiores, botao flutuante arrastavel, tela cheia e coluna unica em telas estreitas.

## Comunidade

Entre no Discord: https://discord.gg/FZNKhzZGY6
