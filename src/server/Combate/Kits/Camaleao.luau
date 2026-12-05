--!strict
-- Camaleão: some no ambiente, se passa por inimigo, copia o Q de outro herói e o Golpe surpresa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Visual = require(script.Parent.Visual)
local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))

local VERDE = Color3.fromRGB(80, 200, 90)

local Kit: Tipos.Kit = {}

-- disfarce de inimigo: troca o lado por um tempo (os inimigos não conseguem acertar)
local function tirarDisfarce(ctx: Tipos.Ctx)
	local dados = ctx.estado.dados
	if dados.ladoOriginal then
		ctx.personagem:SetAttribute("Lado", dados.ladoOriginal)
		dados.ladoOriginal = nil
	end
	if Visual.sumido(ctx.personagem) then
		Visual.voltar(ctx.personagem)
	end
end

-- bônus de quem ataca saindo do disfarce
local function bonusDisfarce(ctx: Tipos.Ctx): number
	local disfarcado = Visual.sumido(ctx.personagem) or ctx.estado.dados.ladoOriginal ~= nil
	tirarDisfarce(ctx)
	return if disfarcado then Balanceamento.KITS.Camaleao.Q.bonus else 1
end

-- Q: Disfarce (toque: some) / Disfarce de inimigo (segurar) -------------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		local dur = d.duracao
		-- COMBO "TROCA DE PELE": acabou de copiar um golpe
		if ctx.depois("E", 2) then
			ctx.anunciar("TROCA DE PELE")
			dur *= 2
		end
		Sons.tocar("teleporte", ctx.raiz, 0.4)
		Efeitos.explosao(ctx.raiz.Position, 3, VERDE, 0.3)
		Visual.sumir(ctx.personagem, dur, 0.9)
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local dados = ctx.estado.dados
		local lado = ctx.personagem:GetAttribute("Lado")
		if dados.ladoOriginal == nil and typeof(lado) == "string" then
			dados.ladoOriginal = lado
			ctx.personagem:SetAttribute("Lado", if lado == "Vilao" then "Heroi" else "Vilao")
		end
		Sons.tocar("teleporte", ctx.raiz, 0.4)
		Efeitos.explosao(ctx.raiz.Position, 3, VERDE, 0.3)
		Visual.sumir(ctx.personagem, d.duracaoInimigo, 0.5)
		local personagem = ctx.personagem
		task.delay(d.duracaoInimigo, function()
			if dados.ladoOriginal and personagem.Parent then
				personagem:SetAttribute("Lado", dados.ladoOriginal)
				dados.ladoOriginal = nil
			end
		end)
	end,
}

-- E: Copiar Q (o Q de quem estiver na mira; sem Q, um tiro de energia) --------------------

local function tiroPadrao(ctx: Tipos.Ctx, mult: number)
	local d = ctx.def
	local de = ctx.mao()
	local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcance, 0.9)
	Efeitos.feixe(de, fim, VERDE, 0.6, 0.25)
	Sons.tocar("tiro_energia", de)
	if alvo then
		Dano.aplicar(ctx.personagem, alvo, d.danoPadrao * mult, { distancia = true })
	end
end

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local mult = bonusDisfarce(ctx)
		-- COMBO "EMBOSCADA": sai do disfarce copiando
		if mult > 1 and ctx.depois("Q", 5) then
			ctx.anunciar("EMBOSCADA")
		end
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem, "todos")
		if alvo == ctx.personagem then
			alvo = nil
		end
		local id = if alvo then alvo:GetAttribute("PersonagemId") else nil
		local kits = script.Parent
		local modulo = if typeof(id) == "string" and id ~= "Camaleao" then kits:FindFirstChild(id) else nil
		local defQ = if typeof(id) == "string" then (Balanceamento.KITS :: any)[id] else nil
		defQ = defQ and defQ.Q
		if not (modulo and modulo:IsA("ModuleScript") and defQ) then
			tiroPadrao(ctx, mult)
			return
		end
		local ok, kit = pcall(require, modulo)
		local acao = if ok and kit then kit.Q else nil
		if not acao then
			tiroPadrao(ctx, mult)
			return
		end
		-- o golpe copiado usa os números do dono, com o bônus do disfarce
		local def = table.clone(defQ)
		for k, v in pairs(def) do
			if typeof(v) == "number" and string.find(string.lower(k), "dano", 1, true) then
				def[k] = v * mult
			end
		end
		local copia = table.clone(ctx) :: any
		copia.def = def
		copia.tecla = "Q"
		Efeitos.feixe(ctx.peito(), (Alvos.raiz(alvo :: Model) :: BasePart).Position, VERDE, 0.2, 0.3)
		ctx.anunciar("COPIOU " .. string.upper(tostring(id)))
		if acao.toque then
			acao.toque(copia)
		elseif acao.segurarFim then
			acao.segurarFim(copia, def.segurarMax or 1)
		end
	end,
}

-- R: Golpe surpresa (especial): aparece nas costas do inimigo mais perto -----------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local mult = bonusDisfarce(ctx)
		local alvo: Model? = nil
		local melhor = d.alcance
		for _, m in ipairs(Alvos.naEsfera(ctx.raiz.Position, d.alcance, ctx.personagem)) do
			local r = Alvos.raiz(m)
			if r and (r.Position - ctx.raiz.Position).Magnitude < melhor then
				alvo, melhor = m, (r.Position - ctx.raiz.Position).Magnitude
			end
		end
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		local destino = Efeitos.destinoSeguro(ctx.personagem, r.Position, r.Position - r.CFrame.LookVector * 4, 6)
		Efeitos.teleportar(ctx.personagem, destino, r.Position)
		Sons.tocar("soco_pesado", r.Position)
		Efeitos.explosao(r.Position, 4, VERDE, 0.3)
		Dano.aplicar(ctx.personagem, alvo, d.dano * mult, { quebraGuarda = true })
		Status.aplicar(alvo, "atordoado", d.atordoa)
		Visual.sumir(ctx.personagem, d.disfarce, 0.9)
	end,
}

return Kit
