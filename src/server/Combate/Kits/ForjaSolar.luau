--!strict
-- Forja Solar: repulsores, mísseis teleguiados e o Unifeixe do peito.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Comum = require(script.Parent.Comum)
local Balanceamento = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local CIANO = Color3.fromRGB(150, 235, 255)
local LARANJA = Color3.fromRGB(255, 150, 50)

local Kit: Tipos.Kit = {}

-- Q: Repulsor (toque) / Raio contínuo (segurar) ------------------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		-- COMBO "QUEIMA-ROUPA": 3º golpe do clique e Q logo em seguida
		if ctx.depois("Clique", 1.2) and ctx.estado.combo == #Balanceamento.combo(ctx.id) then
			ctx.anunciar("QUEIMA-ROUPA")
			local s = ctx.escala
			Sons.tocar("tiro_energia", ctx.mao())
			local atingidos = Comum.golpeNaFrente(ctx, d.dano * 1.6, Vector3.new(7, 7, 8) * s, 75)
			Efeitos.explosao(ctx.raiz.Position + ctx.frente() * 4 * s, 4 * s, CIANO, 0.3)
			if #atingidos > 0 then
				Sons.tocar("explosao", ctx.raiz.Position, 0.6)
			end
			return
		end
		local de = ctx.mao()
		Efeitos.explosao(de, 1.2, CIANO, 0.15)
		Sons.tocar("tiro_energia", de)
		Efeitos.projetil({
			dono = ctx.personagem,
			origem = de,
			direcao = ctx.mira() - de,
			velocidade = d.velocidade,
			alcance = d.alcance,
			raio = 1,
			cor = CIANO,
			tamanho = Vector3.new(0.9, 0.9, 2.6),
			aoAcertar = function(alvo, pos)
				Efeitos.explosao(pos, 2.5, CIANO)
				if alvo then
					Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
					-- lembra quem levou o repulsor (combo RASTREIO com o E)
					ctx.estado.dados.repulsorAlvo = alvo
					ctx.estado.dados.repulsorEm = os.clock()
				end
			end,
		})
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		local feixe = Efeitos.feixeVivo(CIANO, 1.4)
		local mao = ctx.personagem:FindFirstChild("RightHand") :: BasePart?
		local pararSom = Sons.loop("raio_loop", mao or ctx.raiz)
		while ctx.segurando() do
			local de = ctx.mao()
			local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcanceRaio, 0.8)
			feixe.mover(de, fim)
			if alvo then
				Dano.aplicar(ctx.personagem, alvo, d.danoRaio, { distancia = true })
			end
			Efeitos.explosao(fim, 1.5, CIANO, 0.15)
			-- o feixe acompanha a mira entre um pulso e outro
			local passos = math.max(1, math.floor(d.intervaloRaio / 0.05))
			for _ = 1, passos do
				task.wait(d.intervaloRaio / passos)
				if not ctx.segurando() then
					break
				end
				local de2 = ctx.mao()
				local _, fim2 = Efeitos.raio(ctx.personagem, de2, ctx.mira(), d.alcanceRaio, 0.8)
				feixe.mover(de2, fim2)
			end
		end
		feixe.apagar()
		pararSom()
	end,
}

-- E: Mísseis (toque) / Travar mira em até 3 alvos (segurar) ------------------------

local function dispararMisseis(ctx: Tipos.Ctx, alvos: { Model })
	local d = ctx.def
	for i = 1, d.misseis do
		local alvo = if #alvos > 0 then alvos[(i - 1) % #alvos + 1] else nil
		local ombro = ctx.peito() + Vector3.new(0, 1.2, 0) + ctx.raiz.CFrame.RightVector * (i - 2) * 1.2
		-- sobem um pouco antes de virar para o alvo
		local dirInicial = (ctx.mira() - ombro).Unit + Vector3.new(0, 0.6, 0)
		Sons.tocar("missil", ombro, 0.6)
		Efeitos.projetil({
			dono = ctx.personagem,
			origem = ombro,
			direcao = dirInicial,
			velocidade = d.velocidade,
			alcance = d.alcance,
			raio = 1.2,
			cor = LARANJA,
			tamanho = Vector3.new(0.6, 0.6, 1.6),
			alvo = alvo,
			curva = 5,
			aoAcertar = function(atingido, pos)
				Efeitos.explosao(pos, 3, LARANJA)
				Sons.tocar("explosao", pos, 0.5)
				if atingido then
					Dano.aplicar(ctx.personagem, atingido, d.dano, { distancia = true })
				end
			end,
		})
		task.wait(0.12)
	end
end

local function alvoAutomatico(ctx: Tipos.Ctx): { Model }
	local a = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), ctx.def.alcance, ctx.personagem)
	return if a then { a } else {}
end

-- marca visual em cima de quem foi travado
local function marcarAlvo(alvo: Model)
	local r = Alvos.raiz(alvo)
	if not r then
		return
	end
	local altura = alvo:GetAttribute("Altura")
	local y = if typeof(altura) == "number" then altura * 0.6 else 4
	Efeitos.circulo(r.Position + Vector3.new(0, y, 0), 1.4, LARANJA, 1.6, 0.2)
end

Kit.E = {
	toque = function(ctx)
		-- COMBO "RASTREIO": acertou o repulsor (Q) e soltou os mísseis logo depois
		local dados = ctx.estado.dados
		local marcado = dados.repulsorAlvo
		if
			ctx.depois("Q", 2.5)
			and typeof(marcado) == "Instance"
			and marcado:IsA("Model")
			and Alvos.vivo(marcado)
			and os.clock() - (dados.repulsorEm or 0) <= 2.5
		then
			ctx.anunciar("RASTREIO")
			marcarAlvo(marcado)
			dispararMisseis(ctx, { marcado })
			return
		end
		dispararMisseis(ctx, alvoAutomatico(ctx))
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		local travados: { Model } = {}
		local ja: { [Model]: boolean } = {}
		ctx.estado.dados.travados = travados
		while ctx.segurando() and #travados < d.misseis do
			local a = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem, "inimigos", ja)
			if a then
				ja[a] = true
				table.insert(travados, a)
				marcarAlvo(a)
			end
			task.wait(d.travarIntervalo)
		end
	end,

	segurarFim = function(ctx)
		local travados = ctx.estado.dados.travados
		ctx.estado.dados.travados = nil
		if typeof(travados) ~= "table" or #travados == 0 then
			travados = alvoAutomatico(ctx)
		end
		dispararMisseis(ctx, travados)
	end,
}

-- R: Unifeixe (especial) ---------------------------------------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local porPulso = d.danoTotal / d.pulsos
		local feixe = Efeitos.feixeVivo(Color3.fromRGB(200, 250, 255), d.largura * 1.3)
		ctx.personagem:SetAttribute("Canalizando", true)
		Sons.tocar("unifeixe", ctx.raiz)
		-- fica parado no lugar enquanto dispara
		Status.aplicar(ctx.personagem, "lento", d.duracao, 1)
		for _ = 1, d.pulsos do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			local de = ctx.peito() + ctx.raiz.CFrame.LookVector * 1.2
			local dir = (ctx.mira() - de)
			dir = if dir.Magnitude > 0.1 then dir.Unit else ctx.raiz.CFrame.LookVector
			-- o feixe para na parede, mas atravessa todos os inimigos no caminho
			local bate = workspace:Raycast(de, dir * d.alcance, Alvos.parametros(Alvos.todos()))
			local fim = if bate then bate.Position else de + dir * d.alcance
			feixe.mover(de, fim)
			for _, alvo in ipairs(Alvos.naLinha(de, fim, d.largura, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, alvo, porPulso, { distancia = true })
			end
			Efeitos.explosao(fim, 4, CIANO, 0.2)
			task.wait(d.duracao / d.pulsos)
		end
		feixe.apagar()
		ctx.personagem:SetAttribute("Canalizando", nil)
	end,
}

return Kit
