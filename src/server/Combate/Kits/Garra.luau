--!strict
-- Garra: investida com as garras, regeneração e o Frenesi.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Comum = require(script.Parent.Comum)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local PRATA = Color3.fromRGB(225, 230, 240)
local VERDE = Color3.fromRGB(110, 255, 140)

local Kit: Tipos.Kit = {}

-- Q: Investida (toque) / Pulo no alvo (segurar) ---------------------------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		local mult = 1
		-- COMBO "BOTE": esquivou e partiu para cima
		local bote = ctx.depois("Shift", 1.2)
		if bote then
			ctx.anunciar("BOTE")
			mult = 1.5
		end
		local inicio = ctx.raiz.Position
		local frente = ctx.frente()
		local fim = Efeitos.destinoSeguro(ctx.personagem, inicio, inicio + frente * d.distancia, d.distancia)
		Sons.tocar("espada", ctx.raiz)
		Efeitos.teleportar(ctx.personagem, fim, fim + frente * 10)
		Efeitos.feixe(inicio, fim, PRATA, 0.5, 0.25)
		local atingidos = Alvos.naLinha(inicio, fim, 4, ctx.personagem)
		for _, a in ipairs(atingidos) do
			Dano.aplicar(ctx.personagem, a, d.dano * mult)
			if bote then
				Status.aplicar(a, "atordoado", 0.8)
			end
			local r = Alvos.raiz(a)
			if r then
				Efeitos.corte(r.CFrame, Vector3.new(4, 4, 0.5), PRATA)
			end
		end
		if #atingidos > 0 then
			ctx.estado.dados.investidaAcertouEm = os.clock()
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcancePulo, ctx.personagem)
		if not alvo then
			-- sem alvo: vira uma investida comum
			local acao = Kit.Q.toque :: (Tipos.Ctx) -> ()
			acao(ctx)
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		local frente = (r.Position - ctx.raiz.Position) * Vector3.new(1, 0, 1)
		local dir = if frente.Magnitude > 0.1 then frente.Unit else ctx.frente()
		-- salta em arco e cai na frente do alvo
		Sons.tocar("golpe_ar", ctx.raiz)
		Efeitos.impulso(ctx.personagem, dir * math.min(frente.Magnitude * 2.2, 110) + Vector3.new(0, 45, 0), 0.25)
		task.wait(0.45)
		if not Alvos.vivo(ctx.personagem) then
			return
		end
		local cheguei = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, r.Position - dir * 3, 60)
		Efeitos.teleportar(ctx.personagem, cheguei, r.Position)
		Comum.golpeNaFrente(ctx, d.danoPulo, Vector3.new(6, 7, 7) * ctx.escala, 40)
		ctx.estado.dados.investidaAcertouEm = os.clock()
	end,
}

-- E: Regeneração (toque) / Regeneração forte (segurar: cura mais, fica lento) ------------

local function regenerar(ctx: Tipos.Ctx, cura: number, duracao: number)
	local dados = ctx.estado.dados
	-- COMBO "SEDE DE SANGUE": a investida acertou alguém há pouco
	if os.clock() - (dados.investidaAcertouEm or 0) < 2.5 then
		ctx.anunciar("SEDE DE SANGUE")
		dados.investidaAcertouEm = 0
		cura *= 2
	end
	Sons.tocar("escudo", ctx.raiz, 0.6)
	local passos = math.floor(duracao / 0.5)
	for _ = 1, passos do
		if not Alvos.vivo(ctx.personagem) then
			return
		end
		Dano.curarAos(ctx.personagem, cura / passos)
		Efeitos.circulo(ctx.raiz.Position - Vector3.new(0, 2.5, 0), 3, VERDE, 0.4, 0.5)
		task.wait(0.5)
	end
end

Kit.E = {
	toque = function(ctx)
		regenerar(ctx, ctx.def.cura, ctx.def.duracao)
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		Status.aplicar(ctx.personagem, "lento", d.duracaoForte, d.lentoForte)
		regenerar(ctx, d.curaForte, d.duracaoForte)
	end,
}

-- R: Frenesi (especial): cortes em volta sem parar -----------------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local intervalo = d.duracao / d.cortes
		for i = 1, d.cortes do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			local centro = ctx.raiz.Position
			local giro = CFrame.new(centro) * CFrame.Angles(0, i * 1.3, math.rad(if i % 2 == 0 then 35 else -35))
			Efeitos.corte(giro, Vector3.new(d.raio * 2, 0.4, d.raio * 2), PRATA)
			Sons.tocar("espada", centro, 0.8)
			for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano)
			end
			task.wait(intervalo)
		end
	end,
}

return Kit
