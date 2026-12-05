--!strict
-- Automato: feixe da gema na testa, fica intangível e a Queda Densa.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local AMARELO = Color3.fromRGB(255, 220, 90)
local VERDE = Color3.fromRGB(90, 230, 140)

local Kit: Tipos.Kit = {}

local function testa(ctx: Tipos.Ctx): Vector3
	local cabeca = ctx.personagem:FindFirstChild("Head") :: BasePart?
	return if cabeca then cabeca.Position + cabeca.CFrame.LookVector * 0.6 else ctx.peito()
end

local function intangivel(m: Model): boolean
	local ate = m:GetAttribute("FantasmaAte")
	return typeof(ate) == "number" and ate > os.clock()
end

-- Deixa o corpo meio transparente enquanto está intangível.
local function fantasma(ctx: Tipos.Ctx, duracao: number)
	local ate = os.clock() + duracao
	ctx.personagem:SetAttribute("FantasmaAte", ate)
	local partes: { BasePart } = {}
	for _, p in ipairs(ctx.personagem:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 0.5 and p.Name ~= "HumanoidRootPart" then
			p.Transparency = 0.6
			table.insert(partes, p)
		end
	end
	task.delay(duracao, function()
		if ctx.personagem:GetAttribute("FantasmaAte") ~= ate then
			return
		end
		for _, p in ipairs(partes) do
			if p.Parent then
				p.Transparency = 0
			end
		end
	end)
end

-- Q: Feixe da gema (toque) / Feixe contínuo (segurar) -------------------------------------

Kit.Q = {
	toque = function(ctx)
		local d = ctx.def
		local de = testa(ctx)
		Sons.tocar("tiro_energia", de)
		-- COMBO "FEIXE FANTASMA": atirou ainda intangível: atravessa todos na linha
		if ctx.depois("E", 2.5) and intangivel(ctx.personagem) then
			ctx.anunciar("FEIXE FANTASMA")
			local dir = (ctx.mira() - de).Unit
			local fim = de + dir * d.alcance
			Efeitos.feixe(de, fim, VERDE, 0.9, 0.35)
			for _, a in ipairs(Alvos.naLinha(de, fim, 2, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, a, d.dano * 1.2, { distancia = true })
			end
			return
		end
		local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcance, 0.8)
		Efeitos.feixe(de, fim, AMARELO, 0.7, 0.3)
		Efeitos.explosao(fim, 2, AMARELO, 0.2)
		if alvo then
			Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
		end
	end,

	segurarInicio = function(ctx)
		local d = ctx.def
		local feixe = Efeitos.feixeVivo(AMARELO, 1.1)
		local pararSom = Sons.loop("raio_loop", ctx.raiz)
		local proximo = 0
		while ctx.segurando() and Alvos.vivo(ctx.personagem) do
			local de = testa(ctx)
			local alvo, fim = Efeitos.raio(ctx.personagem, de, ctx.mira(), d.alcance, 0.8)
			feixe.mover(de, fim)
			local t = os.clock()
			if t >= proximo then
				proximo = t + d.intervaloFeixe
				if alvo then
					Dano.aplicar(ctx.personagem, alvo, d.danoFeixe, { distancia = true, semCombo = true })
				end
				Efeitos.explosao(fim, 1.3, AMARELO, 0.12)
			end
			task.wait(0.05)
		end
		feixe.apagar()
		pararSom()
	end,
}

-- E: Intangível (toque) / Desarmar (segurar: atravessa o alvo e o atordoa) ----------------

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local duracao = d.duracao
		-- COMBO "PASSO FANTASMA": esquivou e ficou intangível
		if ctx.depois("Shift", 1.2) then
			ctx.anunciar("PASSO FANTASMA")
			duracao *= 2
			Dano.curarAos(ctx.personagem, 30)
		end
		Sons.tocar("teleporte", ctx.raiz, 0.6)
		Dano.reducao(ctx.personagem, d.reducao, duracao)
		fantasma(ctx, duracao)
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcanceDesarmar, ctx.personagem)
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		-- atravessa o alvo e para do outro lado
		local dir = (r.Position - ctx.raiz.Position) * Vector3.new(1, 0, 1)
		dir = if dir.Magnitude > 0.1 then dir.Unit else ctx.frente()
		local inicio = ctx.raiz.Position
		local fim = Efeitos.destinoSeguro(ctx.personagem, inicio, r.Position + dir * 4, d.alcanceDesarmar + 5)
		fantasma(ctx, 0.6)
		Efeitos.teleportar(ctx.personagem, fim, fim + dir * 10)
		Efeitos.feixe(inicio, fim, VERDE, 0.6, 0.3)
		Sons.tocar("teleporte", fim)
		Dano.aplicar(ctx.personagem, alvo, d.danoDesarmar)
		Status.aplicar(alvo, "atordoado", d.atordoa)
	end,
}

-- R: Queda Densa (especial): fica pesado e cai em cima de todos ----------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local voando = ctx.personagem:GetAttribute("Voando") == true
		if not voando then
			Efeitos.impulso(ctx.personagem, Vector3.new(0, 75, 0), 0.3)
			task.wait(0.5)
		end
		-- desce com força até o chão (no máximo 2,5 s)
		if not voando then
			Efeitos.impulso(ctx.personagem, Vector3.new(0, -90, 0), 0.12)
		end
		local inicio = os.clock()
		while
			not voando
			and ctx.humanoid.FloorMaterial == Enum.Material.Air
			and os.clock() - inicio < 2.5
			and Alvos.vivo(ctx.personagem)
		do
			task.wait(0.05)
		end
		if not Alvos.vivo(ctx.personagem) then
			return
		end
		local pos = ctx.raiz.Position - Vector3.new(0, 2.5, 0)
		Sons.tocar("explosao", pos)
		Efeitos.explosao(pos, d.raio, AMARELO, 0.5)
		Efeitos.circulo(pos, d.raio, VERDE, 0.8, 0.3)
		for _, a in ipairs(Alvos.naEsfera(pos, d.raio, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.dano)
			Status.aplicar(a, "atordoado", d.atordoa)
		end
	end,
}

return Kit
