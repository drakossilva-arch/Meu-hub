-- dry sfx | feito por dryy
-- Menu leve: Score Effects, Playercards, Balls, Jerseys + Extras (spoofers/misc)
-- Ícone flutuante azul "R" abre/fecha o menu (arraste para mover). RightShift também abre/fecha.

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local lp = Players.LocalPlayer

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env.DRYSFX_UNLOAD) == "function" then pcall(env.DRYSFX_UNLOAD) end

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	conns[#conns + 1] = c
	return c
end
local alive = true

local function new(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function stroke(o, c, t)
	return new("UIStroke", { Color = c, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function guiParent()
	local p
	pcall(function() p = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") end)
	return p or lp:WaitForChild("PlayerGui")
end

local C = {
	bg = Color3.fromRGB(12, 17, 30),
	panel = Color3.fromRGB(18, 24, 42),
	raised = Color3.fromRGB(28, 37, 62),
	sunken = Color3.fromRGB(8, 12, 22),
	accent = Color3.fromRGB(50, 115, 240),
	line = Color3.fromRGB(40, 62, 115),
	text = Color3.fromRGB(245, 248, 255),
	sub = Color3.fromRGB(170, 185, 215),
	red = Color3.fromRGB(200, 50, 70),
	green = Color3.fromRGB(70, 190, 120),
}

---------------------------------------------------------------- Intro
do
	local sg = new("ScreenGui", { Name = "dryysplash", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 10000 }, guiParent())
	-- tela preta cobrindo tudo
	local black = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0, BorderSizePixel = 0, Active = true,
	}, sg)
	-- texto bem grande (se ajusta ao tamanho da tela)
	local big = new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.92, 0.4), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 1, Text = "Feito por dryy",
	}, black)
	new("UITextSizeConstraint", { MaxTextSize = 200, MinTextSize = 20 }, big)
	local glow = new("UIStroke", { Color = C.accent, Thickness = 3, Transparency = 1 }, big)

	-- tela preta por 2,5 segundos, com o texto aparecendo logo no começo
	TS:Create(big, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
	TS:Create(glow, TweenInfo.new(0.3), { Transparency = 0.2 }):Play()
	task.wait(2.5)
	TS:Create(big, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
	TS:Create(glow, TweenInfo.new(0.3), { Transparency = 1 }):Play()
	TS:Create(black, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
	task.wait(0.35)
	sg:Destroy()
end

---------------------------------------------------------------- Dados dos itens
local CATS = { "ScoreEffect", "PlayerCard", "Ball", "Jersey" }
local CAT_LABEL = { ScoreEffect = "Effects", PlayerCard = "Playercards", Ball = "Balls", Jersey = "Jerseys" }
local items = { ScoreEffect = {}, PlayerCard = {}, Ball = {}, Jersey = {} }
local sel = { ScoreEffect = {}, PlayerCard = {}, Ball = {}, Jersey = {} } -- {id,name,pct}

local function collect()
	local ok, Item = pcall(require, RS.Content.Item)
	local ents = RS.Content.Item:FindFirstChild("Entities")
	if ok and type(Item) == "table" and Item.Type and ents then
		for _, m in ipairs(ents:GetChildren()) do
			if m:IsA("ModuleScript") then
				local ok2, d = pcall(require, m)
				if ok2 and type(d) == "table" and d.Type then
					for _, cat in ipairs(CATS) do
						if d.Type == Item.Type[cat] then
							local l = items[cat]
							l[#l + 1] = { id = m.Name, name = tostring(d.DisplayName or d.Name or m.Name) }
						end
					end
				end
			end
		end
	end
	local assets = RS:FindFirstChild("Assets")
	for _, cat in ipairs(CATS) do
		if #items[cat] == 0 and assets then
			local f = assets:FindFirstChild(cat)
			if f then
				for _, c in ipairs(f:GetChildren()) do
					items[cat][#items[cat] + 1] = { id = c.Name, name = c.Name }
				end
			end
		end
		table.sort(items[cat], function(x, y) return x.name:lower() < y.name:lower() end)
	end
end
pcall(collect)

local function pickFrom(cat)
	local l = sel[cat]
	if #l == 0 then return nil end
	local total = 0
	for _, e in ipairs(l) do total = total + e.pct end
	if total <= 0 then return l[math.random(#l)].id end
	local r = math.random() * total
	for _, e in ipairs(l) do
		r = r - e.pct
		if r <= 0 then return e.id end
	end
	return l[#l].id
end

---------------------------------------------------------------- Score Effect (HitGround)
local HG = {}
local function localInvolved(args)
	local name = lp.Name
	for i = 1, args.n do
		local v = args[i]
		if v ~= nil and typeof(v) ~= "boolean" and typeof(v) ~= "number" and tostring(v) == name then
			return true
		end
	end
	return false
end
local function myPoint(pos)
	if typeof(pos) ~= "Vector3" then return false end
	local map = workspace:FindFirstChild("Map")
	local court = map and map:FindFirstChild("Court")
	if court then
		local half = court.Size * 0.5 + Vector3.new(2.5, 0, 2.5)
		if math.abs(pos.X - court.Position.X) > half.X or math.abs(pos.Z - court.Position.Z) > half.Z then
			return false
		end
	end
	local net = map and map:FindFirstChild("BallCollideOnly") and map.BallCollideOnly:FindFirstChild("Net")
	if not net then return true end
	local idx = lp.Team and lp.Team:GetAttribute("Index")
	local sign
	if idx == 1 then sign = 1
	elseif idx == 2 then sign = -1
	else
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if not root then return true end
		sign = (root.Position.Z < net.Position.Z) and 1 or -1
	end
	return (pos.Z - net.Position.Z) * sign > 0
end

local function wrapRemote(store, remote, handler)
	if store.own or type(getconnections) ~= "function" then return store.own ~= nil end
	local ok, list = pcall(getconnections, remote.OnClientEvent)
	if not ok or type(list) ~= "table" then return false end
	local orig = {}
	for _, c in ipairs(list) do
		if type(c.Function) == "function" then orig[#orig + 1] = c end
	end
	if #orig == 0 then return false end
	for _, c in ipairs(orig) do pcall(function() c:Disable() end) end
	store.orig = orig
	store.own = remote.OnClientEvent:Connect(function(...)
		local args = table.pack(...)
		pcall(handler, args)
		for _, c in ipairs(orig) do
			task.spawn(c.Function, table.unpack(args, 1, args.n))
		end
	end)
	return true
end
local function unwrapRemote(store)
	if store.own then store.own:Disconnect() store.own = nil end
	for _, c in ipairs(store.orig or {}) do pcall(function() c:Enable() end) end
	store.orig = nil
end

local function knitService(path)
	local ok, r = pcall(function()
		local node = RS.Packages._Index["sleitnick_knit@1.7.0"].knit.Services
		for _, n in ipairs(path) do node = node[n] end
		return node
	end)
	return ok and r or nil
end

local effStore = {}
local function ensureEffectHook()
	if effStore.own then return end
	local remote = knitService({ "BallService", "RE", "HitGround" })
	if not remote then return end
	wrapRemote(effStore, remote, function(args)
		if #sel.ScoreEffect == 0 then return end
		if not (localInvolved(args) and myPoint(args[1])) then return end
		local eff = pickFrom("ScoreEffect")
		if not eff then return end
		if eff == "GroundHit1" or eff == "GroundHit2" then
			args[2] = (eff == "GroundHit2")
			args[5] = nil
		else
			args[2] = true
			args[5] = eff
		end
	end)
end

---------------------------------------------------------------- PlayerCard (OnFlashCard)
local cardStore = {}
local function ensureCardHook()
	if cardStore.own then return end
	local remote = knitService({ "PlayerCardService", "RE", "OnFlashCard" })
	if not remote then return end
	wrapRemote(cardStore, remote, function(args)
		if #sel.PlayerCard == 0 then return end
		local p = args[1]
		if type(p) ~= "table" then return end
		local mine = false
		for i = 1, args.n do
			local v = args[i]
			if v == lp or (type(v) == "table" and v.Player == lp) then mine = true break end
		end
		if not mine then return end
		local pid = type(p.Context) == "table" and p.Context.PlacementId or nil
		if pid == nil or pid == "ScoredPoint" then
			local copy = table.clone(p)
			copy.PlayerCardItemId = pickFrom("PlayerCard")
			args[1] = copy
		end
	end)
end

---------------------------------------------------------------- Ball
local BALL_TAG = "dsfx_" .. tostring(math.random(100000, 999999))
local ballState = setmetatable({}, { __mode = "k" })

local function ballClear(m)
	local st = ballState[m]
	if not st then return end
	if st.clone then st.clone:Destroy() end
	for inst, s in pairs(st.saved) do
		if inst.Parent then pcall(function() inst[s.field] = s.value end) end
	end
	ballState[m] = nil
end

local function ballApply(m)
	local id = pickFrom("Ball")
	if not id then return end
	local folder = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ball")
	local tpl = folder and folder:FindFirstChild(id)
	local base = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
	if not (tpl and base) then return end
	ballClear(m)
	local saved = {}
	local function save(inst, field, value)
		saved[inst] = { field = field, value = inst[field] }
		inst[field] = value
	end
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then save(d, "Transparency", 1)
		elseif d:IsA("Decal") or d:IsA("Texture") then save(d, "Transparency", 1)
		elseif d:IsA("Trail") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Light")
			or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then save(d, "Enabled", false)
		end
	end
	local clone = tpl:Clone()
	clone.Name = BALL_TAG
	clone.Parent = m
	local parts = {}
	if clone:IsA("BasePart") then parts[#parts + 1] = clone end
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BasePart") then parts[#parts + 1] = d end
	end
	-- centraliza a maior parte "redonda" na bola original
	local main = clone:IsA("Model") and clone.PrimaryPart or nil
	if not main then
		local best
		for _, p in ipairs(parts) do
			local v = p.Size.X * p.Size.Y * p.Size.Z
			if p:IsA("Part") and p.Shape == Enum.PartType.Ball then v = v * 6 end
			if not best or v > best then main, best = p, v end
		end
	end
	if main then
		local off = clone:GetPivot():ToObjectSpace(main.CFrame)
		clone:PivotTo(base.CFrame * off:Inverse())
	else
		clone:PivotTo(base.CFrame)
	end
	for _, p in ipairs(parts) do
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		new("WeldConstraint", { Part0 = base, Part1 = p }, p)
	end
	ballState[m] = { clone = clone, saved = saved }
end

local function refreshBalls()
	for _, m in ipairs(workspace:GetChildren()) do
		if m:IsA("Model") and m.Name:match("^CLIENT_BALL_") then
			ballClear(m)
			if #sel.Ball > 0 then pcall(ballApply, m) end
		end
	end
end
bind(workspace.ChildAdded, function(c)
	if #sel.Ball == 0 or not c:IsA("Model") or not c.Name:match("^CLIENT_BALL_") then return end
	task.spawn(function()
		for _ = 1, 40 do
			if c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart") then break end
			task.wait(0.05)
		end
		if c.Parent and #sel.Ball > 0 then pcall(ballApply, c) end
	end)
end)

---------------------------------------------------------------- Jersey
local jerseyBackup = {}
local teamName

local function detectTeam(char)
	local shirt = char:FindFirstChildOfClass("Shirt")
	local folder = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Jersey")
	if not (shirt and folder) then return nil end
	for _, grp in ipairs(folder:GetChildren()) do
		for _, j in ipairs(grp:GetChildren()) do
			local s = j:FindFirstChild("Shirt")
			if s and s:IsA("Shirt") and s.ShirtTemplate == shirt.ShirtTemplate then return j.Name end
		end
	end
	return nil
end

local function jerseyStrip(char)
	for _, d in ipairs(char:GetChildren()) do
		if d.Name == "JerseyFront" or d.Name == "JerseyBack" or d.Name == "_jerseyInstances"
			or d:IsA("Clothing") or d:IsA("ShirtGraphic") then
			d:Destroy()
		end
	end
end

local function jerseyApply(id)
	local char = lp.Character
	if not (char and char:FindFirstChild("UpperTorso") and id) then return false end
	local ok, J = pcall(require, RS.Tools.Jersey)
	if not ok or type(J) ~= "table" or not J.set then return false end
	if not jerseyBackup[char] then
		local list = {}
		for _, d in ipairs(char:GetChildren()) do
			if d.Name == "JerseyFront" or d.Name == "JerseyBack" or d:IsA("Clothing") or d:IsA("ShirtGraphic") then
				list[#list + 1] = d:Clone()
			end
		end
		jerseyBackup[char] = list
	end
	teamName = teamName or detectTeam(char)
	local ok2 = pcall(J.set, { Player = lp, Character = char, Id = id, TeamName = teamName })
	teamName = teamName or detectTeam(char)
	return ok2
end

local function jerseyRestore()
	local char = lp.Character
	local list = char and jerseyBackup[char]
	if not list then return end
	jerseyStrip(char)
	for _, d in ipairs(list) do
		local c = d:Clone()
		if c:IsA("SurfaceGui") then c.Adornee = char:FindFirstChild("UpperTorso") end
		c.Parent = char
	end
	jerseyBackup[char] = nil
	teamName = nil
end

bind(lp.CharacterAdded, function(char)
	teamName = nil
	if char:WaitForChild("UpperTorso", 10) and #sel.Jersey > 0 then
		task.wait(1)
		jerseyApply(pickFrom("Jersey"))
	end
end)

---------------------------------------------------------------- Extras: spoofers e misc
local X = { lvlOn = false, lvl = "1", nameOn = false, name = "dry sfx", fps = false }
local hooked = setmetatable({}, { __mode = "k" })

local function holdText(lbl, getter)
	if hooked[lbl] then return end
	hooked[lbl] = true
	bind(lbl:GetPropertyChangedSignal("Text"), function()
		local want = getter()
		if want and lbl.Text ~= want then lbl.Text = want end
	end)
end
local function setText(lbl, getter)
	local want = getter()
	if want and lbl and lbl.Parent then
		if lbl.Text ~= want then lbl.Text = want end
		holdText(lbl, getter)
	end
end
local function lvlNum() return X.lvlOn and tostring(X.lvl):match("%d+") or nil end

local function applyExtras()
	if not alive then return end
	local char = lp.Character
	local nt = char and char:FindFirstChild("Nametag")
	if X.nameOn then
		local pn = nt and nt:FindFirstChild("PlayerName")
		if pn and pn:IsA("TextLabel") then
			setText(pn, function() return X.nameOn and X.name or nil end)
		end
	end
	if lvlNum() then
		local c = nt and nt:FindFirstChild("Container")
		local pl = c and c:FindFirstChild("PlayerLvl")
		if pl and pl:IsA("TextLabel") then
			setText(pl, function() local n = lvlNum() return n and ("Lvl " .. n .. " - ") or nil end)
		end
		local pg = lp:FindFirstChild("PlayerGui")
		local ui = pg and pg:FindFirstChild("Interface")
		if ui then
			for _, d in ipairs(ui:GetDescendants()) do
				if d.Name == "PlayerLevelButton" then
					local a = d:FindFirstChild("Amount")
					if a and a:IsA("TextLabel") then
						setText(a, function() local n = lvlNum() return n and ("LVL " .. n) or nil end)
					end
				end
			end
		end
	end
end
local function restoreNametag()
	local nt = lp.Character and lp.Character:FindFirstChild("Nametag")
	local pn = nt and nt:FindFirstChild("PlayerName")
	if pn and pn:IsA("TextLabel") then pn.Text = lp.DisplayName ~= "" and lp.DisplayName or lp.Name end
end
task.spawn(function()
	while alive do
		pcall(applyExtras)
		task.wait(2)
	end
end)
bind(lp.CharacterAdded, function() task.wait(1.5) pcall(applyExtras) end)

local function setFps(on)
	X.fps = on
	pcall(function()
		settings().Rendering.QualityLevel = on and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
	end)
end

---------------------------------------------------------------- UI
local gui = new("ScreenGui", {
	Name = tostring(math.random(100000, 999999)), ResetOnSpawn = false,
	IgnoreGuiInset = true, DisplayOrder = 9999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, guiParent())

local win = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(380, 520), BackgroundColor3 = C.bg, BorderSizePixel = 0,
	Active = true, Visible = false,
}, gui)
corner(win, 14)
stroke(win, C.accent, 1.5)
local uiScale = new("UIScale", { Scale = 1 }, win)
local function fit()
	local vs = gui.AbsoluteSize
	if vs.X < 1 then return end
	uiScale.Scale = math.clamp(math.min((vs.X - 16) / 380, (vs.Y - 16) / 520, 1), 0.4, 1)
end
bind(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
task.defer(fit)

-- cabeçalho (arrastar a janela)
local header = new("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Active = true }, win)
new("TextLabel", {
	Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(200, 44), BackgroundTransparency = 1,
	Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left, Text = "drysfx",
}, header)

local function dragify(handle, target, onClick)
	local dragging, moved, startIn, startPos = false, false, nil, nil
	bind(handle.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, moved, startIn, startPos = true, false, i.Position, target.Position
			local ch
			ch = i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					dragging = false
					ch:Disconnect()
					if onClick and not moved then onClick() end
				end
			end)
		end
	end)
	bind(UIS.InputChanged, function(i)
		if not dragging then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - startIn
			if d.Magnitude > 6 then moved = true end
			if moved then
				target.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y
				)
			end
		end
	end)
end
dragify(header, win)

local function smallBtn(text, x, color, cb)
	local b = new("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0, 22), Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = color, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 13,
		TextColor3 = C.text, Text = text, AutoButtonColor = false,
	}, header)
	corner(b, 14)
	bind(b.MouseButton1Click, cb)
	return b
end
local minimized = false
local body = new("Frame", { Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 1, -44), BackgroundTransparency = 1 }, win)
local function setMin(v)
	minimized = v
	body.Visible = not v
	win.Size = v and UDim2.fromOffset(380, 44) or UDim2.fromOffset(380, 520)
end
smallBtn("X", -10, C.red, function() win.Visible = false end)
smallBtn("-", -44, C.raised, function() setMin(not minimized) end)

-- busca
local search = new("TextBox", {
	Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, 30), BackgroundColor3 = C.panel,
	BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text,
	PlaceholderText = "Search...", PlaceholderColor3 = C.sub, ClearTextOnFocus = false, Text = "",
}, body)
corner(search, 8)
new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, search)

-- abas
local TABS = { { "Effects", "ScoreEffect" }, { "Cards", "PlayerCard" }, { "Balls", "Ball" }, { "Jerseys", "Jersey" }, { "Extras", nil } }
local tabBtns = {}
local tabRow = new("Frame", { Position = UDim2.fromOffset(12, 36), Size = UDim2.new(1, -24, 0, 28), BackgroundTransparency = 1 }, body)
new("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder,
}, tabRow)

-- páginas
local grid = new("ScrollingFrame", {
	Position = UDim2.fromOffset(12, 70), Size = UDim2.new(1, -24, 0, 236), BackgroundColor3 = C.panel,
	BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor
