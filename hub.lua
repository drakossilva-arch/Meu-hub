--[[
	OBLIVION HUB | Loader direto (sem key)
]]

local SERVER = "https://oblivion-hub-2.onrender.com"
local DISCORD_INVITE = "https://discord.gg/aRMjMQSEV"

local ADMIN_SOUND_ID = ""
local ADMIN_SOUND_URL = SERVER .. "/admin-intro.mp3"
local ADMIN_SOUND_FILE = "OblivionHub_admin_intro_v4.mp3"
local ADMIN_SOUND_VOLUME = 0.6

local CREATOR_SOUND_ID = ""
local CREATOR_SOUND_URL = SERVER .. "/creator-intro.mp3"
local CREATOR_SOUND_FILE = "OblivionHub_creator_intro.mp3"
local CREATOR_SOUND_VOLUME = 0.6

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local env = (getgenv and getgenv()) or _G

local C = {
	ink0 = Color3.fromRGB(4, 2, 10),
	ink1 = Color3.fromRGB(10, 6, 20),
	ink2 = Color3.fromRGB(16, 9, 31),
	line = Color3.fromRGB(58, 32, 98),
	ember = Color3.fromRGB(168, 85, 255),
	emberHi = Color3.fromRGB(210, 140, 255),
	emberLo = Color3.fromRGB(110, 40, 190),
	bone = Color3.fromRGB(244, 239, 248),
	ash = Color3.fromRGB(190, 176, 210),
	smoke = Color3.fromRGB(140, 122, 168),
	ok = Color3.fromRGB(86, 224, 146),
	err = Color3.fromRGB(255, 82, 98),
}

local function notify(title, text)
	pcall(function()
		StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = 10})
	end)
	warn("[" .. title .. "] " .. text)
end

local httpRequest = (syn and syn.request) or (fluxus and fluxus.request) or http_request or request
if not httpRequest then
	return notify("Oblivion Hub", "Seu executor não suporta requisições HTTP.")
end

local function fallbackGuiParent()
	local ok, core = pcall(function()
		local c = game:GetService("CoreGui")
		if cloneref then
			c = cloneref(c)
		end
		local probe = Instance.new("Folder")
		probe.Parent = c
		probe:Destroy()
		return c
	end)
	if ok and core then
		return core
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function getGuiParent()
	local ok, parent = pcall(function()
		if gethui then
			return gethui()
		end
	end)
	if ok and parent then
		return parent
	end
	return fallbackGuiParent()
end

if type(gethui) ~= "function" and type(env.gethui) ~= "function" then
	env.gethui = fallbackGuiParent
end

local adminIntro
local creatorIntro

local function runHub(body, role)
	local fn, err = loadstring(body)
	if not fn then
		notify("Oblivion Hub", "Erro ao carregar o script: " .. tostring(err))
		return
	end
	task.spawn(function()
		if role == "admin" and adminIntro then
			pcall(adminIntro)
		elseif role == "creator" and creatorIntro then
			pcall(creatorIntro)
		end
		local ok, e = pcall(fn)
		if not ok then
			warn("[Oblivion Hub] " .. tostring(e))
			notify("Oblivion Hub", "Erro ao abrir o hub: " .. string.sub(tostring(e), 1, 180))
		end
	end)
end

local function make(class, props, parent)
	local inst = Instance.new(class)
	local keys = {}
	for k in pairs(props) do
		keys[#keys + 1] = k
	end
	table.sort(keys)
	for _, k in ipairs(keys) do
		inst[k] = props[k]
	end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	return make("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end

local function stroke(parent, color, thickness)
	return make("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function gradient(parent, rotation)
	return make("UIGradient", {
		Rotation = rotation or 45,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.emberHi),
			ColorSequenceKeypoint.new(0.5, C.ember),
			ColorSequenceKeypoint.new(1, C.emberLo),
		}),
	}, parent)
end

local function makeLogo(parent, size, position)
	local logo = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size, size),
		Position = position,
		Name = "Logo",
	}, parent)
	local glow = make("Frame", {
		BackgroundColor3 = C.ember,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size * 0.95, size * 0.95),
	}, logo)
	corner(glow, 999)
	local diamond = make("Frame", {
		BackgroundColor3 = C.ink1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size * 0.6, size * 0.6),
		Rotation = 45,
		ZIndex = 2,
	}, logo)
	corner(diamond, math.max(2, size * 0.09))
	gradient(stroke(diamond, C.ember, math.max(1.5, size * 0.05)), 45)
	local void = make("Frame", {
		BackgroundColor3 = C.ink0,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size * 0.37, size * 0.37),
		ZIndex = 3,
	}, logo)
	corner(void, 999)
	stroke(void, C.ember, math.max(1, size * 0.04))
	local disc = make("Frame", {
		BackgroundColor3 = C.emberHi,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size * 0.82, math.max(1.5, size * 0.065)),
		Rotation = -28,
		ZIndex = 4,
	}, logo)
	corner(disc, 999)
	local core = make("Frame", {
		BackgroundColor3 = C.ember,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.max(3, size * 0.1), math.max(3, size * 0.1)),
		ZIndex = 5,
	}, logo)
	corner(core, 999)
	return logo
end

adminIntro = function()
	local GOLD = Color3.fromRGB(255, 196, 64)
	local GOLD_HI = Color3.fromRGB(255, 232, 150)
	local GOLD_LO = Color3.fromRGB(190, 120, 20)
	local parent = getGuiParent()

	local gui = make("ScreenGui", {
		Name = "OblivionAdminIntro",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, parent)

	local function tween(inst, time, props, style, dir)
		local t = TweenService:Create(inst, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
		t:Play()
		return t
	end

	local sound
	task.spawn(function()
		local id = ADMIN_SOUND_ID
		if id == "" and ADMIN_SOUND_URL ~= "" then
			pcall(function()
				if writefile and isfile and getcustomasset then
					if not isfile(ADMIN_SOUND_FILE) then
						local res = httpRequest({Url = ADMIN_SOUND_URL, Method = "GET"})
						local code = type(res) == "table" and (res.StatusCode or res.Status)
						if code == 200 and type(res.Body) == "string" and #res.Body > 1000 then
							writefile(ADMIN_SOUND_FILE, res.Body)
						end
					end
					if isfile(ADMIN_SOUND_FILE) then
						id = getcustomasset(ADMIN_SOUND_FILE)
					end
				end
			end)
		end
		if id ~= "" and gui.Parent then
			pcall(function()
				sound = make("Sound", {SoundId = id, Volume = ADMIN_SOUND_VOLUME, Looped = false}, gui)
				sound:Play()
			end)
		end
	end)

	local bg = make("Frame", {
		BackgroundColor3 = Color3.fromRGB(3, 2, 6),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, gui)
	tween(bg, 0.4, {BackgroundTransparency = 0.12})

	local S = 150
	local RunService = game:GetService("RunService")

	local rays = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Name = "Rays",
		Position = UDim2.new(0.5, 0, 0.5, -60),
		Size = UDim2.fromOffset(560, 560),
	}, gui)
	for i = 0, 4 do
		local beam = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = GOLD_HI,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Rotation = i * 36,
			Size = UDim2.fromOffset(i % 2 == 0 and 7 or 4, 560),
		}, rays)
		make("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.78),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, beam)
	end

	local logo = make("Frame", {
		BackgroundTransparency = 1,
		Name = "Crown",
		Position = UDim2.new(0.5, -S / 2, 0.5, -60 - S / 2),
		Size = UDim2.fromOffset(S, S),
	}, gui)

	local glowBig = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = GOLD,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(S * 1.7, S * 1.7),
	}, logo)
	corner(glowBig, 999)
	local glow = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = GOLD_HI,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(S * 1.05, S * 1.05),
	}, logo)
	corner(glow, 999)

	local function flatCrown()
		local function part(color, x, y, w, h, z, radius, rotation, shape)
			local f = make("Frame", {
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(S * x, S * y),
				Rotation = rotation or 0,
				Size = UDim2.fromOffset(S * w, S * h),
				ZIndex = z,
			}, logo)
			if shape == "circle" then
				corner(f, 999)
			elseif radius then
				corner(f, radius)
			end
			return f
		end
		part(GOLD, 0.2, 0.4, 0.22, 0.22, 1, 3, 45)
		part(GOLD, 0.5, 0.4, 0.3, 0.3, 1, 4, 45)
		part(GOLD, 0.8, 0.4, 0.22, 0.22, 1, 3, 45)
		part(GOLD_HI, 0.2, 0.235, 0.075, 0.075, 3, nil, 0, "circle")
		part(GOLD_HI, 0.5, 0.175, 0.09, 0.09, 3, nil, 0, "circle")
		part(GOLD_HI, 0.8, 0.235, 0.075, 0.075, 3, nil, 0, "circle")
		part(GOLD, 0.5, 0.56, 0.9, 0.3, 2, 4)
		part(GOLD_LO, 0.5, 0.76, 0.96, 0.15, 3, 5)
		local gem = part(C.ink0, 0.5, 0.55, 0.1, 0.1, 4, nil, 45)
		stroke(gem, GOLD_HI, 2)
		for _, x in ipairs({0.2, 0.5, 0.8}) do
			part(GOLD_HI, x, 0.76, 0.05, 0.05, 4, nil, 0, "circle")
		end
	end

	local crownModel, crownPearls, crownGems = nil, {}, {}
	local function build3dCrown()
		local vp = make("ViewportFrame", {
			Ambient = Color3.fromRGB(170, 124, 52),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			LightColor = Color3.fromRGB(255, 246, 220),
			LightDirection = Vector3.new(-0.55, -0.85, -0.6),
			Name = "Crown3D",
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.fromScale(1.15, 1.15),
			ZIndex = 5,
		}, logo)
		local model = make("Model", {Name = "OblivionCrown"}, vp)
		local GOLD3 = Color3.fromRGB(236, 178, 36)
		local GOLD3_LIGHT = Color3.fromRGB(255, 226, 120)
		local GOLD3_DARK = Color3.fromRGB(176, 118, 18)
		local RUBY = Color3.fromRGB(215, 24, 48)
		local SAPPHIRE = Color3.fromRGB(38, 92, 215)
		local EMERALD = Color3.fromRGB(26, 170, 96)
		local function piece(size, cf, color, material, shape)
			local pt = Instance.new("Part")
			pt.Anchored = true
			pt.CanCollide = false
			pt.CanTouch = false
			pt.CanQuery = false
			pt.CastShadow = false
			pt.TopSurface = Enum.SurfaceType.Smooth
			pt.BottomSurface = Enum.SurfaceType.Smooth
			pt.Material = material or Enum.Material.Metal
			pt.Size = size
			pt.CFrame = cf
			pt.Color = color
			if shape then
				pt.Shape = shape
			end
			pt.Parent = model
			return pt
		end
		model.WorldPivot = CFrame.new(0, 0, 0)
		local R, N = 1, 32
		local segW = 2 * R * math.tan(math.pi / N) * 1.07
		for i = 0, N - 1 do
			local a = i * 2 * math.pi / N
			local ring = CFrame.Angles(0, a, 0)
			piece(Vector3.new(segW, 0.46, 0.13), ring * CFrame.new(0, 0, R), GOLD3)
			piece(Vector3.new(segW, 0.08, 0.2), ring * CFrame.new(0, 0.25, R), GOLD3_LIGHT)
			piece(Vector3.new(segW, 0.08, 0.2), ring * CFrame.new(0, -0.25, R), GOLD3_LIGHT)
			if i % 2 == 0 then
				piece(Vector3.new(segW * 0.5, 0.05, 0.19), ring * CFrame.new(0, 0, R + 0.01), GOLD3_DARK)
			end
			if i % 4 == 0 then
				local col = ({RUBY, SAPPHIRE, EMERALD, SAPPHIRE})[(i // 4) % 4 + 1]
				local g = piece(Vector3.new(0.23, 0.23, 0.23), ring * CFrame.new(0, 0, R + 0.08), col, Enum.Material.Glass, Enum.PartType.Ball)
				crownGems[#crownGems + 1] = g
			end
		end
		piece(Vector3.new(0.3, 2 * R * 0.9, 2 * R * 0.9), CFrame.new(0, 0.05, 0) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromRGB(150, 16, 40), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		local SPIKES, SLABS = 6, 10
		for k = 0, SPIKES - 1 do
			local a = k * 2 * math.pi / SPIKES + math.pi / SPIKES
			local ring = CFrame.Angles(0, a, 0)
			local tall = (k % 2 == 0)
			local H = tall and 1.05 or 0.68
			local baseW = 0.64
			for j = 0, SLABS - 1 do
				local tt = (j + 0.5) / SLABS
				local w = baseW * (1 - tt) ^ 0.85 + 0.05
				piece(Vector3.new(w, H / SLABS * 1.18, 0.13), ring * CFrame.new(0, 0.28 + H * tt, R), (j % 2 == 0) and GOLD3 or GOLD3_LIGHT)
			end
			local pearl = piece(Vector3.new(0.22, 0.22, 0.22), ring * CFrame.new(0, 0.28 + H + 0.07, R), Color3.fromRGB(255, 246, 214), Enum.Material.Neon, Enum.PartType.Ball)
			crownPearls[#crownPearls + 1] = pearl
			if tall then
				local rub = piece(Vector3.new(0.16, 0.16, 0.16), ring * CFrame.new(0, 0.28 + H * 0.24, R + 0.07), RUBY, Enum.Material.Glass, Enum.PartType.Ball)
				crownGems[#crownGems + 1] = rub
			end
		end
		local cam = Instance.new("Camera")
		cam.FieldOfView = 32
		cam.CFrame = CFrame.lookAt(Vector3.new(0, 1.6, 4.8), Vector3.new(0, 0.62, 0))
		cam.Parent = vp
		vp.CurrentCamera = cam
		crownModel = model
	end
	local ok3d, err3d = pcall(build3dCrown)
	if not ok3d then
		warn("[Oblivion Hub] coroa 3D falhou, usando a 2D: " .. tostring(err3d))
		pcall(flatCrown)
	end

	local logoScale = make("UIScale", {Scale = 0}, logo)
	tween(logoScale, 0.7, {Scale = 1}, Enum.EasingStyle.Back)
	logo.Rotation = -14
	tween(logo, 0.9, {Rotation = 0}, Enum.EasingStyle.Quint)

	local t0 = os.clock()
	local animConn
	animConn = RunService.RenderStepped:Connect(function()
		if not gui.Parent then
			animConn:Disconnect()
			return
		end
		local t = os.clock() - t0
		rays.Rotation = t * 9
		local pulse = 0.5 + 0.5 * math.sin(t * 3)
		glow.BackgroundTransparency = 0.74 + 0.12 * pulse
		glowBig.BackgroundTransparency = 0.86 + 0.06 * pulse
		if crownModel then
			local settle = 1 - math.clamp(t / 1.4, 0, 1)
			local spin = t * 1.1 - 9 * settle * settle
			crownModel:PivotTo(CFrame.Angles(0, spin, 0))
			for k, pearl in ipairs(crownPearls) do
				local p = 0.5 + 0.5 * math.sin(t * 5 + k * 1.3)
				pearl.Color = Color3.fromRGB(255, 236 + math.floor(19 * p), 160 + math.floor(95 * p))
			end
			for k, g in ipairs(crownGems) do
				g.Transparency = 0.05 + 0.2 * (0.5 + 0.5 * math.sin(t * 4 + k * 0.9))
			end
		end
	end)

	local glints = {}
	for i = 1, 7 do
		local holder = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Name = "Glint",
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromOffset(26, 26),
		}, gui)
		glints[#glints + 1] = holder
	end
end

-- Carregamento direto (sem key / sem painel)
local okReq, response = pcall(httpRequest, {
	Url = SERVER .. "/loader.lua",
	Method = "GET",
})
if okReq and type(response) == "table" and type(response.Body) == "string" and #response.Body > 0 then
	runHub(response.Body, nil)
else
	notify("Oblivion Hub", "Não consegui abrir o hub sem key.")
end
