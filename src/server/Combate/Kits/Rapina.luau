--!strict
-- Rapina: arqueiro. Flechas explosivas e perfurantes, rede, gancho e a Chuva de flechas.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local ROXO = Color3.fromRGB(150, 80, 220)
local LARANJA = Color3.fromRGB(255, 150, 60)
local BRANCO = Color3.fromRGB(235, 235, 245)

local Kit: Tipos.Kit = {}

local function flechaExplosiva(ctx: Tipos.Ctx, desvio: number?, combo: boolean)
	local d = ctx.def
	local de = ctx.mao()
	local dir = ctx.mira() - de
	if desvio then
		dir = CFrame.Angles(0, math.rad(desvio), 0):VectorToWorldSpace(dir)
	end
	Sons.tocar("golpe_ar", de)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = dir,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 0.7,
		cor = ROXO,
		tamanho = Vector3.new(0.3, 0.3, 2.6),
		aoAcertar = function(alvo, pos)
			Efeitos.explosao(pos, d.raio, LARANJA, 0.3)
			Sons.tocar("explosao", pos, 0.5)
			if alvo then
				local mult = 1
				-- COMBO "ALVO FÁCIL": a flecha explode em quem está preso na rede
				if combo and Status.tem(alvo, "preso") then
					ctx.anunciar("ALVO FÁCIL")
					mult = 1.6
				end
				Dano.aplicar(ctx.personagem, alvo, d.dano * mult, { distancia = true })
			end
			for _, a in ipairs(Alvos.naEsfera(pos, d.raio, ctx.personagem)) do
				if a ~= alvo then
					Dano.aplicar(ctx.personagem, a, d.danoArea, { distancia = true })
				end
			end
		end,
	})
end

-- Q: Flecha explosiva (toque) / Perfurante (segurar: atravessa todos na linha) -------------

Kit.Q = {
	toque = function(ctx)
		-- COMBO "TIRO RÁPIDO": esquivou e atirou: três flechas em leque
		if ctx.depois("Shift", 1.2) then
			ctx.anunciar("TIRO RÁPIDO")
			for _, ang in ipairs({ -8, 0, 8 }) do
				flechaExplosiva(ctx, ang, false)
			end
			return
		end
		flechaExplosiva(ctx, nil, ctx.depois("E", 3))
	end,

	segurarFim = function(ctx, tempo)
		local d = ctx.def
		local carga = math.clamp(tempo / d.segurarMax, 0, 1)
		local de = ctx.mao()
		local dir = (ctx.mira() - de).Unit
		local fim = de + dir * d.alcancePerfurante
		local bate = workspace:Raycast(de, dir * d.alcancePerfurante, Alvos.parametros({ ctx.personagem }))
		-- para na parede, mas atravessa personagens
		if bate and not Alvos.personagemDe(bate.Instance) then
			fim = bate.Position
		end
		Sons.tocar("golpe_ar", de)
		Efeitos.feixe(de, fim, ROXO, 0.35, 0.3)
		for _, a in ipairs(Alvos.naLinha(de, fim, 1.5, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.danoPerfurante + d.danoExtra * carga, { distancia = true })
		end
	end,
}

-- E: Flecha de rede (toque) / Flecha-gancho (segurar: se puxa até onde mira) ----------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local de = ctx.mao()
		Sons.tocar("golpe_ar", de)
		Efeitos.projetil({
			dono = ctx.personagem,
			origem = de,
			direcao = ctx.mira() - de,
			velocidade = d.velocidade,
			alcance = d.alcance,
			raio = 1,
			cor = BRANCO,
			tamanho = Vector3.new(0.4, 0.4, 2.4),
			aoAcertar = function(_, pos)
				Efeitos.circulo(pos - Vector3.new(0, 1, 0), d.raio, BRANCO, d.presoPor, 0.4)
				for _, a in ipairs(Alvos.naEsfera(pos, d.raio, ctx.personagem)) do
					Status.aplicar(a, "preso", d.presoPor)
				end
			end,
		})
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local de = ctx.mao()
		local dir = (ctx.mira() - de).Unit
		local bate = workspace:Raycast(de, dir * d.alcanceGancho, Alvos.parametros({ ctx.personagem }))
		if not bate then
			return
		end
		Efeitos.feixe(de, bate.Position, BRANCO, 0.2, 0.5)
		Sons.tocar("golpe_ar", ctx.raiz)
		local para = bate.Position - ctx.raiz.Position
		Efeitos.impulso(
			ctx.personagem,
			para.Unit * math.clamp(para.Magnitude * 3, 50, 120) + Vector3.new(0, 15, 0),
			0.3
		)
	end,
}

-- R: Chuva de flechas (especial) -----------------------------------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local centro = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcance)
		Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raio, ROXO, d.duracao + 0.3, 0.5)
		Sons.tocar("golpe_ar", ctx.mao())
		local intervalo = d.duracao / d.flechas
		for _ = 1, d.flechas do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			local a = math.random() * math.pi * 2
			local onde = centro + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random() * d.raio
			Efeitos.feixe(onde + Vector3.new(0, 30, 0), onde, ROXO, 0.2, 0.15)
			for _, alvo in ipairs(Alvos.naEsfera(onde, 3, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true, semCombo = true })
				Status.aplicar(alvo, "lento", 1, d.lento)
			end
			task.wait(intervalo)
		end
	end,
}

return Kit
