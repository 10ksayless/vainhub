-- Vain Hub loader: asks for a key, then gets Vain Hub from the key server. This is the script behind the loadstring.
-- The key server lives at Cloudflare; its code is worker.js.
local SERVER = "https://vainhub.pages.dev"
local FILE = "VainHubKey.txt"

local Http = game:GetService("HttpService")
local home = if gethui then gethui() else game:GetService("CoreGui")
local run = (getgenv().VainKeyRun or 0) + 1
getgenv().VainKeyRun = run

local function device()
	local ok, id = pcall(function() return gethwid() end)
	return if ok and type(id) == "string" and #id >= 8 then id else game:GetService("RbxAnalyticsService"):GetClientId()
end

-- The server's answer, or nil when it can't be reached.
local function ask(path, key)
	local ok, answer = pcall(function()
		local r = (request or http_request)({ Url = SERVER .. path, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = Http:JSONEncode({ key = key, hwid = device() }) })
		return Http:JSONDecode(r.Body)
	end)
	return if ok and type(answer) == "table" and type(answer.ok) == "boolean" then answer else nil
end

local function timeLeft(left)
	if not left then return "Lifetime key" end
	for _, u in { { "day", 86400 }, { "hour", 3600 }, { "minute", 60 } } do
		local n = left // u[2]
		if n >= 1 then return n .. " " .. u[1] .. (if n > 1 then "s" else "") .. " left" end
	end
	return "Under a minute left"
end

-- The key window. try(key) gives whether the key works and what to say; done() runs after closing.
local window = (function()
local TweenService = game:GetService("TweenService")
return function(home, message, try, done)
	local old = home:FindFirstChild("VainHubKey")
	if old then old:Destroy() end
	local WHITE, MUTED, PURPLE, AMBER, GREEN = Color3.new(1, 1, 1), Color3.fromRGB(200, 184, 230), Color3.fromRGB(151, 71, 255), Color3.fromRGB(255, 200, 110), Color3.fromRGB(120, 255, 160)
	local calm = game:GetService("GuiService").ReducedMotionEnabled
	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in props do o[k] = v end
		o.Parent = parent
		return o
	end
	local function round(parent, radius) new("UICorner", { CornerRadius = UDim.new(0, radius) }, parent) end
	local function tween(o, time, props, style)
		TweenService:Create(o, TweenInfo.new(if calm then 0 else time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
	end
	local gui = new("ScreenGui", { Name = "VainHubKey", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 2147483647, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, home)
	local dim = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(8, 3, 18), BackgroundTransparency = 1 }, gui)
	local card = new("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 24), Size = UDim2.fromOffset(420, 268), BackgroundColor3 = Color3.fromRGB(20, 10, 37), GroupTransparency = 1, Active = true }, gui)
	round(card, 22)
	local view = workspace.CurrentCamera.ViewportSize
	local fit = math.min(view.X / 460, view.Y / 300, math.max(1, view.Y / 860))
	local scale = new("UIScale", { Scale = fit * 0.9 }, card)
	local edge = new("UIStroke", { Thickness = 1.5, Color = WHITE }, card)
	local glow = new("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, PURPLE), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(48, 24, 92)), ColorSequenceKeypoint.new(0.65, Color3.fromRGB(226, 120, 255)), ColorSequenceKeypoint.new(1, PURPLE) }) }, edge)
	local function label(text, size, font, color, y, height)
		return new("TextLabel", { Text = text, TextSize = size, Font = font, TextColor3 = color, Position = UDim2.fromOffset(28, y), Size = UDim2.new(1, -56, 0, height), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, card)
	end
	label("Vain Hub", 24, Enum.Font.GothamBlack, WHITE, 24, 30)
	local status = label(message or "Enter your key to open the hub", 14, Enum.Font.GothamMedium, if message then AMBER else MUTED, 58, 36)
	local close = new("TextButton", { Text = "×", TextSize = 26, Font = Enum.Font.GothamMedium, TextColor3 = MUTED, BackgroundColor3 = WHITE, BackgroundTransparency = 0.93, Position = UDim2.new(1, -52, 0, 20), Size = UDim2.fromOffset(34, 34) }, card)
	round(close, 17)
	local box = new("TextBox", { Text = "", PlaceholderText = "VAIN-XXXX-XXXX-XXXX-XXXX", PlaceholderColor3 = Color3.fromRGB(150, 130, 190), ClearTextOnFocus = false, TextSize = 16, Font = Enum.Font.RobotoMono, TextColor3 = WHITE, BackgroundColor3 = Color3.fromRGB(43, 25, 76), Position = UDim2.fromOffset(28, 106), Size = UDim2.new(1, -56, 0, 50) }, card)
	round(box, 14)
	local ring = new("UIStroke", { Color = PURPLE, Transparency = 0.7, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, box)
	box.Focused:Connect(function() tween(ring, 0.2, { Transparency = 0 }) end)
	local button = new("TextButton", { Text = "Unlock", TextSize = 17, Font = Enum.Font.GothamBold, TextColor3 = WHITE, BackgroundColor3 = PURPLE, Position = UDim2.fromOffset(28, 184), Size = UDim2.new(1, -56, 0, 50) }, card)
	round(button, 14)

	tween(dim, 0.4, { BackgroundTransparency = 0.45 })
	tween(card, 0.4, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) })
	tween(scale, 0.6, { Scale = fit }, Enum.EasingStyle.Back)
	if not calm then
		TweenService:Create(glow, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 }):Play()
	end
	local function leave()
		tween(dim, 0.3, { BackgroundTransparency = 1 })
		tween(card, 0.3, { GroupTransparency = 1 })
		tween(scale, 0.3, { Scale = fit * 0.94 })
		task.wait(if calm then 0 else 0.3)
		gui:Destroy()
	end
	local busy = false
	local function say(text, color) status.Text, status.TextColor3 = text, color end
	local function refuse(text)
		say(text, AMBER)
		button.Text, busy = "Unlock", false
		for _, x in if calm then {} else { 10, -8, 5, 0 } do -- a short shake
			tween(card, 0.07, { Position = UDim2.new(0.5, x, 0.5, 0) }, Enum.EasingStyle.Sine)
			task.wait(0.07)
		end
	end
	local function unlock()
		if busy then return end
		local key = box.Text:gsub("%s", ""):upper()
		if key == "" then return refuse("Type or paste your key first") end
		busy = true
		button.Text = "Checking"
		local ok, text = try(key)
		if not ok then return refuse(text) end
		say(text, GREEN)
		button.Text = "Welcome"
		task.wait(0.8)
		leave()
		done()
	end
	button.Activated:Connect(unlock)
	box.FocusLost:Connect(function(enter)
		tween(ring, 0.2, { Transparency = 0.7 })
		if enter then unlock() end
	end)
	close.Activated:Connect(function() if not busy then busy = true leave() end end)
end
end)()

local show

-- Runs the hub, then asks every 5 minutes whether the key still works. A server that is down for a while closes nothing.
local function start(key, answer)
	assert(loadstring(answer.script), "Vain Hub did not arrive whole")()
	task.spawn(function()
		while true do
			task.wait(math.clamp((answer.left or 300) + 1, 5, 300))
			if getgenv().VainKeyRun ~= run then return end
			local now = ask("/check", key)
			if now and not now.ok then
				if getgenv().VainHubClose then pcall(getgenv().VainHubClose) end
				local picker = home:FindFirstChild("VainHubPicker")
				if picker then picker:Destroy() end
				return show(now.message)
			end
			answer = now or {}
		end
	end)
end

function show(message)
	local key, answer
	window(home, message, function(typed)
		key, answer = typed, ask("/load", typed)
		if not answer then return false, "The key server is not answering. Try again in a minute" end
		if not answer.ok then return false, answer.message end
		pcall(function() writefile(FILE, key) end)
		return true, "Key accepted. " .. timeLeft(answer.left)
	end, function() start(key, answer) end)
end

-- A key that worked before opens the hub without asking again.
local saved
pcall(function() if isfile(FILE) then saved = readfile(FILE) end end)
if not saved then return show() end
local answer = ask("/load", saved)
if answer and answer.ok then return start(saved, answer) end
show(if answer then answer.message else "The key server is not answering. Try again in a minute")
