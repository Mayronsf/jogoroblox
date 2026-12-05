--!strict
-- Tempesta: relâmpagos do céu, rajada de vento, tornado e o Furacão.

local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local RAIO = Color3.fromRGB(190, 220, 255)
local VENTO = Color3.fromRGB(220, 235, 245)

local Kit: Tipos.Kit = {}

local function noAr(m: Model): boolean
	local h = Alvos.humanoid(m)
	return Status.tem(m, "suspenso") or (h ~= nil and h.FloorMaterial == Enum.Material.Air)
end

-- Q: Relâmpago (toque) / Em cadeia (segurar) ------------------------------------------------

local function relampago(ctx: Tipos.Ctx, cadeia: boolean)
	local d = ctx.def
	-- COMBO "TEMPESTADE PERFEITA": depois do vento, o relâmpago dobra em quem está no ar
	local perfeita = ctx.depois("E", 2.5)
	local alvoMira = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
	local ponto = if alvoMira
		then (Alvos.raiz(alvoMira) :: BasePart).Position
		else Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcance)
	Efeitos.feixe(ponto + Vector3.new(0, 70, 0), ponto, RAIO, 1.1, 0.25)
	Efeitos.explosao(ponto, d.raio, RAIO, 0.3)
	Sons.tocar("explosao", ponto, 0.6)
	local atingidos = Alvos.naEsfera(ponto, d.raio, ctx.personagem)
	for _, a in ipairs(atingidos) do
		local mult = 1
		if perfeita and noAr(a) then
			ctx.anunciar("TEMPESTADE PERFEITA")
			mult = 2
		end
		Dano.aplicar(ctx.personagem, a, d.dano * mult, { distancia = true })
	end
	ctx.estado.dados.relampagoEm = os.clock()
	if not cadeia or #atingidos == 0 then
		return
	end
	-- pula de inimigo em inimigo
	local ja: { [Model]: boolean } = {}
	for _, a in ipairs(atingidos) do
		ja[a] = true
	end
	local atual = ponto
	for _ = 1, d.saltos do
		local proximo: Model? = nil
		local melhor = d.alcanceCadeia
		for _, m in ipairs(Alvos.naEsfera(atual, d.alcanceCadeia, ctx.personagem)) do
			local r = Alvos.raiz(m)
			if r and not ja[m] and (r.Position - atual).Magnitude < melhor then
				proximo, melhor = m, (r.Position - atual).Magnitude
			end
		end
		if not proximo then
			break
		end
		local rp = Alvos.raiz(proximo) :: BasePart
		task.wait(0.08)
		Efeitos.feixe(atual, rp.Position, RAIO, 0.4, 0.25)
		Dano.aplicar(ctx.personagem, proximo, d.danoCadeia, { distancia = true })
		ja[proximo] = true
		atual = rp.Position
	end
end

Kit.Q = {
	toque = function(ctx)
		relampago(ctx, false)
	end,
	segurarFim = function(ctx)
		relampago(ctx, true)
	end,
}

-- E: Rajada de vento (toque: cone que empurra) / Tornado (segurar: na mira, puxa e prende) -

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local s = ctx.escala
		local frente = ctx.frente()
		-- COMBO "VENTO CARREGADO": o relâmpago caiu há pouco e o vento atordoa
		local carregado = ctx.depois("Q", 2)
		if carregado then
			ctx.anunciar("VENTO CARREGADO")
		end
		Sons.tocar("golpe_ar", ctx.raiz)
		local cf = CFrame.lookAt(ctx.raiz.Position, ctx.raiz.Position + frente) * CFrame.new(0, 0, -d.alcanceVento / 2)
		Efeitos.corte(cf, Vector3.new(10, 6, d.alcanceVento) * s, VENTO)
		for _, a in ipairs(Alvos.naCaixa(cf, Vector3.new(10, 8, d.alcanceVento) * s, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.dano, { distancia = true })
			Efeitos.impulso(a, frente * d.empurrao + Vector3.new(0, 25, 0), 0.2)
			if carregado then
				Status.aplicar(a, "atordoado", 0.6)
			end
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local centro = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcance)
		local fim = os.clock() + d.duracaoTornado
		local anel = Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raioTornado, VENTO, d.duracaoTornado, 0.5)
		local _ = anel
		Sons.tocar("golpe_ar", centro)
		local proximo = 0
		local giro = 0
		local con: RBXScriptConnection
		con = RunService.Heartbeat:Connect(function(dt)
			if os.clock() >= fim or not Alvos.vivo(ctx.personagem) then
				con:Disconnect()
				return
			end
			giro += dt * 8
			local t = os.clock()
			if t < proximo then
				return
			end
			proximo = t + 0.5
			-- faixas girando para parecer um funil
			for i = 0, 2 do
				local a = giro + i * 2.1
				local p = centro + Vector3.new(math.cos(a) * 2.5, i * 3, math.sin(a) * 2.5)
				Efeitos.feixe(p, p + Vector3.new(-math.sin(a), 0.6, math.cos(a)) * 4, VENTO, 0.6, 0.45)
			end
			for _, a in ipairs(Alvos.naEsfera(centro, d.raioTornado, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.danoTornado, { distancia = true, semCombo = true })
				Status.aplicar(a, "suspenso", 0.5)
				local r = Alvos.raiz(a)
				if r then
					local paraCentro = (centro - r.Position) * Vector3.new(1, 0, 1)
					Efeitos.impulso(a, paraCentro * 3 + Vector3.new(0, 18, 0), 0.2)
				end
			end
		end)
	end,
}

-- R: Furacão (especial): vendaval em volta dela por alguns segundos ------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local fim = os.clock() + d.duracao
		Sons.tocar("unifeixe", ctx.raiz, 0.5)
		while os.clock() < fim and Alvos.vivo(ctx.personagem) do
			local centro = ctx.raiz.Position
			Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raio, VENTO, d.intervalo, 0.6)
			-- um relâmpago aleatório dentro do furacão a cada pulso
			local ang = math.random() * math.pi * 2
			local p = centro + Vector3.new(math.cos(ang), 0, math.sin(ang)) * math.random(3, d.raio)
			Efeitos.feixe(p + Vector3.new(0, 50, 0), p, RAIO, 0.8, 0.2)
			for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano, { distancia = true, semCombo = true })
				Status.aplicar(a, "lento", d.intervalo + 0.1, d.lento)
			end
			task.wait(d.intervalo)
		end
	end,
}

return Kit
