local function capitalize(value)
	return (string.gsub(value, "^%l", string.upper))
end

local function makeParticles(parent)
	local layer = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 0,
		Visible = false,
		Parent = parent,
	})
	local pool = {}
	for index = 1, 40 do
		local size = math.random(2, 4)
		local dot = create("Frame", {
			Size = UDim2.fromOffset(size, size),
			Rotation = 45,
			BackgroundTransparency = 0.7,
			BorderSizePixel = 0,
			Visible = false,
			Parent = layer,
		})
		bind(dot, "BackgroundColor3", "Accent")
		pool[index] = {
			Dot = dot,
			X = math.random(),
			Y = math.random(),
			Speed = 0.02 + math.random() * 0.05,
			Drift = (math.random() - 0.5) * 0.02,
			Phase = math.random() * 6.28,
		}
	end
	local object = {Active = false, Amount = 24}
	local function applyAmount()
		for index, entry in ipairs(pool) do
			entry.Dot.Visible = object.Active and index <= object.Amount
		end
	end
	connect(RunService.Heartbeat, function(delta)
		if not object.Active then
			return
		end
		for index = 1, object.Amount do
			local entry = pool[index]
			entry.Y = entry.Y - entry.Speed * delta
			entry.X = (entry.X + entry.Drift * delta) % 1
			entry.Phase = entry.Phase + delta
			if entry.Y < -0.05 then
				entry.Y = 1.05
				entry.X = math.random()
			end
			entry.Dot.Position = UDim2.fromScale(entry.X, entry.Y)
			entry.Dot.BackgroundTransparency = 0.6 + math.sin(entry.Phase * 2) * 0.2
		end
	end)
	function object:Set(on)
		object.Active = on and true or false
		layer.Visible = object.Active
		applyAmount()
	end
	function object:SetAmount(value)
		object.Amount = math.clamp(math.floor(tonumber(value) or 24), 1, 40)
		applyAmount()
	end
	return object
end

local function extendWindow(window, context)
	local scale = context.Scale
	local options = context.Options
	local main = window.Main
	local flashLine = function(frame)
		local line = frame:FindFirstChildOfClass("UIStroke")
		if line then
			tween(line, {Color = Theme.Accent}, 0.2)
			task.delay(0.9, function()
				if line.Parent then
					tween(line, {Color = Theme.Border}, 0.4)
				end
			end)
		end
	end
	window.Commands = {}
	window.Favorites = {}
	window.Secondary = nil
	window.BlurSize = 0
	function window:AddCommand(title, iconName, run, key)
		table.insert(window.Commands, {Title = title, Icon = iconName, Run = run, Key = key})
	end
	local particles = makeParticles(main)
	function window:SetParticles(on)
		particles:Set(on)
	end
	function window:SetParticleAmount(value)
		particles:SetAmount(value)
	end
	local function applyBlur()
		Library:Blur(window.Visible and window.BlurSize or 0)
	end
	function window:SetBlur(size)
		window.BlurSize = tonumber(size) or 0
		applyBlur()
	end
	function window:Jump(tab, item)
		if not window.Visible then
			window:Toggle(true)
		end
		window:SelectTab(tab)
		task.delay(0.4, function()
			local scroller = tab.Scroller
			local factor = math.max(scale.Scale, 0.1)
			local offset = (item.Frame.AbsolutePosition.Y - scroller.AbsolutePosition.Y) / factor + scroller.CanvasPosition.Y - 40
			scroller.CanvasPosition = Vector2.new(0, math.max(offset, 0))
			flashLine(item.Frame)
		end)
	end

	local menuGui = create("ScreenGui", {
		Name = "FxMenu",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1600,
		Enabled = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(menuGui)
	local menuShade = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = menuGui,
	})
	local menuCard = create("CanvasGroup", {
		Size = UDim2.fromOffset(190, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Active = true,
		Parent = menuGui,
	})
	bind(menuCard, "BackgroundColor3", "Raised")
	round(menuCard, 10)
	stroke(menuCard, "Border")
	padding(menuCard, 6, 6, 6, 6)
	listLayout(menuCard, 2)
	local function closeMenu()
		menuGui.Enabled = false
	end
	connect(menuShade.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
			closeMenu()
		end
	end)
	local function showMenu(position, entries)
		for index, child in ipairs(menuCard:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for index, entry in ipairs(entries) do
			local button = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				LayoutOrder = index,
				Parent = menuCard,
			})
			bind(button, "BackgroundColor3", "Hover")
			round(button, 6)
			local symbol = icon(button, entry.Icon, 14, "Accent")
			symbol.AnchorPoint = Vector2.new(0, 0.5)
			symbol.Position = UDim2.new(0, 8, 0.5, 0)
			local label = text({
				TextSize = 12,
				Text = entry.Title,
				Position = UDim2.fromOffset(32, 0),
				Size = UDim2.new(1, -38, 1, 0),
				Parent = button,
			})
			bind(label, "TextColor3", "Text")
			connect(button.MouseEnter, function()
				tween(button, {BackgroundTransparency = 0}, 0.1)
			end)
			connect(button.MouseLeave, function()
				tween(button, {BackgroundTransparency = 1}, 0.1)
			end)
			connect(button.MouseButton1Click, function()
				closeMenu()
				fire(entry.Run)
			end)
		end
		local area = viewport()
		local height = #entries * 32 + 12
		menuCard.Position = UDim2.fromOffset(math.clamp(position.X, 8, math.max(area.X - 198, 8)), math.clamp(position.Y, 8, math.max(area.Y - height - 8, 8)))
		menuCard.GroupTransparency = 1
		menuGui.Enabled = true
		tween(menuCard, {GroupTransparency = 0}, 0.12)
	end

	local floatGui = create("ScreenGui", {
		Name = "FxFloat",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1400,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(floatGui)
	local floatCount = 0
	local function floatElement(element, title, tab, item)
		floatCount = floatCount + 1
		local isToggle = element.Type == "Toggle"
		local card = create("Frame", {
			Position = UDim2.fromOffset(20 + floatCount * 14, 120 + floatCount * 14),
			Size = UDim2.fromOffset(0, 34),
			AutomaticSize = Enum.AutomaticSize.X,
			BorderSizePixel = 0,
			Parent = floatGui,
		})
		bind(card, "BackgroundColor3", "Background")
		round(card, 8)
		stroke(card, "Accent", 0.4)
		padding(card, 12, 0, 12, 0)
		local layout = listLayout(card, 10, Enum.FillDirection.Horizontal)
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		local label = text({
			Weight = Enum.FontWeight.Medium,
			TextSize = 12,
			Text = capitalize(title),
			Size = UDim2.fromOffset(0, 34),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 1,
			Parent = card,
		})
		bind(label, "TextColor3", "Text")
		local value = text({
			TextSize = 12,
			Text = "",
			Size = UDim2.fromOffset(0, 34),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			Parent = card,
		})
		bind(value, "TextColor3", "Accent")
		local function paint()
			local ok, current = pcall(function()
				return element:Get()
			end)
			if not ok then
				return
			end
			if isToggle then
				value.Text = current and "ON" or "OFF"
				value.TextColor3 = current and Theme.Accent or Theme.Muted
			else
				value.Text = typeof(current) == "Color3" and "cor" or tostring(current)
			end
		end
		paint()
		task.spawn(function()
			while card.Parent do
				paint()
				task.wait(0.3)
			end
		end)
		connect(card.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton2 then
				card:Destroy()
				return
			end
			if pressed(input) then
				local last = input.Position
				local travelled = 0
				drag(input, function(position)
					local delta = position - last
					last = position
					travelled = travelled + delta.Magnitude
					if travelled > 6 then
						card.Position = UDim2.new(card.Position.X.Scale, card.Position.X.Offset + delta.X, card.Position.Y.Scale, card.Position.Y.Offset + delta.Y)
					end
				end, function()
					if travelled <= 6 then
						if isToggle then
							Library:Click()
							element:Set(not element:Get())
							paint()
						else
							window:Jump(tab, item)
						end
					end
				end)
			end
		end)
	end

	local favoriteTab = nil
	local favoriteRows = {}
	local favoriteSet = {}
	local pending = {}
	local favoritePath = Library.Folder .. "/favorites.json"
	local function saveFavorites()
		if not filesReady() then
			return
		end
		pcall(function()
			ensureFolder()
			local keys = {}
			for index, favorite in ipairs(window.Favorites) do
				table.insert(keys, favorite.Key)
			end
			writefile(favoritePath, HttpService:JSONEncode(keys))
		end)
	end
	local function rebuildFavorites()
		if not favoriteTab then
			favoriteTab = window:AddTab({Title = "Favoritos", Icon = "star", Description = "Atalhos para as opcoes marcadas"})
		end
		for index, frame in ipairs(favoriteRows) do
			frame:Destroy()
		end
		favoriteRows = {}
		table.clear(favoriteTab.Items)
		for index, favorite in ipairs(window.Favorites) do
			favoriteTab:AddButton({
				Title = capitalize(favorite.Title),
				Description = favorite.Tab.Title,
				Icon = "star",
				Callback = function()
					window:Jump(favorite.Tab, favorite.Item)
				end,
			})
			local added = favoriteTab.Items[#favoriteTab.Items]
			favorite.Frame = added.Frame
			table.insert(favoriteRows, added.Frame)
		end
	end
	local function addFavorite(tab, item, quiet)
		local key = tab.Title .. "|" .. item.Title
		if favoriteSet[key] then
			return
		end
		local favorite = {Key = key, Title = item.Title, Tab = tab, Item = item}
		favoriteSet[key] = favorite
		table.insert(window.Favorites, favorite)
		rebuildFavorites()
		saveFavorites()
		if not quiet then
			Library:Notify({Title = "Favorito", Content = capitalize(item.Title), Type = "Success", Duration = 2})
		end
	end
	local function removeFavorite(key)
		local favorite = favoriteSet[key]
		if not favorite then
			return
		end
		favoriteSet[key] = nil
		table.remove(window.Favorites, table.find(window.Favorites, favorite))
		rebuildFavorites()
		saveFavorites()
	end
	if filesReady() and isfile(favoritePath) then
		pcall(function()
			for index, key in ipairs(HttpService:JSONDecode(readfile(favoritePath))) do
				pending[key] = true
			end
		end)
	end
	task.spawn(function()
		while window.Gui.Parent do
			if next(pending) then
				for tabIndex, tab in ipairs(window.Tabs) do
					if tab ~= favoriteTab then
						for itemIndex, item in ipairs(tab.Items) do
							local key = tab.Title .. "|" .. item.Title
							if pending[key] then
								pending[key] = nil
								addFavorite(tab, item, true)
							end
						end
					end
				end
			end
			task.wait(1)
		end
	end)

	local function applySplit()
		local secondary = window.Secondary
		if secondary == window.Active then
			secondary = nil
			window.Secondary = nil
		end
		for index, tab in ipairs(window.Tabs) do
			if secondary and tab == window.Active then
				tab.Canvas.Visible = true
				tab.Canvas.Size = UDim2.new(0.5, -4, 1, 0)
			elseif secondary and tab == secondary then
				tab.Canvas.Visible = true
				tab.Canvas.Size = UDim2.new(0.5, -4, 1, 0)
				tab.Canvas.Position = UDim2.new(0.5, 4, 0, 0)
				tab.Canvas.GroupTransparency = 0
			else
				tab.Canvas.Size = UDim2.fromScale(1, 1)
			end
		end
	end
	local baseSelect = window.SelectTab
	function window:SelectTab(tab)
		if window.Secondary == tab then
			window.Secondary = nil
		end
		baseSelect(window, tab)
		task.defer(applySplit)
	end
	function window:SetSplit(tab)
		window.Secondary = tab
		applySplit()
		if not tab then
			for index, other in ipairs(window.Tabs) do
				other.Canvas.Visible = other == window.Active
			end
		end
	end

	local pill = nil
	local pillEnabled = false
	local function buildPill()
		pill = create("TextButton", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, topInset() + 10),
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 30,
			Parent = window.Gui,
		})
		bind(pill, "BackgroundColor3", "Background")
		create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = pill})
		stroke(pill, "Accent", 0.4)
		padding(pill, 14, 0, 14, 0)
		local layout = listLayout(pill, 8, Enum.FillDirection.Horizontal)
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		local mark = icon(pill, options.Icon or "gem", 14, "Accent")
		mark.LayoutOrder = 1
		mark.ZIndex = 31
		local name = text({
			Weight = Enum.FontWeight.Medium,
			TextSize = 12,
			Text = options.Title or "Fx Library",
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 2,
			ZIndex = 31,
			Parent = pill,
		})
		bind(name, "TextColor3", "Text")
		local fps = text({
			TextSize = 12,
			Text = "",
			Size = UDim2.fromOffset(0, 32),
			AutomaticSize = Enum.AutomaticSize.X,
			LayoutOrder = 3,
			ZIndex = 31,
			Parent = pill,
		})
		bind(fps, "TextColor3", "Muted")
		local frames = 0
		connect(RunService.RenderStepped, function()
			frames = frames + 1
		end)
		task.spawn(function()
			while pill.Parent do
				task.wait(0.5)
				fps.Text = math.floor(frames * 2) .. " FPS"
				frames = 0
			end
		end)
		connect(pill.InputBegan, function(input)
			if pressed(input) then
				local last = input.Position
				local travelled = 0
				drag(input, function(position)
					local delta = position - last
					last = position
					travelled = travelled + delta.Magnitude
					if travelled > 6 then
						pill.Position = UDim2.new(pill.Position.X.Scale, pill.Position.X.Offset + delta.X, pill.Position.Y.Scale, pill.Position.Y.Offset + delta.Y)
					end
				end, function()
					if travelled <= 6 then
						window:Toggle(true)
					end
				end)
			end
		end)
	end
	function window:SetPill(on)
		pillEnabled = on and true or false
		if pillEnabled and not pill then
			buildPill()
		end
		if pill then
			pill.Visible = pillEnabled and not window.Visible
		end
	end
	local baseToggle = window.Toggle
	function window:Toggle(shown)
		baseToggle(window, shown)
		if pill then
			pill.Visible = pillEnabled and not window.Visible
		end
		applyBlur()
	end

	local paletteGui = create("ScreenGui", {
		Name = "FxPalette",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1500,
		Enabled = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(paletteGui)
	local paletteShade = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.55,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = paletteGui,
	})
	local rowsMax = 8
	local paletteCard = create("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.16, 0),
		Size = UDim2.fromOffset(math.min(400, viewport().X - 32), 60 + rowsMax * 34),
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Active = true,
		Parent = paletteGui,
	})
	bind(paletteCard, "BackgroundColor3", "Background")
	round(paletteCard, 12)
	stroke(paletteCard, "Accent", 0.5)
	local paletteBox = create("TextBox", {
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.new(1, -24, 0, 36),
		ClearTextOnFocus = false,
		PlaceholderText = "Buscar opcao, aba ou comando",
		Text = "",
		FontFace = fontOf(Enum.FontWeight.Regular),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		BorderSizePixel = 0,
		Parent = paletteCard,
	})
	bind(paletteBox, "BackgroundColor3", "Surface")
	bind(paletteBox, "TextColor3", "Text")
	bind(paletteBox, "PlaceholderColor3", "Muted")
	round(paletteBox, 8)
	padding(paletteBox, 36, 0, 10, 0)
	local paletteMark = icon(paletteBox, "search", 14, "Muted")
	paletteMark.Position = UDim2.new(0, -24, 0.5, -7)
	local results = create("Frame", {
		Position = UDim2.fromOffset(0, 54),
		Size = UDim2.new(1, 0, 1, -58),
		BackgroundTransparency = 1,
		Parent = paletteCard,
	})
	padding(results, 8, 0, 8, 0)
	listLayout(results, 2)
	local shown = {}
	local selected = 1
	local function collect()
		local list = {}
		for index, command in ipairs(window.Commands) do
			table.insert(list, {Title = command.Title, Hint = command.Key or "Comando", Icon = command.Icon or "terminal", Run = command.Run, Key = string.lower(command.Title)})
		end
		for index, tab in ipairs(window.Tabs) do
			table.insert(list, {Title = tab.Title, Hint = "Aba", Icon = "panel-left", Key = string.lower(tab.Title), Run = function()
				window:SelectTab(tab)
			end})
			for itemIndex, item in ipairs(tab.Items) do
				if item.Title ~= "" then
					table.insert(list, {Title = capitalize(item.Title), Hint = tab.Title, Icon = "sliders-horizontal", Key = item.Title, Run = function()
						window:Jump(tab, item)
					end})
				end
			end
		end
		return list
	end
	local function paintSelection()
		for index, entry in ipairs(shown) do
			tween(entry.Button, {BackgroundTransparency = index == selected and 0 or 1}, 0.08)
		end
	end
	local function closePalette()
		if not paletteGui.Enabled then
			return
		end
		tween(paletteCard, {GroupTransparency = 1}, 0.15)
		task.delay(0.16, function()
			paletteGui.Enabled = false
		end)
	end
	local function runEntry(entry)
		closePalette()
		task.defer(function()
			fire(entry.Run)
		end)
	end
	local function refreshPalette()
		for index, child in ipairs(results:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		shown = {}
		local query = string.lower(paletteBox.Text)
		local ranked = {}
		for index, entry in ipairs(collect()) do
			local at = query == "" and 1 or string.find(entry.Key, query, 1, true)
			if at then
				table.insert(ranked, {Entry = entry, Rank = at * 100 + #entry.Key})
			end
		end
		table.sort(ranked, function(first, second)
			return first.Rank < second.Rank
		end)
		for index = 1, math.min(#ranked, rowsMax) do
			local entry = ranked[index].Entry
			local button = create("TextButton", {
				Size = UDim2.new(1, 0, 0, 32),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				LayoutOrder = index,
				Parent = results,
			})
			bind(button, "BackgroundColor3", "Raised")
			round(button, 8)
			local symbol = icon(button, entry.Icon, 14, "Accent")
			symbol.AnchorPoint = Vector2.new(0, 0.5)
			symbol.Position = UDim2.new(0, 10, 0.5, 0)
			local label = text({
				TextSize = 13,
				Text = entry.Title,
				Position = UDim2.fromOffset(34, 0),
				Size = UDim2.new(1, -130, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = button,
			})
			bind(label, "TextColor3", "Text")
			local hint = text({
				TextSize = 11,
				Text = entry.Hint,
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -10, 0, 0),
				Size = UDim2.new(0, 90, 1, 0),
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = button,
			})
			bind(hint, "TextColor3", "Muted")
			connect(button.MouseEnter, function()
				selected = index
				paintSelection()
			end)
			connect(button.MouseButton1Click, function()
				runEntry(entry)
			end)
			table.insert(shown, {Button = button, Entry = entry})
		end
		selected = 1
		paintSelection()
	end
	function window:OpenPalette()
		paletteBox.Text = ""
		refreshPalette()
		paletteCard.GroupTransparency = 1
		paletteGui.Enabled = true
		tween(paletteCard, {GroupTransparency = 0}, 0.18)
		task.defer(function()
			paletteBox:CaptureFocus()
		end)
	end
	function window:ClosePalette()
		closePalette()
	end
	connect(paletteBox:GetPropertyChangedSignal("Text"), refreshPalette)
	connect(paletteBox.FocusLost, function(enterPressed)
		if enterPressed and shown[selected] then
			runEntry(shown[selected].Entry)
		end
	end)
	connect(paletteShade.MouseButton1Click, closePalette)
	connect(UserInputService.InputBegan, function(input, processed)
		if paletteGui.Enabled then
			if input.KeyCode == Enum.KeyCode.Escape then
				closePalette()
			elseif input.KeyCode == Enum.KeyCode.Down then
				selected = math.min(selected + 1, math.max(#shown, 1))
				paintSelection()
			elseif input.KeyCode == Enum.KeyCode.Up then
				selected = math.max(selected - 1, 1)
				paintSelection()
			end
		end
		if input.KeyCode == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
			if paletteGui.Enabled then
				closePalette()
			elseif not processed and window.Visible then
				window:OpenPalette()
			end
		end
	end)

	local function findElement(item)
		for flag, element in pairs(Library.Elements) do
			if element.Row == item.Frame then
				return element
			end
		end
		return nil
	end
	local function openMenuAt(position)
		if not window.Visible then
			return
		end
		for index, tab in ipairs(window.Tabs) do
			if inside(position, tab.Button) then
				local entries = {}
				if tab ~= window.Active then
					table.insert(entries, {Title = "Abrir ao lado", Icon = "columns-2", Run = function()
						window:SetSplit(tab)
					end})
				end
				if window.Secondary then
					table.insert(entries, {Title = "Fechar divisao", Icon = "x", Run = function()
						window:SetSplit(nil)
					end})
				end
				if #entries > 0 then
					showMenu(position, entries)
				end
				return
			end
		end
		local active = {window.Active, window.Secondary}
		for tabIndex, tab in pairs(active) do
			if tab then
				for itemIndex, item in ipairs(tab.Items) do
					if item.Frame.Visible and inside(position, item.Frame) then
						local entries = {}
						if tab == favoriteTab then
							for favoriteIndex, favorite in ipairs(window.Favorites) do
								if favorite.Frame == item.Frame then
									table.insert(entries, {Title = "Remover favorito", Icon = "star-off", Run = function()
										removeFavorite(favorite.Key)
									end})
								end
							end
						else
							local key = tab.Title .. "|" .. item.Title
							if item.Title ~= "" then
								if favoriteSet[key] then
									table.insert(entries, {Title = "Remover favorito", Icon = "star-off", Run = function()
										removeFavorite(key)
									end})
								else
									table.insert(entries, {Title = "Favoritar", Icon = "star", Run = function()
										addFavorite(tab, item)
									end})
								end
							end
							local element = findElement(item)
							if element and element.Type == "Toggle" then
								table.insert(entries, {Title = "Soltar na tela", Icon = "move", Run = function()
									floatElement(element, item.Title, tab, item)
								end})
							end
						end
						if #entries > 0 then
							showMenu(position, entries)
						end
						return
					end
				end
			end
		end
	end
	connect(UserInputService.InputBegan, function(input, processed)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			openMenuAt(input.Position)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			local origin = input.Position
			local scroller = window.Active and window.Active.Scroller
			local startCanvas = scroller and scroller.CanvasPosition
			task.delay(0.55, function()
				if input.UserInputState ~= Enum.UserInputState.End and (input.Position - origin).Magnitude < 8 and (not scroller or scroller.CanvasPosition == startCanvas) then
					openMenuAt(input.Position)
				end
			end)
		end
	end)

	function window:Tutorial(steps)
		steps = steps or {
			{Target = context.Sidebar, Title = "Abas", Text = "Troque de pagina aqui. Clique com o botao direito numa aba para abrir ao lado."},
			{Target = context.Content, Title = "Opcoes", Text = "Clique com o botao direito numa opcao para favoritar ou soltar na tela."},
			{Target = context.Controls, Title = "Controles", Text = "Busca, barra lateral, tela cheia, esconder e fechar. Ctrl+K abre a paleta de comandos."},
		}
		local layer = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = true,
			ZIndex = 50,
			Parent = main,
		})
		local dims = {}
		for index = 1, 4 do
			dims[index] = create("Frame", {
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.4,
				BorderSizePixel = 0,
				ZIndex = 50,
				Parent = layer,
			})
		end
		local frame = create("Frame", {
			Size = UDim2.fromOffset(10, 10),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 51,
			Parent = layer,
		})
		round(frame, 10)
		local frameStroke = create("UIStroke", {Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Theme.Accent, Parent = frame})
		local card = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -16),
			Size = UDim2.fromOffset(280, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BorderSizePixel = 0,
			ZIndex = 52,
			Parent = layer,
		})
		bind(card, "BackgroundColor3", "Background")
		round(card, 10)
		stroke(card, "Accent", 0.4)
		padding(card, 14, 12, 14, 12)
		listLayout(card, 6)
		local title = text({
			Serif = true,
			TextSize = 16,
			Text = "",
			Size = UDim2.new(1, 0, 0, 20),
			LayoutOrder = 1,
			ZIndex = 53,
			Parent = card,
		})
		bind(title, "TextColor3", "Text")
		local body = text({
			TextSize = 12,
			Text = "",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			LayoutOrder = 2,
			ZIndex = 53,
			Parent = card,
		})
		bind(body, "TextColor3", "Muted")
		local buttons = create("Frame", {
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
			ZIndex = 53,
			Parent = card,
		})
		local current = 0
		local function finish()
			layer:Destroy()
			if filesReady() then
				pcall(function()
					ensureFolder()
					writefile(Library.Folder .. "/tutorial.txt", "1")
				end)
			end
		end
		local nextButton = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(88, 28),
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			ZIndex = 54,
			Parent = buttons,
		})
		bind(nextButton, "BackgroundColor3", "Accent")
		round(nextButton, 6)
		local nextLabel = text({
			Weight = Enum.FontWeight.Bold,
			TextSize = 12,
			Text = "Proximo",
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 55,
			Parent = nextButton,
		})
		bind(nextLabel, "TextColor3", "Background")
		local skip = create("TextButton", {
			Size = UDim2.fromOffset(60, 28),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 54,
			Parent = buttons,
		})
		local skipLabel = text({
			TextSize = 12,
			Text = "Pular",
			Size = UDim2.fromScale(1, 1),
			ZIndex = 55,
			Parent = skip,
		})
		bind(skipLabel, "TextColor3", "Muted")
		local function show(index)
			local step = steps[index]
			if not step then
				finish()
				return
			end
			title.Text = step.Title
			body.Text = step.Text
			nextLabel.Text = index == #steps and "Concluir" or "Proximo"
			local factor = math.max(scale.Scale, 0.1)
			local origin = (step.Target.AbsolutePosition - main.AbsolutePosition) / factor
			local size = step.Target.AbsoluteSize / factor
			local hx = origin.X - 3
			local hy = origin.Y - 3
			local hw = size.X + 6
			local hh = size.Y + 6
			local total = main.AbsoluteSize / factor
			tween(frame, {Position = UDim2.fromOffset(hx, hy), Size = UDim2.fromOffset(hw, hh)}, 0.3)
			tween(dims[1], {Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(total.X, math.max(hy, 0))}, 0.3)
			tween(dims[2], {Position = UDim2.fromOffset(0, hy + hh), Size = UDim2.fromOffset(total.X, math.max(total.Y - hy - hh, 0))}, 0.3)
			tween(dims[3], {Position = UDim2.fromOffset(0, hy), Size = UDim2.fromOffset(math.max(hx, 0), hh)}, 0.3)
			tween(dims[4], {Position = UDim2.fromOffset(hx + hw, hy), Size = UDim2.fromOffset(math.max(total.X - hx - hw, 0), hh)}, 0.3)
		end
		connect(nextButton.MouseButton1Click, function()
			current = current + 1
			show(current)
		end)
		connect(skip.MouseButton1Click, finish)
		current = 1
		show(1)
	end
	task.defer(function()
		if options.Tutorial and window.Gui.Parent then
			local seen = false
			if filesReady() then
				seen = isfile(Library.Folder .. "/tutorial.txt")
			end
			if not seen then
				task.wait(1.6)
				if window.Gui.Parent then
					window:Tutorial()
				end
			end
		end
	end)

	window:AddCommand("Tela cheia", "maximize", function()
		window:SetFullscreen(not window.State.Fullscreen)
	end)
	window:AddCommand("Buscar opcoes", "search", function()
		window:SetSearch(true)
	end)
	window:AddCommand("Desfazer", "undo-2", function()
		Library:Undo()
	end, "Ctrl+Z")
	window:AddCommand("Refazer", "redo-2", function()
		Library:Redo()
	end, "Ctrl+Y")
	window:AddCommand("Tutorial", "circle-help", function()
		window:Tutorial()
	end)
	window:AddCommand("Esconder janela", "minus", function()
		window:Toggle(false)
	end)
end
