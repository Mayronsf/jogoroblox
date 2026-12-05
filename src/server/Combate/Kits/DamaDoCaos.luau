--!strict
-- Dama do Caos: esferas do caos, suspende e arremessa inimigos e a Explosão do caos.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local VERMELHO = Color3.fromRGB(230, 40, 80)
local ROSA = Color3.fromRGB(255, 110, 160)

local Kit: Tipos.Kit = {}

-- Q: Esfera do caos (toque) / Rajada carregada (segurar) -----------------------------------

local function esfera(ctx: Tipos.Ctx, dano: number, raio: number?)
	local d = ctx.def
	local de = ctx.mao()
	-- COMBO "CAOS SUSPENSO": logo depois de suspender, a esfera dobra em quem está suspenso
	local combo = ctx.depois("E", 3)
	Sons.tocar("tiro_energia", de)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = ctx.mira() - de,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 1.2,
		cor = VERMELHO,
		tamanho = if raio then Vector3.new(2.2, 2.2, 2.2) else Vector3.new(1.3, 1.3, 1.3),
		aoAcertar = function(alvo, pos)
			Efeitos.explosao(pos, raio or 2.5, VERMELHO, 0.3)
			local atingidos: { Model } = {}
			if raio then
				atingidos = Alvos.naEsfera(pos, raio, ctx.personagem)
				Sons.tocar("explosao", pos, 0.6)
			elseif alvo then
				atingidos = { alvo }
			end
			for _, a in ipairs(atingidos) do
				local mult = 1
				if combo and Status.tem(a, "suspenso") then
					ctx.anunciar("CAOS SUSPENSO")
					mult = 2
				end
				Dano.aplicar(ctx.personagem, a, dano * mult, { distancia = true })
			end
			if alvo then
				ctx.estado.dados.esferaAlvo = alvo
				ctx.estado.dados.esferaEm = os.clock()
			end
		end,
	})
end

Kit.Q = {
	toque = function(ctx)
		esfera(ctx, ctx.def.dano)
	end,
	segurarFim = function(ctx, tempo)
		local d = ctx.def
		local carga = math.clamp(tempo / d.segurarMax, 0, 1)
		esfera(ctx, d.dano + d.danoExtra * carga, d.raioCarregado * math.max(carga, 0.5))
	end,
}

-- E: Suspender (toque) / Arremessar (segurar) ---------------------------------------------

local function suspender(ctx: Tipos.Ctx, alvo: Model)
	local r = Alvos.raiz(alvo)
	if not r then
		return
	end
	Status.aplicar(alvo, "suspenso", ctx.def.suspensoPor)
	Efeitos.impulso(alvo, Vector3.new(0, 30, 0), 0.25)
	Efeitos.feixe(ctx.mao(), r.Position, ROSA, 0.3, 0.4)
	Efeitos.circulo(r.Position - Vector3.new(0, 2.5, 0), 3, ROSA, ctx.def.suspensoPor, 0.5)
end

local function alvosDoE(ctx: Tipos.Ctx): { Model }
	local d = ctx.def
	local dados = ctx.estado.dados
	-- COMBO "ONDA DO CAOS": a esfera acertou alguém há pouco: pega todos em volta dele
	local marcado = dados.esferaAlvo :: Model?
	if ctx.depois("Q", 2.5) and marcado and os.clock() - (dados.esferaEm or 0) < 2.5 and Alvos.vivo(marcado) then
		local r = Alvos.raiz(marcado)
		if r then
			ctx.anunciar("ONDA DO CAOS")
			dados.esferaAlvo = nil
			Efeitos.explosao(r.Position, d.raioOnda, ROSA, 0.4)
			return Alvos.naEsfera(r.Position, d.raioOnda, ctx.personagem)
		end
	end
	local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
	return if alvo then { alvo } else {}
end

Kit.E = {
	toque = function(ctx)
		Sons.tocar("portal", ctx.mao(), 0.6)
		for _, a in ipairs(alvosDoE(ctx)) do
			suspender(ctx, a)
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local alvos = alvosDoE(ctx)
		Sons.tocar("portal", ctx.mao(), 0.6)
		for _, a in ipairs(alvos) do
			suspender(ctx, a)
		end
		task.wait(0.5)
		-- arremessa para onde ela está mirando agora
		for _, a in ipairs(alvos) do
			local r = Alvos.raiz(a)
			if r and Alvos.vivo(a) then
				local dir = (ctx.mira() - r.Position)
				dir = if dir.Magnitude > 0.1 then dir.Unit else ctx.frente()
				Dano.aplicar(ctx.personagem, a, d.danoArremesso)
				Efeitos.impulso(a, dir * d.forcaArremesso + Vector3.new(0, 15, 0), 0.3)
				Efeitos.feixe(r.Position, r.Position + dir * 10, ROSA, 0.4, 0.3)
			end
		end
	end,
}

-- R: Explosão do caos (especial) ----------------------------------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local centro = ctx.raiz.Position
		Sons.tocar("explosao", centro)
		Efeitos.explosao(centro, d.raio * 0.5, ROSA, 0.3)
		task.wait(0.25)
		Efeitos.explosao(centro, d.raio, VERMELHO, 0.6)
		Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raio, VERMELHO, d.duracaoLento, 0.5)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.dano)
			Status.aplicar(a, "lento", d.duracaoLento, d.lento)
			local r = Alvos.raiz(a)
			if r then
				local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
				local dir = if fora.Magnitude > 0.1 then fora.Unit else Vector3.zero
				Efeitos.impulso(a, dir * 50 + Vector3.new(0, 25, 0), 0.2)
			end
		end
	end,
}

return Kit
