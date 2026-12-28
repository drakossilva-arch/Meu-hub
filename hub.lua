-- dry sfx | feito por dryy
-- Nível do menu: Efeitos de pontuação, Cartões de jogador, Bolas, Uniformes + Extras (spoofers/diversos)
-- Ícone flutuante azul "R" abre/fecha o menu (arraste para mover). RightShift também abre/fecha.

Jogadores locais = jogo:ObterServiço("Jogadores")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local lp = Players.LocalPlayer

ambiente local = (tipo(getgenv) == "função" e getgenv()) ou _G
se type(env.DRYSFX_UNLOAD) == "function" então pcall(env.DRYSFX_UNLOAD) fim

conexões locais = {}
função local bind(sig, fn)
	local c = sig:Connect(fn)
	conns[#conns + 1] = c
	retornar c
fim
local vivo = verdadeiro

função local nova(cls, props, parent)
	local o = Instance.new(cls)
	para k, v em pares(props) faça o[k] = v fim
	o.Parent = pai
	retornar o
fim
função local corner(o, r) retorna novo("UICorner", { CornerRadius = UDim.new(0, r) }, o) fim
função local stroke(o, c, t)
	retornar novo("UIStroke", { Color = c, Thickness = t ou 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
fim
função local guiParent()
	local p
	pcall(function() p = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui") end)
	retornar p ou lp:WaitForChild("PlayerGui")
fim

local C = {
	bg = Color3.fromRGB(12, 17, 30),
	painel = Color3.fromRGB(18, 24, 42),
	elevado = Color3.fromRGB(28, 37, 62),
	afundado = Color3.fromRGB(8, 12, 22),
	acento = Color3.fromRGB(50, 115, 240),
	linha = Color3.fromRGB(40, 62, 115),
	texto = Color3.fromRGB(245, 248, 255),
	sub = Color3.fromRGB(170, 185, 215),
	vermelho = Color3.fromRGB(200, 50, 70),
	verde = Color3.fromRGB(70, 190, 120),
}

---------------------------------------------------------------- Introdução
do
	local sg = new("ScreenGui", { Name = "dryysplash", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 10000 }, guiParent())
	-- tela preta amenize tudo
	local preto = novo("Quadro", {
		Tamanho = UDim2.fromScale(1, 1), CorFundo3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0, BorderSizePixel = 0, Active = true,
	}, sg)
	-- texto bem grande (se ajusta ao tamanho da tela)
	local big = new("TextLabel", {
		PontoAncora = Vector2.new(0.5, 0.5), Posição = UDim2.fromScale(0.5, 0.5),
		Tamanho = UDim2.fromScale(0.92, 0.4), Transparência de fundo = 1,
		Fonte = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.new(1, 1, 1),
		TextTransparency = 1, Text = "Feito por seco",
	}, preto)
	novo("UITextSizeConstraint", { MaxTextSize = 200, MinTextSize = 20 }, grande)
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
fim

---------------------------------------------------------------- Dados dos itens
local CATS = { "EfeitoPontuação", "CartaJogador", "Bola", "Camisa" }
local CAT_LABEL = { ScoreEffect = "Efeitos", PlayerCard = "Cartões de Jogador", Ball = "Bolas", Jersey = "Camisas" }
itens locais = { ScoreEffect = {}, PlayerCard = {}, Ball = {}, Jersey = {} }
local sel = { ScoreEffect = {}, PlayerCard = {}, Ball = {}, Jersey = {} } -- {id,name,pct}

função local collect()
	local ok, Item = pcall(require, RS.Content.Item)
	local ents = RS.Content.Item:FindFirstChild("Entities")
	se ok e type(Item) == "table" e Item.Type e ents então
		para _, m em ipairs(ents:GetChildren()) faça
			Se m:IsA("ModuleScript") então
				local ok2, d = pcall(require, m)
				se ok2 e type(d) == "table" e d.Type então
					para _, gato em ipairs(CATS) faça
						se d.Type == Item.Type[cat] então
							local l = itens[cat]
							l[#l + 1] = { id = m.Name, name = tostring(d.DisplayName or d.Name or m.Name) }
						fim
					fim
				fim
			fim
		fim
	fim
	ativos locais = RS:FindFirstChild("Assets")
	para _, gato em ipairs(CATS) faça
		se #itens[cat] == ​​0 e ativos então
			local f = assets:FindFirstChild(cat)
			se f então
				para _, c em ipairs(f:GetChildren()) faça
					items[cat][#items[cat] + 1] = { id = c.Name, name = c.Name }
				fim
			fim
		fim
		tabela.sort(itens[cat], função(x, y) retorna x.nome:minúsculo() < y.nome:minúsculo() fim)
	fim
fim
pcall (cobrar)

função local pickFrom(cat)
	local l = sel[cat]
	se #l == 0 então retorne nil fim
	total local = 0
	para _, e em ipairs(l) faça total = total + e.pct fim
	Se total <= 0 então retorne l[math.random(#l)].id fim
	local r = math.random() * total
	para _, e em ipairs(l) faça
		r = r - e.pct
		se r <= 0 então retorne e.id fim
	fim
	return l[#l].id
fim

---------------------------------------------------------------- Efeito de pontuação (HitGround)
local HG = {}
função local localInvolved(args)
	nome local = lp.Nome
	para i = 1, args.n faça
		local v = args[i]
		se v ~= nil e typeof(v) ~= "boolean" e typeof(v) ~= "number" e tostring(v) == name então
			retornar verdadeiro
		fim
	fim
	retornar falso
fim
função local myPoint(pos)
	se typeof(pos) ~= "Vector3" então retorne falso fim
	mapa local = espaço de trabalho:EncontrarPrimeiroFilho("Mapa")
	tribunal local = mapa e mapa:FindFirstChild("Tribunal")
	se for tribunal então
		local half = court.Size * 0.5 + Vector3.new(2.5, 0, 2.5)
		se math.abs(pos.X - court.Position.X) > half.X ou math.abs(pos.Z - court.Position.Z) > half.Z então
			retornar falso
		fim
	fim
	local net = map e map:FindFirstChild("BallCollideOnly") e map.BallCollideOnly:FindFirstChild("Net")
	Se não for líquido, retorne verdadeiro. Fim.
	local idx = lp.Team e lp.Team:GetAttribute("Index")
	sinal local
	se idx == 1 então sign = 1
	senão se idx == 2 então sign = -1
	outro
		local root = lp.Character e lp.Character:FindFirstChild("HumanoidRootPart")
		Se não for raiz, retorne verdadeiro.
		sinal = (root.Position.Z < net.Position.Z) e 1 ou -1
	fim
	retornar (pos.Z - net.Position.Z) * sinal > 0
fim

função local wrapRemote(store, remote, handler)
	Se store.own ou type(getconnections) ~= "function" então retorne store.own ~= nil fim
	local ok, lista = pcall(getconnections, remote.OnClientEvent)
	Se não estiver tudo bem ou o tipo (lista) for diferente de "tabela", retorne falso.
	origem local = {}
	para _, c em ipairs(lista) faça
		se type(c.Function) == "function" então orig[#orig + 1] = c fim
	fim
	se #orig == 0 então retorne falso fim
	para _, c em ipairs(orig) faça pcall(function() c:Disable() fim) fim
	store.orig = orig
	store.own = remote.OnClientEvent:Connect(function(...)
		argumentos locais = tabela.pack(...)
		pcall(handler, args)
		para _, c em ipairs(orig) faça
			tarefa.spawn(c.Function, tabela.unpack(args, 1, args.n))
		fim
	fim)
	retornar verdadeiro
fim
função local unwrapRemote(store)
	se store.own então store.own:Desconectar() store.own = nil fim
	para _, c em ipairs(store.orig ou {}) faça pcall(function() c:Enable() fim) fim
	store.orig = nil
fim

função local knitService(caminho)
	local ok, r = pcall(function()
		nó local = RS.Packages._Index["sleitnick_knit@1.7.0"].knit.Services
		para _, n em ipairs(caminho) faça nó = nó[n] fim
		nó de retorno
	fim)
	retornar ok e r ou nulo
fim

local effStore = {}
função local ensureEffectHook()
	Se effStore.own então retorne fim
	local remoto = knitService({ "BallService", "RE", "HitGround" })
	Se não for remoto, retorne ao fim.
	wrapRemote(effStore, remote, function(args)
		Se #sel.ScoreEffect == 0, então retorne.
		se não (localInvolved(args) e myPoint(args[1])) então retorne fim
		local eff = pickFrom("ScoreEffect")
		se não for efetivo, retorne fim
		se eff == "GroundHit1" ou eff == "GroundHit2" então
			args[2] = (eff == "GroundHit2")
			args[5] = nil
		outro
			args[2] = true
			args[5] = eff
		fim
	fim)
fim

---------------------------------------------------------------- PlayerCard (OnFlashCard)
local cardStore = {}
função local ensureCardHook()
	Se cardStore.own então retorne fim
	local remoto = knitService({ "PlayerCardService", "RE", "OnFlashCard" })
	Se não for remoto, retorne ao fim.
	wrapRemote(cardStore, remote, function(args)
		Se #sel.PlayerCard == 0 então retorne fim
		local p = args[1]
		se type(p) ~= "table" então retorne fim
		mina local = falso
		para i = 1, args.n faça
			local v = args[i]
			se v == lp ou (tipo(v) == "mesa" e v.Jogador == lp) então mine = true break end
		fim
		Se não for meu, devolva o final.
		local pid = type(p.Context) == "table" and p.Context.PlacementId or nil
		se pid == nil ou pid == "PontoAvaliado" então
			cópia local = tabela.clone(p)
			copy.PlayerCardItemId = pickFrom("PlayerCard")
			args[1] = copiar
		fim
	fim)
fim

---------------------------------------------------------------- Bola
local BALL_TAG = "dsfx_" .. tostring(math.random(100000, 999999))
local ballState = setmetatable({}, { __mode = "k" })

função local ballClear(m)
	local st = ballState[m]
	se não st então retorne fim
	se st.clone então st.clone:Destroy() fim
	para inst, s em pares(st.salvo) faça
		se inst.Parent então pcall(function() inst[s.field] = s.value end) fim
	fim
	ballState[m] = nil
fim

função local ballApply(m)
	id local = pickFrom("Ball")
	Se não for um ID, retorne o fim.
	pasta local = RS:FindFirstChild("Assets") e RS.Assets:FindFirstChild("Ball")
	local tpl = pasta e pasta:FindFirstChild(id)
	base local = m.PrimaryPart ou m:FindFirstChildWhichIsA("BasePart")
	se não (tpl e base) então retorne fim
	ballClear(m)
	local salvo = {}
	função local salvar(inst, campo, valor)
		saved[inst] = { field = field, value = inst[field] }
		inst[campo] = valor
	fim
	para _, d em ipairs(m:GetDescendants()) faça
		se d:IsA("BasePart") então salve(d, "Transparência", 1)
		senão se d:IsA("Decalque") ou d:IsA("Textura") então salve(d, "Transparência", 1)
		senão se d:IsA("Trail") ou d:IsA("ParticleEmitter") ou d:IsA("Beam") ou d:IsA("Light")
			ou d:IsA("Fumaça") ou d:IsA("Fogo") ou d:IsA("Faíscas") então salve(d, "Ativado", falso)
		fim
	fim
	clone local = tpl:Clone()
	clone.Name = BALL_TAG
	clone.Parent = m
	partes locais = {}
	se clone:IsA("BasePart") então parts[#parts + 1] = clone fim
	para _, d em ipairs(clone:GetDescendants()) faça
		se d:IsA("BasePart") então partes[#partes + 1] = d fim
	fim
	-- centraliza a maior parte "redonda" na bola original
	local main = clone:IsA("Model") and clone.PrimaryPart or nil
	se não for principal então
		melhor local
		para _, p em ipairs(partes) faça
			local v = p.Tamanho.X * p.Tamanho.Y * p.Tamanho.Z
			se p:IsA("Part") e p.Shape == Enum.PartType.Ball então v = v * 6 fim
			se não melhor ou v > melhor então principal, melhor = p, v fim
		fim
	fim
	se principal então
		local off = clone:GetPivot():ToObjectSpace(main.CFrame)
		clone:PivotTo(base.CFrame * off:Inverse())
	outro
		clone:PivotTo(base.CFrame)
	fim
	para _, p em ipairs(partes) faça
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		novo("WeldConstraint", { Part0 = base, Part1 = p }, p)
	fim
	ballState[m] = { clone = clone, saved = saved }
fim

função local refreshBalls()
	para _, m em ipairs(workspace:GetChildren()) faça
		se m:IsA("Model") e m.Name:match("^CLIENT_BALL_") então
			ballClear(m)
			se #sel.Ball > 0 então pcall(ballApply, m) fim
		fim
	fim
fim
bind(workspace.ChildAdded, function(c)
	se #sel.Ball == 0 ou não c:IsA("Model") ou não c.Name:match("^CLIENT_BALL_") então retorne fim
	task.spawn(function()
		para _ = 1, 40 faça
			se c.PrimaryPart ou c:FindFirstChildWhichIsA("BasePart") então interrompa o processo
			task.wait(0.05)
		fim
		se c.Parent e #sel.Ball > 0 então pcall(ballApply, c) fim
	fim)
fim)

---------------------------------------------------------------- Jersey
local jerseyBackup = {}
nome da equipe local

função local detectTeam(char)
	camisa local = char:FindFirstChildOfClass("Camisa")
	pasta local = RS:FindFirstChild("Assets") e RS.Assets:FindFirstChild("Jersey")
	se não (camisa e pasta) então retorne nulo fim
	para _, grp em ipairs(folder:GetChildren()) faça
		para _, j em ipairs(grp:GetChildren()) faça
			local s = j:FindFirstChild("Camisa")
			Se s e s:IsA("Shirt") e s.ShirtTemplate == shirt.ShirtTemplate então retorne j.Name fim
		fim
	fim
	retornar nulo
fim

função local jerseyStrip(char)
	para _, d em ipairs(char:GetChildren()) faça
		se d.Name == "JerseyFront" ou d.Name == "JerseyBack" ou d.Name == "_jerseyInstances"
			ou d:IsA("Roupa") ou d:IsA("Estampa de Camiseta") então
			d:Destroy()
		fim
	fim
fim

função local jerseyApply(id)
	caractere local = lp.Character
	se não (char e char:FindFirstChild("UpperTorso") e id) então retorne falso fim
	local ok, J = pcall(require, RS.Tools.Jersey)
	se não estiver ok ou type(J) ~= "table" ou não for J.set então retorne falso fim
	se não jerseyBackup[char] então
		lista local = {}
		para _, d em ipairs(char:GetChildren()) faça
			se d.Name == "JerseyFront" ou d.Name == "JerseyBack" ou d:IsA("Clothing") ou d:IsA("ShirtGraphic") então
				lista[#lista + 1] = d:Clone()
			fim
		fim
		jerseyBackup[char] = lista
	fim
	teamName = teamName ou detectTeam(char)
	local ok2 = pcall(J.set, { Player = lp, Character = char, Id = id, TeamName = teamName })
	teamName = teamName ou detectTeam(char)
	retornar ok2
fim

função local jerseyRestore()
	caractere local = lp.Character
	lista local = char e jerseyBackup[char]
	Se não for uma lista, retorne ao fim.
	jerseyStrip(char)
	para _, d em ipairs(lista) faça
		local c = d:Clone()
		se c:IsA("SurfaceGui") então c.Adornee = char:FindFirstChild("UpperTorso") fim
		c.Parent = char
	fim
	jerseyBackup[char] = nil
	teamName = nulo
fim

bind(lp.CharacterAdded, function(char)
	teamName = nulo
	se char:WaitForChild("UpperTorso", 10) e #sel.Jersey > 0 então
		task.wait(1)
		jerseyApply(pickFrom("Jersey"))
	fim
fim)

---------------------------------------------------------------- Extras: falsificadores e outros
local X = { lvlOn = false, lvl = "1", nameOn = false, name = "dry sfx", fps = false }
local hooked = setmetatable({}, { __mode = "k" })

função local holdText(lbl, getter)
	se hooked[lbl] então retorne fim
	hooked[lbl] = true
	bind(lbl:GetPropertyChangedSignal("Text"), function()
		local quer = getter()
		Se quiser e lbl.Text ~= querer então lbl.Text = querer fim
	fim)
fim
função local setText(lbl, getter)
	local quer = getter()
	se quiser e lbl e lbl.Parent então
		Se lbl.Text ~= querer então lbl.Text = querer fim
		holdText(lbl, getter)
	fim
fim
função local lvlNum() retorna X.lvlOn e tostring(X.lvl):match("%d+") ou nil fim

função local applyExtras()
	Se não estiver vivo, retorne ao fim.
	caractere local = lp.Character
	local nt = char e char:FindFirstChild("Nametag")
	Se X.nameOn então
		local pn = nt e nt:FindFirstChild("PlayerName")
		se pn e pn:IsA("TextLabel") então
			setText(pn, function() return X.nameOn and X.name or nil end)
		fim
	fim
	se lvlNum() então
		local c = nt e nt:FindFirstChild("Container")
		local pl = c e c:FindFirstChild("PlayerLvl")
		se pl e pl:IsA("TextLabel") então
			setText(pl, function() local n = lvlNum() return n and ("Nível " .. n .. " - ") or nil end)
		fim
		local pg = lp:FindFirstChild("PlayerGui")
		local ui = pg e pg:FindFirstChild("Interface")
		se ui então
			para _, d em ipairs(ui:GetDescendants()) faça
				se d.Name == "PlayerLevelButton" então
					local a = d:FindFirstChild("Amount")
					se a e a:IsA("TextLabel") então
						setText(a, function() local n = lvlNum() return n and ("LVL " .. n) or nil end)
					fim
				fim
			fim
		fim
	fim
fim
função local restoreNametag()
	local nt = lp.Character e lp.Character:FindFirstChild("Nametag")
	local pn = nt e nt:FindFirstChild("PlayerName")
	se pn e pn:IsA("TextLabel") então pn.Text = lp.DisplayName ~= "" e lp.DisplayName ou lp.Name fim
fim
task.spawn(function()
	enquanto vivo
		pcall(applyExtras)
		task.wait(2)
	fim
fim)
bind(lp.CharacterAdded, function() task.wait(1.5) pcall(applyExtras) end)

função local setFps(on)
	X.fps = ligado
	pcall(function()
		settings().Rendering.QualityLevel = on e Enum.QualityLevel.Level01 ou Enum.QualityLevel.Automatic
	fim)
fim

---------------------------------------------------------------- UI
gui local = novo("ScreenGui", {
	Nome = tostring(math.random(100000, 999999)), ResetOnSpawn = false,
	IgnoreGuiInset = true, DisplayOrder = 9999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, guiParent())

local win = new("Frame", {
	PontoAncora = Vector2.new(0.5, 0.5), Posição = UDim2.fromScale(0.5, 0.5),
	Tamanho = UDim2.fromOffset(380, 520), CorDeFundo3 = C.bg, TamanhoDaBordaPixel = 0,
	Ativo = verdadeiro, Visível = falso,
}, gui)
canto(win, 14)
stroke(win, C.accent, 1.5)
local uiScale = new("UIScale", { Scale = 1 }, win)
função local fit()
	local vs = gui.AbsoluteSize
	Se vs.X < 1, então retorne.
	uiScale.Scale = math.clamp(math.min((vs.X - 16) / 380, (vs.Y - 16) / 520, 1), 0.4, 1)
fim
bind(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
task.defer(fit)

-- cabeçalho (arrastar a janela)
cabeçalho local = novo("Frame", { Tamanho = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Active = true }, win)
novo("TextLabel", {
	Posição = UDim2.fromOffset(14, 0), Tamanho = UDim2.fromOffset(200, 44), Transparência de fundo = 1,
	Fonte = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = C.text,
	TextXAlinhamento = Enum.TextXAlinhamento.Esquerda, Texto = "drysfx",
}, cabeçalho)

função local dragify(handle, target, onClick)
	arrastar local, movido, iniciarEm, posiçãoInicial = falso, falso, nulo, nulo
	bind(handle.InputBegan, function(i)
		Se i.UserInputType == Enum.UserInputType.MouseButton1 ou i.UserInputType == Enum.UserInputType.Touch então
			arrastando, movido, iniciarEm, posiçãoInicial = verdadeiro, falso, i.Posição, alvo.Posição
			local ch
			ch = i.Changed:Connect(function()
				se i.UserInputState == Enum.UserInputState.End então
					arrastar = falso
					ch:Desconectar()
					Se onClick e não movido então onClick() fim
				fim
			fim)
		fim
	fim)
	bind(UIS.InputChanged, function(i)
		Se não estiver arrastando, retorne ao fim.
		Se i.UserInputType == Enum.UserInputType.MouseMovement ou i.UserInputType == Enum.UserInputType.Touch então
			local d = i.Position - startIn
			se d.Magnitude > 6 então movido = verdadeiro fim
			se movido então
				target.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + dX, startPos.Y.Scale, startPos.Y.Offset + dY
				)
			fim
		fim
	fim)
fim
dragify(header, win)

função local smallBtn(texto, x, cor, cb)
	local b = novo("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0, 22), Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = cor, BorderSizePixel = 0, Font = Enum.Font.GothamBold, TextSize = 13,
		TextColor3 = C.text, Texto = texto, AutoButtonColor = falso,
	}, cabeçalho)
	canto(b, 14)
	bind(b.MouseButton1Click, cb)
	retornar b
fim
minimizado local = falso
corpo local = novo("Frame", { Posição = UDim2.fromOffset(0, 44), Tamanho = UDim2.new(1, 0, 1, -44), BackgroundTransparency = 1 }, win)
função local setMin(v)
	minimizado = v
	corpo.Visível = não v
	win.Size = v e UDim2.fromOffset(380, 44) ou UDim2.fromOffset(380, 520)
fim
smallBtn("X", -10, C.red, function() win.Visible = false end)
smallBtn("-", -44, C.raised, function() setMin(não minimizado) end)

-- busca
pesquisa local = novo("Caixa de Texto", {
	Posição = UDim2.fromOffset(12, 0), Tamanho = UDim2.new(1, -24, 0, 30), CorDeFundo3 = C.panel,
	BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.text,
	Texto do espaço reservado = "Pesquisar...", Cor do espaço reservado 3 = C.sub, Limpar texto ao focar = falso, Texto = "",
}, body)
canto(pesquisa, 8)
novo("UIPadding", { PaddingLeft = UDim.new(0, 10) }, pesquisa)

-- abas
local TABS = { { "Efeitos", "EfeitoPontuação" }, { "Cartas", "CartaJogador" }, { "Bolas", "Bola"
