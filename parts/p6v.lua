Library.Version = "2.3.0"

do
	Themes.Sangue = palette({
		Background = Color3.fromRGB(8, 8, 8),
		Surface = Color3.fromRGB(13, 13, 13),
		Raised = Color3.fromRGB(19, 19, 19),
		Hover = Color3.fromRGB(28, 28, 28),
		Border = Color3.fromRGB(36, 31, 31),
		Accent = Color3.fromRGB(224, 27, 36),
		Text = Color3.fromRGB(238, 236, 236),
		Muted = Color3.fromRGB(126, 120, 120),
		Danger = Color3.fromRGB(255, 84, 84),
	})
	Themes.Carmesim = palette({
		Background = Color3.fromRGB(10, 5, 6),
		Surface = Color3.fromRGB(16, 8, 9),
		Raised = Color3.fromRGB(23, 12, 13),
		Hover = Color3.fromRGB(34, 17, 19),
		Border = Color3.fromRGB(52, 26, 28),
		Accent = Color3.fromRGB(170, 18, 30),
		Text = Color3.fromRGB(232, 224, 224),
		Muted = Color3.fromRGB(128, 108, 110),
		Danger = Color3.fromRGB(255, 84, 84),
	})
	Themes.Terminal = palette({
		Background = Color3.fromRGB(3, 6, 3),
		Surface = Color3.fromRGB(7, 12, 7),
		Raised = Color3.fromRGB(11, 18, 11),
		Hover = Color3.fromRGB(17, 27, 17),
		Border = Color3.fromRGB(24, 42, 24),
		Accent = Color3.fromRGB(0, 255, 102),
		Text = Color3.fromRGB(200, 255, 214),
		Muted = Color3.fromRGB(86, 130, 98),
		Danger = Color3.fromRGB(255, 84, 84),
	})
	Themes.Mono = palette({
		Background = Color3.fromRGB(9, 9, 9),
		Surface = Color3.fromRGB(15, 15, 15),
		Raised = Color3.fromRGB(21, 21, 21),
		Hover = Color3.fromRGB(30, 30, 30),
		Border = Color3.fromRGB(42, 42, 42),
		Accent = Color3.fromRGB(235, 235, 235),
		Text = Color3.fromRGB(235, 235, 235),
		Muted = Color3.fromRGB(118, 118, 118),
	})
	Themes.Branco = palette({
		Background = Color3.fromRGB(244, 244, 244),
		Surface = Color3.fromRGB(234, 234, 234),
		Raised = Color3.fromRGB(255, 255, 255),
		Hover = Color3.fromRGB(238, 238, 238),
		Border = Color3.fromRGB(214, 214, 214),
		Accent = Color3.fromRGB(214, 24, 34),
		Text = Color3.fromRGB(14, 14, 14),
		Muted = Color3.fromRGB(112, 112, 112),
		Danger = Color3.fromRGB(200, 30, 30),
	})
	Library.ThemeNames = {"Sangue", "Carmesim", "Terminal", "Mono", "Branco", "Obsidian", "Onyx"}
	for key, color in pairs(Themes.Sangue) do
		Theme[key] = color
	end
	Library.ThemeName = "Sangue"

	presets.Luxo = nil
	presets.Neon = nil
	presets.Agressivo = {Theme = "Sangue", Body = "Gotham", Title = "Oswald", Density = "Normal", Slider = "Bar", Switch = "Square", Panel = 0, Corner = "Sharp", Mark = "Bar"}
	presets.Terminal = {Theme = "Terminal", Body = "Code", Title = "Code", Density = "Compact", Slider = "Bar", Switch = "Square", Panel = 0, Corner = "Sharp", Mark = "Bar"}
	presets.Branco = {Theme = "Branco", Body = "Gotham", Title = "Oswald", Density = "Normal", Slider = "Bar", Switch = "Square", Panel = 0, Corner = "Sharp", Mark = "Bar"}
	presets.Minimal = {Theme = "Mono", Body = "Gotham", Title = "Gotham", Density = "Compact", Slider = "Bar", Switch = "Pill", Panel = 0, Corner = "Soft", Mark = "Diamond"}
	Library.PresetNames = {"Agressivo", "Terminal", "Branco", "Minimal"}

	local style = Library.Style
	style.Slider = "Bar"
	style.Switch = "Square"
	style.Corner = "Sharp"
	style.Mark = "Bar"
	style.Motion = "Seco"
	style.Grid = true
	style.Scan = true
	style.Glitch = true
	style.Caps = true

	Library:SetFont("Gotham", "Oswald")
	Library:SetGradient(false)

	local corners = {}
	local marks = {}
	local baseRound = round
	local baseDiamond = diamond
	local baseText = text
	local baseTween = tween
	local baseSetStyle = Library.SetStyle
	local baseSetPreset = Library.SetPreset
	local baseSetTheme = Library.SetTheme
	local baseNotify = Library.Notify

	local function applyCorners()
		for index = #corners, 1, -1 do
			local entry = corners[index]
			if entry.Corner.Parent then
				if Library.Style.Corner == "Sharp" then
					entry.Corner.CornerRadius = UDim.new(0, 0)
				else
					entry.Corner.CornerRadius = entry.Radius
				end
			else
				table.remove(corners, index)
			end
		end
	end

	round = function(parent, radius)
		local corner = baseRound(parent, radius)
		if #corners > 400 then
			applyCorners()
		end
		table.insert(corners, {Corner = corner, Radius = corner.CornerRadius})
		if Library.Style.Corner == "Sharp" then
			corner.CornerRadius = UDim.new(0, 0)
		end
		return corner
	end

	local function shapeMark(entry)
		if Library.Style.Mark == "Diamond" then
			entry.Mark.Rotation = 45
			entry.Mark.Size = UDim2.fromOffset(entry.Size, entry.Size)
		else
			entry.Mark.Rotation = 0
			entry.Mark.Size = UDim2.fromOffset(math.max(math.floor(entry.Size / 3), 2), math.floor(entry.Size * 1.6))
		end
	end

	local function applyMarks()
		for index = #marks, 1, -1 do
			local entry = marks[index]
			if entry.Mark.Parent then
				shapeMark(entry)
			else
				table.remove(marks, index)
			end
		end
	end

	diamond = function(parent, size, key)
		local mark = baseDiamond(parent, size, key)
		local entry = {Mark = mark, Size = size}
		table.insert(marks, entry)
		shapeMark(entry)
		return mark
	end

	text = function(properties)
		if properties.Serif and Library.Style.Caps ~= false and type(properties.Text) == "string" then
			properties.Text = string.upper(properties.Text)
		end
		return baseText(properties)
	end

	tween = function(instance, properties, duration, easing, direction)
		if Library.Style.Motion ~= "Suave" then
			if easing == Enum.EasingStyle.Back or easing == Enum.EasingStyle.Elastic or easing == Enum.EasingStyle.Bounce then
				easing = Enum.EasingStyle.Exponential
			end
			if duration == nil then
				duration = 0.18
			end
			if duration > 0 then
				duration = math.max(duration * 0.65, 0.07)
			end
		end
		return baseTween(instance, properties, duration, easing, direction)
	end

	local customStyle = {Corner = true, Mark = true, Motion = true, Grid = true, Scan = true, Glitch = true, Caps = true}

	function Library:SetStyle(key, value)
		if customStyle[key] then
			if value == nil then
				return
			end
			Library.Style[key] = value
			if key == "Corner" then
				applyCorners()
			elseif key == "Mark" then
				applyMarks()
			end
			baseSetStyle(Library, "Refresh", nil)
			return
		end
		baseSetStyle(Library, key, value)
	end

	function Library:SetPreset(name)
		local entry = presets[name]
		local done = baseSetPreset(Library, name)
		if done and entry then
			Library:SetStyle("Corner", entry.Corner or "Sharp")
			Library:SetStyle("Mark", entry.Mark or "Bar")
		end
		return done
	end

	local function glitchWindow(window)
		if Library.Style.Glitch == false or not window.Visible or window.State.Fullscreen or window.Glitching then
			return
		end
		window.Glitching = true
		local root = window.Root
		local main = window.Main
		local origin = root.Position
		task.spawn(function()
			for step = 1, 4 do
				if not root.Parent then
					return
				end
				root.Position = UDim2.new(origin.X.Scale, origin.X.Offset + math.random(-6, 6), origin.Y.Scale, origin.Y.Offset + math.random(-2, 2))
				local slice = create("Frame", {
					Position = UDim2.new(0, 0, math.random(), 0),
					Size = UDim2.new(1, 0, 0, math.random(3, 9)),
					BackgroundColor3 = Theme.Accent,
					BackgroundTransparency = 0.55,
					BorderSizePixel = 0,
					ZIndex = 45,
					Parent = main,
				})
				task.delay(0.07, function()
					slice:Destroy()
				end)
				task.wait(0.04)
			end
			if root.Parent then
				root.Position = origin
			end
			window.Glitching = false
		end)
	end

	function Library:SetTheme(value)
		baseSetTheme(Library, value)
		for index, window in ipairs(Library.Windows) do
			glitchWindow(window)
		end
	end

	function Library:Notify(options)
		if options and options.Type == "Error" then
			for index, window in ipairs(Library.Windows) do
				glitchWindow(window)
			end
		end
		return baseNotify(Library, options)
	end

	local crosshair = nil

	function Library:Cursor(on)
		if not on then
			if crosshair then
				crosshair:Destroy()
				crosshair = nil
			end
			UserInputService.MouseIconEnabled = true
			return
		end
		if crosshair or Library.Touch then
			return
		end
		crosshair = create("ScreenGui", {
			Name = "FxCursor",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 2000,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})
		mount(crosshair)
		local current = crosshair
		local function piece(width, height)
			local frame = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromOffset(width, height),
				BorderSizePixel = 0,
				Parent = current,
			})
			bind(frame, "BackgroundColor3", "Accent")
			return frame
		end
		local left = piece(7, 2)
		local right = piece(7, 2)
		local top = piece(2, 7)
		local bottom = piece(2, 7)
		local center = piece(2, 2)
		connect(RunService.RenderStepped, function()
			if not current.Parent then
				return
			end
			local position = UserInputService:GetMouseLocation()
			local x = position.X
			local y = position.Y
			left.Position = UDim2.fromOffset(x - 8, y)
			right.Position = UDim2.fromOffset(x + 8, y)
			top.Position = UDim2.fromOffset(x, y - 8)
			bottom.Position = UDim2.fromOffset(x, y + 8)
			center.Position = UDim2.fromOffset(x, y)
		end)
		UserInputService.MouseIconEnabled = false
		table.insert(Library.Guis, {
			Destroy = function()
				UserInputService.MouseIconEnabled = true
			end,
		})
	end

	Library.PanicOn = false
	Library.PanicKey = Enum.KeyCode.Delete
	local hiddenGuis = {}

	function Library:Panic(on)
		if on == nil then
			on = not Library.PanicOn
		end
		if on == Library.PanicOn then
			return
		end
		Library.PanicOn = on
		if on then
			hiddenGuis = {}
			for index, gui in ipairs(Library.Guis) do
				if typeof(gui) == "Instance" and gui:IsA("ScreenGui") and gui.Enabled then
					table.insert(hiddenGuis, gui)
					gui.Enabled = false
				end
			end
			Library:Blur(0)
			UserInputService.MouseIconEnabled = true
		else
			for index, gui in ipairs(hiddenGuis) do
				if gui.Parent then
					gui.Enabled = true
				end
			end
			hiddenGuis = {}
			if crosshair then
				UserInputService.MouseIconEnabled = false
			end
			for index, window in ipairs(Library.Windows) do
				if window.Visible then
					window:SetBlur(window.BlurSize)
				end
			end
		end
	end

	connect(UserInputService.InputBegan, function(input, processed)
		if input.KeyCode == Library.PanicKey and not UserInputService:GetFocusedTextBox() and not capture.Active then
			Library:Panic()
		end
	end)

	local streamerState = nil

	function Library:Streamer(on)
		if on then
			if streamerState then
				return
			end
			streamerState = {Accent = Theme.Accent, Sound = Library.Sound, Titles = {}}
			for index, window in ipairs(Library.Windows) do
				streamerState.Titles[window] = window.TitleText
				window:SetTitle("Painel")
			end
			Library:SetAccent(Color3.fromRGB(150, 150, 150))
			Library.Sound = false
		elseif streamerState then
			local saved = streamerState
			streamerState = nil
			Library:SetAccent(saved.Accent)
			Library.Sound = saved.Sound
			for window, title in pairs(saved.Titles) do
				if window.Gui and window.Gui.Parent then
					window:SetTitle(title)
				end
			end
		end
	end

	local function elementOf(item)
		for flag, element in pairs(Library.Elements) do
			if element.Row == item.Frame then
				return element
			end
		end
		return nil
	end

	local previousExtend = extendWindow

	extendWindow = function(window, context)
		local options = context.Options
		local wantSplash = options.Splash ~= false
		options.Splash = false
		previousExtend(window, context)
		local main = window.Main
		local root = window.Root
		window.TitleText = options.Title or "Fx Library"
		window.Splashing = false

		local baseSetTitle = window.SetTitle
		function window:SetTitle(value)
			window.TitleText = value
			if Library.Style.Caps ~= false then
				baseSetTitle(window, string.upper(value))
			else
				baseSetTitle(window, value)
			end
		end

		local function scan()
			if Library.Style.Scan == false then
				return
			end
			local line = create("Frame", {
				Position = UDim2.new(0, 0, 0, 0),
				Size = UDim2.new(1, 0, 0, 2),
				BackgroundColor3 = Theme.Accent,
				BorderSizePixel = 0,
				ZIndex = 40,
				Parent = main,
			})
			tween(line, {Position = UDim2.new(0, 0, 1, -2)}, 0.55, Enum.EasingStyle.Quad)
			tween(line, {BackgroundTransparency = 1}, 0.55, Enum.EasingStyle.Linear)
			task.delay(0.7, function()
				line:Destroy()
			end)
		end

		local grid = create("Frame", {
			Name = "Grid",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 2,
			Parent = main,
		})
		local columns = {}
		local rows = {}
		local function fillLines(list, count, vertical)
			for index = #list + 1, count do
				local line = create("Frame", {
					BackgroundColor3 = Theme.Accent,
					BackgroundTransparency = 0.95,
					BorderSizePixel = 0,
					ZIndex = 2,
					Parent = grid,
				})
				list[index] = line
			end
			for index, line in ipairs(list) do
				local used = index <= count
				line.Visible = used
				if used then
					if vertical then
						line.Position = UDim2.new(0, index * 32, 0, 0)
						line.Size = UDim2.new(0, 1, 1, 0)
					else
						line.Position = UDim2.new(0, 0, 0, index * 32)
						line.Size = UDim2.new(1, 0, 0, 1)
					end
				end
			end
		end
		local function rebuildGrid()
			fillLines(columns, math.min(math.floor(root.Size.X.Offset / 32), 70), true)
			fillLines(rows, math.min(math.floor(root.Size.Y.Offset / 32), 40), false)
		end
		rebuildGrid()
		local gridPending = false
		connect(root:GetPropertyChangedSignal("Size"), function()
			if gridPending then
				return
			end
			gridPending = true
			task.delay(0.2, function()
				gridPending = false
				if grid.Parent then
					rebuildGrid()
				end
			end)
		end)
		themed(function()
			grid.Visible = Library.Style.Grid ~= false
			for index, line in ipairs(columns) do
				line.BackgroundColor3 = Theme.Accent
			end
			for index, line in ipairs(rows) do
				line.BackgroundColor3 = Theme.Accent
			end
		end)

		local brackets = {}
		local function bracket(anchorX, anchorY)
			for index = 1, 2 do
				local piece = create("Frame", {
					AnchorPoint = Vector2.new(anchorX, anchorY),
					Position = UDim2.fromScale(anchorX, anchorY),
					Size = index == 1 and UDim2.fromOffset(14, 2) or UDim2.fromOffset(2, 14),
					BorderSizePixel = 0,
					ZIndex = 41,
					Parent = main,
				})
				bind(piece, "BackgroundColor3", "Accent")
				table.insert(brackets, piece)
			end
		end
		bracket(0, 0)
		bracket(1, 0)
		bracket(0, 1)
		bracket(1, 1)
		themed(function()
			for index, piece in ipairs(brackets) do
				piece.Visible = Library.Style.Corner == "Sharp"
			end
		end)

		local statusBar = nil
		local statusOn = false
		local function buildStatus()
			statusBar = create("Frame", {
				Position = UDim2.new(0, 0, 1, 6),
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				Visible = false,
				Parent = root,
			})
			local left = text({
				TextSize = 11,
				Text = "",
				Size = UDim2.new(0.7, 0, 1, 0),
				Parent = statusBar,
			})
			bind(left, "TextColor3", "Muted")
			local right = text({
				TextSize = 11,
				Text = "",
				TextXAlignment = Enum.TextXAlignment.Right,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, 0),
				Size = UDim2.new(0.3, 0, 1, 0),
				Parent = statusBar,
			})
			bind(right, "TextColor3", "Accent")
			local frames = 0
			connect(RunService.RenderStepped, function()
				frames = frames + 1
			end)
			task.spawn(function()
				while statusBar.Parent do
					task.wait(0.5)
					local fps = math.floor(frames * 2)
					frames = 0
					local ping = ""
					pcall(function()
						ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) .. " MS   "
					end)
					left.Text = fps .. " FPS   " .. ping .. os.date("%H:%M")
					right.Text = string.upper(Library:GetAutoload() or "sem config")
				end
			end)
		end
		function window:SetStatusBar(on)
			statusOn = on and true or false
			if statusOn and not statusBar then
				buildStatus()
			end
			if statusBar then
				statusBar.Visible = statusOn and window.Visible
			end
		end

		local previousToggle = window.Toggle
		function window:Toggle(shown)
			previousToggle(window, shown)
			if statusBar then
				statusBar.Visible = statusOn and window.Visible
			end
			if window.Visible and not window.Splashing then
				scan()
			end
		end

		function window:Glitch()
			glitchWindow(window)
		end

		window.Hotkeys = {}
		local function showHint(item, key)
			if not item.Hint then
				item.Hint = text({
					TextSize = 10,
					Text = "",
					TextXAlignment = Enum.TextXAlignment.Right,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -8, 0, 3),
					Size = UDim2.fromOffset(70, 12),
					ZIndex = 6,
					Parent = item.Frame,
				})
				bind(item.Hint, "TextColor3", "Muted")
			end
			item.Hint.Text = key and string.upper(key.Name) or ""
		end
		function window:ListToggles()
			local list = {}
			for tabIndex, tab in ipairs(window.Tabs) do
				for itemIndex, item in ipairs(tab.Items) do
					local element = elementOf(item)
					if element and element.Type == "Toggle" and item.Title ~= "" then
						table.insert(list, {Name = tab.Title .. " / " .. capitalize(item.Title), Element = element, Item = item})
					end
				end
			end
			return list
		end
		function window:SetHotkey(entry, key)
			if not entry then
				return
			end
			if key then
				window.Hotkeys[entry.Item] = {Key = key, Element = entry.Element}
			else
				window.Hotkeys[entry.Item] = nil
			end
			showHint(entry.Item, key)
		end
		connect(UserInputService.InputBegan, function(input, processed)
			if processed or capture.Active or UserInputService:GetFocusedTextBox() then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			for item, binding in pairs(window.Hotkeys) do
				if binding.Key == input.KeyCode then
					Library:Click()
					binding.Element:Set(not binding.Element:Get())
				end
			end
		end)

		window:AddCommand("Modo panico", "eye-off", function()
			Library:Panic(true)
		end, "Delete")
		window:AddCommand("Efeito glitch", "zap", function()
			glitchWindow(window)
		end)

		if wantSplash then
			window.Splashing = true
			local splash = create("Frame", {
				Size = UDim2.fromScale(1, 1),
				BorderSizePixel = 0,
				Active = true,
				ZIndex = 60,
				Parent = main,
			})
			bind(splash, "BackgroundColor3", "Background")
			local name = text({
				Serif = true,
				TextSize = 22,
				Text = options.Title or "Fx Library",
				TextXAlignment = Enum.TextXAlignment.Center,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, -8),
				Size = UDim2.new(1, 0, 0, 28),
				ZIndex = 61,
				Parent = splash,
			})
			bind(name, "TextColor3", "Text")
			local bar = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 14),
				Size = UDim2.fromOffset(0, 2),
				BorderSizePixel = 0,
				ZIndex = 62,
				Parent = splash,
			})
			bind(bar, "BackgroundColor3", "Accent")
			local hold = math.max((options.SplashTime or 0.9) - 0.35, 0.2)
			task.spawn(function()
				tween(bar, {Size = UDim2.new(1, 0, 0, 2)}, 0.4, Enum.EasingStyle.Exponential)
				task.wait(hold)
				tween(splash, {BackgroundTransparency = 1}, 0.2)
				tween(name, {TextTransparency = 1}, 0.2)
				tween(bar, {BackgroundTransparency = 1}, 0.2)
				task.wait(0.25)
				splash:Destroy()
				window.Splashing = false
				scan()
			end)
		end
	end
end
