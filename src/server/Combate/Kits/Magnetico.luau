--!strict
-- Magnético: lâminas de metal, puxa inimigos, arremessa sucata e o Campo magnético.

local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local METAL = Color3.fromRGB(170, 175, 190)
local ROXO = Color3.fromRGB(170, 60, 200)

local Kit: Tipos.Kit = {}

local function lamina(ctx: Tipos.Ctx, desvio: number, alvo: Model?)
	local d = ctx.def
	local de = ctx.mao()
	local dir = CFrame.Angles(0, math.rad(desvio), 0):VectorToWorldSpace(ctx.mira() - de)
	Efeitos.projetil({
		dono = ctx.personagem,
		origem = de,
		direcao = dir,
		velocidade = d.velocidade,
		alcance = d.alcance,
		raio = 0.8,
		cor = METAL,
		tamanho = Vector3.new(1.4, 0.15, 1.4),
		alvo = alvo,
		curva = 8,
		aoAcertar = function(quem, pos)
			Efeitos.explosao(pos, 1.2, METAL, 0.12)
			if quem then
				Sons.tocar("metal_acerto", pos, 0.6)
				Dano.aplicar(ctx.personagem, quem, d.dano, { distancia = true })
			end
		end,
	})
end

-- Q: Lâminas (toque: leque) / Em círculo (segurar: giram em volta dele) --------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		local dados = ctx.estado.dados
		Sons.tocar("espada", ctx.mao())
		-- COMBO "TEMPESTADE DE AÇO": esquivou e lançou: o dobro de lâminas
		if ctx.depois("Shift", 1.2) then
			ctx.anunciar("TEMPESTADE DE AÇO")
			for _, ang in ipairs({ -15, -9, -3, 3, 9, 15 }) do
				lamina(ctx, ang)
			end
			return
		end
		-- COMBO "ÍMÃ": puxou alguém há pouco: as lâminas vão atrás dele
		local puxado = dados.puxadoAlvo :: Model?
		if ctx.depois("E", 2.5) and puxado and os.clock() - (dados.puxadoEm or 0) < 2.5 and Alvos.vivo(puxado) then
			ctx.anunciar("ÍMÃ")
			dados.puxadoAlvo = nil
			for _, ang in ipairs({ -25, 0, 25 }) do
				lamina(ctx, ang, puxado)
			end
			return
		end
		local n = d.laminas
		for i = 1, n do
			lamina(ctx, (i - (n + 1) / 2) * 8)
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local pecas: { BasePart } = {}
		for _ = 1, 4 do
			local p = Efeitos.peca("Lamina", Vector3.new(1.4, 0.15, 1.4), METAL)
			p.Parent = Alvos.pastaEfeitos
			table.insert(pecas, p)
		end
		Sons.tocar("espada", ctx.raiz)
		local fim = os.clock() + d.duracaoCirculo
		local giro = 0
		local proximo = 0
		local con: RBXScriptConnection
		con = RunService.Heartbeat:Connect(function(dt)
			if os.clock() >= fim or not Alvos.vivo(ctx.personagem) then
				con:Disconnect()
				for _, p in ipairs(pecas) do
					p:Destroy()
				end
				return
			end
			giro += dt * 7
			local centro = ctx.raiz.Position
			for i, p in ipairs(pecas) do
				local a = giro + i * (math.pi / 2)
				p.CFrame = CFrame.new(centro + Vector3.new(math.cos(a), 0, math.sin(a)) * d.raioCirculo * 0.7)
					* CFrame.Angles(0, -a, 0)
			end
			local t = os.clock()
			if t >= proximo then
				proximo = t + 0.4
				for _, a in ipairs(Alvos.naEsfera(centro, d.raioCirculo, ctx.personagem)) do
					Dano.aplicar(ctx.personagem, a, d.danoCirculo, { semCombo = true })
				end
			end
		end)
	end,
}

-- E: Puxar (toque) / Arremessar sucata (segurar) -------------------------------------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
		Sons.tocar("portal", ctx.mao(), 0.5)
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		Efeitos.feixe(ctx.mao(), r.Position, ROXO, 0.3, 0.35)
		Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
		local paraMim = (ctx.raiz.Position - r.Position) * Vector3.new(1, 0, 1)
		if paraMim.Magnitude > 0.1 then
			Efeitos.impulso(alvo, paraMim.Unit * d.forca + Vector3.new(0, 15, 0), 0.25)
		end
		task.delay(0.3, function()
			Status.aplicar(alvo, "preso", d.presoPor)
		end)
		ctx.estado.dados.puxadoAlvo = alvo
		ctx.estado.dados.puxadoEm = os.clock()
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local de = ctx.raiz.Position + Vector3.new(0, 5, 0)
		Sons.tocar("metal_acerto", de)
		Efeitos.projetil({
			dono = ctx.personagem,
			origem = de,
			direcao = ctx.mira() - de,
			velocidade = d.velocidadeSucata,
			alcance = d.alcance + 30,
			raio = 1.6,
			cor = METAL,
			tamanho = Vector3.new(3, 3, 3),
			aoAcertar = function(_, pos)
				Efeitos.explosao(pos, d.raioSucata, METAL, 0.35)
				Sons.tocar("explosao", pos, 0.7)
				for _, a in ipairs(Alvos.naEsfera(pos, d.raioSucata, ctx.personagem)) do
					Dano.aplicar(ctx.personagem, a, d.danoSucata, { distancia = true })
				end
			end,
		})
	end,
}

-- R: Campo magnético (especial): prende todos em volta e explode no fim -------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local fim = os.clock() + d.duracao
		Sons.tocar("portal", ctx.raiz)
		while os.clock() < fim and Alvos.vivo(ctx.personagem) do
			local centro = ctx.raiz.Position
			Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raio, ROXO, d.intervalo, 0.6)
			for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano, { distancia = true, semCombo = true })
				Status.aplicar(a, "lento", d.intervalo + 0.1, d.lento)
			end
			task.wait(d.intervalo)
		end
		if not Alvos.vivo(ctx.personagem) then
			return
		end
		local centro = ctx.raiz.Position
		Efeitos.explosao(centro, d.raio, ROXO, 0.5)
		Sons.tocar("explosao", centro)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.danoFinal)
			local r = Alvos.raiz(a)
			if r then
				local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
				local dir = if fora.Magnitude > 0.1 then fora.Unit else Vector3.zero
				Efeitos.impulso(a, dir * 60 + Vector3.new(0, 25, 0), 0.2)
			end
		end
	end,
}

return Kit
