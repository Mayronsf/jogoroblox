--!strict
-- Arauto: arremessa a arma (que volta), Salto do Trovão e a Tempestade.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local CINZA = Color3.fromRGB(170, 175, 185)
local RAIO = Color3.fromRGB(150, 210, 255)

local Kit: Tipos.Kit = {}

local function noAr(ctx: Tipos.Ctx): boolean
	return ctx.humanoid.FloorMaterial == Enum.Material.Air
end

-- Relâmpago que pula de um inimigo para os mais perto dele.
local function cadeia(ctx: Tipos.Ctx, primeiro: Model, saltos: number, dano: number, alcance: number)
	local ja: { [Model]: boolean } = { [primeiro] = true }
	local atual = primeiro
	for _ = 1, saltos do
		local ra = Alvos.raiz(atual)
		if not ra then
			return
		end
		local proximo: Model? = nil
		local melhor = alcance
		for _, m in ipairs(Alvos.naEsfera(ra.Position, alcance, ctx.personagem)) do
			local r = Alvos.raiz(m)
			if r and not ja[m] then
				local dist = (r.Position - ra.Position).Magnitude
				if dist < melhor then
					proximo, melhor = m, dist
				end
			end
		end
		if not proximo then
			return
		end
		local rp = Alvos.raiz(proximo) :: BasePart
		Efeitos.feixe(ra.Position, rp.Position, RAIO, 0.35, 0.3)
		Dano.aplicar(ctx.personagem, proximo, dano, { distancia = true })
		ja[proximo] = true
		atual = proximo
		task.wait(0.08)
	end
end

-- Q: arremessa a arma (toque) / arma com raio (segurar) ------------------------------------

local function arremessar(ctx: Tipos.Ctx, comRaio: boolean)
	local d = ctx.def
	local de = ctx.mao()
	-- COMBO "RAIO DO ALTO": arremessou logo depois do Salto do Trovão
	local doAlto = ctx.depois("E", 2.5) and noAr(ctx)
	if doAlto then
		ctx.anunciar("RAIO DO ALTO")
	end
	Sons.tocar("golpe_ar", de)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = ctx.mira() - de,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 1.3,
		cor = if comRaio then RAIO else CINZA,
		tamanho = Vector3.new(1.4, 1.4, 2),
		aoAcertar = function(alvo, pos)
			Efeitos.explosao(pos, 2.5, if comRaio then RAIO else CINZA, 0.25)
			if alvo then
				Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
				Sons.tocar("metal_acerto", pos)
				if doAlto then
					Status.aplicar(alvo, "atordoado", 1)
				end
				if comRaio then
					cadeia(ctx, alvo, d.saltos, d.danoCadeia, d.alcanceCadeia)
				end
			end
			-- a arma volta para a mão e acerta quem estiver no caminho
			task.delay(0.15, function()
				if not Alvos.vivo(ctx.personagem) then
					return
				end
				local mao = ctx.mao()
				Efeitos.feixe(pos, mao, CINZA, 0.6, 0.2)
				for _, a in ipairs(Alvos.naLinha(pos, mao, 2.5, ctx.personagem)) do
					if a ~= alvo then
						Dano.aplicar(ctx.personagem, a, d.danoVolta, { distancia = true })
					end
				end
			end)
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

-- E: Salto do Trovão: sobe e cai causando dano em área -------------------------------------

local function salto(ctx: Tipos.Ctx, forca: number)
	local d = ctx.def
	local mult, raio = 1, d.raio
	-- COMBO "TROVÃO RETORNADO": arremessou a arma (Q) e logo saltou
	if ctx.depois("Q", 1.5) then
		ctx.anunciar("TROVÃO RETORNADO")
		mult, raio = 1.5, d.raio * 1.4
	end
	Sons.tocar("golpe_ar", ctx.raiz)
	-- voando, o trovão sai na hora onde ele está
	local voando = ctx.personagem:GetAttribute("Voando") == true
	if not voando then
		Efeitos.impulso(ctx.personagem, ctx.frente() * forca * 0.35 + Vector3.new(0, forca, 0), 0.3)
		task.wait(0.35)
	end
	-- espera tocar o chão (no máximo 3 s)
	local inicio = os.clock()
	while not voando and noAr(ctx) and os.clock() - inicio < 3 and Alvos.vivo(ctx.personagem) do
		-- acelera a queda
		local v = ctx.raiz.AssemblyLinearVelocity
		if v.Y < 0 then
			ctx.raiz.AssemblyLinearVelocity = Vector3.new(v.X, math.min(v.Y, -60), v.Z)
		end
		task.wait(0.05)
	end
	if not Alvos.vivo(ctx.personagem) then
		return
	end
	local pos = ctx.raiz.Position - Vector3.new(0, 2.5, 0)
	Sons.tocar("explosao", pos)
	Efeitos.explosao(pos, raio, RAIO, 0.4)
	Efeitos.circulo(pos, raio, RAIO, 0.6, 0.3)
	for _, a in ipairs(Alvos.naEsfera(pos, raio, ctx.personagem)) do
		Dano.aplicar(ctx.personagem, a, d.dano * mult)
		local r = Alvos.raiz(a)
		if r then
			local fora = (r.Position - pos) * Vector3.new(1, 0, 1)
			local dir = if fora.Magnitude > 0.1 then fora.Unit else Vector3.zero
			Efeitos.impulso(a, dir * 40 + Vector3.new(0, 30, 0), 0.2)
		end
	end
end

Kit.E = {
	toque = function(ctx)
		salto(ctx, ctx.def.forca)
	end,
	segurarFim = function(ctx)
		salto(ctx, ctx.def.forcaAlta)
	end,
}

-- R: Tempestade (especial): raios caem nos inimigos em volta -------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		Sons.tocar("unifeixe", ctx.raiz, 0.6)
		local intervalo = d.duracao / d.raios
		for _ = 1, d.raios do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			local inimigos = Alvos.naEsfera(ctx.raiz.Position, d.raio, ctx.personagem)
			local pos: Vector3
			local alvo: Model? = nil
			if #inimigos > 0 then
				alvo = inimigos[math.random(1, #inimigos)]
				pos = (Alvos.raiz(alvo :: Model) :: BasePart).Position
			else
				local a = math.random() * math.pi * 2
				pos = ctx.raiz.Position + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random(6, d.raio)
			end
			Efeitos.feixe(pos + Vector3.new(0, 60, 0), pos, RAIO, 1.2, 0.25)
			Efeitos.explosao(pos, 4, RAIO, 0.3)
			Sons.tocar("explosao", pos, 0.5)
			if alvo then
				Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
				Status.aplicar(alvo, "atordoado", d.atordoa)
			end
			task.wait(intervalo)
		end
	end,
}

return Kit
