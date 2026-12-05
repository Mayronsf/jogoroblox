--!strict
-- Soberano de Ferro: feitiçaria e tecnologia. Mago e atirador, de longe.
--
-- Mecânicas próprias:
--   * Fases: a armadura quebra em 75% / 50% / 25% da vida (mais servos, levita, arcano puro).
--   * Roubar Poderes: herói derrotado por ele fica 5 s no chão; segurando F em cima, o
--     Soberano absorve o especial (R) do herói, que vai para a tecla V. Roubar o Cronomante
--     libera o Cataclismo Arcano (G).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))
local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Remotos = require(script.Parent.Parent.Remotos)
local Servos = require(script.Parent.Parent.Servos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)

local VERDE = Color3.fromRGB(90, 230, 120)
local VERDE_ESCURO = Color3.fromRGB(30, 140, 70)
local FERRO = Color3.fromRGB(170, 180, 170)

local S = Balanceamento.SOBERANO

local Kit: Tipos.Kit & { tentarAbsorver: (c: Model) -> boolean } = {} :: any

local function fase(m: Model): number
	local f = m:GetAttribute("Fase")
	return if typeof(f) == "number" then f else 1
end

-- Q: Raio Arcano (toque, 3 cargas) / Feixe contínuo (segurar) -----------------------------

local function disparo(ctx: Tipos.Ctx, desvio: Vector3)
	local d = ctx.def
	local de = ctx.mao()
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = (ctx.mira() - de) + desvio,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 1.1,
		cor = VERDE,
		tamanho = Vector3.new(0.8, 0.8, 3),
		aoAcertar = function(alvo, pos)
			Efeitos.explosao(pos, 2.5, VERDE, 0.25)
			if alvo then
				Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true, cor = VERDE })
			end
		end,
	})
end

Kit.Q = {
	toque = function(ctx)
		Sons.tocar("tiro_energia", ctx.mao())
		Efeitos.explosao(ctx.mao(), 1.2, VERDE, 0.15)
		if fase(ctx.personagem) >= 4 then
			-- arcano puro: raio duplo
			local lado = ctx.raiz.CFrame.RightVector * 2.5
			disparo(ctx, lado)
			disparo(ctx, -lado)
		else
			disparo(ctx, Vector3.zero)
		end
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		local duplo = fase(ctx.personagem) >= 4
		local feixe = Efeitos.feixeVivo(VERDE, if duplo then 2.2 else 1.4)
		local pararSom = Sons.loop("raio_loop", ctx.raiz)
		while ctx.segurando() do
			local de = ctx.mao()
			local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcanceRaio, if duplo then 1.4 else 0.8)
			feixe.mover(de, fim)
			if alvo then
				Dano.aplicar(ctx.personagem, alvo, d.danoRaio * (if duplo then 1.6 else 1), {
					distancia = true,
					semCombo = true,
					cor = VERDE,
				})
			end
			Efeitos.explosao(fim, 1.5, VERDE, 0.15)
			task.wait(d.intervaloRaio)
		end
		feixe.apagar()
		pararSom()
	end,
}

-- E: Escudo de Ferro (toque) / Reflexão (segurar) -------------------------------------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		Dano.reducao(ctx.personagem, d.reducao, d.duracao)
		Sons.tocar("escudo", ctx.raiz)
		Efeitos.circulo(ctx.raiz.Position - Vector3.new(0, 2.5, 0), 5, FERRO, d.duracao, 0.5)
		Efeitos.explosao(ctx.peito(), 4, FERRO, 0.3)
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		Dano.reflexao(ctx.personagem, d.reflexao, d.segurarMax + 0.1)
		Sons.tocar("escudo", ctx.raiz)
		while ctx.segurando() do
			Efeitos.explosao(ctx.peito(), 5, VERDE, 0.2)
			task.wait(0.2)
		end
		ctx.personagem:SetAttribute("RefletirAte", 0)
	end,
	segurarFim = function(ctx)
		ctx.personagem:SetAttribute("RefletirAte", 0)
	end,
}

-- R: Servos de Ferro (toque) / Servo-bomba (segurar) -----------------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local quantos = if fase(ctx.personagem) >= 2 then d.servosFase2 else d.servos
		local frente = ctx.frente()
		local lado = ctx.raiz.CFrame.RightVector
		Sons.tocar("portal", ctx.raiz.Position, 0.8)
		for i = 1, quantos do
			local desloc = (i - (quantos + 1) / 2) * 4
			local pos = ctx.raiz.Position + frente * 6 + lado * desloc
			Efeitos.circulo(pos - Vector3.new(0, 2.5, 0), 2.5, VERDE, 0.6, 0.3)
			Servos.criar(ctx.personagem, pos, d)
			task.wait(0.12)
		end
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), 140, ctx.personagem)
		local pos = ctx.raiz.Position + ctx.frente() * 5
		Servos.bomba(ctx.personagem, pos, alvo, d)
	end,
}

-- C: Passo Arcano (toque) / Prisão rúnica (segurar) -------------------------------------------

Kit.C = {
	toque = function(ctx)
		local d = ctx.def
		local de = ctx.raiz.Position
		local para = Efeitos.destinoSeguro(ctx.personagem, de, ctx.mira(), d.distancia)
		Efeitos.explosao(de, 4, VERDE, 0.35)
		Sons.tocar("teleporte", de)
		Efeitos.teleportar(ctx.personagem, para, ctx.mira())
		Efeitos.explosao(para, 4, VERDE, 0.35)
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local centro = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcancePrisao)
		local chao = centro - Vector3.new(0, 2.6, 0)
		Sons.tocar("portal", centro, 0.7)
		-- o círculo arma em 0,5 s; depois prende quem pisar (uma vez por herói)
		Efeitos.circulo(chao, d.raioPrisao, VERDE_ESCURO, 0.5, 0.6)
		task.wait(0.5)
		Efeitos.circulo(chao, d.raioPrisao, VERDE, d.duracaoPrisao, 0.45)
		local presos: { [Model]: boolean } = {}
		local fim = os.clock() + d.duracaoPrisao
		while os.clock() < fim and Alvos.vivo(ctx.personagem) do
			for _, a in ipairs(Alvos.naEsfera(centro, d.raioPrisao, ctx.personagem)) do
				if not presos[a] then
					presos[a] = true
					Status.aplicar(a, "preso", d.presoPor)
					local r = Alvos.raiz(a)
					if r then
						Efeitos.circulo(r.Position - Vector3.new(0, 2.5, 0), 2.2, VERDE, d.presoPor, 0.2)
						Sons.tocar("joia", r)
					end
				end
			end
			task.wait(0.15)
		end
	end,
}

-- V: Poder roubado -----------------------------------------------------------------------

Kit.V = {
	toque = function(ctx)
		local heroi = ctx.personagem:GetAttribute("PoderRoubado")
		if typeof(heroi) ~= "string" then
			return
		end
		-- usa o especial (R) do herói, se ele já tem kit no jogo
		local modulo = script.Parent:FindFirstChild(heroi)
		local ok, kitHeroi = false, nil
		if modulo and modulo:IsA("ModuleScript") then
			ok, kitHeroi = pcall(require, modulo)
		end
		local acao = ok and kitHeroi and (kitHeroi :: any).R
		local defR = Balanceamento.kit(heroi).R
		if acao and acao.toque and defR then
			local ctx2 = table.clone(ctx)
			ctx2.def = defR
			Efeitos.explosao(ctx.peito(), 4, VERDE, 0.3)
			acao.toque(ctx2)
			return
		end
		-- herói ainda sem kit: rajada genérica com a cor dele
		local d = ctx.def
		local cor = Balanceamento.personagem(heroi).cor or VERDE
		local centro = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), 80)
		Efeitos.feixe(ctx.mao(), centro, cor, 1.2, 0.3)
		task.wait(0.2)
		Efeitos.explosao(centro, d.raio, cor, 0.5)
		Sons.tocar("explosao", centro)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.dano)
		end
	end,
}

-- G: Cataclismo Arcano (só depois de roubar o Cronomante) ---------------------------------
-- Marca o chão embaixo de cada herói; quem não sair do círculo a tempo leva a explosão.

Kit.G = {
	toque = function(ctx)
		local d = ctx.def
		local pontos: { Vector3 } = {}
		for _, a in ipairs(Alvos.todos()) do
			if Alvos.inimigos(ctx.personagem, a) and not a:GetAttribute("Servo") then
				local r = Alvos.raiz(a)
				if r then
					local p = r.Position
					table.insert(pontos, p)
					Efeitos.circulo(p - Vector3.new(0, 2.5, 0), d.raio, VERDE, d.aviso, 0.45)
				end
			end
		end
		Remotos.Aviso:FireAllClients("CATACLISMO ARCANO! Saiam dos círculos verdes!")
		Sons.tocar("unifeixe", ctx.raiz)
		task.wait(d.aviso)
		for _, p in ipairs(pontos) do
			Efeitos.explosao(p, d.raio, VERDE, 0.6)
			Sons.tocar("explosao", p)
			for _, a in ipairs(Alvos.naEsfera(p, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano)
			end
		end
	end,
}

-- Fases da armadura -----------------------------------------------------------------------

local NOMES_FASE = {
	[2] = "ARMADURA 75%: agora chama 5 servos",
	[3] = "ARMADURA 50%: o Soberano levita",
	[4] = "ARMADURA 25%: ARCANO PURO (mais rápido, raio duplo)",
}

local function verFase(c: Model)
	local h = Alvos.humanoid(c)
	if not h or h.MaxHealth <= 0 or h.Health <= 0 then
		return
	end
	local frac = h.Health / h.MaxHealth
	local nova = 1
	for i, limiar in ipairs(S.fases) do
		if frac <= limiar then
			nova = i + 1
		end
	end
	if nova <= fase(c) then
		return -- a armadura não volta
	end
	c:SetAttribute("Fase", nova)
	local r = Alvos.raiz(c)
	if r then
		Efeitos.explosao(r.Position, 8, VERDE, 0.5)
		Sons.tocar("metal_acerto", r.Position, 1.3)
		Sons.tocar("explosao", r.Position, 0.6)
	end
	if nova >= 3 and c:GetAttribute("Voa") ~= true then
		c:SetAttribute("Voa", true)
		c:SetAttribute("Propulsores", Balanceamento.VOO.propulsores)
	end
	if nova >= 4 then
		c:SetAttribute("MultRecarga", S.multRecargaFase4)
	end
	Remotos.Aviso:FireAllClients(NOMES_FASE[nova] or "")
end

-- Roubar poderes ----------------------------------------------------------------------------

type Corpo = { heroi: string, ate: number, dono: Model }
local corpos: { [Model]: Corpo } = {}

local function ehSoberano(m: Model?): boolean
	return m ~= nil and m:GetAttribute("PersonagemId") == "Soberano"
end

Dano.aoAplicar:Connect(function(atacante: Model?, alvo: Model, _tirado: number)
	if not atacante then
		return
	end
	local h = Alvos.humanoid(alvo)
	local heroi = alvo:GetAttribute("PersonagemId")
	if not h or h.Health > 0 or typeof(heroi) ~= "string" or Alvos.lado(alvo) ~= "Heroi" then
		return
	end
	if corpos[alvo] then
		return
	end
	-- vale o golpe final do Soberano, dos servos dele ou de qualquer aliado do vilão
	-- (tropas da IA da Partida): o corpo fica para o Soberano em jogo absorver
	local dono = if ehSoberano(atacante) then atacante else Servos.donoDe(atacante)
	if not dono or not ehSoberano(dono) then
		dono = nil
		if Alvos.lado(atacante) == "Vilao" then
			for _, m in ipairs(Alvos.todos()) do
				if ehSoberano(m) then
					dono = m
					break
				end
			end
		end
	end
	if not dono then
		return
	end
	local janela = if heroi == "Cronomante" then S.janelaRoubo * 2 else S.janelaRoubo
	corpos[alvo] = { heroi = heroi, ate = os.clock() + janela, dono = dono }
	local r = Alvos.raiz(alvo)
	if r then
		Efeitos.circulo(r.Position - Vector3.new(0, 2.5, 0), S.alcanceRoubo * 0.5, VERDE, S.janelaRoubo, 0.5)
	end
	local jogador = Players:GetPlayerFromCharacter(dono)
	if jogador then
		local texto = if heroi == "Cronomante"
			then "O CRONOMANTE CAIU! Vá até o corpo e segure F para virar Feiticeiro Supremo!"
			else "Segure F em cima do herói para roubar o poder!"
		Remotos.Aviso:FireClient(jogador, texto)
	end
end)

-- Chamado pelo bloqueio (F): se tem herói caído perto, absorve em vez de bloquear.
function Kit.tentarAbsorver(c: Model): boolean
	if not ehSoberano(c) or not Alvos.vivo(c) then
		return false
	end
	local r = Alvos.raiz(c)
	if not r then
		return false
	end
	local t = os.clock()
	local escolhido: Model? = nil
	for corpo, info in pairs(corpos) do
		if info.ate < t or not corpo.Parent then
			corpos[corpo] = nil
		else
			local rc = corpo:FindFirstChild("HumanoidRootPart") :: BasePart?
				or corpo:FindFirstChild("UpperTorso") :: BasePart?
			if rc and (rc.Position - r.Position).Magnitude <= S.alcanceRoubo then
				escolhido = corpo
			end
		end
	end
	if not escolhido then
		return false
	end
	local info = corpos[escolhido]
	corpos[escolhido] = nil

	task.spawn(function()
		Status.aplicar(c, "preso", S.tempoRoubo)
		local rc = (escolhido :: Model):FindFirstChild("HumanoidRootPart") :: BasePart?
		local fim = os.clock() + S.tempoRoubo
		while os.clock() < fim and Alvos.vivo(c) do
			if rc then
				Efeitos.feixe(rc.Position, r.Position, VERDE, 0.6, 0.12)
			end
			task.wait(0.1)
		end
		if not Alvos.vivo(c) then
			return
		end
		c:SetAttribute("PoderRoubado", info.heroi)
		local defR = Balanceamento.kit(info.heroi).R
		local nome = if defR then defR.nome else "Rajada de " .. info.heroi
		c:SetAttribute("PoderRoubadoNome", nome)
		if info.heroi == "Cronomante" then
			c:SetAttribute("FeiticeiroSupremo", true)
		end
		Efeitos.explosao(r.Position, 6, VERDE, 0.5)
		Sons.tocar("joia", r)
		local jogador = Players:GetPlayerFromCharacter(c)
		if jogador then
			local extra = if info.heroi == "Cronomante" then " · G liberado: CATACLISMO ARCANO" else ""
			Remotos.Aviso:FireClient(jogador, "Poder roubado: " .. nome .. " (V)" .. extra)
		end
	end)
	return true
end

-- confere as fases de todos os Soberanos 4 vezes por segundo
local acumulado = 0
RunService.Heartbeat:Connect(function(dt)
	acumulado += dt
	if acumulado < 0.25 then
		return
	end
	acumulado = 0
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if c and ehSoberano(c) then
			verFase(c)
		end
	end
end)

return Kit
