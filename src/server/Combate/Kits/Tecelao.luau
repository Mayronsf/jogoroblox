--!strict
-- Tecelão: teias que prendem e puxam, balanço pelo mapa e o Casulo.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Comum = require(script.Parent.Comum)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local BRANCO = Color3.fromRGB(240, 240, 250)
local VERMELHO = Color3.fromRGB(220, 50, 60)

local Kit: Tipos.Kit = {}

local function lancarTeia(ctx: Tipos.Ctx, direcao: Vector3)
	local d = ctx.def
	local de = ctx.mao()
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = direcao,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 1.2,
		cor = BRANCO,
		tamanho = Vector3.new(1.4, 1.4, 1.4),
		aoAcertar = function(alvo, pos)
			Efeitos.circulo(pos, 2, BRANCO, 0.6, 0.3)
			if alvo then
				Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
				Status.aplicar(alvo, "preso", d.presoPor)
				-- guarda quem ficou preso (combo CHUTE BALANÇADO com o E)
				ctx.estado.dados.teiaAlvo = alvo
				ctx.estado.dados.teiaEm = os.clock()
			end
		end,
	})
end

-- Q: Teia que prende (toque) / Puxão (segurar e soltar) --------------------------------

Kit.Q = {
	toque = function(ctx)
		Sons.tocar("golpe_ar", ctx.mao())
		local dir = ctx.mira() - ctx.mao()
		-- COMBO "BALANÇO-TEIA": balançou (E) e atirou teia logo em seguida
		if ctx.depois("E", 1.5) then
			ctx.anunciar("BALANÇO-TEIA")
			for _, ang in ipairs({ -12, 0, 12 }) do
				lancarTeia(ctx, CFrame.Angles(0, math.rad(ang), 0):VectorToWorldSpace(dir))
			end
			return
		end
		lancarTeia(ctx, dir)
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local de = ctx.mao()
		local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcancePuxao, 1)
		Efeitos.feixe(de, fim, BRANCO, 0.25, 0.35)
		Sons.tocar("golpe_ar", de)
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo)
		if not r then
			return
		end
		Dano.aplicar(ctx.personagem, alvo, d.danoPuxao, { distancia = true })
		local paraMim = (ctx.raiz.Position - r.Position) * Vector3.new(1, 0, 1)
		local dir = if paraMim.Magnitude > 0.1 then paraMim.Unit else Vector3.zero
		Efeitos.impulso(alvo, dir * d.forcaPuxao + Vector3.new(0, 18, 0), 0.25)
	end,
}

-- E: Balanço (toque) / Balanço longo (segurar) -----------------------------------------

local function balancar(ctx: Tipos.Ctx, forca: number)
	local d = ctx.def
	local dados = ctx.estado.dados
	-- COMBO "CHUTE BALANÇADO": a teia prendeu alguém há pouco: balança até ele e chuta
	local preso = dados.teiaAlvo :: Model?
	if preso and os.clock() - (dados.teiaEm or 0) < 2.5 and Alvos.vivo(preso) then
		local rp = Alvos.raiz(preso)
		if rp then
			ctx.anunciar("CHUTE BALANÇADO")
			dados.teiaAlvo = nil
			Efeitos.feixe(ctx.mao(), rp.Position, BRANCO, 0.25, 0.4)
			local para = rp.Position - ctx.raiz.Position
			Efeitos.impulso(ctx.personagem, para.Unit * math.min(para.Magnitude * 4, 110) + Vector3.new(0, 12, 0), 0.25)
			task.wait(0.3)
			if Alvos.vivo(ctx.personagem) then
				Comum.golpeNaFrente(ctx, d.danoChute, Vector3.new(7, 7, 8) * ctx.escala, 70)
			end
			return
		end
	end
	-- linha de teia até um ponto alto à frente e o impulso para lá
	local frente = ctx.frente()
	local ancora = ctx.raiz.Position + frente * 30 + Vector3.new(0, 25, 0)
	Efeitos.feixe(ctx.mao(), ancora, BRANCO, 0.2, 0.5)
	Sons.tocar("golpe_ar", ctx.raiz)
	Efeitos.impulso(ctx.personagem, frente * forca + Vector3.new(0, forca * 0.45, 0), 0.3)
end

Kit.E = {
	toque = function(ctx)
		balancar(ctx, ctx.def.forca)
	end,
	segurarFim = function(ctx)
		balancar(ctx, ctx.def.forcaLonga)
	end,
}

-- R: Casulo (especial): uma bola de teia que prende todos onde estoura ----------------

Kit.R = {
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
			raio = 2,
			cor = BRANCO,
			tamanho = Vector3.new(3, 3, 3),
			aoAcertar = function(_, pos)
				Efeitos.explosao(pos, d.raio, BRANCO, 0.5)
				Efeitos.circulo(pos, d.raio, VERMELHO, d.presoPor, 0.5)
				Sons.tocar("explosao", pos, 0.6)
				for _, a in ipairs(Alvos.naEsfera(pos, d.raio, ctx.personagem)) do
					Dano.aplicar(ctx.personagem, a, d.dano, { distancia = true })
					Status.aplicar(a, "preso", d.presoPor)
				end
			end,
		})
	end,
}

return Kit
