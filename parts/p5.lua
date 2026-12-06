function tabMethods:AddSlider(options)
	options = options or {}
	local minimum = options.Min or 0
	local maximum = options.Max or 100
	local step = options.Step or 1
	local suffix = options.Suffix or ""
	local hasDescription = options.Description ~= nil and options.Description ~= ""
	local height = hasDescription and 78 or 66
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Slider", options.Description, 100, hasDescription and height or 42, options)
	local readout = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, hasDescription and 10 or 11),
		Size = UDim2.fromOffset(86, 22),
		BackgroundTransparency = 1,
		FontFace = fontOf(Enum.FontWeight.Medium),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		ClearTextOnFocus = false,
		BorderSizePixel = 0,
		Text = "",
		Parent = row,
	})
	bind(readout, "TextColor3", "Accent")
	local track = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0, height - 18),
		Size = UDim2.new(1, -28, 0, 4),
		BorderSizePixel = 0,
		Parent = row,
	})
	bind(track, "BackgroundColor3", "Border")
	round(track, 2)
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		Parent = track,
	})
	bind(fill, "BackgroundColor3", "Accent")
	round(fill, 2)
	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = track,
	})
	bind(knob, "BackgroundColor3", "Text")
	local knobCorner = round(knob, 8)
	stroke(knob, "Background")
	local function knobSize(grow)
		local shape = Library.Style.Slider
		local extra = grow and 4 or 0
		if shape == "Circle" then
			return UDim2.fromOffset(12 + extra, 12 + extra)
		elseif shape == "Pill" then
			return UDim2.fromOffset(8 + extra / 2, 16 + extra)
		elseif shape == "Bar" then
			return UDim2.fromOffset(4, 16 + extra)
		end
		return UDim2.fromOffset(10 + extra, 10 + extra)
	end
	local function applyShape()
		local shape = Library.Style.Slider
		knob.Rotation = shape == "Diamond" and 45 or 0
		knob.Size = knobSize(false)
		if shape == "Circle" then
			knobCorner.CornerRadius = UDim.new(0.5, 0)
		elseif shape == "Pill" then
			knobCorner.CornerRadius = UDim.new(0, 4)
		else
			knobCorner.CornerRadius = UDim.new(0, 2)
		end
	end
	themed(applyShape)
	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, 0, height - 40),
		Size = UDim2.new(1, 0, 0, 40),
		Text = "",
		ZIndex = 2,
		Parent = row,
	})
	hover(row, hit)
	local element = {Type = "Slider", Value = minimum, Ready = false, Row = row}
	local function paint(value, animate)
		local alpha = (value - minimum) / math.max(maximum - minimum, 0.000001)
		local duration = animate and 0.08 or 0
		tween(fill, {Size = UDim2.fromScale(alpha, 1)}, duration)
		tween(knob, {Position = UDim2.fromScale(alpha, 0.5)}, duration)
		readout.Text = tostring(value) .. suffix
	end
	function element:Set(value, silent)
		value = snap(tonumber(value) or minimum, minimum, maximum, step)
		paint(value, element.Ready)
		if element.Ready and element.Value == value then
			return
		end
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	local function read(position)
		local alpha = math.clamp((position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		element:Set(minimum + (maximum - minimum) * alpha)
	end
	local default = snap(options.Default or minimum, minimum, maximum, step)
	local lastClick = 0
	connect(hit.InputBegan, function(input)
		if pressed(input) then
			local now = os.clock()
			if now - lastClick < 0.3 then
				lastClick = 0
				element:Set(default)
				return
			end
			lastClick = now
			self.Scroller.ScrollingEnabled = false
			tween(knob, {Size = knobSize(true)}, 0.1)
			drag(input, read, function()
				self.Scroller.ScrollingEnabled = true
				tween(knob, {Size = knobSize(false)}, 0.1)
			end)
		end
	end)
	connect(readout.Focused, function()
		readout.Text = tostring(element.Value)
	end)
	connect(readout.FocusLost, function()
		local number = tonumber(readout.Text)
		if number then
			element:Set(number)
		else
			paint(element.Value, false)
		end
	end)
	register(element, options.Flag, default)
	element.Persist = options.Persist
	element:Set(default, true)
	element.Ready = true
	return element
end

function tabMethods:AddProgress(options)
	options = options or {}
	local minimum = options.Min or 0
	local maximum = options.Max or 100
	local height = 56
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Progresso", nil, 90, 40, options)
	local readout = text({
		Weight = Enum.FontWeight.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 11),
		Size = UDim2.fromOffset(80, 18),
		Parent = row,
	})
	bind(readout, "TextColor3", "Accent")
	local track = create("Frame", {
		Position = UDim2.new(0, 14, 0, height - 20),
		Size = UDim2.new(1, -28, 0, 6),
		BorderSizePixel = 0,
		Parent = row,
	})
	bind(track, "BackgroundColor3", "Border")
	round(track, 3)
	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BorderSizePixel = 0,
		Parent = track,
	})
	bind(fill, "BackgroundColor3", "Accent")
	round(fill, 3)
	local element = {Type = "Progress", Value = minimum, Row = row}
	function element:Set(value, silent)
		value = math.clamp(tonumber(value) or minimum, minimum, maximum)
		local alpha = (value - minimum) / math.max(maximum - minimum, 0.000001)
		tween(fill, {Size = UDim2.fromScale(alpha, 1)}, element.Ready and 0.3 or 0)
		if options.Format then
			local ok, label = pcall(options.Format, value, alpha)
			readout.Text = ok and tostring(label) or ""
		else
			readout.Text = math.floor(alpha * 100 + 0.5) .. "%"
		end
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	register(element, options.Flag, options.Default or minimum)
	element.Persist = options.Persist == true
	element:Set(options.Default or minimum, true)
	element.Ready = true
	return element
end

function tabMethods:AddInput(options)
	options = options or {}
	local height = rowHeight(options.Description)
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Campo", options.Description, 184, height, options)
	local box = create("TextBox", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(156, fieldHeight),
		ClearTextOnFocus = false,
		PlaceholderText = options.Placeholder or "",
		Text = "",
		FontFace = fontOf(Enum.FontWeight.Regular),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	bind(box, "TextColor3", "Text")
	bind(box, "PlaceholderColor3", "Muted")
	round(box, 6)
	padding(box, 8, 0, 8, 0)
	local line = stroke(box, "Border")
	local element = {Type = "Input", Value = "", Row = row}
	function element:Set(value, silent)
		value = tostring(value or "")
		box.Text = value
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	register(element, options.Flag, options.Default or "")
	element.Persist = options.Persist
	element.Value = options.Default or ""
	box.Text = element.Value
	if options.Numeric then
		connect(box:GetPropertyChangedSignal("Text"), function()
			local cleaned = string.gsub(box.Text, "[^%d%.%-]", "")
			if cleaned ~= box.Text then
				box.Text = cleaned
			end
		end)
	end
	connect(box.Focused, function()
		tween(line, {Color = Theme.Accent}, 0.15)
	end)
	connect(box.FocusLost, function(enterPressed)
		tween(line, {Color = Theme.Border}, 0.15)
		if options.Finished and not enterPressed then
			return
		end
		commit(element, box.Text, false, options.Callback)
	end)
	return element
end

function tabMethods:AddTextArea(options)
	options = options or {}
	local areaHeight = options.Height or 90
	local height = 40 + areaHeight + 12
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Texto", nil, 28, 40, options)
	local box = create("TextBox", {
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0, areaHeight),
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = true,
		PlaceholderText = options.Placeholder or "",
		Text = "",
		FontFace = fontOf(Enum.FontWeight.Regular),
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	bind(box, "TextColor3", "Text")
	bind(box, "PlaceholderColor3", "Muted")
	round(box, 6)
	padding(box, 10, 8, 10, 8)
	local line = stroke(box, "Border")
	local element = {Type = "TextArea", Value = "", Row = row}
	function element:Set(value, silent)
		value = tostring(value or "")
		box.Text = value
		commit(element, value, silent, options.Callback)
	end
	function element:Get()
		return element.Value
	end
	register(element, options.Flag, options.Default or "")
	element.Persist = options.Persist
	element.Value = options.Default or ""
	box.Text = element.Value
	connect(box.Focused, function()
		self.Scroller.ScrollingEnabled = false
		tween(line, {Color = Theme.Accent}, 0.15)
	end)
	connect(box.FocusLost, function()
		self.Scroller.ScrollingEnabled = true
		tween(line, {Color = Theme.Border}, 0.15)
		commit(element, box.Text, false, options.Callback)
	end)
	return element
end

function tabMethods:AddSegmented(options)
	options = options or {}
	local values = options.Values or {}
	local height = rowHeight(options.Description)
	local row = newRow(self, height, options.Title, options)
	local count = math.max(#values, 1)
	local width = math.min(count * 74, 260)
	rowText(row, options.Title or "Selecao", options.Description, width + 20, height, options)
	local strip = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(width, fieldHeight),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = row,
	})
	bind(strip, "BackgroundColor3", "Surface")
	round(strip, 6)
	stroke(strip, "Border")
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = strip,
	})
	local records = {}
	local element = {Type = "Segmented", Value = nil, Values = values, Row = row}
	local function paint()
		for name, record in pairs(records) do
			local active = element.Value == name
			tween(record.Label, {TextColor3 = active and Theme.Accent or Theme.Muted}, 0.15)
			tween(record.Mark, {BackgroundTransparency = active and 0 or 1}, 0.15)
		end
	end
	themed(paint)
	for index, name in ipairs(values) do
		local item = create("TextButton", {
			Size = UDim2.new(1 / count, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = index,
			ZIndex = 3,
			Parent = strip,
		})
		local label = text({
			Weight = Enum.FontWeight.Medium,
			TextSize = 11,
			Text = tostring(name),
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 4,
			Parent = item,
		})
		local mark = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -2),
			Size = UDim2.fromOffset(14, 2),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = 4,
			Parent = item,
		})
		bind(mark, "BackgroundColor3", "Accent")
		records[name] = {Label = label, Mark = mark}
		connect(item.MouseButton1Click, function()
			element:Set(name)
		end)
	end
	function element:Set(value, silent)
		commit(element, value, silent, options.Callback)
		paint()
	end
	function element:Get()
		return element.Value
	end
	register(element, options.Flag, options.Default or values[1])
	element.Persist = options.Persist
	element.Value = options.Default or values[1]
	paint()
	return element
end

function tabMethods:AddStat(options)
	options = options or {}
	local row = newRow(self, 72, options.Title, options)
	local caption = text({
		Weight = Enum.FontWeight.Medium,
		TextSize = 11,
		Text = string.upper(options.Title or "Valor"),
		Position = UDim2.fromOffset(16, 12),
		Size = UDim2.new(1, -48, 0, 14),
		Parent = row,
	})
	bind(caption, "TextColor3", "Muted")
	local number = text({
		Serif = true,
		TextSize = 26,
		Text = tostring(options.Value or "0"),
		Position = UDim2.fromOffset(16, 28),
		Size = UDim2.new(1, -32, 0, 34),
		Parent = row,
	})
	bind(number, "TextColor3", "Accent")
	local mark = diamond(row, 7, "Accent")
	mark.Position = UDim2.new(1, -20, 0, 19)
	local element = {Type = "Stat", Row = row}
	function element:Set(value)
		number.Text = tostring(value)
	end
	function element:SetTitle(value)
		caption.Text = string.upper(value)
	end
	return element
end

function tabMethods:AddPreview(options)
	options = options or {}
	local boxHeight = options.Height or 150
	local height = 40 + boxHeight + 12
	local row = newRow(self, height, options.Title, options)
	rowText(row, options.Title or "Preview", nil, 28, 40, options)
	local box = create("Frame", {
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0, boxHeight),
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = row,
	})
	bind(box, "BackgroundColor3", "Surface")
	round(box, 8)
	stroke(box, "Border")
	local image = create("ImageLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		Parent = box,
	})
	local view = create("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(170, 170, 170),
		LightColor = Color3.fromRGB(210, 210, 210),
		Visible = false,
		Parent = box,
	})
	local camera = create("Camera", {FieldOfView = 40, Parent = view})
	view.CurrentCamera = camera
	local current = nil
	local spin = options.Spin ~= false
	local dragging = false
	local angle = 0.6
	local center = Vector3.zero
	local radius = 4
	local function layoutBoth()
		if image.Visible and view.Visible then
			image.Size = UDim2.new(0.5, 0, 1, 0)
			view.Size = UDim2.new(0.5, 0, 1, 0)
			view.Position = UDim2.fromScale(0.5, 0)
		else
			image.Size = UDim2.fromScale(1, 1)
			view.Size = UDim2.fromScale(1, 1)
			view.Position = UDim2.new()
		end
	end
	local function assignImage(value)
		if value == nil or value == "" then
			image.Visible = false
			image.Image = ""
			layoutBoth()
			return
		end
		image.ImageRectSize = Vector2.zero
		image.ImageRectOffset = Vector2.zero
		local source = tostring(value)
		if string.match(source, "^%d+$") then
			image.Image = "rbxassetid://" .. source
		elseif string.find(source, "rbx", 1, true) or string.find(source, "http", 1, true) then
			image.Image = source
		elseif not applyIcon(image, source) then
			image.Image = source
		end
		image.Visible = true
		layoutBoth()
	end
	local loadSource = nil
	loadSource = function(source)
		if typeof(source) == "Instance" then
			local archivable = source.Archivable
			source.Archivable = true
			local copy = source:Clone()
			source.Archivable = archivable
			return copy
		end
		if source == "Player" then
			local character = Players.LocalPlayer and Players.LocalPlayer.Character
			if character then
				return loadSource(character)
			end
			return nil
		end
		local identifier = tostring(source)
		if string.match(identifier, "^%d+$") then
			identifier = "rbxassetid://" .. identifier
		end
		local ok, result = pcall(function()
			return game:GetObjects(identifier)[1]
		end)
		if ok then
			return result
		end
		return nil
	end
	local function assignModel(source)
		if current then
			current:Destroy()
			current = nil
		end
		if source == nil or source == "" then
			view.Visible = false
			layoutBoth()
			return
		end
		local object = loadSource(source)
		if not object then
			view.Visible = false
			layoutBoth()
			return
		end
		local model = object
		if not object:IsA("Model") then
			model = Instance.new("Model")
			object.Parent = model
		end
		for index, item in ipairs(model:GetDescendants()) do
			if item:IsA("BaseScript") then
				item:Destroy()
			end
		end
		model.Parent = view
		current = model
		local ok, boxCFrame, boxSize = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok then
			center = boxCFrame.Position
			radius = math.max(boxSize.Magnitude / 2, 0.5)
		end
		view.Visible = true
		layoutBoth()
	end
	connect(RunService.RenderStepped, function(delta)
		if not current or not view.Visible or not view:IsDescendantOf(game) then
			return
		end
		if spin and not dragging then
			angle = angle + delta * 0.9
		end
		local distance = radius / math.tan(math.rad(camera.FieldOfView / 2)) * 1.15
		local eye = center + Vector3.new(math.sin(angle) * distance, radius * 0.3, math.cos(angle) * distance)
		camera.CFrame = CFrame.lookAt(eye, center)
	end)
	connect(box.InputBegan, function(input)
		if pressed(input) and current then
			dragging = true
			self.Scroller.ScrollingEnabled = false
			local last = nil
			drag(input, function(position)
				if last then
					angle = angle - (position.X - last.X) * 0.02
				end
				last = position
			end, function()
				dragging = false
				self.Scroller.ScrollingEnabled = true
			end)
		end
	end)
	assignImage(options.Image)
	assignModel(options.Model)
	return {
		SetImage = function(self2, value)
			assignImage(value)
		end,
		SetModel = function(self2, value)
			assignModel(value)
		end,
		SetSpin = function(self2, value)
			spin = value and true or false
		end,
		Row = row,
	}
end
