--!strict
-- Colosso: armadura gigante. Soco blindado, barreira e o Bombardeio.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Comum = require(script.Parent.Comum)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local VERMELHO = Color3.fromRGB(220, 50, 40)
local DOURADO = Color3.fromRGB(255, 200, 80)
local AZUL = Color3.fromRGB(140, 210, 255)

local Kit: Tipos.Kit = {}

local function temEscudo(m: Model): boolean
	local e = m:GetAttribute("Escudo")
	return typeof(e) == "number" and e > 0
end

-- Q: Soco blindado (toque) / Carregado (segurar) -------------------------------------------

local function soco(ctx: Tipos.Ctx, dano: number, lancar: number?)
	local d = ctx.def
	local s = ctx.escala
	local empurrao = d.empurrao
	local atordoa = false
	-- COMBO "INVESTIDA BLINDADA": esquivou e já chega socando
	if ctx.depois("Shift", 1.2) then
		ctx.anunciar("INVESTIDA BLINDADA")
		local frente = ctx.frente()
		local fim = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.raiz.Position + frente * 14, 14)
		Efeitos.teleportar(ctx.personagem, fim, fim + frente * 10)
		Efeitos.explosao(fim, 3, DOURADO, 0.2)
	end
	-- COMBO "ARÍETE": soco com a barreira ligada
	if ctx.depois("E", 4) and temEscudo(ctx.personagem) then
		ctx.anunciar("ARÍETE")
		empurrao *= 2
		atordoa = true
	end
	local atingidos = Comum.golpeNaFrente(ctx, dano, Vector3.new(7, 7, 8) * s, empurrao, nil, lancar)
	Efeitos.explosao(ctx.raiz.Position + ctx.frente() * 5 * s, 3 * s, DOURADO, 0.2)
	if atordoa then
		for _, a in ipairs(atingidos) do
			Status.aplicar(a, "atordoado", 1)
		end
	end
end

Kit.Q = {
	toque = function(ctx)
		soco(ctx, ctx.def.dano)
	end,
	segurarFim = function(ctx, tempo)
		local d = ctx.def
		local carga = math.clamp(tempo / d.segurarMax, 0, 1)
		soco(ctx, d.dano + d.danoExtra * carga, if carga >= 0.99 then 55 else nil)
	end,
}

-- E: Barreira (toque: em si) / Barreira grande (segurar: no time em volta) -----------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		Dano.escudo(ctx.personagem, d.escudo, d.duracao, AZUL)
		Efeitos.circulo(ctx.raiz.Position - Vector3.new(0, 2.5, 0), 5, AZUL, 0.6, 0.3)
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		local centro = ctx.raiz.Position
		Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raioTime, AZUL, 0.8, 0.4)
		Dano.escudo(ctx.personagem, d.escudoTime, d.duracao, AZUL)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raioTime, ctx.personagem, "aliados")) do
			if a ~= ctx.personagem then
				Dano.escudo(a, d.escudoTime, d.duracao, AZUL)
			end
		end
	end,
}

-- R: Bombardeio (especial): mísseis caem em volta de onde ele mira -------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local centro = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcance)
		Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raio, VERMELHO, d.duracao + 0.5, 0.5)
		local intervalo = d.duracao / d.misseis
		for _ = 1, d.misseis do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			local a = math.random() * math.pi * 2
			local onde = centro + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random() * d.raio
			local de = onde + Vector3.new(0, 45, 0)
			Sons.tocar("missil", ctx.raiz, 0.4)
			Efeitos.projetil({
				dono = ctx.personagem,
				origem = de,
				direcao = Vector3.new(0, -1, 0),
				velocidade = 110,
				alcance = 60,
				raio = 1,
				cor = DOURADO,
				tamanho = Vector3.new(0.8, 0.8, 2.4),
				aoAcertar = function(_, pos)
					Efeitos.explosao(pos, d.raioMissil, VERMELHO, 0.3)
					Sons.tocar("explosao", pos, 0.5)
					for _, alvo in ipairs(Alvos.naEsfera(pos, d.raioMissil, ctx.personagem)) do
						Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
					end
				end,
			})
			task.wait(intervalo)
		end
	end,
}

return Kit
