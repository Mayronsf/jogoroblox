--!strict
-- Titã Eterno: espada de lâmina dupla, investida e as joias da manopla.
-- Começa com Força (Q), Vazio (E), Ilusão (R) e Espírito (C).
-- Era (V) e Pensamento (G) chegam na etapa das joias (pegar do portador derrotado).

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local ROXO = Color3.fromRGB(150, 70, 255)
local AZUL = Color3.fromRGB(70, 150, 255)
local VERMELHO = Color3.fromRGB(235, 50, 60)
local LARANJA = Color3.fromRGB(255, 150, 40)
local DOURADO = Color3.fromRGB(255, 205, 90)

local VERDE = Color3.fromRGB(60, 220, 110)
local AMARELO = Color3.fromRGB(255, 220, 60)

local Kit: Tipos.Kit = {}

-- Clique segurado: giro da lâmina dupla --------------------------------------------

Kit.Clique = {
	segurarInicio = function(ctx)
		local dano = 25
		local raio = 9 * ctx.escala / 1.5
		while ctx.segurando() do
			local centro = ctx.raiz.Position
			for _, alvo in ipairs(Alvos.naEsfera(centro, raio, ctx.personagem)) do
				Dano.aplicar(ctx.personagem, alvo, dano)
				local r = Alvos.raiz(alvo)
				if r then
					local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
					if fora.Magnitude > 0.1 then
						Efeitos.impulso(alvo, fora.Unit * 25 + Vector3.new(0, 8, 0), 0.15)
					end
				end
			end
			Efeitos.circulo(centro - Vector3.new(0, 2, 0), raio, DOURADO, 0.3, 0.5)
			task.wait(0.4)
		end
	end,
	segurarFim = function(_ctx) end,
}

-- Shift: investida com o ombro ----------------------------------------------------------

Kit.Shift = {
	toque = function(ctx)
		local d = ctx.def
		local frente = ctx.frente()
		Efeitos.impulso(ctx.personagem, frente * d.velocidade, d.duracao)
		Sons.tocar("missil", ctx.raiz, 0.8)
		local atingidos: { [Model]: boolean } = {}
		local fim = os.clock() + d.duracao + 0.1
		while os.clock() < fim and Alvos.vivo(ctx.personagem) do
			for _, alvo in ipairs(Alvos.naEsfera(ctx.raiz.Position + frente * 2, 4.5 * ctx.escala / 1.5, ctx.personagem)) do
				if not atingidos[alvo] then
					atingidos[alvo] = true
					Dano.aplicar(ctx.personagem, alvo, d.dano)
					Sons.tocar("soco_pesado", ctx.raiz.Position)
					Efeitos.impulso(alvo, frente * 55 + Vector3.new(0, 22, 0), 0.2)
					Efeitos.explosao(ctx.raiz.Position + frente * 3, 3, DOURADO, 0.25)
				end
			end
			task.wait(0.05)
		end
	end,
}

-- Q: Joia da Força --------------------------------------------------------------------

Kit.Q = {
	-- soco que explode na frente
	toque = function(ctx)
		local d = ctx.def
		-- COMBO "ESMAGAR": investida (Shift) e Força (Q) logo depois: área maior, mais dano, atordoa
		local esmagar = ctx.depois("Shift", 1.5)
		if esmagar then
			ctx.anunciar("ESMAGAR")
		end
		local raio = d.raio * (if esmagar then 1.6 else 1)
		local dano = d.dano * (if esmagar then 1.3 else 1)
		local centro = ctx.raiz.Position + ctx.frente() * 5
		task.wait(0.15)
		Efeitos.explosao(centro, raio, ROXO, 0.4)
		Sons.tocar("soco_pesado", centro)
		Sons.tocar("explosao", centro, 0.7)
		for _, alvo in ipairs(Alvos.naEsfera(centro, raio, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, alvo, dano)
			if esmagar then
				Status.aplicar(alvo, "atordoado", 0.6)
			end
			local r = Alvos.raiz(alvo)
			if r then
				local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
				local dir = if fora.Magnitude > 0.1 then fora.Unit else ctx.frente()
				Efeitos.impulso(alvo, dir * 60 + Vector3.new(0, 30, 0), 0.2)
			end
		end
	end,

	-- segurou: onda de força que corre pelo chão em linha reta
	segurarInicio = function(ctx)
		while ctx.segurando() do
			Efeitos.explosao(ctx.mao(), 1.5, ROXO, 0.2)
			task.wait(0.2)
		end
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		local frente = ctx.frente()
		local pos = ctx.raiz.Position - Vector3.new(0, 1.5, 0)
		local atingidos: { [Model]: boolean } = {}
		local andado = 0
		Sons.tocar("explosao", ctx.raiz.Position)
		while andado < d.alcanceOnda do
			pos += frente * 4
			andado += 4
			Efeitos.explosao(pos, 3.5, ROXO, 0.3)
			for _, alvo in ipairs(Alvos.naEsfera(pos, 5, ctx.personagem)) do
				if not atingidos[alvo] then
					atingidos[alvo] = true
					Dano.aplicar(ctx.personagem, alvo, d.danoOnda)
					Efeitos.impulso(alvo, Vector3.new(0, 45, 0) + frente * 15, 0.2)
				end
			end
			task.wait(0.035)
		end
	end,
}

-- E: Joia do Vazio ----------------------------------------------------------------------

Kit.E = {
	-- teleporte curto para onde mira
	toque = function(ctx)
		local d = ctx.def
		local de = ctx.raiz.Position
		local para = Efeitos.destinoSeguro(ctx.personagem, de, ctx.mira(), d.distancia)
		Efeitos.explosao(de, 4, AZUL, 0.35)
		Sons.tocar("teleporte", de)
		Efeitos.teleportar(ctx.personagem, para, ctx.mira())
		Efeitos.explosao(para, 4, AZUL, 0.35)
	end,

	-- segurou: abre um portal que puxa o herói mirado para a frente dele
	segurarInicio = function(ctx)
		while ctx.segurando() do
			local a = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), ctx.def.alcancePuxar, ctx.personagem)
			if a then
				local r = Alvos.raiz(a)
				if r then
					Efeitos.circulo(r.Position - Vector3.new(0, 2.5, 0), 3, AZUL, 0.25, 0.4)
				end
			end
			task.wait(0.2)
		end
	end,
	segurarFim = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcancePuxar, ctx.personagem)
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo)
		if not r then
			return
		end
		Efeitos.explosao(r.Position, 3.5, AZUL, 0.35)
		Sons.tocar("portal", r.Position, 0.8)
		local destino = ctx.raiz.Position + ctx.frente() * (5 * ctx.escala / 1.5)
		Efeitos.teleportar(alvo, destino, ctx.raiz.Position)
		Efeitos.explosao(destino, 3.5, AZUL, 0.35)
		Status.aplicar(alvo, "atordoado", 0.5)
	end,
}

-- R: Joia da Ilusão -------------------------------------------------------------------

local function areaLenta(ctx: Tipos.Ctx)
	local d = ctx.def
	local centro = Efeitos.destinoSeguro(ctx.personagem, ctx.raiz.Position, ctx.mira(), d.alcance)
	local chao = workspace:Raycast(centro + Vector3.new(0, 3, 0), Vector3.new(0, -30, 0), Alvos.parametros(Alvos.todos()))
	local base = if chao then chao.Position else centro - Vector3.new(0, 3, 0)
	Efeitos.circulo(base + Vector3.new(0, 0.2, 0), d.raio, VERMELHO, d.duracao, 0.55)
	Sons.tocar("bola_fogo", base, 0.7)
	local fim = os.clock() + d.duracao
	while os.clock() < fim do
		for _, alvo in ipairs(Alvos.naEsfera(base + Vector3.new(0, 3, 0), d.raio, ctx.personagem)) do
			Status.aplicar(alvo, "lento", 0.35, d.lentidao)
		end
		task.wait(0.3)
	end
end

local function criarCopias(ctx: Tipos.Ctx)
	local d = ctx.def
	local original = ctx.personagem
	local arquivavel = original.Archivable
	original.Archivable = true
	local molde = original:Clone()
	original.Archivable = arquivavel
	if not molde then
		return
	end
	for _, inst in ipairs(molde:GetDescendants()) do
		if inst:IsA("LuaSourceContainer") or inst.Name == "BolhaEscudo" then
			inst:Destroy()
		end
	end
	for nome in pairs(molde:GetAttributes()) do
		molde:SetAttribute(nome, nil)
	end
	molde:SetAttribute("Lado", "Vilao")
	molde:SetAttribute("Copia", true)

	for i = 1, d.copias do
		local copia = molde:Clone()
		local lado = if i % 2 == 0 then 1 else -1
		local destino = ctx.raiz.CFrame * CFrame.new(lado * 6, 0, -2)
		copia:PivotTo(destino)
		local h = copia:FindFirstChildOfClass("Humanoid")
		if h then
			h.MaxHealth = 1
			h.Health = 1
		end
		copia.Parent = workspace
		Efeitos.explosao(destino.Position, 4, VERMELHO, 0.35)
		Sons.tocar("teleporte", destino.Position)
		local r = Alvos.raiz(copia)
		if r then
			pcall(function()
				r:SetNetworkOwner(nil)
			end)
		end
		-- anda até o herói mais perto e some quando leva qualquer golpe
		task.spawn(function()
			local fim = os.clock() + d.duracaoCopias
			while os.clock() < fim and Alvos.vivo(copia) do
				local rr = Alvos.raiz(copia)
				local hh = Alvos.humanoid(copia)
				if rr and hh then
					local maisPerto: BasePart? = nil
					local melhor = math.huge
					for _, m in ipairs(Alvos.todos()) do
						if Alvos.inimigos(copia, m) and m:GetAttribute("Copia") ~= true then
							local mr = Alvos.raiz(m)
							if mr and (mr.Position - rr.Position).Magnitude < melhor then
								melhor = (mr.Position - rr.Position).Magnitude
								maisPerto = mr
							end
						end
					end
					if maisPerto then
						hh:MoveTo(maisPerto.Position)
					end
				end
				task.wait(0.3)
			end
			local rr = Alvos.raiz(copia)
			if rr then
				Efeitos.explosao(rr.Position, 4, VERMELHO, 0.35)
			end
			copia:Destroy()
		end)
	end
	molde:Destroy()
end

Kit.R = {
	toque = areaLenta,
	segurarFim = criarCopias,
}

-- C: Joia do Espírito -------------------------------------------------------------------

Kit.C = {
	-- marca um herói: ele leva +50% de dano por 5 s
	toque = function(ctx)
		local d = ctx.def
		-- COMBO "CAÇADA": teleporte do Vazio (E) e Espírito (C) logo depois: marca todos em volta
		if ctx.depois("E", 2) then
			local perto = Alvos.naEsfera(ctx.raiz.Position, 18, ctx.personagem)
			if #perto > 0 then
				ctx.anunciar("CAÇADA")
				Efeitos.explosao(ctx.raiz.Position, 18, LARANJA, 0.4)
				for _, a in ipairs(perto) do
					Status.aplicar(a, "marcado", d.duracao, d.multDano)
					local ra = Alvos.raiz(a)
					if ra then
						Sons.tocar("joia", ra)
					end
				end
				return
			end
		end
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo)
		if r then
			Efeitos.feixe(ctx.mao(), r.Position, LARANJA, 0.35, 0.3)
		end
		Status.aplicar(alvo, "marcado", d.duracao, d.multDano)
		if r then
			Sons.tocar("joia", r)
		end
	end,

	-- segurou: suga vida de quem estiver perto
	segurarInicio = function(ctx)
		local d = ctx.def
		local passo = 0.25
		local pararSom = Sons.loop("raio_loop", ctx.raiz, 0.7)
		while ctx.segurando() do
			local centro = ctx.raiz.Position
			local total = 0
			for _, alvo in ipairs(Alvos.naEsfera(centro, d.raioSugar, ctx.personagem)) do
				local tirado = Dano.aplicar(ctx.personagem, alvo, d.sugarPorSegundo * passo)
				total += tirado
				local r = Alvos.raiz(alvo)
				if r then
					Efeitos.feixe(r.Position, ctx.peito(), LARANJA, 0.3, passo)
				end
			end
			if total > 0 then
				Dano.curarAos(ctx.personagem, total)
			end
			Efeitos.circulo(centro - Vector3.new(0, 2.5, 0), d.raioSugar, LARANJA, passo + 0.05, 0.75)
			task.wait(passo)
		end
		pararSom()
	end,
	segurarFim = function(_ctx) end,
}

-- V: Joia da Era (pega do Cronomante) --------------------------------------------------

Kit.V = {
	-- para o tempo dos heróis em volta
	toque = function(ctx)
		local d = ctx.def
		local centro = ctx.raiz.Position
		Sons.tocar("joia", ctx.raiz)
		Efeitos.explosao(centro, d.raio, VERDE, 0.5)
		Efeitos.circulo(centro - Vector3.new(0, 3, 0), d.raio, VERDE, d.atordoa, 0.5)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raio, ctx.personagem)) do
			Status.aplicar(a, "atordoado", d.atordoa)
		end
	end,
	-- segurou: volta a vida (cura grande, fora da regra de 25%)
	segurarFim = function(ctx)
		local d = ctx.def
		Sons.tocar("joia", ctx.raiz)
		Efeitos.explosao(ctx.raiz.Position, 7, VERDE, 0.6)
		Dano.curar(ctx.personagem, d.cura, true)
	end,
}

-- G: Joia do Pensamento (pega do Autômato) ----------------------------------------------

Kit.G = {
	-- confunde um herói: controles invertidos
	toque = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
		if not alvo then
			return
		end
		local r = Alvos.raiz(alvo) :: BasePart
		Efeitos.feixe(ctx.mao(), r.Position, AMARELO, 0.4, 0.3)
		Sons.tocar("joia", r)
		Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true })
		Status.aplicar(alvo, "invertido", d.invertido)
	end,
	-- segurou: revela todos os heróis no mapa e deixa marcados
	segurarFim = function(ctx)
		local d = ctx.def
		local centro = ctx.raiz.Position
		Sons.tocar("joia", ctx.raiz)
		Efeitos.explosao(centro, 10, AMARELO, 0.6)
		for _, a in ipairs(Alvos.naEsfera(centro, d.raioRevelar, ctx.personagem)) do
			local r = Alvos.raiz(a)
			if r then
				Efeitos.feixe(centro + Vector3.new(0, 4, 0), r.Position, AMARELO, 0.15, 0.6)
			end
			if a:GetAttribute("Invisivel") then
				require(script.Parent.Visual).voltar(a)
			end
			Status.aplicar(a, "marcado", d.duracaoRevelar, d.multRevelar)
		end
	end,
}

return Kit
