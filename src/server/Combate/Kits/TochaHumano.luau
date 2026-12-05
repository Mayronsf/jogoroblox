--!strict
-- Tocha Humano (forma normal): bola de fogo, muro de fogo e Acender (C), que vira a Chama Viva.

local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Tipos = require(script.Parent.Tipos)
local TrocaForma = require(script.Parent.TrocaForma)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local FOGO = Color3.fromRGB(255, 120, 30)
local AMARELO = Color3.fromRGB(255, 210, 80)

local Kit: Tipos.Kit = {}

local function bola(ctx: Tipos.Ctx, desvio: number)
	local d = ctx.def
	local de = ctx.mao()
	local dir = CFrame.Angles(0, math.rad(desvio), 0):VectorToWorldSpace(ctx.mira() - de)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = dir,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 1.1,
		cor = FOGO,
		tamanho = Vector3.new(1.4, 1.4, 1.4),
		aoAcertar = function(_, pos)
			Efeitos.explosao(pos, d.raio, FOGO, 0.25)
			Sons.tocar("explosao", pos, 0.4)
			for _, a in ipairs(Alvos.naEsfera(pos, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano, { distancia = true })
			end
		end,
	})
end

-- Q: Bola de fogo (toque) / Três bolas (segurar) ------------------------------------------

Kit.Q = {
	toque = function(ctx)
		Sons.tocar("bola_fogo", ctx.mao())
		bola(ctx, 0)
	end,
	segurarFim = function(ctx)
		Sons.tocar("bola_fogo", ctx.mao())
		for _, ang in ipairs({ -8, 0, 8 }) do
			bola(ctx, ang)
		end
	end,
}

-- E: Muro de fogo: uma faixa de chamas na frente que queima quem passa -------------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local frente = ctx.frente()
		local lado = Vector3.new(-frente.Z, 0, frente.X)
		local meio = ctx.raiz.Position + frente * 8 - Vector3.new(0, 2.5, 0)
		local a = meio - lado * d.comprimento / 2
		local b = meio + lado * d.comprimento / 2
		Sons.tocar("bola_fogo", meio)
		local muro = Efeitos.peca("MuroFogo", Vector3.new(d.comprimento, 4, 1.2), FOGO)
		muro.Material = Enum.Material.Neon
		muro.Transparency = 0.35
		muro.CFrame = CFrame.lookAt(meio + Vector3.new(0, 2, 0), meio + Vector3.new(0, 2, 0) + frente)
		muro.Parent = Alvos.pastaEfeitos
		local fim = os.clock() + d.duracao
		local proximo = 0
		local con: RBXScriptConnection
		con = RunService.Heartbeat:Connect(function()
			local t = os.clock()
			if t >= fim then
				con:Disconnect()
				muro:Destroy()
				return
			end
			if t < proximo then
				return
			end
			proximo = t + d.intervalo
			for _, alvo in ipairs(Alvos.naLinha(a + Vector3.new(0, 2, 0), b + Vector3.new(0, 2, 0), d.largura, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true, semCombo = true })
			end
		end)
	end,
}

-- C: Acender: vira a Chama Viva (forma voadora) ------------------------------------------

Kit.C = {
	toque = function(ctx)
		local d = ctx.def
		if not TrocaForma.pode(ctx.jogador) then
			return
		end
		local pos = ctx.raiz.Position
		Sons.tocar("bola_fogo", pos)
		Efeitos.explosao(pos, 5, AMARELO, 0.4)
		-- COMBO "PAVIO": acende explodindo
		if ctx.depois("Q", 2) then
			ctx.anunciar("PAVIO")
			Efeitos.explosao(pos, d.raioPavio, FOGO, 0.4)
			for _, a in ipairs(Alvos.naEsfera(pos, d.raioPavio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.danoPavio)
			end
		end
		TrocaForma.trocar(ctx.jogador, "Tocha")
	end,
}

-- R: Supernova: explode e já acende ------------------------------------------------------

local function supernova(ctx: Tipos.Ctx)
	local d = ctx.def
	local centro = ctx.raiz.Position
	Sons.tocar("explosao", centro)
	Efeitos.explosao(centro, d.raio, AMARELO, 0.6)
	Efeitos.explosao(centro, d.raio * 0.6, FOGO, 0.8)
	for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
		local r = Alvos.raiz(a) :: BasePart
		-- mais perto do centro, mais dano (mínimo 50%)
		local perto = 1 - math.clamp((r.Position - centro).Magnitude / d.raio, 0, 0.5)
		Dano.aplicar(ctx.personagem, a, d.dano * perto)
		local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
		local dir = if fora.Magnitude > 0.1 then fora.Unit else ctx.frente()
		Efeitos.impulso(a, dir * 70 + Vector3.new(0, 35, 0), 0.2)
	end
end

Kit.R = {
	toque = function(ctx)
		supernova(ctx)
		if TrocaForma.pode(ctx.jogador) then
			TrocaForma.trocar(ctx.jogador, "Tocha")
		end
	end,
}

Kit.supernova = supernova :: any

return Kit
