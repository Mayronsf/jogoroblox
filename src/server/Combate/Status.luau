--!strict
-- Efeitos que duram um tempo: lento, preso, atordoado, suspenso, marcado, invertido.
-- No vilão, prender/atordoar/suspender duram metade e depois ele fica imune por 6 s.
--
-- O cliente lê os atributos do personagem:
--   "Preso", "Atordoado" (bool) e "Invertido" (bool) para travar os controles;
--   "MultDanoRecebido" (número) para mostrar a marca;
--   "StatusLista" ("tipo:fim,tipo:fim", fim em GetServerTimeNow) para o HUD mostrar cada efeito.

local Balanceamento = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Alvos = require(script.Parent.Alvos)

local Status = {}

type Efeito = { tipo: string, ate: number, valor: number }

local ativos: { [Model]: { Efeito } } = {}

local CONTROLE_FORTE: { [string]: boolean } = {
	preso = true,
	atordoado = true,
	suspenso = true,
}

local function agora(): number
	return os.clock()
end

local function base(m: Model, nome: string, padrao: number): number
	local v = m:GetAttribute(nome)
	return if typeof(v) == "number" then v else padrao
end

-- Recalcula velocidade, pulo e atributos a partir de todos os efeitos ativos.
local function recalcular(m: Model)
	local h = Alvos.humanoid(m)
	if not h then
		return
	end
	local lista = ativos[m] or {}
	local t = agora()
	local multVel = 1
	local parado = false
	local atordoado = false
	local invertido = false
	local multDano = 1
	local fimPorTipo: { [string]: number } = {}
	for _, e in ipairs(lista) do
		if e.ate > t then
			fimPorTipo[e.tipo] = math.max(fimPorTipo[e.tipo] or 0, e.ate)
			if e.tipo == "lento" then
				multVel *= (1 - e.valor)
			elseif e.tipo == "preso" then
				parado = true
			elseif e.tipo == "atordoado" or e.tipo == "suspenso" then
				parado = true
				atordoado = true
			elseif e.tipo == "invertido" then
				invertido = true
			elseif e.tipo == "marcado" then
				multDano = math.max(multDano, e.valor)
			end
		end
	end

	-- bloqueando (F) anda mais devagar
	if m:GetAttribute("Bloqueando") == true then
		multVel *= 1 - Balanceamento.BLOQUEIO.lentidao
	end

	local velBase = base(m, "VelocidadeBase", 16)
	local puloBase = base(m, "PuloBase", 7.2)
	h.WalkSpeed = if parado then 0 else velBase * multVel
	h.JumpHeight = if parado then 0 else puloBase

	m:SetAttribute("Preso", parado)
	m:SetAttribute("Atordoado", atordoado)
	m:SetAttribute("Invertido", invertido)
	m:SetAttribute("MultDanoRecebido", if multDano ~= 1 then multDano else nil)
	m:SetAttribute("Lento", if multVel < 1 then true else nil)

	-- lista para o HUD: o fim de cada efeito no relógio do servidor (o cliente lê o mesmo relógio)
	local servAgora = workspace:GetServerTimeNow()
	local partes = {}
	for tipo, fim in pairs(fimPorTipo) do
		table.insert(partes, string.format("%s:%.2f", tipo, servAgora + (fim - t)))
	end
	table.sort(partes)
	m:SetAttribute("StatusLista", if #partes > 0 then table.concat(partes, ",") else nil)
end

-- Aplica um efeito. Devolve a duração que valeu de verdade (0 se o alvo estava imune).
function Status.aplicar(alvo: Model, tipo: string, duracao: number, valor: number?): number
	if not Alvos.vivo(alvo) then
		return 0
	end
	local t = agora()
	if CONTROLE_FORTE[tipo] and Alvos.lado(alvo) == "Vilao" then
		local imuneAte = alvo:GetAttribute("ImuneControleAte")
		if typeof(imuneAte) == "number" and imuneAte > t then
			return 0
		end
		duracao *= Balanceamento.CONTROLE_VILAO.multDuracao
		alvo:SetAttribute("ImuneControleAte", t + duracao + Balanceamento.CONTROLE_VILAO.imunidade)
	end

	local lista = ativos[alvo]
	if not lista then
		lista = {}
		ativos[alvo] = lista
		alvo.Destroying:Once(function()
			ativos[alvo] = nil
		end)
	end
	table.insert(lista, { tipo = tipo, ate = t + duracao, valor = valor or 0 })
	recalcular(alvo)

	task.delay(duracao + 0.02, function()
		local l = ativos[alvo]
		if not l then
			return
		end
		local tt = agora()
		for i = #l, 1, -1 do
			if l[i].ate <= tt then
				table.remove(l, i)
			end
		end
		if alvo.Parent then
			recalcular(alvo)
		end
	end)
	return duracao
end

function Status.tem(alvo: Model, tipo: string): boolean
	local l = ativos[alvo]
	if not l then
		return false
	end
	local t = agora()
	for _, e in ipairs(l) do
		if e.tipo == tipo and e.ate > t then
			return true
		end
	end
	return false
end

function Status.atordoado(alvo: Model): boolean
	return Status.tem(alvo, "atordoado") or Status.tem(alvo, "suspenso")
end

-- Tira todos os efeitos (ex.: Voltar no Tempo).
function Status.limpar(alvo: Model)
	ativos[alvo] = {}
	recalcular(alvo)
end

-- Chame quando mudar a velocidade base do personagem.
Status.recalcular = recalcular

return Status
