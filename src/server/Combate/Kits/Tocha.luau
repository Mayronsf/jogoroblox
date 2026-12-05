--!strict
-- Chama Viva (forma voadora do Tocha Humano): bolas de fogo, lança-chamas, rastro de fogo,
-- Apagar (C, volta à forma normal) e a Supernova.

local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Tipos = require(script.Parent.Tipos)
local TrocaForma = require(script.Parent.TrocaForma)
local TochaHumano = require(script.Parent.TochaHumano) :: any
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local FOGO = Color3.fromRGB(255, 120, 30)
local AZUL = Color3.fromRGB(90, 170, 255)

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
		raio = 0.9,
		cor = FOGO,
		tamanho = Vector3.new(1.1, 1.1, 1.1),
		aoAcertar = function(_, pos)
			Efeitos.explosao(pos, d.raio, FOGO, 0.2)
			for _, a in ipairs(Alvos.naEsfera(pos, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano, { distancia = true })
			end
		end,
	})
end

-- Q: Bolas de fogo (toque) / Lança-chamas (segurar) ---------------------------------------

Kit.Q = {
	toque = function(ctx)
		Sons.tocar("bola_fogo", ctx.mao())
		local angulos = { -3, 3 }
		-- COMBO "COMETA": passou o rastro e atirou: o dobro de bolas
		if ctx.depois("E", 2) then
			ctx.anunciar("COMETA")
			angulos = { -9, -3, 3, 9 }
		end
		for _, ang in ipairs(angulos) do
			bola(ctx, ang)
		end
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		local mult, cor = 1, FOGO
		-- COMBO "CHAMA AZUL": esquivou e acendeu o lança-chamas
		if ctx.depois("Shift", 1.2) then
			ctx.anunciar("CHAMA AZUL")
			mult, cor = 2, AZUL
		end
		local feixe = Efeitos.feixeVivo(cor, 2.2)
		local pararSom = Sons.loop("raio_loop", ctx.raiz)
		local proximo = 0
		while ctx.segurando() and Alvos.vivo(ctx.personagem) do
			local de = ctx.mao()
			local dir = ctx.mira() - de
			dir = if dir.Magnitude > 0.1 then dir.Unit else ctx.frente()
			local fim = de + dir * d.alcanceChama
			feixe.mover(de, fim)
			local t = os.clock()
			if t >= proximo then
				proximo = t + d.intervaloChama
				for _, a in ipairs(Alvos.naLinha(de, fim, 3, ctx.personagem)) do
					Dano.aplicar(ctx.personagem, a, d.danoChama * mult, { distancia = true, semCombo = true })
				end
			end
			task.wait(0.05)
		end
		feixe.apagar()
		pararSom()
	end,
}

-- E: Rastro de fogo: voa reto e deixa um rastro que queima ------------------------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local inicio = ctx.raiz.Position
		local dir = ctx.mira() - inicio
		dir = if dir.Magnitude > 0.1 then dir.Unit else ctx.frente()
		local fim = Efeitos.destinoSeguro(ctx.personagem, inicio, inicio + dir * d.distancia, d.distancia)
		Sons.tocar("bola_fogo", inicio)
		Efeitos.teleportar(ctx.personagem, fim, fim + dir * 10)
		for _, a in ipairs(Alvos.naLinha(inicio, fim, d.largura, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.dano)
		end
		local rastro = Efeitos.feixe(inicio, fim, FOGO, d.largura * 0.6, d.duracaoRastro)
		local _ = rastro
		local acaba = os.clock() + d.duracaoRastro
		local proximo = os.clock() + d.intervalo
		local con: RBXScriptConnection
		con = RunService.Heartbeat:Connect(function()
			local t = os.clock()
			if t >= acaba then
				con:Disconnect()
				return
			end
			if t < proximo then
				return
			end
			proximo = t + d.intervalo
			for _, a in ipairs(Alvos.naLinha(inicio, fim, d.largura, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.danoRastro, { distancia = true, semCombo = true })
			end
		end)
	end,
}

-- C: Apagar: volta à forma normal -------------------------------------------------------

Kit.C = {
	toque = function(ctx)
		if not TrocaForma.pode(ctx.jogador) then
			return
		end
		Efeitos.explosao(ctx.raiz.Position, 4, FOGO, 0.3)
		TrocaForma.trocar(ctx.jogador, "TochaHumano")
	end,
}

-- R: Supernova ---------------------------------------------------------------------------

Kit.R = {
	toque = function(ctx)
		TochaHumano.supernova(ctx)
	end,
}

return Kit
