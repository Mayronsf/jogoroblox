--!strict
-- Elástico: soco que estica, martelo, agarrão, rede e a Bola elástica.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local AZUL = Color3.fromRGB(60, 120, 230)
local BRANCO = Color3.fromRGB(235, 240, 250)

local Kit: Tipos.Kit = {}

-- Q: Soco esticado (toque) / Martelo (segurar: cai na mira) -------------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		local dados = ctx.estado.dados
		local de = ctx.mao()
		local frente = ctx.frente()
		local fim = de + frente * d.alcance
		Sons.tocar("soco", de)
		Efeitos.feixe(de, fim, AZUL, 0.9, 0.2)
		local agarrado = dados.agarrado :: Model?
		-- COMBO "ESTILINGUE": soco em quem acabou de ser agarrado
		local estilingue = ctx.depois("E", 2) and agarrado ~= nil and Alvos.vivo(agarrado)
		for _, a in ipairs(Alvos.naLinha(de, fim, d.largura, ctx.personagem)) do
			if estilingue and a == agarrado then
				ctx.anunciar("ESTILINGUE")
				Dano.aplicar(ctx.personagem, a, d.dano * 1.6)
				Efeitos.impulso(a, frente * d.empurrao * 1.6 + Vector3.new(0, 50, 0), 0.25)
				dados.agarrado = nil
			else
				Dano.aplicar(ctx.personagem, a, d.dano)
				Efeitos.impulso(a, frente * d.empurrao + Vector3.new(0, 15, 0), 0.2)
			end
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local centro = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcanceMartelo)
		local alto = ctx.raiz.Position + Vector3.new(0, 10, 0)
		Efeitos.feixe(ctx.mao(), alto, AZUL, 0.9, 0.25)
		Efeitos.feixe(alto, centro, AZUL, 1.6, 0.25)
		task.wait(0.15)
		Sons.tocar("soco_pesado", centro)
		Efeitos.explosao(centro, d.raioMartelo, BRANCO, 0.3)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raioMartelo, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.danoMartelo)
			Status.aplicar(a, "atordoado", d.atordoa)
		end
	end,
}

-- E: Agarrar (toque: puxa e segura) / Rede elástica (segurar: prende todos numa área) ----

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local alcance = d.alcance
		-- COMBO "ABRAÇO": depois do soco, o braço vai o dobro
		if ctx.depois("Q", 2) then
			ctx.anunciar("ABRAÇO")
			alcance *= 2
		end
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), alcance, ctx.personagem)
		Sons.tocar("golpe_ar", ctx.mao())
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		Efeitos.feixe(ctx.mao(), r.Position, AZUL, 0.6, 0.3)
		Dano.aplicar(ctx.personagem, alvo, d.dano)
		local paraMim = (ctx.raiz.Position + ctx.frente() * 4 - r.Position) * Vector3.new(1, 0, 1)
		if paraMim.Magnitude > 0.1 then
			Efeitos.impulso(alvo, paraMim.Unit * math.min(paraMim.Magnitude * 4, 90) + Vector3.new(0, 10, 0), 0.25)
		end
		task.delay(0.3, function()
			Status.aplicar(alvo, "preso", d.presoPor)
		end)
		ctx.estado.dados.agarrado = alvo
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local centro = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcanceRede)
		Sons.tocar("golpe_ar", centro)
		Efeitos.feixe(ctx.mao(), centro, AZUL, 0.4, 0.3)
		-- a rede: linhas cruzadas no chão
		for i = 0, 3 do
			local a = i * math.pi / 4
			local v = Vector3.new(math.cos(a), 0, math.sin(a)) * d.raioRede
			Efeitos.feixe(centro - v, centro + v, AZUL, 0.3, d.presoRede)
		end
		Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raioRede, AZUL, d.presoRede, 0.6)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raioRede, ctx.personagem)) do
			Status.aplicar(a, "preso", d.presoRede)
			Status.aplicar(a, "lento", d.presoRede + 1.5, 0.4)
		end
	end,
}

-- R: Bola elástica (especial): vira uma bola que quica na direção da mira ----------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local intervalo = d.duracao / d.pulos
		Sons.tocar("golpe_ar", ctx.raiz)
		for _ = 1, d.pulos do
			if not Alvos.vivo(ctx.personagem) then
				return
			end
			Dano.reducao(ctx.personagem, d.reducao, intervalo + 0.1)
			local frente = ctx.frente()
			Efeitos.impulso(ctx.personagem, frente * 45 + Vector3.new(0, 40, 0), 0.18)
			task.wait(intervalo)
			local pos = ctx.raiz.Position
			Efeitos.explosao(pos, d.raio, AZUL, 0.25)
			Sons.tocar("soco_pesado", pos, 0.6)
			for _, a in ipairs(Alvos.naEsfera(pos, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano, { semCombo = true })
				local fora = (Alvos.raiz(a) :: BasePart).Position - pos
				fora = Vector3.new(fora.X, 0, fora.Z)
				local dir = if fora.Magnitude > 0.1 then fora.Unit else frente
				Efeitos.impulso(a, dir * d.empurrao + Vector3.new(0, 30, 0), 0.2)
			end
		end
	end,
}

return Kit
