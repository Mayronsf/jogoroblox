--!strict
-- Saltador Azul: teleportes com fumaça, golpe pelas costas e o Multi-teleporte.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local AZUL = Color3.fromRGB(40, 70, 200)
local FUMACA = Color3.fromRGB(70, 40, 110)

local Kit: Tipos.Kit = {}

-- fumaça que machuca quem está perto (na saída e na chegada)
local function fumaca(ctx: Tipos.Ctx, pos: Vector3)
	local d = ctx.def
	Efeitos.explosao(pos, 3.5, FUMACA, 0.4)
	for _, a in ipairs(Alvos.naEsfera(pos, d.raio or 5, ctx.personagem)) do
		Dano.aplicar(ctx.personagem, a, d.dano or 10, { semCombo = true })
	end
end

-- Q: Teleporte (toque) / Teleporte longo (segurar) ----------------------------------------

local function teleporte(ctx: Tipos.Ctx, alcance: number)
	local d = ctx.def
	local inicio = ctx.raiz.Position
	local destino = Efeitos.destinoSeguro(ctx.personagem, inicio, ctx.mira(), alcance)
	Sons.tocar("teleporte", inicio)
	fumaca(ctx, inicio)
	Efeitos.teleportar(ctx.personagem, destino, destino + ctx.frente() * 10)
	fumaca(ctx, destino)
	-- COMBO "FUGA": acabou de bater pelas costas e já sumiu
	if ctx.depois("E", 1.5) then
		ctx.anunciar("FUGA")
		Dano.escudo(ctx.personagem, 50, 3, AZUL)
	end
	local _ = d
end

Kit.Q = {
	toque = function(ctx)
		teleporte(ctx, ctx.def.alcance)
	end,
	segurarFim = function(ctx)
		teleporte(ctx, ctx.def.alcanceLongo)
	end,
}

-- E: Atrás do alvo (toque) / Levar aliado (segurar) ---------------------------------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		local inicio = ctx.raiz.Position
		local atras = r.Position - r.CFrame.LookVector * 4
		local destino = Efeitos.destinoSeguro(ctx.personagem, r.Position, atras, 6)
		Sons.tocar("teleporte", inicio)
		Efeitos.explosao(inicio, 3, FUMACA, 0.3)
		Efeitos.teleportar(ctx.personagem, destino, r.Position)
		Efeitos.explosao(destino, 3, FUMACA, 0.3)
		local mult = 1
		-- COMBO "PISCADA": teleportou e logo apareceu nas costas
		if ctx.depois("Q", 1.5) then
			ctx.anunciar("PISCADA")
			mult = 1.5
		end
		Sons.tocar("soco_pesado", r.Position)
		Dano.aplicar(ctx.personagem, alvo, d.dano * mult, { quebraGuarda = true })
		Status.aplicar(alvo, "atordoado", d.atordoa)
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local aliado = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcanceAliado, ctx.personagem, "aliados")
		if not aliado or aliado == ctx.personagem then
			return
		end
		-- vai até o aliado e volta trazendo ele para o lado
		local r = Alvos.raiz(aliado) :: BasePart
		local de = r.Position
		local volta = ctx.raiz.Position + ctx.frente() * 4
		Sons.tocar("teleporte", de)
		Efeitos.explosao(de, 3, FUMACA, 0.3)
		Efeitos.teleportar(aliado, Efeitos.destinoSeguro(aliado, ctx.raiz.Position, volta, 8), volta + ctx.frente() * 10)
		Efeitos.explosao(volta, 3, FUMACA, 0.3)
		Dano.escudo(aliado, d.escudoAliado, 3, AZUL)
	end,
}

-- R: Multi-teleporte (especial): pula de inimigo em inimigo batendo ------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local origem = ctx.raiz.Position
		local ultimo: Model? = nil
		for _ = 1, d.saltos do
			if not Alvos.vivo(ctx.personagem) then
				return
			end
			-- o inimigo mais perto que não foi o último
			local alvo: Model? = nil
			local melhor = d.alcance
			for _, m in ipairs(Alvos.naEsfera(ctx.raiz.Position, d.alcance, ctx.personagem)) do
				local r = Alvos.raiz(m)
				local dist = if r then (r.Position - ctx.raiz.Position).Magnitude else math.huge
				if r and m ~= ultimo and dist < melhor then
					alvo, melhor = m, dist
				end
			end
			alvo = alvo or ultimo
			if not alvo or not Alvos.vivo(alvo) then
				break
			end
			local r = Alvos.raiz(alvo) :: BasePart
			local ang = math.random() * math.pi * 2
			local perto = r.Position + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 4
			local destino = Efeitos.destinoSeguro(ctx.personagem, r.Position, perto, 6)
			Efeitos.explosao(ctx.raiz.Position, 2.5, FUMACA, 0.25)
			Efeitos.teleportar(ctx.personagem, destino, r.Position)
			Sons.tocar("teleporte", destino, 0.6)
			Dano.aplicar(ctx.personagem, alvo, d.dano)
			ultimo = alvo
			task.wait(d.intervalo)
		end
		if Alvos.vivo(ctx.personagem) then
			Efeitos.explosao(ctx.raiz.Position, 3, FUMACA, 0.3)
			Efeitos.teleportar(ctx.personagem, origem)
		end
	end,
}

return Kit
