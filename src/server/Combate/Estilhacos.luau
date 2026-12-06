--!strict
-- Estilhaços do Núcleo do Titã Eterno.
--   • Quando um Titã entra em jogo, até 4 heróis sorteados passam a carregar um estilhaço
--     (atributo "Estilhaco" = true e uma placa em cima da cabeça, visível para todos).
--     Se faltam heróis, os estilhaços que sobram caem no chão perto do Titã.
--   • O portador caiu (ou saiu): o estilhaço fica no chão brilhando.
--   • O Titã encosta e pega: o atributo "Estilhacos" (número) sobe. O Titã da IA puxa sozinho.
--   • Com 3, armadura; com 4, a Ascensão (X) fica liberada (Kits/Tita.luau).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Alvos)
local Dano = require(script.Parent.Dano)
local Efeitos = require(script.Parent.Efeitos)
local Remotos = require(script.Parent.Remotos)
local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))

local E = Balanceamento.ESTILHACOS

local Estilhacos = {}

type Caido = { parte: BasePart, desde: number, puxavel: boolean } -- puxavel: o Titã da IA puxa de longe

local caidos: { Caido } = {}
local portadores: { [Model]: Vector3 } = {} -- herói -> última posição conhecida
local titaAtual: Model? = nil
local titaDesde = 0
local distribuido = false
local iniciado = false

local function avisar(texto: string)
	Remotos.Aviso:FireAllClients(texto)
end

function Estilhacos.quantos(m: Model): number
	local v = m:GetAttribute("Estilhacos")
	return if typeof(v) == "number" then v else 0
end

-- quantos ainda estão em jogo (no chão + com heróis)
local function emJogo(): number
	local n = #caidos
	for _ in pairs(portadores) do
		n += 1
	end
	return n
end

local function placa(pai: Instance, texto: string, deslocY: number): BillboardGui
	local b = Instance.new("BillboardGui")
	b.Name = "PlacaEstilhaco"
	b.Size = UDim2.fromOffset(170, 26)
	b.StudsOffset = Vector3.new(0, deslocY, 0)
	b.AlwaysOnTop = true
	b.MaxDistance = 300
	b.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 15
	t.TextColor3 = E.cor
	t.TextStrokeTransparency = 0.3
	t.Text = texto
	t.Parent = b
	b.Parent = pai
	return b
end

-- estilhaço no chão
function Estilhacos.soltar(pos: Vector3, puxavel: boolean?)
	local p = Efeitos.peca("Estilhaco", Vector3.new(0.9, 2.2, 0.9), E.cor)
	p.Material = Enum.Material.Neon
	p.Transparency = 0
	p.CFrame = CFrame.new(pos + Vector3.new(0, 1.5, 0))
	local luz = Instance.new("PointLight")
	luz.Color = E.cor
	luz.Range = 14
	luz.Brightness = 3
	luz.Parent = p
	placa(p, "ESTILHAÇO DO NÚCLEO", 2.5)
	p.Parent = Alvos.pastaEfeitos
	Efeitos.explosao(pos, 4, E.cor, 0.5)
	Sons.tocar("joia", p)
	table.insert(caidos, { parte = p, desde = os.clock(), puxavel = puxavel ~= false })
end

local function tirarPortador(m: Model)
	portadores[m] = nil
	if m.Parent then
		m:SetAttribute("Estilhaco", nil)
		local cabeca = m:FindFirstChild("Head")
		local pl = cabeca and cabeca:FindFirstChild("PlacaEstilhaco")
		if pl then
			pl:Destroy()
		end
	end
end

local function darAoHeroi(m: Model)
	portadores[m] = (Alvos.raiz(m) :: BasePart).Position
	m:SetAttribute("Estilhaco", true)
	local cabeca = m:FindFirstChild("Head") or Alvos.raiz(m)
	if cabeca then
		placa(cabeca, "◆ ESTILHAÇO", 3)
	end
	local h = Alvos.humanoid(m)
	if h then
		h.Died:Once(function()
			if portadores[m] then
				local pos = portadores[m]
				tirarPortador(m)
				if titaAtual and Alvos.vivo(titaAtual) then
					Estilhacos.soltar(pos)
				end
			end
		end)
	end
end

local function heroisVivos(): { Model }
	local lista: { Model } = {}
	for _, m in ipairs(Alvos.todos()) do
		if Alvos.lado(m) == "Heroi" and Alvos.vivo(m) and m:GetAttribute("Copia") ~= true and Alvos.raiz(m) then
			table.insert(lista, m)
		end
	end
	return lista
end

-- sorteia os portadores e joga as sobras no chão
local function distribuir(tita: Model)
	local herois = heroisVivos()
	for i = #herois, 2, -1 do
		local j = math.random(1, i)
		herois[i], herois[j] = herois[j], herois[i]
	end
	local faltam = E.total - Estilhacos.quantos(tita)
	for i = 1, math.min(faltam, #herois) do
		darAoHeroi(herois[i])
	end
	local raizT = Alvos.raiz(tita)
	for _ = 1, faltam - math.min(faltam, #herois) do
		if raizT then
			local ang = math.random() * math.pi * 2
			local pos = raizT.Position + Vector3.new(math.cos(ang), 0, math.sin(ang)) * E.distanciaSobra
			local chao = workspace:Raycast(pos + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0), Alvos.parametros(Alvos.todos()))
			Estilhacos.soltar(if chao then chao.Position else pos, false) -- sobra: até a IA precisa ir buscar
		end
	end
	avisar("ESTILHAÇOS DO NÚCLEO! " .. math.min(faltam, #herois) .. " heróis carregam um (◆). O Titã quer os " .. E.total .. ".")
end

-- limpa tudo (Titã saiu ou morreu)
function Estilhacos.limpar()
	for _, c in ipairs(caidos) do
		c.parte:Destroy()
	end
	table.clear(caidos)
	for m in pairs(portadores) do
		tirarPortador(m)
	end
	titaAtual = nil
	distribuido = false
end

-- dá um estilhaço ao Titã
function Estilhacos.dar(tita: Model)
	local n = math.min(E.total, Estilhacos.quantos(tita) + 1)
	tita:SetAttribute("Estilhacos", n)
	local r = Alvos.raiz(tita)
	if r then
		Efeitos.explosao(r.Position, 6, E.cor, 0.6)
		Sons.tocar("joia", r)
	end
	if n >= E.armaduraCom then
		Dano.reducao(tita, E.armadura, 1e6)
	end
	local jogador = Players:GetPlayerFromCharacter(tita)
	local frase = if n == 1 then "V liberado"
		elseif n == 2 then "G liberado"
		elseif n == 3 then "armadura do Núcleo"
		else "ASCENSÃO liberada [X]"
	if jogador then
		Remotos.Aviso:FireClient(jogador, "◆ ESTILHAÇO " .. n .. "/" .. E.total .. " · " .. frase)
	end
	if n == E.total then
		avisar("O TITÃ TEM OS " .. E.total .. " ESTILHAÇOS! Ele pode ascender a qualquer momento.")
	end
end

local function achaTita(): Model?
	for _, m in ipairs(Alvos.todos()) do
		if m:GetAttribute("PersonagemId") == "Tita" and Alvos.vivo(m) and m:GetAttribute("Copia") ~= true then
			return m
		end
	end
	return nil
end

function Estilhacos.iniciar()
	if iniciado then
		return
	end
	iniciado = true
	local proxima = 0
	RunService.Heartbeat:Connect(function()
		local t = os.clock()
		for _, c in ipairs(caidos) do
			if c.parte.Parent then
				local base = c.parte.Position
				c.parte.CFrame = CFrame.new(base) * CFrame.Angles(0, t * 2, 0)
			end
		end
		if t < proxima then
			return
		end
		proxima = t + 0.2

		local tita = achaTita()
		if tita ~= titaAtual then
			Estilhacos.limpar()
			titaAtual = tita
			titaDesde = t
		end
		if not tita then
			return
		end
		-- espera os heróis entrarem na arena antes de sortear
		if not distribuido and t - titaDesde >= 3 and (#heroisVivos() > 0 or t - titaDesde >= 10) then
			distribuido = true
			if emJogo() + Estilhacos.quantos(tita) < E.total then
				distribuir(tita)
			end
		end

		-- portador saiu sem morrer (trocou de personagem, saiu do jogo): o estilhaço cai onde estava
		for m, pos in pairs(portadores) do
			if not m.Parent then
				portadores[m] = nil
				Estilhacos.soltar(pos)
			else
				local r = Alvos.raiz(m)
				if r then
					portadores[m] = r.Position
				end
			end
		end

		-- o Titã encostou em algum?
		local r = Alvos.raiz(tita)
		if not r then
			return
		end
		local ehBot = Players:GetPlayerFromCharacter(tita) == nil
		for i = #caidos, 1, -1 do
			local c = caidos[i]
			if not c.parte.Parent then
				table.remove(caidos, i)
				continue
			end
			local perto = (r.Position - c.parte.Position).Magnitude <= E.raioPegar + r.Size.X
			if perto or (ehBot and c.puxavel and t - c.desde >= E.botPegaEm) then
				if ehBot and not perto then
					Efeitos.feixe(c.parte.Position, r.Position, E.cor, 0.6, 0.4)
				end
				c.parte:Destroy()
				table.remove(caidos, i)
				Estilhacos.dar(tita)
			end
		end
	end)
end

return Estilhacos
