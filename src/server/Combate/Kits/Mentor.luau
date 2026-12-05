--!strict
-- Mentor Mental: onda mental em cone, ligação que deixa o alvo mais frágil e a Paralisia.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local ROXO = Color3.fromRGB(190, 120, 255)

local Kit: Tipos.Kit = {}

local function ligado(m: Model): boolean
	return Status.tem(m, "marcado")
end

-- Q: Onda mental (toque: cone curto) / Cone longo (segurar) -------------------------------

local function onda(ctx: Tipos.Ctx, dano: number, largura: number, alcance: number, longo: boolean)
	local d = ctx.def
	local frente = ctx.frente()
	-- COMBO "SOBRECARGA": acabou de ligar alguém
	local sobrecarga = ctx.depois("E", 3)
	local cf = CFrame.lookAt(ctx.raiz.Position, ctx.raiz.Position + frente) * CFrame.new(0, 0, -alcance / 2)
	Sons.tocar("unifeixe", ctx.raiz, 0.5)
	Efeitos.corte(cf, Vector3.new(largura, 5, alcance), ROXO)
	for _, a in ipairs(Alvos.naCaixa(cf, Vector3.new(largura, 8, alcance), ctx.personagem)) do
		local mult = 1
		if sobrecarga and ligado(a) then
			ctx.anunciar("SOBRECARGA")
			mult = 1.6
		end
		Dano.aplicar(ctx.personagem, a, dano * mult, { distancia = true })
		if longo then
			Status.aplicar(a, "atordoado", d.atordoa)
		else
			Status.aplicar(a, "lento", 1.5, d.lento)
		end
		ctx.estado.dados.ultimoOnda = a
	end
end

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		onda(ctx, d.dano, d.largura, d.alcance, false)
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		onda(ctx, d.danoLongo, d.larguraLonga, d.alcanceLongo, true)
	end,
}

-- E: Ligação (toque: um alvo) / Ligar todos (segurar: todos em volta) ---------------------

local function ligar(ctx: Tipos.Ctx, alvo: Model)
	local d = ctx.def
	local r = Alvos.raiz(alvo)
	if not r then
		return
	end
	Efeitos.feixe(ctx.peito(), r.Position, ROXO, 0.25, 0.5)
	Efeitos.circulo(r.Position - Vector3.new(0, 2.5, 0), 3, ROXO, d.duracao, 0.6)
	Status.aplicar(alvo, "marcado", d.duracao, d.mult)
end

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
		Sons.tocar("portal", ctx.raiz, 0.5)
		if not alvo then
			return
		end
		ligar(ctx, alvo)
		-- COMBO "ECO MENTAL": a onda acabou de passar: a ligação pula para o mais perto
		if ctx.depois("Q", 2) then
			local r = Alvos.raiz(alvo) :: BasePart
			local outro: Model? = nil
			local melhor = 20
			for _, m in ipairs(Alvos.naEsfera(r.Position, 20, ctx.personagem)) do
				local rm = Alvos.raiz(m)
				if rm and m ~= alvo and (rm.Position - r.Position).Magnitude < melhor then
					outro, melhor = m, (rm.Position - r.Position).Magnitude
				end
			end
			ctx.anunciar("ECO MENTAL")
			if outro then
				ligar(ctx, outro)
			end
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		Sons.tocar("portal", ctx.raiz)
		Efeitos.circulo(ctx.raiz.Position - Vector3.new(0, 2.5, 0), d.raioTodos, ROXO, 0.5, 0.4)
		for _, a in ipairs(Alvos.naEsfera(ctx.raiz.Position, d.raioTodos, ctx.personagem)) do
			ligar(ctx, a)
		end
	end,
}

-- R: Paralisia (especial): todo mundo em volta fica parado -------------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local centro = ctx.raiz.Position
		Sons.tocar("explosao", centro, 0.6)
		Efeitos.explosao(centro, d.raio, ROXO, 0.6)
		Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raio, ROXO, d.atordoa, 0.5)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.dano)
			Status.aplicar(a, "atordoado", d.atordoa)
		end
	end,
}

return Kit
