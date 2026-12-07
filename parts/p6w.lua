Library.Gradient = true
Library.Defaults = {}

local gradients = {}
local baseBind = bind

bind = function(instance, property, key)
	baseBind(instance, property, key)
	if property == "BackgroundColor3" and key == "Accent" and instance:IsA("Frame") then
		local gradient = create("UIGradient", {
			Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.74, 0.74, 0.74)),
			Rotation = 25,
			Enabled = Library.Gradient,
			Parent = instance,
		})
		table.insert(gradients, gradient)
	end
end

function Library:SetGradient(on)
	Library.Gradient = on and true or false
	for index, gradient in ipairs(gradients) do
		if gradient.Parent then
			gradient.Enabled = Library.Gradient
		end
	end
end

local baseRowText = rowText

rowText = function(row, title, description, reserve, height, options)
	local titleLabel, descriptionLabel = baseRowText(row, title, description, reserve, height, options)
	if options and options.Symbol then
		local symbol = icon(row, options.Symbol, 14, "Accent")
		symbol.AnchorPoint = Vector2.new(0, 0.5)
		symbol.Position = UDim2.new(0, 14, 0, math.floor(height / 2))
		for index, label in ipairs({titleLabel, descriptionLabel}) do
			label.Position = UDim2.new(label.Position.X.Scale, label.Position.X.Offset + 22, label.Position.Y.Scale, label.Position.Y.Offset)
			label.Size = UDim2.new(label.Size.X.Scale, label.Size.X.Offset - 22, label.Size.Y.Scale, label.Size.Y.Offset)
		end
	end
	return titleLabel, descriptionLabel
end

local defaultsOwner = Library.Elements
task.spawn(function()
	while Library.Elements == defaultsOwner do
		task.wait(0.5)
		for flag, element in pairs(Library.Elements) do
			if Library.Defaults[flag] == nil then
				Library.Defaults[flag] = element.Value
			end
		end
	end
end)

function Library:ResetAll()
	for flag, default in pairs(Library.Defaults) do
		local element = Library.Elements[flag]
		if element and element.Persist ~= false and element.Value ~= default then
			pcall(function()
				element:Set(default)
			end)
		end
	end
end

function Library:SaveProfile(name)
	if not filesReady() or not name or name == "" then
		return false
	end
	ensureFolder()
	local accent = Theme.Accent
	local data = {
		Theme = Library.ThemeName,
		Accent = {accent.R, accent.G, accent.B},
		Font = Library.FontName,
		TitleFont = Library.TitleFontName,
		Style = table.clone(Library.Style),
	}
	writefile(Library.Folder .. "/profile-" .. name .. ".json", HttpService:JSONEncode(data))
	return true
end

function Library:LoadProfile(name)
	if not filesReady() or not name then
		return false
	end
	local path = Library.Folder .. "/profile-" .. name .. ".json"
	if not isfile(path) then
		return false
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(readfile(path))
	end)
	if not ok or type(data) ~= "table" then
		return false
	end
	Library:SetTheme(data.Theme)
	if data.Accent then
		Library:SetAccent(Color3.new(data.Accent[1], data.Accent[2], data.Accent[3]))
	end
	Library:SetFont(data.Font, data.TitleFont)
	local style = data.Style or {}
	Library:SetStyle("Density", style.Density)
	Library:SetStyle("Scale", style.Scale)
	Library:SetStyle("Panel", (style.Panel or 0) * 100)
	Library:SetStyle("Slider", style.Slider)
	Library:SetStyle("Switch", style.Switch)
	Library:SetStyle("Corner", style.Corner)
	Library:SetStyle("Mark", style.Mark)
	Library:SetStyle("Motion", style.Motion)
	return true
end

function Library:ListProfiles()
	local names = {}
	if listfiles and isfolder and isfolder(Library.Folder) then
		for index, path in ipairs(listfiles(Library.Folder)) do
			local name = string.match(path, "profile%-([^/\\]+)%.json$")
			if name then
				table.insert(names, name)
			end
		end
	end
	table.sort(names)
	return names
end

local baseExtend = extendWindow

extendWindow = function(window, context)
	baseExtend(window, context)
	local scale = context.Scale
	local root = window.Root
	local state = window.State

	local autoCompact = false
	local internal = false
	local baseSidebar = window.SetSidebar
	function window:SetSidebar(open)
		if not internal then
			autoCompact = false
		end
		baseSidebar(window, open)
	end
	connect(root:GetPropertyChangedSignal("Size"), function()
		if state.TabPos == "Top" or state.TabPos == "Bottom" then
			return
		end
		local width = root.Size.X.Offset
		if width < 540 and state.SidebarOpen and not autoCompact then
			autoCompact = true
			internal = true
			window:SetSidebar(false)
			internal = false
		elseif width >= 580 and autoCompact then
			autoCompact = false
			internal = true
			window:SetSidebar(true)
			internal = false
		end
	end)

	function window:SetAtmosphere(on)
		window:SetParticles(on)
		Library:SetStyle("Panel", on and 35 or 0)
		local panel = Library.Elements.FxPanel
		if panel then
			panel:Set(on and 35 or 0, true)
		end
	end

	local baseSelectTab = window.SelectTab
	function window:SelectTab(tab)
		local changed = window.Active ~= tab
		baseSelectTab(window, tab)
		if changed then
			for index, item in ipairs(tab.Items) do
				if item.Scale then
					item.Scale.Scale = 0.96
					task.delay(math.min(index, 10) * 0.03, function()
						if item.Scale.Parent then
							tween(item.Scale, {Scale = 1}, 0.35, Enum.EasingStyle.Back)
						end
					end)
				end
			end
		end
	end

	task.spawn(function()
		while window.Gui.Parent do
			for tabIndex, tab in ipairs(window.Tabs) do
				for itemIndex, item in ipairs(tab.Items) do
					if not item.Prepared then
						item.Prepared = true
						item.Scale = create("UIScale", {Scale = 1, Parent = item.Frame})
						if not Library.Touch then
							local glow = create("Frame", {
								AnchorPoint = Vector2.new(0.5, 0.5),
								Size = UDim2.fromOffset(150, 150),
								BackgroundTransparency = 1,
								BorderSizePixel = 0,
								ZIndex = 0,
								Parent = item.Frame,
							})
							create("UICorner", {CornerRadius = UDim.new(0.5, 0), Parent = glow})
							themed(function()
								glow.BackgroundColor3 = Theme.Accent
							end)
							item.Glow = glow
						end
					end
				end
			end
			task.wait(0.5)
		end
	end)

	if not Library.Touch then
		connect(UserInputService.InputChanged, function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseMovement or not window.Visible then
				return
			end
			local position = input.Position
			local factor = math.max(scale.Scale, 0.1)
			for tabIndex, tab in pairs({window.Active, window.Secondary}) do
				if tab then
					for index, item in ipairs(tab.Items) do
						local glow = item.Glow
						local frame = item.Frame
						local line = frame:FindFirstChildOfClass("UIStroke")
						if Library.Style.Corner == "Sharp" and line then
							if frame.Visible and inside(position, frame) then
								if not item.LineOn then
									item.LineOn = true
									tween(line, {Color = Theme.Accent}, 0.1)
								end
							elseif item.LineOn then
								item.LineOn = false
								tween(line, {Color = Theme.Border}, 0.15)
							end
						elseif glow then
							if frame.Visible and inside(position, frame) then
								glow.Position = UDim2.fromOffset((position.X - frame.AbsolutePosition.X) / factor, (position.Y - frame.AbsolutePosition.Y) / factor)
								if not item.GlowOn then
									item.GlowOn = true
									tween(glow, {BackgroundTransparency = 0.93}, 0.2)
								end
							elseif item.GlowOn then
								item.GlowOn = false
								tween(glow, {BackgroundTransparency = 1}, 0.25)
							end
						end
					end
				end
			end
		end)
	end

	local emptyBox = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(220, 60),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 6,
		Parent = context.Content,
	})
	local emptyIcon = icon(emptyBox, "search-x", 22, "Muted")
	emptyIcon.AnchorPoint = Vector2.new(0.5, 0)
	emptyIcon.Position = UDim2.fromScale(0.5, 0)
	emptyIcon.ZIndex = 6
	local emptyText = text({
		TextSize = 13,
		Text = "Nada encontrado",
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 18),
		ZIndex = 6,
		Parent = emptyBox,
	})
	bind(emptyText, "TextColor3", "Muted")
	local searchInput = nil
	for index, object in ipairs(context.Content:GetDescendants()) do
		if object:IsA("TextBox") and object.PlaceholderText == "Buscar opcoes" then
			searchInput = object
			break
		end
	end
	if searchInput then
		connect(searchInput:GetPropertyChangedSignal("Text"), function()
			task.defer(function()
				local total = 0
				for tabIndex, tab in ipairs(window.Tabs) do
					for itemIndex, item in ipairs(tab.Items) do
						if item.Frame.Visible then
							total = total + 1
						end
					end
				end
				emptyBox.Visible = searchInput.Text ~= "" and total == 0
			end)
		end)
	end
end
