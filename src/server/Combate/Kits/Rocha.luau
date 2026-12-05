--!strict
-- Rocha: soco de pedra, agarrar e arremessar e o Terremoto.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Comum = require(script.Parent.Comum)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local LARANJA = Color3.fromRGB(230, 140, 60)
local TERRA = Color3.fromRGB(150, 110, 75)

local Kit: Tipos.Kit = {}

local function noAr(m: Model): boolean
	local h = Alvos.humanoid(m)
	return h ~= nil and h.FloorMaterial == Enum.Material.Air and m:GetAttribute("Voando") ~= true
end

-- Q: Soco de pedra (toque) / Carregado (segurar: mais forte e lança) ----------------------

local function soco(ctx: Tipos.Ctx, dano: number, lancar: number?)
	local d = ctx.def
	local s = ctx.escala
	-- COMBO "AVALANCHE": ataque pesado (M2) e logo o soco: quem está no ar leva mais e vai ao chão
	if ctx.depois("Pesado", 1.5) then
		ctx.anunciar("AVALANCHE")
		local frente = ctx.frente()
		local cf = CFrame.lookAt(ctx.raiz.Position, ctx.raiz.Position + frente) * CFrame.new(0, 2, -5 * s)
		for _, a in ipairs(Alvos.naCaixa(cf, Vector3.new(8, 12, 9) * s, ctx.personagem)) do
			local mult = if noAr(a) then 1.5 else 1
			Dano.aplicar(ctx.personagem, a, dano * mult)
			Efeitos.impulso(a, frente * 20 + Vector3.new(0, -90, 0), 0.2)
			Status.aplicar(a, "atordoado", 0.6)
		end
		Efeitos.explosao(ctx.raiz.Position + frente * 5 * s, 5 * s, TERRA, 0.35)
		Sons.tocar("soco_pesado", ctx.raiz)
		return
	end
	Comum.golpeNaFrente(ctx, dano, Vector3.new(6, 6, 7) * s, d.empurrao, nil, lancar)
	Efeitos.explosao(ctx.raiz.Position + ctx.frente() * 4 * s, 2.5 * s, LARANJA, 0.2)
end

Kit.Q = {
	toque = function(ctx)
		soco(ctx, ctx.def.dano)
	end,
	segurarFim = function(ctx, tempo)
		local d = ctx.def
		local carga = math.clamp(tempo / d.segurarMax, 0, 1)
		soco(ctx, d.dano + d.danoExtra * carga, if carga >= 0.99 then 55 else nil)
	end,
}

-- E: Agarrar e arremessar (toque) / Longe (segurar) ------------------------------------------

local function arremessar(ctx: Tipos.Ctx, dano: number, forca: number)
	local d = ctx.def
	local s = ctx.escala
	local frente = ctx.frente()
	local cf = CFrame.lookAt(ctx.raiz.Position, ctx.raiz.Position + frente) * CFrame.new(0, 0, -4 * s)
	local pegos = Alvos.naCaixa(cf, Vector3.new(6, 7, 6) * s, ctx.personagem)
	if #pegos == 0 then
		Sons.tocar("golpe_ar", ctx.raiz)
		return
	end
	local alvo = pegos[1]
	-- COMBO "ARREMESSO DE ROCHA": socou (Q) e arremessou: explode onde ele cair
	local explode = ctx.depois("Q", 1.5)
	if explode then
		ctx.anunciar("ARREMESSO DE ROCHA")
	end
	Status.aplicar(alvo, "atordoado", 0.5)
	Sons.tocar("soco_pesado", ctx.raiz)
	Dano.aplicar(ctx.personagem, alvo, dano)
	Efeitos.impulso(alvo, frente * forca + Vector3.new(0, forca * 0.45, 0), 0.25)
	if explode then
		task.delay(0.35, function()
			local inicio = os.clock()
			while noAr(alvo) and os.clock() - inicio < 2 do
				task.wait(0.05)
			end
			local r = Alvos.raiz(alvo)
			if not r or not Alvos.vivo(ctx.personagem) then
				return
			end
			local pos = r.Position
			Efeitos.explosao(pos, d.raioQueda, TERRA, 0.4)
			Sons.tocar("explosao", pos, 0.7)
			for _, a in ipairs(Alvos.naEsfera(pos, d.raioQueda, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.danoQueda)
			end
		end)
	end
end

Kit.E = {
	toque = function(ctx)
		arremessar(ctx, ctx.def.dano, ctx.def.forca)
	end,
	segurarFim = function(ctx)
		arremessar(ctx, ctx.def.danoLonge, ctx.def.forcaLonge)
	end,
}

-- R: Terremoto (especial): três ondas de choque cada vez mais largas -----------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local centro = ctx.raiz.Position - Vector3.new(0, 2.5, 0)
		local jaAtingidos: { [Model]: boolean } = {}
		for i, raio in ipairs(d.aneis) do
			if not Alvos.vivo(ctx.personagem) then
				break
			end
			Sons.tocar("explosao", centro, 0.8)
			Efeitos.circulo(centro, raio, TERRA, 0.5, 0.2)
			Efeitos.explosao(centro, raio * 0.4, LARANJA, 0.3)
			local anterior = d.aneis[i - 1] or 0
			for _, a in ipairs(Alvos.naEsfera(centro, raio, ctx.personagem)) do
				local r = Alvos.raiz(a)
				-- cada onda acerta só quem está no anel dela, uma vez
				if r and not jaAtingidos[a] and (r.Position - centro).Magnitude >= anterior - 1 then
					jaAtingidos[a] = true
					Dano.aplicar(ctx.personagem, a, d.dano)
					Status.aplicar(a, "atordoado", d.atordoa)
					Efeitos.impulso(a, Vector3.new(0, 35, 0), 0.2)
				end
			end
			task.wait(0.35)
		end
	end,
}

return Kit
