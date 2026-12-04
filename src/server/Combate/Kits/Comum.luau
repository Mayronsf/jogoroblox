--!strict
-- Golpes que todo personagem tem: combo do clique, clique carregado e esquiva.
-- Os kits de cada personagem podem substituir qualquer um deles.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local Comum = {}

local COR_CORTE = Color3.fromRGB(255, 250, 230)

-- Acerta quem estiver numa caixa na frente do personagem.
function Comum.golpeNaFrente(
	ctx: Tipos.Ctx,
	dano: number,
	tamanho: Vector3,
	empurrao: number?,
	opcoes: Dano.Opcoes?,
	lancar: number?
): { Model }
	local s = ctx.escala
	local frente = ctx.frente()
	local base = ctx.raiz.Position
	local cf = CFrame.lookAt(base, base + frente) * CFrame.new(0, 0, -(tamanho.Z / 2 + 0.5 * s))
	local atingidos = Alvos.naCaixa(cf, tamanho, ctx.personagem)
	Sons.tocar(if ctx.id == "Tita" then "espada" else "golpe_ar", ctx.raiz)
	for _, alvo in ipairs(atingidos) do
		Dano.aplicar(ctx.personagem, alvo, dano, opcoes)
		local r = Alvos.raiz(alvo)
		if r then
			local metal = alvo:GetAttribute("Boneco") == true
			Sons.tocar(if metal then "metal_acerto" elseif dano >= 30 then "soco_pesado" else "soco", r.Position)
		end
		if lancar and lancar > 0 then
			-- joga para cima (abre o combo no ar)
			Efeitos.impulso(alvo, frente * 8 + Vector3.new(0, lancar, 0), 0.2)
		elseif empurrao and empurrao > 0 then
			Efeitos.impulso(alvo, frente * empurrao + Vector3.new(0, empurrao * 0.35, 0), 0.18)
		end
	end
	Efeitos.corte(cf, tamanho, COR_CORTE)
	return atingidos
end

local function virarParaMira(ctx: Tipos.Ctx)
	local frente = ctx.frente()
	if ctx.personagem:GetAttribute("Voando") ~= true then
		local p = ctx.raiz.Position
		ctx.raiz.CFrame = CFrame.lookAt(p, p + frente)
	end
end

local Kit: Tipos.Kit = {}

Kit.Clique = {
	-- combo de 3 golpes; o terceiro é mais forte e empurra
	toque = function(ctx)
		local combo = Balanceamento.combo(ctx.id)
		local agora = os.clock()
		if agora - ctx.estado.ultimoClique > Balanceamento.COMBO_RESET then
			ctx.estado.combo = 0
		end
		ctx.estado.combo = ctx.estado.combo % #combo + 1
		ctx.estado.ultimoClique = agora
		local i = ctx.estado.combo
		virarParaMira(ctx)
		task.wait(0.1)
		if not Alvos.vivo(ctx.personagem) then
			return
		end
		local s = ctx.escala
		local final = i == #combo
		Comum.golpeNaFrente(ctx, combo[i], Vector3.new(6, 7, 6) * s, if final then 35 else 8)
	end,

	-- segurou o clique: golpe carregado ao soltar
	segurarInicio = function(ctx)
		ctx.personagem:SetAttribute("Carregando", true)
	end,
	segurarFim = function(ctx, tempo)
		ctx.personagem:SetAttribute("Carregando", nil)
		if not Alvos.vivo(ctx.personagem) then
			return
		end
		virarParaMira(ctx)
		local forca = math.clamp(tempo / 1.0, 0.5, 1)
		local dano = Balanceamento.carregado(ctx.id) * forca
		local s = ctx.escala
		Comum.golpeNaFrente(ctx, dano, Vector3.new(8, 8, 8) * s, 70 * forca)
		Efeitos.explosao(ctx.raiz.Position + ctx.frente() * 5 * s, 4 * s, Color3.fromRGB(255, 220, 150))
	end,
}

-- M2: golpe pesado. Demora um pouco, lança o alvo para cima e quebra a guarda.
Kit.Pesado = {
	toque = function(ctx)
		local P = Balanceamento.PESADO
		virarParaMira(ctx)
		ctx.personagem:SetAttribute("Carregando", true)
		Sons.tocar("golpe_ar", ctx.raiz, 0.8)
		task.wait(P.preparo)
		ctx.personagem:SetAttribute("Carregando", nil)
		if not Alvos.vivo(ctx.personagem) then
			return
		end
		virarParaMira(ctx)
		local s = ctx.escala
		local dano = Balanceamento.carregado(ctx.id) * P.multDano
		Comum.golpeNaFrente(ctx, dano, Vector3.new(7, 8, 7) * s, 0, { quebraGuarda = true }, P.lancar)
		Efeitos.explosao(ctx.raiz.Position + ctx.frente() * 4 * s, 3 * s, Color3.fromRGB(255, 160, 80))
	end,
}

-- A esquiva dos heróis acontece no cliente (para não ter atraso); aqui só conta a recarga.
Kit.Shift = {
	toque = function(_ctx) end,
}

Comum.Kit = Kit

return Comum
