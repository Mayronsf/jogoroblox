--!strict
-- Fúria Esmeralda (Tanque): pancada, onda de choque, saltos que racham o chão e a Fúria.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Comum = require(script.Parent.Comum)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local VERDE = Color3.fromRGB(70, 200, 90)
local TERRA = Color3.fromRGB(130, 105, 70)

local Kit: Tipos.Kit = {}

-- impacto no chão: dano em área e joga para fora
local function impacto(ctx: Tipos.Ctx, centro: Vector3, raio: number, dano: number, forca: number)
	Efeitos.explosao(centro, raio, TERRA, 0.4)
	Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), raio, VERDE, 0.4, 0.4)
	Sons.tocar("soco_pesado", centro)
	local atingidos = Alvos.naEsfera(centro, raio, ctx.personagem)
	for _, a in ipairs(atingidos) do
		Dano.aplicar(ctx.personagem, a, dano)
		local r = Alvos.raiz(a)
		if r then
			local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
			local dir = if fora.Magnitude > 0.1 then fora.Unit else ctx.frente()
			Efeitos.impulso(a, dir * forca + Vector3.new(0, 30, 0), 0.2)
		end
	end
	return atingidos
end

-- Q: Pancada (toque) / Onda de choque (segurar: soco no chão) -----------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		local atordoa = 0
		-- COMBO "ESMAGA": esquivou e já socou
		if ctx.depois("Shift", 1.2) then
			ctx.anunciar("ESMAGA")
			atordoa = 1
		end
		local atingidos =
			Comum.golpeNaFrente(ctx, d.dano, Vector3.new(8, 7, 7) * ctx.escala, d.empurrao, { quebraGuarda = true })
		for _, a in ipairs(atingidos) do
			if atordoa > 0 then
				Status.aplicar(a, "atordoado", atordoa)
			end
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local raio = d.raioOnda
		-- COMBO "TERREMOTO": acabou de cair do salto
		if ctx.depois("E", 4) then
			ctx.anunciar("TERREMOTO")
			raio *= 1.5
		end
		for _, a in ipairs(impacto(ctx, ctx.raiz.Position, raio, d.danoOnda, 45)) do
			Status.aplicar(a, "lento", 2, d.lento)
		end
	end,
}

-- E: Salto (toque) / Salto altíssimo (segurar) ---------------------------------------------

local function salto(ctx: Tipos.Ctx, frente: number, alto: number, tempo: number, raio: number, dano: number, atordoa: number)
	local dir = (ctx.mira() - ctx.raiz.Position) * Vector3.new(1, 0, 1)
	dir = if dir.Magnitude > 0.1 then dir.Unit else ctx.frente()
	Sons.tocar("golpe_ar", ctx.raiz)
	Efeitos.explosao(ctx.raiz.Position, 3, TERRA, 0.3)
	Efeitos.impulso(ctx.personagem, dir * frente + Vector3.new(0, alto, 0), 0.25)
	task.wait(tempo)
	if not Alvos.vivo(ctx.personagem) then
		return
	end
	-- desce rápido (impulso curto para não atravessar o chão)
	Efeitos.impulso(ctx.personagem, Vector3.new(0, -60, 0), 0.1)
	task.wait(0.2)
	for _, a in ipairs(impacto(ctx, ctx.raiz.Position, raio, dano, 40)) do
		if atordoa > 0 then
			Status.aplicar(a, "atordoado", atordoa)
		end
	end
end

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		salto(ctx, 55, 60, 0.6, d.raio, d.dano, 0)
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		salto(ctx, 70, 110, 1.0, d.raioAlto, d.danoAlto, d.atordoa)
	end,
}

-- R: Fúria (especial): mais resistente e mais rápido, racha o chão em volta --------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local c = ctx.personagem
		local base = c:GetAttribute("VelocidadeBase")
		local velBase = if typeof(base) == "number" then base else 14
		c:SetAttribute("VelocidadeBase", velBase * d.velocidade)
		Status.recalcular(c)
		Sons.tocar("explosao", ctx.raiz)
		Efeitos.explosao(ctx.raiz.Position, 8, VERDE, 0.5)
		local fim = os.clock() + d.duracao
		while os.clock() < fim and Alvos.vivo(c) do
			Dano.reducao(c, d.reducao, d.intervalo + 0.1)
			impacto(ctx, ctx.raiz.Position, d.raio, d.dano, 25)
			task.wait(d.intervalo)
		end
		if c.Parent then
			c:SetAttribute("VelocidadeBase", velBase)
			Status.recalcular(c)
		end
	end,
}

return Kit
