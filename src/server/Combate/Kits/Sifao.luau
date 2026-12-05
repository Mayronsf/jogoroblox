--!strict
-- Sifão: soco voador, drena vida, copia o golpe que levou e a Investida de colosso.

local Alvos = require(script.Parent.Parent.Alvos)
local Dano = require(script.Parent.Parent.Dano)
local Efeitos = require(script.Parent.Parent.Efeitos)
local Status = require(script.Parent.Parent.Status)
local Tipos = require(script.Parent.Tipos)
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local DOURADO = Color3.fromRGB(255, 200, 60)
local VERDE = Color3.fromRGB(110, 255, 140)

local Kit: Tipos.Kit = {}

-- quem está na área da chegada ou no caminho do voo (o corpo de alvos grandes
-- para o voo antes do centro deles)
local function atingidosNoVoo(dono: Model, inicio: Vector3, fim: Vector3, raio: number): { Model }
	local lista = Alvos.naEsfera(fim, raio, dono)
	local ja: { [Model]: boolean } = {}
	for _, a in ipairs(lista) do
		ja[a] = true
	end
	local dir = fim - inicio
	local alem = if dir.Magnitude > 0.1 then fim + dir.Unit * 4 else fim
	for _, a in ipairs(Alvos.naLinha(inicio, alem, raio * 0.8, dono)) do
		if not ja[a] then
			ja[a] = true
			table.insert(lista, a)
		end
	end
	return lista
end

-- Q: Soco voador (toque) / Investida aérea (segurar: carrega mais dano) --------------------

local function soco(ctx: Tipos.Ctx, dano: number, forca: number)
	local d = ctx.def
	local dados = ctx.estado.dados
	local opcoes: { [string]: any } = {}
	-- COMBO "PUNHO DE AÇO": esquivou e socou
	if ctx.depois("Shift", 1.2) then
		ctx.anunciar("PUNHO DE AÇO")
		dano *= 1.4
		opcoes.quebraGuarda = true
	end
	-- COMBO "DRENO TOTAL": drenou e socou: cura metade
	local dreno = ctx.depois("E", 3)
	-- dano copiado (E segurado)
	local copia = dados.copia or 0
	if copia > 0 then
		dano += copia
		dados.copia = 0
	end
	local inicio = ctx.raiz.Position
	local dir = ctx.mira() - inicio
	dir = if dir.Magnitude > 0.1 then dir.Unit else ctx.frente()
	Sons.tocar("golpe_ar", ctx.raiz)
	Efeitos.impulso(ctx.personagem, dir * forca, 0.25)
	task.wait(0.28)
	if not Alvos.vivo(ctx.personagem) then
		return
	end
	local pos = ctx.raiz.Position
	Efeitos.feixe(inicio, pos, DOURADO, 0.6, 0.25)
	Efeitos.explosao(pos, d.raio, DOURADO, 0.25)
	Sons.tocar("soco_pesado", pos)
	local total = 0
	for _, a in ipairs(atingidosNoVoo(ctx.personagem, inicio, pos, d.raio)) do
		total += Dano.aplicar(ctx.personagem, a, dano, opcoes)
	end
	if dreno and total > 0 then
		ctx.anunciar("DRENO TOTAL")
		Dano.curarAos(ctx.personagem, total * 0.5)
	end
end

Kit.Q = {
	toque = function(ctx)
		soco(ctx, ctx.def.dano, ctx.def.forca)
	end,
	segurarFim = function(ctx, tempo)
		local d = ctx.def
		local carga = math.clamp(tempo / d.segurarMax, 0, 1)
		soco(ctx, d.dano + d.danoExtra * carga, d.forca * (1 + 0.4 * carga))
	end,
}

-- E: Drenar (toque) / Copiar golpe (segurar: segura o dano que levar e devolve no soco) ----

Kit.E = {
	toque = function(ctx)
		local d = ctx.def
		local alvo = Alvos.maisPertoDaMira(ctx.peito(), ctx.mira(), d.alcance, ctx.personagem)
		if not alvo then
			return
		end
		Sons.tocar("raio_loop", ctx.raiz, 0.4)
		for _ = 1, d.pulsos do
			if not (Alvos.vivo(alvo) and Alvos.vivo(ctx.personagem)) then
				break
			end
			local r = Alvos.raiz(alvo) :: BasePart
			if (r.Position - ctx.raiz.Position).Magnitude > d.alcance * 1.3 then
				break
			end
			Efeitos.feixe(r.Position, ctx.peito(), VERDE, 0.3, d.intervalo)
			local tirou = Dano.aplicar(ctx.personagem, alvo, d.dano, { distancia = true, semCombo = true })
			Dano.curarAos(ctx.personagem, tirou)
			task.wait(d.intervalo)
		end
	end,

	segurarFim = function(ctx)
		local d = ctx.def
		local dados = ctx.estado.dados
		local h = ctx.humanoid
		Sons.tocar("escudo", ctx.raiz)
		Dano.reducao(ctx.personagem, d.reducaoCopia, d.duracaoCopia)
		Efeitos.circulo(ctx.raiz.Position - Vector3.new(0, 2.5, 0), 4, DOURADO, d.duracaoCopia, 0.5)
		Status.aplicar(ctx.personagem, "lento", d.duracaoCopia, 0.3)
		-- soma o dano que levar nesse tempo
		local ultimo = h.Health
		local guardado = 0
		local con = h.HealthChanged:Connect(function(v)
			if v < ultimo then
				guardado += ultimo - v
			end
			ultimo = v
		end)
		task.wait(d.duracaoCopia)
		con:Disconnect()
		-- o que foi cortado pela redução também conta (dano "copiado" inteiro)
		local copia = math.min(guardado / (1 - d.reducaoCopia), d.maxCopia)
		dados.copia = copia
		if copia > 0 then
			Efeitos.explosao(ctx.raiz.Position, 3, DOURADO, 0.3)
		end
	end,
}

-- R: Investida de colosso (especial): atravessa tudo numa linha --------------------------

Kit.R = {
	toque = function(ctx)
		local d = ctx.def
		local frente = ctx.frente()
		local inicio = ctx.raiz.Position
		local fim = Efeitos.destinoSeguro(ctx.personagem, inicio, inicio + frente * d.distancia, d.distancia)
		Sons.tocar("explosao", inicio, 0.7)
		Efeitos.teleportar(ctx.personagem, fim, fim + frente * 10)
		Efeitos.feixe(inicio, fim, DOURADO, d.largura * 0.6, 0.4)
		Efeitos.explosao(fim, 5, DOURADO, 0.35)
		for _, a in ipairs(Alvos.naLinha(inicio, fim, d.largura, ctx.personagem)) do
			Dano.aplicar(ctx.personagem, a, d.dano, { quebraGuarda = true })
			Status.aplicar(a, "atordoado", d.atordoa)
			Efeitos.impulso(a, frente * d.empurrao + Vector3.new(0, 35, 0), 0.2)
		end
	end,
}

return Kit
