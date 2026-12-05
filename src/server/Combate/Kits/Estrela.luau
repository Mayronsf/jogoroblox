--!strict
-- Estrela: escudo arremessado que volta, empurrão/bloqueio e o Grito de liderança.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Comum = require(script.Parent.Comum)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local AZUL = Color3.fromRGB(60, 110, 230)
local BRANCO = Color3.fromRGB(240, 240, 250)
local VERMELHO = Color3.fromRGB(220, 50, 50)

local Kit: Tipos.Kit = {}

-- O escudo volta para a mão e acerta quem estiver no caminho.
local function voltar(ctx: Tipos.Ctx, de: Vector3, ja: { [Model]: boolean })
	task.wait(0.15)
	if not Alvos.vivo(ctx.personagem) then
		return
	end
	local mao = ctx.mao()
	Efeitos.feixe(de, mao, BRANCO, 0.8, 0.2)
	for _, a in ipairs(Alvos.naLinha(de, mao, 2.5, ctx.personagem)) do
		if not ja[a] then
			Dano.aplicar(ctx.personagem, a, ctx.def.danoVolta, { distancia = true })
		end
	end
end

local function arremessar(ctx: Tipos.Ctx, ricochete: boolean)
	local d = ctx.def
	local de = ctx.mao()
	local mult, atordoa = 1, 0
	-- COMBO "ESCUDO NA CARA": empurrou (E) e logo arremessou o escudo
	if ctx.depois("E", 1.5) then
		ctx.anunciar("ESCUDO NA CARA")
		mult, atordoa = 1.5, 0.8
	end
	Sons.tocar("golpe_ar", de)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = ctx.mira() - de,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 1.3,
		cor = AZUL,
		tamanho = Vector3.new(2.2, 0.4, 2.2),
		aoAcertar = function(alvo, pos)
			local ja: { [Model]: boolean } = {}
			local ultimo = pos
			if alvo then
				ja[alvo] = true
				Sons.tocar("metal_acerto", pos)
				Dano.aplicar(ctx.personagem, alvo, d.dano * mult, { distancia = true })
				if atordoa > 0 then
					Status.aplicar(alvo, "atordoado", atordoa)
				end
				-- ricochete: pula para os inimigos mais perto
				if ricochete then
					local atual = alvo
					for _ = 1, d.saltos do
						local ra = Alvos.raiz(atual)
						if not ra then
							break
						end
						local proximo: Model? = nil
						local melhor = d.alcanceRicochete
						for _, m in ipairs(Alvos.naEsfera(ra.Position, d.alcanceRicochete, ctx.personagem)) do
							local r = Alvos.raiz(m)
							if r and not ja[m] and (r.Position - ra.Position).Magnitude < melhor then
								proximo, melhor = m, (r.Position - ra.Position).Magnitude
							end
						end
						if not proximo then
							break
						end
						local rp = Alvos.raiz(proximo) :: BasePart
						task.wait(0.12)
						Efeitos.feixe(ra.Position, rp.Position, AZUL, 0.9, 0.2)
						Sons.tocar("metal_acerto", rp.Position, 0.7)
						Dano.aplicar(ctx.personagem, proximo, d.danoRicochete, { distancia = true })
						ja[proximo] = true
						atual = proximo
						ultimo = rp.Position
					end
				end
			end
			Efeitos.explosao(pos, 1.8, BRANCO, 0.15)
			voltar(ctx, ultimo, ja)
		end,
	})
end

Kit.Q = {
	toque = function(ctx)
		arremessar(ctx, false)
	end,
	segurarFim = function(ctx)
		arremessar(ctx, true)
	end,
}

-- E: Empurrão (toque) / Bloquear (segurar: corta 70% do dano enquanto segura) -------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		-- COMBO "INVESTIDA DE ESCUDO": esquivou e empurrou: avança antes
		if ctx.depois("Shift", 1.2) then
			ctx.anunciar("INVESTIDA DE ESCUDO")
			local frente = ctx.frente()
			local inicio = ctx.raiz.Position
			local fim = Efeitos.destinoSeguro(ctx.personagem, inicio, inicio + frente * 12, 12)
			Efeitos.teleportar(ctx.personagem, fim, fim + frente * 10)
			Efeitos.feixe(inicio, fim, AZUL, 1.2, 0.25)
			for _, a in ipairs(Alvos.naLinha(inicio, fim, 3.5, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano)
				Efeitos.impulso(a, frente * d.empurrao + Vector3.new(0, 20, 0), 0.2)
			end
		end
		local atingidos =
			Comum.golpeNaFrente(ctx, d.dano, Vector3.new(7, 7, 6) * ctx.escala, d.empurrao, { quebraGuarda = true })
		for _, a in ipairs(atingidos) do
			Status.aplicar(a, "atordoado", d.atordoa)
		end
		Efeitos.circulo(ctx.raiz.Position + ctx.frente() * 3, 2.5, AZUL, 0.3, 0.3)
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		Sons.tocar("escudo", ctx.raiz)
		while ctx.segurando() and Alvos.vivo(ctx.personagem) do
			Dano.reducao(ctx.personagem, d.reducaoBloqueio, 0.25)
			Status.aplicar(ctx.personagem, "lento", 0.25, 0.4)
			Efeitos.circulo(ctx.raiz.Position + ctx.frente() * 2.5, 2, AZUL, 0.2, 0.5)
			task.wait(0.2)
		end
	end,
}

-- R: Grito de liderança (especial): escudo e cura em todo o time em volta -----------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local centro = ctx.raiz.Position
		Sons.tocar("especial_pronto", centro)
		Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raio, BRANCO, 0.8, 0.3)
		Efeitos.explosao(centro, 6, VERMELHO, 0.4)
		local time = Alvos.naEsfera(centro, d.raio, ctx.personagem, "aliados")
		local tem = false
		for _, a in ipairs(time) do
			if a == ctx.personagem then
				tem = true
			end
		end
		if not tem then
			table.insert(time, ctx.personagem)
		end
		for _, a in ipairs(time) do
			Dano.escudo(a, d.escudo, d.duracao, AZUL)
			Dano.curar(a, d.cura)
		end
	end,
}

return Kit
