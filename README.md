# Fx Library v2

Biblioteca de GUI em Luau para Roblox com identidade propria: cantos retos, losangos dourados, titulos serifados e paineis separados. Funciona em PC e celular, com icones Lucide.

## Carregar

```lua
local Fx = loadstring(game:HttpGet("https://raw.githubusercontent.com/abublibuaakab/FxLibraryV2/main/Source.lua"))()
```

O Source.lua baixa as 8 partes da pasta parts e junta tudo.

## Janela

```lua
local Window = Fx:CreateWindow({Title = "Fx Hub", Subtitle = "Luxury", Icon = "gem", Size = Vector2.new(660, 440), ToggleKey = Enum.KeyCode.RightShift, Accent = Color3.fromRGB(201, 168, 106), ConfigFolder = "FxHub"})
local Tab = Window:AddTab({Title = "Principal", Icon = "house", Group = "Geral", Badge = "Novo"})
Window:AddSettingsTab()
```

Metodos da janela: SelectTab, SetSearch, SetSidebar, SetFullscreen, Toggle, SetTitle, SetToggleKey, Destroy.

## Componentes

AddSection, AddDivider, AddLabel, AddParagraph, AddButton, AddToggle, AddSlider, AddProgress, AddInput, AddTextArea, AddKeybind, AddColorPicker, AddDropdown, AddList, AddImage, AddGroup, AddSegmented, AddStat.

Todo componente aceita Title, Description, Tooltip, Badge, Flag e Callback. Toggles aceitam `toggle:AddKeybind{}` e `toggle:AddColorPicker{}`.

## Biblioteca

- Temas: Champagne, Obsidian, Platinum, RoseGold, Emerald, Light via `Fx:SetTheme(nome)` e `Fx:SetAccent(cor)`
- Avisos: `Fx:Notify{Title, Content, Type, Duration}`
- Dialogo: `Fx:Dialog{Title, Content, Confirm, Cancel, Callback}`
- HUD: `Fx:Overlay{Title, Fps, Ping}`
- Configs: SaveConfig, LoadConfig, DeleteConfig, ListConfigs, ExportConfig, ImportConfig, SetAutoload
- `Fx:OnChange(function(flag, value) end)` e `Fx:Unload()`

## Mobile

Alvos de toque maiores, botao flutuante arrastavel, tela cheia e coluna unica em telas estreitas.
