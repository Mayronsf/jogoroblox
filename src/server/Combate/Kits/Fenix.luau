--!strict
-- Fênix: telecinese, barreira em si ou num aliado e a Ascensão (cura o time e queima inimigos).

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local FOGO = Color3.fromRGB(255, 120, 30)
local VERMELHO = Color3.fromRGB(230, 40, 40)
local VERDE = Color3.fromRGB(110, 255, 140)

local Kit: Tipos.Kit = {}

local function temEscudo(m: Model): boolean
	local e = m:GetAttribute("Escudo")
	return typeof(e) == "number" and e > 0
end

-- Q: Golpe telecinético (toque) / Arremessar (segurar: ergue e bate no chão) --------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
		Sons.tocar("golpe_ar", ctx.mao())
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		Efeitos.feixe(ctx.mao(), r.Position, FOGO, 0.3, 0.25)
		Efeitos.explosao(r.Position, 2.5, FOGO, 0.2)
		Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
		local dir = (r.Position - ctx.raiz.Position) * Vector3.new(1, 0, 1)
		if dir.Magnitude > 0.1 then
			Efeitos.impulso(alvo, dir.Unit * d.empurrao + Vector3.new(0, 20, 0), 0.2)
		end
		-- COMBO "FORÇA FÊNIX": golpe com a barreira ligada atordoa
		if ctx.depois("E", 4) and temEscudo(ctx.personagem) then
			ctx.anunciar("FORÇA FÊNIX")
			Status.aplicar(alvo, "atordoado", 0.8)
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		Sons.tocar("portal", r.Position, 0.5)
		Efeitos.feixe(ctx.mao(), r.Position, FOGO, 0.4, d.suspenso)
		Status.aplicar(alvo, "suspenso", d.suspenso)
		Efeitos.impulso(alvo, Vector3.new(0, 45, 0), 0.25)
		task.wait(d.suspenso)
		if not Alvos.vivo(alvo) then
			return
		end
		-- desce rápido (impulso curto para não atravessar o chão)
		Efeitos.impulso(alvo, Vector3.new(0, -60, 0), 0.1)
		task.wait(0.15)
		local pos = (Alvos.raiz(alvo) :: BasePart).Position
		Efeitos.explosao(pos, 4, FOGO, 0.3)
		Sons.tocar("soco_pesado", pos)
		Dano.aplicar(ctx.personagem, alvo, d.danoArremesso, { distancia = true })
	end,
}

-- E: Barreira (toque: em si) / Em aliado (segurar) ----------------------------------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		Sons.tocar("escudo", ctx.raiz)
		Dano.escudo(ctx.personagem, d.escudo, d.duracao, FOGO)
		-- COMBO "ESCUDO REFLETOR": logo depois do golpe, a barreira devolve dano
		if ctx.depois("Q", 2) then
			ctx.anunciar("ESCUDO REFLETOR")
			Dano.reflexao(ctx.personagem, 0.3, d.duracao)
		end
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		local aliado = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem, "aliados")
		aliado = aliado or ctx.personagem
		local r = Alvos.raiz(aliado) :: BasePart
		Sons.tocar("escudo", r.Position)
		Efeitos.feixe(ctx.mao(), r.Position, FOGO, 0.3, 0.3)
		Dano.escudo(aliado, if aliado == ctx.personagem then d.escudo else d.escudoAliado, d.duracao, FOGO)
	end,
}

-- R: Ascensão (especial): aura de fogo que cura o time e queima os inimigos --------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local fim = os.clock() + d.duracao
		Sons.tocar("bola_fogo", ctx.raiz)
		Efeitos.explosao(ctx.raiz.Position, 8, FOGO, 0.5)
		local proximaCura = 0
		while os.clock() < fim and Alvos.vivo(ctx.personagem) do
			local centro = ctx.raiz.Position
			Dano.reducao(ctx.personagem, d.reducao, d.intervalo + 0.1)
			Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raio, FOGO, d.intervalo, 0.6)
			for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano, { distancia = true, semCombo = true, cor = VERMELHO })
			end
			if os.clock() >= proximaCura then
				proximaCura = os.clock() + 1
				for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem, "aliados")) do
					Dano.curarAos(a, d.cura)
				end
				Efeitos.circulo(centro - Vector3.new(0, 2.4, 0), d.raio * 0.6, VERDE, 0.4, 0.7)
			end
			task.wait(d.intervalo)
		end
	end,
}

return Kit
