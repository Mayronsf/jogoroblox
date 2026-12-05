--!strict
-- Artilheiro: metralhadora, canhão de ombro e a Barragem de mísseis.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local AMARELO = Color3.fromRGB(255, 230, 120)
local LARANJA = Color3.fromRGB(255, 140, 50)
local CINZA = Color3.fromRGB(150, 155, 165)

local Kit: Tipos.Kit = {}

local function ombro(ctx: Tipos.Ctx): Vector3
	local tronco = ctx.personagem:FindFirstChild("UpperTorso") :: BasePart?
	if tronco then
		return (tronco.CFrame * CFrame.new(tronco.Size.X * 0.4, tronco.Size.Y * 0.55, 0)).Position
	end
	return ctx.peito() + Vector3.new(0, 1.5, 0)
end

local function bala(ctx: Tipos.Ctx, dano: number)
	local d = ctx.def
	local de = ctx.mao()
	local dir = ctx.mira() - de
	dir = CFrame.Angles(math.rad(math.random(-15, 15) / 10), math.rad(math.random(-20, 20) / 10), 0):VectorToWorldSpace(dir)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = dir,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 0.6,
		cor = AMARELO,
		tamanho = Vector3.new(0.3, 0.3, 1.6),
		aoAcertar = function(alvo, pos)
			Efeitos.explosao(pos, 0.8, AMARELO, 0.1)
			if alvo then
				Dano.aplicar(ctx.personagem, alvo, dano, { distancia = true })
				ctx.estado.dados.metralhadoraAlvo = alvo
				ctx.estado.dados.metralhadoraEm = os.clock()
			end
		end,
	})
end

-- Q: Metralhadora (toque: 5 tiros) / Rajada contínua (segurar, anda devagar) ---------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		for _ = 1, d.tiros do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			Sons.tocar("tiro_energia", ctx.mao(), 0.5)
			bala(ctx, d.dano)
			task.wait(0.08)
		end
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		Status.aplicar(ctx.personagem, "lento", d.segurarMax, 0.4)
		local som = 0
		while ctx.segurando() and Alvos.vivo(ctx.personagem) do
			som += 1
			if som % 2 == 1 then
				Sons.tocar("tiro_energia", ctx.mao(), 0.5)
			end
			bala(ctx, d.danoRajada)
			task.wait(d.intervaloRajada)
		end
	end,
}

-- E: Canhão de ombro (toque) / Tiro carregado (segurar) ------------------------------------

local function canhao(ctx: Tipos.Ctx, dano: number, raio: number, alvoGuiado: Model?, desvio: number?)
	local d = ctx.def
	local de = ombro(ctx)
	local dir = ctx.mira() - de
	if desvio then
		dir = CFrame.Angles(0, math.rad(desvio), 0):VectorToWorldSpace(dir)
	end
	Sons.tocar("missil", de)
	Efeitos.explosao(de, 1.2, LARANJA, 0.15)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = dir,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 1,
		cor = CINZA,
		tamanho = Vector3.new(1, 1, 2.6),
		alvo = alvoGuiado,
		curva = 5,
		aoAcertar = function(_, pos)
			Efeitos.explosao(pos, raio, LARANJA, 0.35)
			Sons.tocar("explosao", pos, 0.7)
			for _, a in ipairs(Alvos.naEsfera(pos, raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, dano, { distancia = true })
			end
		end,
	})
end

local function disparar(ctx: Tipos.Ctx, dano: number, raio: number)
	local dados = ctx.estado.dados
	-- COMBO "RECUO TÁTICO": esquivou e disparou: dois canhões
	if ctx.depois("Shift", 1.2) then
		ctx.anunciar("RECUO TÁTICO")
		canhao(ctx, dano, raio, nil, -4)
		task.wait(0.15)
		canhao(ctx, dano, raio, nil, 4)
		return
	end
	-- COMBO "MARCA E DISPARA": a metralhadora acertou alguém há pouco
	local marcado = dados.metralhadoraAlvo :: Model?
	if ctx.depois("Q", 2) and marcado and os.clock() - (dados.metralhadoraEm or 0) < 2 and Alvos.vivo(marcado) then
		ctx.anunciar("MARCA E DISPARA")
		dados.metralhadoraAlvo = nil
		canhao(ctx, dano * 1.3, raio, marcado)
		return
	end
	canhao(ctx, dano, raio)
end

Kit.E = {
	toque = function(ctx)
		disparar(ctx, ctx.def.dano, ctx.def.raio)
	end,
	segurarFim = function(ctx, tempo)
		local d = ctx.def
		local carga = math.clamp(tempo / d.segurarMax, 0, 1)
		disparar(ctx, d.dano + d.danoExtra * carga, d.raio + (d.raioCarregado - d.raio) * carga)
	end,
}

-- R: Barragem (especial): mísseis teleguiados em todos os inimigos perto -------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local alvos = Alvos.naEsfera(ctx.raiz.Position, d.alcance, ctx.personagem)
		local intervalo = d.duracao / d.misseis
		for i = 1, d.misseis do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			local alvo = if #alvos > 0 then alvos[(i - 1) % #alvos + 1] else nil
			local de = ombro(ctx)
			local a = (i / d.misseis) * math.pi * 2
			local rAlvo = alvo and Alvos.raiz(alvo)
			local base = if rAlvo then (rAlvo.Position - de).Unit else (ctx.mira() - de).Unit
			-- sai num leque pequeno em volta da direção do alvo
			local dir = base + Vector3.new(math.cos(a) * 0.3, 0.25 + math.sin(a) * 0.15, math.sin(a) * 0.3)
			Sons.tocar("missil", de, 0.4)
			Efeitos.projetil({
				dono = ctx.personagem,
				origem = de,
				direcao = dir,
				velocidade = d.velocidade,
				alcance = d.alcance * 1.5,
				raio = 1,
				cor = CINZA,
				tamanho = Vector3.new(0.6, 0.6, 2),
				alvo = alvo,
				curva = 10,
				aoAcertar = function(quem, pos)
					Efeitos.explosao(pos, 2.5, LARANJA, 0.25)
					if quem then
						Dano.aplicar(ctx.personagem, quem, d.dano, { distancia = true })
					end
				end,
			})
			task.wait(intervalo)
		end
	end,
}

return Kit
