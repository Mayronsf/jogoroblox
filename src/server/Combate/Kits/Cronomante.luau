--!strict
-- Cronomante: escudo rúnico, portais e Voltar no Tempo.

local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Balanceamento = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local LARANJA = Color3.fromRGB(255, 160, 60)
local DOURADO = Color3.fromRGB(255, 215, 120)
local VERDE = Color3.fromRGB(90, 255, 150)

local Kit: Tipos.Kit = {}

-- Q: Escudo rúnico (toque: em si) / Escudo no aliado (segurar e soltar mirando) -----

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		-- COMBO "PORTAL BLINDADO": abriu portal (E) e logo deu o escudo (Q):
		-- quem atravessar o portal nos próximos segundos ganha escudo
		if ctx.depois("E", 3) then
			ctx.anunciar("PORTAL BLINDADO")
			ctx.estado.dados.portalBlindadoAte = os.clock() + 8
		end
		Dano.escudo(ctx.personagem, d.escudo, d.duracao, LARANJA)
		Efeitos.circulo(ctx.raiz.Position - Vector3.new(0, 2.5, 0), 4, LARANJA, 0.8, 0.3)
	end,

	segurarInicio = function(ctx)
		-- enquanto segura, mostra em quem o escudo vai cair
		while ctx.segurando() do
			local a = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), ctx.def.alcanceAliado, ctx.personagem, "aliados")
			if a then
				local r = Alvos.raiz(a)
				if r then
					Efeitos.circulo(r.Position - Vector3.new(0, 2.5, 0), 3, LARANJA, 0.25, 0.4)
				end
			end
			task.wait(0.2)
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcanceAliado, ctx.personagem, "aliados")
			or ctx.personagem
		local r = Alvos.raiz(alvo)
		if r and alvo ~= ctx.personagem then
			Efeitos.feixe(ctx.mao(), r.Position, LARANJA, 0.5, 0.3)
		end
		Dano.escudo(alvo, d.escudo, d.duracao, LARANJA)
	end,
}

-- E: Portal (toque: só para ele, 5 s) / Portal do time (segurar: todos, 12 s, ida e volta)

local function criarAnel(pos: Vector3, olhar: Vector3): Model
	local m = Instance.new("Model")
	m.Name = "Portal"
	local raio = 3.2
	local n = 16
	for i = 1, n do
		local a = (i / n) * math.pi * 2
		local p = Efeitos.peca("Faisca", Vector3.new(0.5, 1.4, 0.5), if i % 2 == 0 then LARANJA else DOURADO)
		local local_ = CFrame.new(math.cos(a) * raio, math.sin(a) * raio, 0) * CFrame.Angles(0, 0, a)
		p.CFrame = CFrame.lookAt(pos, pos + olhar) * local_
		p.Parent = m
	end
	local miolo =
		Efeitos.peca("Miolo", Vector3.new(0.2, raio * 1.9, raio * 1.9), Color3.fromRGB(40, 20, 10), Enum.PartType.Cylinder)
	miolo.Material = Enum.Material.Glass
	miolo.Transparency = 0.35
	miolo.CFrame = CFrame.lookAt(pos, pos + olhar) * CFrame.Angles(0, math.rad(90), 0)
	miolo.Parent = m
	m.Parent = Alvos.pastaEfeitos
	return m
end

local function abrirPortais(ctx: Tipos.Ctx, duracao: number, doTime: boolean)
	local d = ctx.def
	local frente = ctx.frente()
	local entrada = ctx.raiz.Position + frente * 4
	local saida = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcance)
	if (saida - entrada).Magnitude < 6 then
		saida = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.raiz.Position + frente * d.alcance, d.alcance)
	end
	local a = criarAnel(entrada, frente)
	local b = criarAnel(saida, frente)
	Sons.tocar("portal", entrada)
	Sons.tocar("portal", saida, 0.7)
	local usadoEm: { [Model]: number } = {}
	local fimEm = os.clock() + duracao

	local function podeUsar(m: Model): boolean
		if m == ctx.personagem then
			return true
		end
		return doTime and Alvos.aliados(ctx.personagem, m)
	end

	local conexao: RBXScriptConnection
	conexao = RunService.Heartbeat:Connect(function()
		local t = os.clock()
		if t >= fimEm or not ctx.personagem.Parent then
			conexao:Disconnect()
			a:Destroy()
			b:Destroy()
			return
		end
		for _, m in ipairs(Alvos.todos()) do
			local r = Alvos.raiz(m)
			if r and podeUsar(m) and (not usadoEm[m] or t - usadoEm[m] > 1.2) then
				local blindado = (ctx.estado.dados.portalBlindadoAte or 0) > t
				local function blindar()
					if blindado then
						local q = Balanceamento.kit("Cronomante").Q
						Dano.escudo(m, q.escudo * 0.6, 4, LARANJA)
					end
				end
				if (r.Position - entrada).Magnitude < 3.5 then
					usadoEm[m] = t
					blindar()
					Efeitos.teleportar(m, saida + frente * 3, saida + frente * 10)
					Sons.tocar("teleporte", saida)
					Efeitos.explosao(saida, 3, LARANJA, 0.3)
				elseif doTime and (r.Position - saida).Magnitude < 3.5 then
					usadoEm[m] = t
					blindar()
					Efeitos.teleportar(m, entrada - frente * 3, entrada - frente * 10)
					Sons.tocar("teleporte", entrada)
					Efeitos.explosao(entrada, 3, LARANJA, 0.3)
				end
			end
		end
	end)
end

Kit.E = {
	toque = function(ctx)
		abrirPortais(ctx, ctx.def.duracao, false)
	end,
	segurarFim = function(ctx)
		abrirPortais(ctx, ctx.def.duracaoTime, true)
	end,
}

-- R: Voltar no Tempo -----------------------------------------------------------------
-- Guarda onde o Cronomante estava e quanta vida tinha nos últimos segundos.

type Registro = { t: number, cf: CFrame, vida: number }
local historico: { [Model]: { Registro } } = {}
local ultimoRegistro = 0
local GUARDAR = 6 -- segundos de histórico

RunService.Heartbeat:Connect(function()
	local t = os.clock()
	if t - ultimoRegistro < 0.2 then
		return
	end
	ultimoRegistro = t
	for _, m in ipairs(Alvos.todos()) do
		-- o Soberano que roubou o Voltar no Tempo também precisa do histórico
		if m:GetAttribute("PersonagemId") == "Cronomante" or m:GetAttribute("PoderRoubado") == "Cronomante" then
			local r = Alvos.raiz(m)
			local h = Alvos.humanoid(m)
			if r and h then
				local lista = historico[m]
				if not lista then
					lista = {}
					historico[m] = lista
					m.Destroying:Once(function()
						historico[m] = nil
					end)
				end
				table.insert(lista, { t = t, cf = r.CFrame, vida = h.Health })
				while #lista > 0 and t - lista[1].t > GUARDAR do
					table.remove(lista, 1)
				end
			end
		end
	end
end)

Kit.R = {
	toque = function(ctx)
		local lista = historico[ctx.personagem]
		if not lista or #lista == 0 then
			return
		end
		local alvoT = os.clock() - ctx.def.segundos
		local escolhido = lista[1]
		for _, reg in ipairs(lista) do
			if reg.t <= alvoT then
				escolhido = reg
			end
		end
		-- rastro dourado de onde estava até onde volta
		local antes = ctx.raiz.Position
		Sons.tocar("voltar_tempo", antes)
		Efeitos.feixe(antes, escolhido.cf.Position, DOURADO, 0.6, 0.6)
		Efeitos.explosao(antes, 4, DOURADO, 0.4)
		ctx.personagem:PivotTo(escolhido.cf)
		ctx.raiz.AssemblyLinearVelocity = Vector3.zero
		Efeitos.explosao(escolhido.cf.Position, 5, VERDE, 0.5)
		-- volta com a vida de antes (se era mais), e sem os efeitos ruins
		-- COMBO "SEGUNDA CHANCE": voltou no tempo logo depois de apanhar muito
		if escolhido.vida - ctx.humanoid.Health >= ctx.humanoid.MaxHealth * 0.15 then
			ctx.anunciar("SEGUNDA CHANCE")
			task.defer(Dano.escudo, ctx.personagem, 40, 3, DOURADO)
		end
		if escolhido.vida > ctx.humanoid.Health then
			ctx.humanoid.Health = math.min(ctx.humanoid.MaxHealth, escolhido.vida)
		end
		Status.limpar(ctx.personagem)
		historico[ctx.personagem] = {}
	end,
}

return Kit
