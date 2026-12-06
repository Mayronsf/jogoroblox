--!strict
-- Dano, cura, escudo e a barra do especial.
-- Todo golpe passa por Dano.aplicar: assim as regras de balanceamento valem para todos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Alvos = require(script.Parent.Alvos)
local Remotos = require(script.Parent.Remotos)
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))
local Status = require(script.Parent.Status)

local Dano = {}

export type Opcoes = {
	distancia: boolean?, -- golpe à distância (fica mais fraco quando o atacante voa)
	semEspecial: boolean?, -- não enche a barra do especial
	refletido: boolean?, -- já é um dano refletido (não reflete de novo)
	quebraGuarda: boolean?, -- ataque pesado: atravessa e quebra o bloqueio
	semCombo: boolean?, -- não conta no combo (dano contínuo, reflexo)
	cor: Color3?,
}

local aoAplicar = Instance.new("BindableEvent")
-- (atacante: Model?, alvo: Model, valor: number)
Dano.aoAplicar = aoAplicar.Event

local COR_DANO = Color3.fromRGB(255, 235, 120)
local COR_CURA = Color3.fromRGB(110, 255, 140)
local COR_ESCUDO = Color3.fromRGB(140, 210, 255)

local function agora(): number
	return os.clock()
end

local function numeroAttr(m: Instance, nome: string): number?
	local v = m:GetAttribute(nome)
	return if typeof(v) == "number" then v else nil
end

-- Barra do especial ------------------------------------------------------------------

function Dano.encherEspecial(jogador: Player, quanto: number)
	local atual = numeroAttr(jogador, "Especial") or 0
	jogador:SetAttribute("Especial", math.clamp(atual + quanto, 0, 100))
end

local function ganharEspecial(modelo: Model, valor: number, causado: boolean)
	local jogador = Alvos.jogadorDe(modelo)
	if not jogador then
		return
	end
	local id = modelo:GetAttribute("PersonagemId") :: string?
	local p = Balanceamento.personagem(id)
	if p.funcao == "Vilao" then
		return
	end
	local E = Balanceamento.ESPECIAL
	local cheio = if causado then E.danoCausadoParaEncher else E.danoRecebidoParaEncher
	local ganho = valor / cheio * 100
	if p.voa then
		ganho *= E.multQuemVoa
	end
	Dano.encherEspecial(jogador, ganho)
end

-- Números flutuantes ------------------------------------------------------------------

local function mostrarTexto(alvo: Model, texto: string, cor: Color3)
	local r = Alvos.raiz(alvo)
	if r then
		Remotos.NumeroDano:FireAllClients(r.Position + Vector3.new(0, r.Size.Y * 0.5 + 3.5, 0), texto, cor)
	end
end

local function mostrarNumero(alvo: Model, valor: number, cor: Color3)
	local r = Alvos.raiz(alvo)
	if not r then
		return
	end
	local pos = r.Position + Vector3.new(math.random() * 2 - 1, r.Size.Y * 0.5 + 2, math.random() * 2 - 1)
	Remotos.NumeroDano:FireAllClients(pos, math.floor(valor + 0.5), cor)
end

-- Bloqueio -----------------------------------------------------------------------------

-- O atacante está na frente do alvo?
local function deFrente(alvo: Model, atacante: Model): boolean
	local ra, rb = Alvos.raiz(alvo), Alvos.raiz(atacante)
	if not ra or not rb then
		return false
	end
	local dir = (rb.Position - ra.Position) * Vector3.new(1, 0, 1)
	if dir.Magnitude < 0.1 then
		return true
	end
	return ra.CFrame.LookVector:Dot(dir.Unit) > 0.1
end

function Dano.quebrarGuarda(alvo: Model)
	alvo:SetAttribute("Bloqueando", nil)
	alvo:SetAttribute("Guarda", 0)
	alvo:SetAttribute("GuardaQuebradaEm", agora())
	Status.aplicar(alvo, "atordoado", Balanceamento.BLOQUEIO.atordoadoAoQuebrar)
	local r = Alvos.raiz(alvo)
	if r then
		Sons.tocar("metal_acerto", r.Position, 1.2)
		Sons.tocar("soco_pesado", r.Position)
	end
	mostrarTexto(alvo, "GUARDA QUEBRADA", Color3.fromRGB(255, 90, 60))
end

-- Escudo ---------------------------------------------------------------------------

local bolhas: { [Model]: BasePart } = {}

local function atualizarBolha(alvo: Model)
	local escudo = numeroAttr(alvo, "Escudo") or 0
	local bolha = bolhas[alvo]
	if escudo <= 0 then
		if bolha then
			bolha:Destroy()
			bolhas[alvo] = nil
		end
		return
	end
	if bolha and bolha.Parent then
		return
	end
	local r = Alvos.raiz(alvo)
	if not r then
		return
	end
	local altura = numeroAttr(alvo, "Altura") or 6
	local b = Instance.new("Part")
	b.Name = "BolhaEscudo"
	b.Shape = Enum.PartType.Ball
	b.Size = Vector3.one * (altura * 1.15)
	b.Material = Enum.Material.ForceField
	b.Color = Color3.fromRGB(255, 170, 70)
	b.CanCollide = false
	b.CanQuery = false
	b.CanTouch = false
	b.Massless = true
	b.CFrame = r.CFrame
	local solda = Instance.new("WeldConstraint")
	solda.Part0 = r
	solda.Part1 = b
	solda.Parent = b
	b.Parent = alvo
	bolhas[alvo] = b
end

-- Dá um escudo que absorve `valor` de dano por `duracao` segundos (não soma, fica o maior).
function Dano.escudo(alvo: Model, valor: number, duracao: number, cor: Color3?)
	local atual = numeroAttr(alvo, "Escudo") or 0
	local novo = math.max(atual, valor)
	local ate = agora() + duracao
	alvo:SetAttribute("Escudo", novo)
	alvo:SetAttribute("EscudoMax", novo)
	alvo:SetAttribute("EscudoAte", ate)
	atualizarBolha(alvo)
	local b = bolhas[alvo]
	if b and cor then
		b.Color = cor
	end
	mostrarNumero(alvo, novo, COR_ESCUDO)
	local r = Alvos.raiz(alvo)
	if r then
		Sons.tocar("escudo", r)
	end
	task.delay(duracao, function()
		if alvo.Parent and numeroAttr(alvo, "EscudoAte") == ate then
			alvo:SetAttribute("Escudo", 0)
			atualizarBolha(alvo)
		end
	end)
end

-- Proteção temporária: corta uma fração do dano (ex.: Escudo de Ferro).
function Dano.reducao(alvo: Model, fracao: number, duracao: number)
	alvo:SetAttribute("Reducao", fracao)
	alvo:SetAttribute("ReducaoAte", agora() + duracao)
end

-- Reflete uma fração do dano de volta (ex.: Reflexão do Soberano).
function Dano.reflexao(alvo: Model, fracao: number, duracao: number)
	alvo:SetAttribute("Refletir", fracao)
	alvo:SetAttribute("RefletirAte", agora() + duracao)
end

-- Dano ---------------------------------------------------------------------------------

-- Aplica dano já com todas as regras. Devolve quanto tirou de vida de verdade.
function Dano.aplicar(atacante: Model?, alvo: Model, valor: number, opcoes: Opcoes?): number
	local op: Opcoes = opcoes or {}
	if valor <= 0 or not Alvos.vivo(alvo) then
		return 0
	end
	if atacante and not Alvos.inimigos(atacante, alvo) then
		return 0
	end
	local h = Alvos.humanoid(alvo) :: Humanoid
	local t = agora()

	-- quem atira voando bate menos
	if atacante and op.distancia and atacante:GetAttribute("Voando") == true then
		valor *= Balanceamento.VOO.multDanoNoAr
	end
	-- combo do atacante: cada acerto seguido soma
	local C = Balanceamento.COMBO
	if atacante and not op.semCombo and not op.refletido then
		local ate = numeroAttr(atacante, "ComboAte")
		local agoraServ = workspace:GetServerTimeNow()
		local combo = if ate and ate > agoraServ then (numeroAttr(atacante, "Combo") or 0) + 1 else 1
		atacante:SetAttribute("Combo", combo)
		atacante:SetAttribute("ComboAte", agoraServ + C.janela)
		if combo == 1 then
			atacante:SetAttribute("ComboDano", 0) -- sequência nova: zera o total
		end
		valor *= 1 + math.min(C.bonusMax, (combo - 1) * C.bonusPorAcerto)
	end
	-- lançado para cima (no ar sem estar voando): dano extra
	if alvo:GetAttribute("Voando") ~= true and h.FloorMaterial == Enum.Material.Air and not alvo:GetAttribute("Boneco") then
		valor *= C.multNoAr
	end
	-- bloqueio de frente
	if atacante and alvo:GetAttribute("Bloqueando") == true and deFrente(alvo, atacante) then
		if op.quebraGuarda then
			Dano.quebrarGuarda(alvo)
		else
			local B = Balanceamento.BLOQUEIO
			local guarda = (numeroAttr(alvo, "Guarda") or B.guarda) - valor
			valor *= 1 - B.reducao
			local r = Alvos.raiz(alvo)
			if r then
				Sons.tocar("metal_acerto", r.Position, 0.6)
			end
			if guarda <= 0 then
				Dano.quebrarGuarda(alvo)
			else
				alvo:SetAttribute("Guarda", guarda)
			end
		end
	end
	-- marcado (Joia do Espírito etc.)
	local mult = numeroAttr(alvo, "MultDanoRecebido")
	if mult then
		valor *= mult
	end
	-- intangível não leva dano
	local intangivelAte = numeroAttr(alvo, "IntangivelAte")
	if intangivelAte and intangivelAte > t then
		return 0
	end
	-- redução temporária
	local redAte = numeroAttr(alvo, "ReducaoAte")
	if redAte and redAte > t then
		valor *= 1 - (numeroAttr(alvo, "Reducao") or 0)
	end
	-- reflexão
	local refAte = numeroAttr(alvo, "RefletirAte")
	if atacante and not op.refletido and refAte and refAte > t then
		local fr = numeroAttr(alvo, "Refletir") or 0
		task.defer(Dano.aplicar, alvo, atacante, valor * fr, { refletido = true, semEspecial = true })
	end

	-- escudo absorve primeiro
	local escudo = numeroAttr(alvo, "Escudo") or 0
	if escudo > 0 then
		local absorvido = math.min(escudo, valor)
		local rEscudo = Alvos.raiz(alvo)
		if rEscudo then
			Sons.tocar("escudo_acerto", rEscudo.Position, 0.7)
		end
		escudo -= absorvido
		valor -= absorvido
		alvo:SetAttribute("Escudo", escudo)
		if escudo <= 0 then
			atualizarBolha(alvo)
		end
		if valor <= 0 then
			mostrarNumero(alvo, absorvido, COR_ESCUDO)
			return 0
		end
	end

	local antes = h.Health
	h.Health = math.max(0, antes - valor)
	local tirado = antes - h.Health

	-- tomar golpe voando gasta propulsores
	if alvo:GetAttribute("Voando") == true then
		local prop = numeroAttr(alvo, "Propulsores") or 0
		alvo:SetAttribute("Propulsores", math.max(0, prop - Balanceamento.VOO.perdaPorGolpe))
	end

	if not op.semEspecial then
		if atacante then
			ganharEspecial(atacante, tirado, true)
		end
		ganharEspecial(alvo, tirado, false)
	end
	if atacante then
		alvo:SetAttribute("UltimoAtacante", atacante.Name)
	end
	-- golpe forte zera o combo de quem apanhou
	if tirado >= C.zeraComGolpeDe then
		alvo:SetAttribute("Combo", 0)
	end

	-- total de dano da sequência, mostrado no HUD junto do combo
	if atacante and not op.semCombo and not op.refletido then
		atacante:SetAttribute("ComboDano", (numeroAttr(atacante, "ComboDano") or 0) + tirado)
	end

	mostrarNumero(alvo, tirado, op.cor or COR_DANO)
	aoAplicar:Fire(atacante, alvo, tirado)
	return tirado
end

-- Cura: no máximo 25% da vida por vez; curado de novo em 8 s, vale metade.
function Dano.curar(alvo: Model, valor: number, ignorarRegras: boolean?): number
	if not Alvos.vivo(alvo) then
		return 0
	end
	local h = Alvos.humanoid(alvo) :: Humanoid
	local C = Balanceamento.CURA
	local t = agora()
	if not ignorarRegras then
		valor = math.min(valor, h.MaxHealth * C.maxPorVez)
		local ultima = numeroAttr(alvo, "UltimaCura")
		if ultima and t - ultima < C.janela then
			valor *= C.multNaJanela
		end
		alvo:SetAttribute("UltimaCura", t)
	end
	local antes = h.Health
	h.Health = math.min(h.MaxHealth, antes + valor)
	local ganho = h.Health - antes
	if ganho >= 1 then
		mostrarNumero(alvo, ganho, COR_CURA)
	end
	return ganho
end

-- Cura contínua pequena (sugar vida, regeneração): sem a janela de 8 s, só o teto de 25%.
function Dano.curarAos(alvo: Model, valor: number): number
	if not Alvos.vivo(alvo) then
		return 0
	end
	local h = Alvos.humanoid(alvo) :: Humanoid
	local antes = h.Health
	h.Health = math.min(h.MaxHealth, antes + valor)
	return h.Health - antes
end

return Dano
