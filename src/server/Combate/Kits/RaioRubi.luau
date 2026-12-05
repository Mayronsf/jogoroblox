--!strict
-- Raio Rubi: rajada óptica dos olhos, ricochete e o Feixe total.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local RUBI = Color3.fromRGB(255, 40, 70)

local Kit: Tipos.Kit = {}

local function olhos(ctx: Tipos.Ctx): Vector3
	local cabeca = ctx.personagem:FindFirstChild("Head") :: BasePart?
	return if cabeca then cabeca.Position + cabeca.CFrame.LookVector * 0.6 else ctx.peito()
end

local function empurrar(alvo: Model, de: Vector3, forca: number)
	local r = Alvos.raiz(alvo)
	if r then
		local dir = (r.Position - de) * Vector3.new(1, 0, 1)
		if dir.Magnitude > 0.1 then
			Efeitos.impulso(alvo, dir.Unit * forca + Vector3.new(0, forca * 0.3, 0), 0.15)
		end
	end
end

-- Q: Rajada óptica (toque) / Feixe contínuo (segurar) --------------------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		local de = olhos(ctx)
		-- COMBO "OLHAR FULMINANTE": esquivou e disparou
		local fulminante = ctx.depois("Shift", 1.2)
		if fulminante then
			ctx.anunciar("OLHAR FULMINANTE")
		end
		Sons.tocar("tiro_energia", de)
		local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcance, 0.9)
		Efeitos.feixe(de, fim, RUBI, 1, 0.3)
		Efeitos.explosao(fim, 2.2, RUBI, 0.2)
		if alvo then
			Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
			empurrar(alvo, de, d.empurrao)
			if fulminante then
				Status.aplicar(alvo, "atordoado", 0.8)
			end
			ctx.estado.dados.rajadaAlvo = alvo
			ctx.estado.dados.rajadaEm = os.clock()
		end
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		local feixe = Efeitos.feixeVivo(RUBI, 1.3)
		local pararSom = Sons.loop("raio_loop", ctx.raiz)
		local proximo = 0
		while ctx.segurando() and Alvos.vivo(ctx.personagem) do
			local de = olhos(ctx)
			local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcance, 0.9)
			feixe.mover(de, fim)
			local t = os.clock()
			if t >= proximo then
				proximo = t + d.intervaloFeixe
				if alvo then
					Dano.aplicar(ctx.personagem, alvo, d.danoFeixe, { distancia = true, semCombo = true })
					empurrar(alvo, de, 12)
				end
				Efeitos.explosao(fim, 1.3, RUBI, 0.12)
			end
			task.wait(0.05)
		end
		feixe.apagar()
		pararSom()
	end,
}

-- E: Ricochete (toque: 1 salto) / Ricochete duplo (segurar: 2 saltos) ---------------------

local function ricochete(ctx: Tipos.Ctx, saltos: number)
	local d = ctx.def
	local dados = ctx.estado.dados
	local de = olhos(ctx)
	local mult = 1
	local primeiro: Model? = nil
	local inicio = de
	-- COMBO "TABELA": o ricochete sai de quem levou a rajada há pouco
	local marcado = dados.rajadaAlvo :: Model?
	if ctx.depois("Q", 2) and marcado and os.clock() - (dados.rajadaEm or 0) < 2 and Alvos.vivo(marcado) then
		ctx.anunciar("TABELA")
		dados.rajadaAlvo = nil
		mult = 1.4
		primeiro = marcado
		local r = Alvos.raiz(marcado) :: BasePart
		Efeitos.feixe(de, r.Position, RUBI, 0.7, 0.2)
		inicio = r.Position
	else
		local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcance, 0.9)
		Efeitos.feixe(de, fim, RUBI, 0.7, 0.25)
		primeiro = alvo
		inicio = fim
	end
	Sons.tocar("tiro_energia", de)
	if not primeiro then
		return
	end
	Dano.aplicar(ctx.personagem, primeiro, d.dano * mult, { distancia = true })
	local ja: { [Model]: boolean } = { [primeiro] = true }
	local atual = inicio
	for _ = 1, saltos do
		local proximo: Model? = nil
		local melhor = d.alcanceSalto
		for _, m in ipairs(Alvos.naEsfera(atual, d.alcanceSalto, ctx.personagem)) do
			local r = Alvos.raiz(m)
			if r and not ja[m] and (r.Position - atual).Magnitude < melhor then
				proximo, melhor = m, (r.Position - atual).Magnitude
			end
		end
		if not proximo then
			break
		end
		local rp = Alvos.raiz(proximo) :: BasePart
		task.wait(0.08)
		Efeitos.feixe(atual, rp.Position, RUBI, 0.7, 0.2)
		Dano.aplicar(ctx.personagem, proximo, d.dano * mult, { distancia = true })
		ja[proximo] = true
		atual = rp.Position
	end
end

Kit.E = {
	toque = function(ctx)
		ricochete(ctx, 1)
	end,
	segurarFim = function(ctx)
		ricochete(ctx, 2)
	end,
}

-- R: Feixe total (especial): rajada larga e longa ------------------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local feixe = Efeitos.feixeVivo(RUBI, d.largura)
		Sons.tocar("unifeixe", ctx.raiz)
		local intervalo = d.duracao / d.pulsos
		for _ = 1, d.pulsos do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			local de = olhos(ctx)
			local dir = (ctx.mira() - de).Unit
			local fim = de + dir * d.alcance
			local bate = workspace:Raycast(de, dir * d.alcance, Alvos.parametros(Alvos.todos()))
			if bate then
				fim = bate.Position
			end
			feixe.mover(de, fim)
			for _, a in ipairs(Alvos.naLinha(de, fim, d.largura, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.danoTotal / d.pulsos, { distancia = true, semCombo = true })
				empurrar(a, de, 20)
			end
			Efeitos.explosao(fim, d.largura, RUBI, 0.15)
			task.wait(intervalo)
		end
		feixe.apagar()
	end,
}

return Kit
