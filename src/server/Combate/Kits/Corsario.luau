--!strict
-- Corsário: pistolas elementais, granada de gravidade e a Rajada dupla.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local CORES = {
	Color3.fromRGB(255, 120, 60), -- fogo
	Color3.fromRGB(120, 200, 255), -- gelo
	Color3.fromRGB(255, 230, 90), -- elétrico
}
local ROXO = Color3.fromRGB(170, 90, 255)

local Kit: Tipos.Kit = {}

local function tiro(ctx: Tipos.Ctx, dano: number, alvo: Model?, desvio: number?, velocidade: number?, alcance: number?)
	local d = ctx.def
	local dados = ctx.estado.dados
	dados.corTiro = ((dados.corTiro or 0) % #CORES) + 1
	local cor = CORES[dados.corTiro]
	local de = ctx.mao()
	local dir = ctx.mira() - de
	if desvio and desvio ~= 0 then
		dir = CFrame.Angles(0, math.rad(desvio), 0):VectorToWorldSpace(dir)
	end
	Sons.tocar("tiro_energia", de, 0.7)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = dir,
		velocidade = velocidade or d.velocidade,
		alcance = alcance or d.alcance,
		raio = 0.8,
		cor = cor,
		tamanho = Vector3.new(0.5, 0.5, 2),
		alvo = alvo,
		curva = 6,
		aoAcertar = function(quem, pos)
			Efeitos.explosao(pos, 1.6, cor, 0.15)
			if quem then
				Dano.aplicar(ctx.personagem, quem, dano, { distancia = true })
			end
		end,
	})
end

-- Q: dois tiros (toque) / Rajada (segurar) ------------------------------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		-- COMBO "CENTRO DE MASSA": granada (E) e logo os tiros: teleguiados e mais fortes
		if ctx.depois("E", 2.5) then
			ctx.anunciar("CENTRO DE MASSA")
			local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
			for _ = 1, 3 do
				tiro(ctx, d.dano * 1.3, alvo)
				task.wait(0.1)
			end
			return
		end
		-- COMBO "TIRO EM MOVIMENTO": esquivou e atirou
		if ctx.depois("Shift", 1.2) then
			ctx.anunciar("TIRO EM MOVIMENTO")
			for _, ang in ipairs({ -6, -2, 2, 6 }) do
				tiro(ctx, d.dano, nil, ang)
			end
			return
		end
		tiro(ctx, d.dano)
		task.wait(0.12)
		tiro(ctx, d.dano)
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		while ctx.segurando() and Alvos.vivo(ctx.personagem) do
			tiro(ctx, d.danoRajada, nil, math.random(-3, 3))
			task.wait(d.intervaloRajada)
		end
	end,
}

-- E: Granada de gravidade (toque perto / segurar longe) ------------------------------------

local function granada(ctx: Tipos.Ctx, velocidade: number, alcance: number)
	local d = ctx.def
	local de = ctx.mao()
	Sons.tocar("golpe_ar", de)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = ctx.mira() - de,
		velocidade = velocidade,
		alcance = alcance,
		raio = 1.2,
		cor = ROXO,
		tamanho = Vector3.new(1.2, 1.2, 1.2),
		aoAcertar = function(_, pos)
			Sons.tocar("explosao", pos, 0.7)
			Efeitos.explosao(pos, d.raio, ROXO, 0.5)
			Efeitos.circulo(pos, d.raio, ROXO, d.duracaoLento, 0.6)
			for _, a in ipairs(Alvos.naEsfera(pos, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano, { distancia = true })
				Status.aplicar(a, "lento", d.duracaoLento, d.lento)
				-- puxa para o centro
				local r = Alvos.raiz(a)
				if r then
					local paraCentro = (pos - r.Position) * Vector3.new(1, 0, 1)
					if paraCentro.Magnitude > 0.5 then
						Efeitos.impulso(a, paraCentro.Unit * math.min(paraCentro.Magnitude * 6, 45), 0.2)
					end
				end
			end
		end,
	})
end

Kit.E = {
	toque = function(ctx)
		granada(ctx, ctx.def.velocidade, ctx.def.alcance)
	end,
	segurarFim = function(ctx)
		granada(ctx, ctx.def.velocidadeLonga, ctx.def.alcanceLongo)
	end,
}

-- R: Rajada dupla (especial): as duas pistolas sem parar --------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local intervalo = d.duracao / d.tiros
		for i = 1, d.tiros do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			tiro(ctx, d.dano, nil, if i % 2 == 0 then 2 else -2, d.velocidade, d.alcance)
			task.wait(intervalo)
		end
	end,
}

return Kit
