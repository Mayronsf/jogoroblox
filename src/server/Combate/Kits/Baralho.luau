--!strict
-- Baralho: cartas que explodem, bastão giratório e o Baralho inteiro.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local ROSA = Color3.fromRGB(255, 60, 170)
local MARROM = Color3.fromRGB(120, 80, 50)

local Kit: Tipos.Kit = {}

local function carta(ctx: Tipos.Ctx, desvio: number, dano: number, raio: number, alvo: Model?, mira: Vector3?)
	local d = ctx.def
	local de = ctx.mao()
	local para = mira or ctx.mira()
	local dir = CFrame.Angles(0, math.rad(desvio), 0):VectorToWorldSpace(para - de)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = dir,
		velocidade = d.velocidade or 110,
		alcance = d.alcance,
		raio = 0.7,
		cor = ROSA,
		tamanho = Vector3.new(0.9, 0.1, 1.3),
		alvo = alvo,
		curva = if alvo then 10 else nil,
		aoAcertar = function(_, pos)
			Efeitos.explosao(pos, raio, ROSA, 0.2)
			Sons.tocar("explosao", pos, 0.35)
			for _, a in ipairs(Alvos.naEsfera(pos, raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, dano, { distancia = true })
			end
		end,
	})
end

-- Q: 3 cartas (toque) / Carta carregada (segurar) ----------------------------------------

local function cartaCarregada(ctx: Tipos.Ctx, carga: number)
	local d = ctx.def
	local raio = d.raio + (d.raioCarregada - d.raio) * carga
	carta(ctx, 0, d.danoCarregada + d.danoExtra * carga, raio)
end

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		Sons.tocar("golpe_ar", ctx.mao())
		-- COMBO "ÁS NA MANGA": esquivou e já sai a carta carregada no máximo
		if ctx.depois("Shift", 1.2) then
			ctx.anunciar("ÁS NA MANGA")
			cartaCarregada(ctx, 1)
			return
		end
		local raio = d.raio
		-- COMBO "CASA CHEIA": girou o bastão e jogou as cartas
		if ctx.depois("E", 1.5) then
			ctx.anunciar("CASA CHEIA")
			raio *= 1.8
		end
		for _, ang in ipairs({ -7, 0, 7 }) do
			carta(ctx, ang, d.dano, raio)
		end
	end,
	segurarFim = function(ctx, tempo)
		Sons.tocar("golpe_ar", ctx.mao())
		cartaCarregada(ctx, math.clamp(tempo / ctx.def.segurarMax, 0, 1))
	end,
}

-- E: Bastão giratório (toque) / Salto com o bastão (segurar) ------------------------------

local function giro(ctx: Tipos.Ctx, dano: number, raio: number)
	local d = ctx.def
	local centro = ctx.raiz.Position
	Sons.tocar("espada", centro)
	Efeitos.circulo(centro - Vector3.new(0, 1, 0), raio, MARROM, 0.25, 0.4)
	for _, a in ipairs(Alvos.naEsfera(centro, raio, ctx.personagem)) do
		Dano.aplicar(ctx.personagem, a, dano)
		local r = Alvos.raiz(a)
		if r then
			local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
			if fora.Magnitude > 0.1 then
				Efeitos.impulso(a, fora.Unit * d.empurrao + Vector3.new(0, 20, 0), 0.2)
			end
		end
	end
end

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		giro(ctx, d.dano, d.raio)
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		-- salta com o bastão e bate na chegada
		Sons.tocar("golpe_ar", ctx.raiz)
		Efeitos.impulso(ctx.personagem, ctx.frente() * 45 + Vector3.new(0, 55, 0), 0.2)
		task.wait(0.55)
		if Alvos.vivo(ctx.personagem) then
			giro(ctx, d.danoSalto, d.raioSalto)
		end
	end,
}

-- R: Baralho inteiro (especial): chuva de cartas nos inimigos em volta --------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local intervalo = d.duracao / d.cartas
		for i = 1, d.cartas do
			if not Alvos.vivo(ctx.personagem) then
				return
			end
			local inimigos = Alvos.naEsfera(ctx.raiz.Position, d.alcance, ctx.personagem)
			local alvo = if #inimigos > 0 then inimigos[(i % #inimigos) + 1] else nil
			local r = if alvo then Alvos.raiz(alvo) else nil
			Sons.tocar("golpe_ar", ctx.mao(), 0.3)
			carta(ctx, math.random(-12, 12), d.dano, d.raio, alvo, if r then r.Position else nil)
			task.wait(intervalo)
		end
	end,
}

return Kit
