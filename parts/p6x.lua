local Lighting = game:GetService("Lighting")

local blurEffect = nil

function Library:Blur(size)
	size = math.clamp(tonumber(size) or 0, 0, 56)
	if size <= 0 then
		if blurEffect and blurEffect.Parent then
			tween(blurEffect, {Size = 0}, 0.3)
		end
		return
	end
	if not blurEffect or not blurEffect.Parent then
		blurEffect = Instance.new("BlurEffect")
		blurEffect.Name = "FxBlur"
		blurEffect.Size = 0
		blurEffect.Parent = Lighting
		table.insert(Library.Guis, blurEffect)
	end
	tween(blurEffect, {Size = size}, 0.3)
end

local cursorGui = nil

function Library:Cursor(on)
	if not on then
		if cursorGui then
			cursorGui:Destroy()
			cursorGui = nil
		end
		UserInputService.MouseIconEnabled = true
		return
	end
	if cursorGui or Library.Touch then
		return
	end
	cursorGui = create("ScreenGui", {
		Name = "FxCursor",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 2000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(cursorGui)
	local trail = {}
	for index = 1, 6 do
		local size = 12 - index
		local dot = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			Rotation = 45,
			BackgroundTransparency = (index - 1) * 0.14,
			BorderSizePixel = 0,
			ZIndex = 10 - index,
			Parent = cursorGui,
		})
		bind(dot, "BackgroundColor3", "Accent")
		trail[index] = {Frame = dot, X = 0, Y = 0}
	end
	local current = cursorGui
	connect(RunService.RenderStepped, function(delta)
		if not current.Parent then
			return
		end
		local position = UserInputService:GetMouseLocation()
		local leaderX = position.X
		local leaderY = position.Y
		for index, entry in ipairs(trail) do
			local follow = index == 1 and 1 or math.clamp(delta * (26 - index * 3), 0, 1)
			entry.X = entry.X + (leaderX - entry.X) * follow
			entry.Y = entry.Y + (leaderY - entry.Y) * follow
			entry.Frame.Position = UDim2.fromOffset(entry.X, entry.Y)
			leaderX = entry.X
			leaderY = entry.Y
		end
	end)
	UserInputService.MouseIconEnabled = false
	table.insert(Library.Guis, {
		Destroy = function()
			UserInputService.MouseIconEnabled = true
		end,
	})
end

function Library:ThemeFromImage(id)
	local number = tonumber(string.match(tostring(id or ""), "%d+"))
	if not number then
		return false
	end
	local ok, color = pcall(function()
		local image = game:GetService("AssetService"):CreateEditableImageAsync(Content.fromAssetId(number))
		local size = image.Size
		local pixels = image:ReadPixelsBuffer(Vector2.zero, size)
		local stepX = math.max(math.floor(size.X / 24), 1)
		local stepY = math.max(math.floor(size.Y / 24), 1)
		local red = 0
		local green = 0
		local blue = 0
		local total = 0
		for y = 0, size.Y - 1, stepY do
			for x = 0, size.X - 1, stepX do
				local offset = (y * size.X + x) * 4
				if buffer.readu8(pixels, offset + 3) >= 128 then
					local r = buffer.readu8(pixels, offset)
					local g = buffer.readu8(pixels, offset + 1)
					local b = buffer.readu8(pixels, offset + 2)
					local hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()
					local weight = saturation * value + 0.001
					red = red + r * weight
					green = green + g * weight
					blue = blue + b * weight
					total = total + weight
				end
			end
		end
		image:Destroy()
		local mean = Color3.fromRGB(red / total, green / total, blue / total)
		local hue, saturation, value = mean:ToHSV()
		return Color3.fromHSV(hue, math.max(saturation, 0.35), math.max(value, 0.7))
	end)
	if ok and color then
		Library:SetAccent(color)
		return true
	end
	return false
end

local history = {Past = {}, Future = {}, Applying = false, Previous = {}}
Library.History = history

local function applyHistory(flag, value)
	local element = Library.Elements[flag]
	if not element then
		return false
	end
	history.Applying = true
	pcall(function()
		element:Set(value)
	end)
	history.Applying = false
	history.Previous[flag] = value
	return true
end

function Library:Undo()
	local entry = table.remove(history.Past)
	if not entry then
		return false
	end
	applyHistory(entry.Flag, entry.Old)
	table.insert(history.Future, entry)
	Library:Log("Desfeito: " .. entry.Flag)
	return true
end

function Library:Redo()
	local entry = table.remove(history.Future)
	if not entry then
		return false
	end
	applyHistory(entry.Flag, entry.New)
	table.insert(history.Past, entry)
	Library:Log("Refeito: " .. entry.Flag)
	return true
end

Library:OnChange(function(flag, value)
	if history.Applying then
		return
	end
	local old = history.Previous[flag]
	history.Previous[flag] = value
	if old == nil or old == value then
		return
	end
	local now = os.clock()
	local last = history.Past[#history.Past]
	if last and last.Flag == flag and now - last.Time < 0.8 then
		last.New = value
		last.Time = now
	else
		table.insert(history.Past, {Flag = flag, Old = old, New = value, Time = now})
		if #history.Past > 60 then
			table.remove(history.Past, 1)
		end
	end
	history.Future = {}
end)

local historyOwner = Library.Elements
task.spawn(function()
	while Library.Elements == historyOwner do
		task.wait(0.5)
		for flag, element in pairs(Library.Elements) do
			if history.Previous[flag] == nil then
				history.Previous[flag] = element.Value
			end
		end
	end
end)

connect(UserInputService.InputBegan, function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then
		return
	end
	local control = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	if not control then
		return
	end
	if input.KeyCode == Enum.KeyCode.Z then
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
			Library:Redo()
		else
			Library:Undo()
		end
	elseif input.KeyCode == Enum.KeyCode.Y then
		Library:Redo()
	end
end)

Library.Logs = {}
Library.LogListeners = {}

function Library:Log(message, kind)
	local entry = {Text = tostring(message), Kind = kind or "Info", Time = os.date("%H:%M:%S")}
	table.insert(Library.Logs, entry)
	if #Library.Logs > 200 then
		table.remove(Library.Logs, 1)
	end
	for index, listener in ipairs(Library.LogListeners) do
		fire(listener, entry)
	end
end

local baseNotify = Library.Notify

function Library:Notify(options)
	options = options or {}
	local label = options.Title or ""
	if options.Content and options.Content ~= "" then
		label = label .. ": " .. options.Content
	end
	Library:Log(label, options.Type)
	return baseNotify(Library, options)
end

Library.Transition = true

local baseSetTheme = Library.SetTheme

local function themeWave()
	if #Library.Windows == 0 or Library.Transition == false then
		return
	end
	local area = viewport()
	local gui = create("ScreenGui", {
		Name = "FxWave",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(gui)
	local circle = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 0),
		BackgroundColor3 = Theme.Accent,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		Parent = gui,
	})
	create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = circle})
	tween(circle, {Size = UDim2.fromOffset(area.Magnitude * 1.3, area.Magnitude * 1.3), BackgroundTransparency = 1}, 0.8, Enum.EasingStyle.Quad)
	task.delay(0.9, function()
		gui:Destroy()
	end)
end

function Library:SetTheme(value)
	baseSetTheme(Library, value)
	themeWave()
end

function Library:KeyGate(options)
	options = options or {}
	local done = false
	local gui = create("ScreenGui", {
		Name = "FxKeyGate",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 3000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(gui)
	local dim = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Active = true,
		Parent = gui,
	})
	local card = create("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.min(320, viewport().X - 32), 222),
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Parent = gui,
	})
	bind(card, "BackgroundColor3", "Background")
	round(card, 12)
	stroke(card, "Accent", 0.5)
	local mark = icon(card, options.Icon or "key", 22, "Accent")
	mark.AnchorPoint = Vector2.new(0.5, 0)
	mark.Position = UDim2.new(0.5, 0, 0, 18)
	local title = text({
		Serif = true,
		TextSize = 17,
		Text = options.Title or "Chave de acesso",
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(0, 50),
		Size = UDim2.new(1, 0, 0, 22),
		Parent = card,
	})
	bind(title, "TextColor3", "Text")
	local note = text({
		TextSize = 12,
		Text = options.Note or "Digite sua chave para continuar",
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(0, 74),
		Size = UDim2.new(1, 0, 0, 16),
		Parent = card,
	})
	bind(note, "TextColor3", "Muted")
	local box = create("TextBox", {
		Position = UDim2.fromOffset(20, 104),
		Size = UDim2.new(1, -40, 0, 34),
		ClearTextOnFocus = false,
		PlaceholderText = "Chave",
		Text = "",
		FontFace = fontOf(Enum.FontWeight.Regular),
		TextSize = 13,
		BorderSizePixel = 0,
		Parent = card,
	})
	bind(box, "BackgroundColor3", "Surface")
	bind(box, "TextColor3", "Text")
	bind(box, "PlaceholderColor3", "Muted")
	round(box, 8)
	padding(box, 10, 0, 10, 0)
	local line = stroke(box, "Border")
	local status = text({
		TextSize = 11,
		Text = "",
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(0, 142),
		Size = UDim2.new(1, 0, 0, 14),
		Parent = card,
	})
	status.TextColor3 = Theme.Danger
	local enter = create("TextButton", {
		Position = UDim2.fromOffset(20, 164),
		Size = UDim2.new(1, -40, 0, 36),
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		Parent = card,
	})
	bind(enter, "BackgroundColor3", "Accent")
	round(enter, 8)
	local enterLabel = text({
		Weight = Enum.FontWeight.Bold,
		TextSize = 13,
		Text = options.Button or "Entrar",
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = enter,
	})
	bind(enterLabel, "TextColor3", "Background")
	tween(card, {GroupTransparency = 0}, 0.3)
	local function shake()
		task.spawn(function()
			for index, offset in ipairs({-9, 9, -6, 6, 0}) do
				tween(card, {Position = UDim2.new(0.5, offset, 0.5, 0)}, 0.05)
				task.wait(0.05)
			end
		end)
	end
	local function submit()
		if done then
			return
		end
		local key = box.Text
		local ok, valid = pcall(options.Validate or function(value)
			return value ~= ""
		end, key)
		if ok and valid then
			done = true
			tween(card, {GroupTransparency = 1}, 0.25)
			tween(dim, {BackgroundTransparency = 1}, 0.25)
			task.delay(0.3, function()
				gui:Destroy()
			end)
			fire(options.Callback, key)
		else
			status.Text = "Chave invalida"
			tween(line, {Color = Theme.Danger}, 0.15)
			task.delay(1.2, function()
				tween(line, {Color = Theme.Border}, 0.3)
			end)
			shake()
		end
	end
	connect(enter.MouseButton1Click, submit)
	connect(box.FocusLost, function(enterPressed)
		if enterPressed then
			submit()
		end
	end)
	if options.Wait then
		while not done and gui.Parent do
			task.wait(0.1)
		end
	end
	return done
end

function tabMethods:AddGraph(options)
	options = options or {}
	local samples = options.Samples or 40
	local graphHeight = options.Height or 80
	local height = 40 + graphHeight + 12
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Grafico", nil, 130, 40, options)
	local readout = text({
		Weight = Enum.FontWeight.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 11),
		Size = UDim2.fromOffset(110, 18),
		Parent = row,
	})
	bind(readout, "TextColor3", "Accent")
	local box = create("Frame", {
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0, graphHeight),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	round(box, 8)
	stroke(box, "Border")
	local bars = {}
	for index = 1, samples do
		local bar = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new((index - 1) / samples, 1, 1, -1),
			Size = UDim2.new(1 / samples, -1, 0, 0),
			BackgroundTransparency = 0.65 - 0.5 * (index / samples),
			BorderSizePixel = 0,
			Parent = box,
		})
		bind(bar, "BackgroundColor3", "Accent")
		bars[index] = bar
	end
	local values = {}
	local element = {Type = "Graph", Row = row}
	local function redraw()
		local top = options.Max or 1
		if not options.Max then
			for index, value in ipairs(values) do
				top = math.max(top, value)
			end
		end
		local shift = samples - #values
		for index = 1, samples do
			local value = values[index - shift]
			local alpha = value and math.clamp(value / top, 0, 1) or 0
			tween(bars[index], {Size = UDim2.new(1 / samples, -1, alpha, 0)}, 0.12)
		end
	end
	function element:Push(value)
		value = tonumber(value) or 0
		table.insert(values, value)
		if #values > samples then
			table.remove(values, 1)
		end
		if options.Format then
			local ok, label = pcall(options.Format, value)
			readout.Text = ok and tostring(label) or ""
		else
			readout.Text = tostring(math.floor(value * 10 + 0.5) / 10) .. (options.Suffix or "")
		end
		redraw()
	end
	function element:Clear()
		values = {}
		readout.Text = ""
		redraw()
	end
	if options.Getter then
		task.spawn(function()
			while row.Parent do
				local ok, value = pcall(options.Getter)
				if ok then
					element:Push(value)
				end
				task.wait(options.Interval or 0.5)
			end
		end)
	end
	return element
end

function tabMethods:AddMinimap(options)
	options = options or {}
	local mapHeight = options.Height or 150
	local range = options.Range or 120
	local height = 40 + mapHeight + 12
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Minimapa", nil, 28, 40, options)
	local box = create("Frame", {
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0, mapHeight),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	round(box, 8)
	stroke(box, "Border")
	local vertical = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BorderSizePixel = 0,
		Parent = box,
	})
	bind(vertical, "BackgroundColor3", "Border")
	local across = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		Parent = box,
	})
	bind(across, "BackgroundColor3", "Border")
	local center = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(8, 8),
		Rotation = 45,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = box,
	})
	bind(center, "BackgroundColor3", "Accent")
	local dots = {}
	local function update()
		local character = Players.LocalPlayer and Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local camera = workspace.CurrentCamera
		if not root or not camera then
			return
		end
		local look = camera.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.01 then
			return
		end
		local frame = CFrame.lookAt(Vector3.zero, flat)
		local seen = {}
		for index, other in ipairs(Players:GetPlayers()) do
			if other ~= Players.LocalPlayer then
				local otherCharacter = other.Character
				local otherRoot = otherCharacter and otherCharacter:FindFirstChild("HumanoidRootPart")
				if otherRoot then
					local relative = frame:VectorToObjectSpace(otherRoot.Position - root.Position)
					local x = relative.X / range
					local y = relative.Z / range
					local dot = dots[other]
					if not dot then
						dot = create("Frame", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Size = UDim2.fromOffset(6, 6),
							BackgroundColor3 = Theme.Danger,
							BorderSizePixel = 0,
							ZIndex = 2,
							Parent = box,
						})
						create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = dot})
						dots[other] = dot
					end
					dot.Visible = math.abs(x) <= 1 and math.abs(y) <= 1
					dot.Position = UDim2.fromScale(0.5 + x * 0.5, 0.5 + y * 0.5)
					seen[other] = true
				end
			end
		end
		for other, dot in pairs(dots) do
			if not seen[other] then
				dot:Destroy()
				dots[other] = nil
			end
		end
	end
	task.spawn(function()
		while row.Parent do
			pcall(update)
			task.wait(0.1)
		end
	end)
	return {Row = row}
end

function tabMethods:AddConsole(options)
	options = options or {}
	local areaHeight = options.Height or 140
	local height = 40 + areaHeight + 12
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Registro", nil, 80, 40, options)
	local box = create("ScrollingFrame", {
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0, areaHeight),
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	bind(box, "ScrollBarImageColor3", "Accent")
	round(box, 6)
	stroke(box, "Border")
	padding(box, 8, 6, 8, 6)
	listLayout(box, 2)
	local lines = {}
	local counter = 0
	local kinds = {Success = Theme.Success, Error = Theme.Danger, Warning = Theme.Warning, Info = Theme.Info}
	local function addLine(entry)
		counter = counter + 1
		local line = text({
			TextSize = 11,
			TextColor3 = kinds[entry.Kind] or Theme.Muted,
			Text = "[" .. entry.Time .. "] " .. entry.Text,
			Size = UDim2.new(1, 0, 0, 15),
			TextTruncate = Enum.TextTruncate.AtEnd,
			LayoutOrder = counter,
			Parent = box,
		})
		table.insert(lines, line)
		if #lines > 200 then
			table.remove(lines, 1):Destroy()
		end
		box.CanvasPosition = Vector2.new(0, 100000)
	end
	for index, entry in ipairs(Library.Logs) do
		addLine(entry)
	end
	table.insert(Library.LogListeners, function(entry)
		if box.Parent then
			addLine(entry)
		end
	end)
	local function tool(name, offset, callback)
		local button = create("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -(14 + offset), 0, 7),
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			BorderSizePixel = 0,
			Parent = row,
		})
		bind(button, "BackgroundColor3", "Hover")
		round(button, 6)
		local symbol = icon(button, name, 14, "Muted")
		symbol.AnchorPoint = Vector2.new(0.5, 0.5)
		symbol.Position = UDim2.fromScale(0.5, 0.5)
		connect(button.MouseEnter, function()
			tween(button, {BackgroundTransparency = 0}, 0.12)
		end)
		connect(button.MouseLeave, function()
			tween(button, {BackgroundTransparency = 1}, 0.12)
		end)
		connect(button.MouseButton1Click, callback)
	end
	tool("trash", 0, function()
		table.clear(Library.Logs)
		for index, line in ipairs(lines) do
			line:Destroy()
		end
		lines = {}
	end)
	tool("copy", 30, function()
		local copy = setclipboard or toclipboard
		if copy then
			local parts = {}
			for index, entry in ipairs(Library.Logs) do
				table.insert(parts, "[" .. entry.Time .. "] " .. entry.Text)
			end
			copy(table.concat(parts, "\n"))
		end
	end)
	return {Row = row}
end
