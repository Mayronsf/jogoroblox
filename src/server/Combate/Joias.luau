--!strict
-- Joias do Titã que estão com os heróis (Era com o Cronomante, Pensamento com o Autômato).
-- Quando o portador morre e há um Titã em jogo, a joia cai no chão brilhando; o Titã
-- encosta nela e ganha a joia (libera a tecla dela). O Titã da IA puxa a joia sozinho.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Alvos)
local Efeitos = require(script.Parent.Efeitos)
local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))

local Joias = {}

type Caida = { id: string, parte: BasePart, desde: number }

local caidas: { Caida } = {}
local vigiados: { [Model]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local iniciado = false

local function defJoia(id: string)
	for _, j in ipairs(Balanceamento.JOIAS) do
		if j.id == id then
			return j
		end
	end
	return nil
end

local function lista(m: Model): { string }
	local v = m:GetAttribute("Joias")
	return if typeof(v) == "string" and v ~= "" then string.split(v, ",") else {}
end

function Joias.tem(m: Model, id: string): boolean
	return table.find(lista(m), id) ~= nil
end

local function titas(): { Model }
	local saida: { Model } = {}
	for _, m in ipairs(Alvos.todos()) do
		if m:GetAttribute("PersonagemId") == "Tita" then
			table.insert(saida, m)
		end
	end
	return saida
end

-- dá a joia ao Titã (sem repetir) e avisa na tela de quem pegou
function Joias.dar(tita: Model, id: string)
	if Joias.tem(tita, id) then
		return
	end
	local l = lista(tita)
	table.insert(l, id)
	tita:SetAttribute("Joias", table.concat(l, ","))
	local def = defJoia(id)
	local r = Alvos.raiz(tita)
	if r and def then
		Efeitos.explosao(r.Position, 6, def.cor, 0.6)
		Sons.tocar("joia", r)
	end
	local jogador = Players:GetPlayerFromCharacter(tita)
	local remotos = ReplicatedStorage:FindFirstChild("CombateRemotos")
	local aviso = remotos and remotos:FindFirstChild("ComboNome")
	if jogador and aviso and def then
		(aviso :: RemoteEvent):FireClient(jogador, "JOIA " .. string.upper(def.nome) .. " [" .. def.tecla .. "]")
	end
end

-- cria a joia caída no chão
function Joias.soltar(id: string, pos: Vector3)
	for _, c in ipairs(caidas) do
		if c.id == id then
			return -- já tem uma no chão
		end
	end
	local def = defJoia(id)
	if not def then
		return
	end
	local p = Efeitos.peca("Joia" .. id, Vector3.new(1.6, 1.6, 1.6), def.cor)
	p.Shape = Enum.PartType.Ball
	p.Material = Enum.Material.Neon
	p.Transparency = 0
	p.CFrame = CFrame.new(pos + Vector3.new(0, 1, 0))
	local luz = Instance.new("PointLight")
	luz.Color = def.cor
	luz.Range = 14
	luz.Brightness = 3
	luz.Parent = p
	local placa = Instance.new("BillboardGui")
	placa.Size = UDim2.fromOffset(180, 30)
	placa.StudsOffset = Vector3.new(0, 2.5, 0)
	placa.AlwaysOnTop = true
	placa.MaxDistance = 250
	local texto = Instance.new("TextLabel")
	texto.Size = UDim2.fromScale(1, 1)
	texto.BackgroundTransparency = 1
	texto.Font = Enum.Font.GothamBold
	texto.TextSize = 16
	texto.TextColor3 = def.cor
	texto.TextStrokeTransparency = 0.3
	texto.Text = "JOIA " .. string.upper(def.nome)
	texto.Parent = placa
	placa.Parent = p
	p.Parent = Alvos.pastaEfeitos
	Efeitos.explosao(pos, 4, def.cor, 0.5)
	Sons.tocar("joia", p)
	table.insert(caidas, { id = id, parte = p, desde = os.clock() })
end

-- tira do chão as joias caídas (fim da rodada)
function Joias.limpar()
	for _, c in ipairs(caidas) do
		c.parte:Destroy()
	end
	table.clear(caidas)
end

-- portador morreu: se há um Titã em jogo que ainda não tem a joia, ela cai
local function aoMorrer(m: Model, id: string)
	local r = Alvos.raiz(m)
	if not r then
		return
	end
	local pos = r.Position
	for _, t in ipairs(titas()) do
		if not Joias.tem(t, id) then
			Joias.soltar(id, pos)
			return
		end
	end
end

local function vigiar(m: Model)
	if vigiados[m] then
		return
	end
	local pid = m:GetAttribute("PersonagemId")
	if typeof(pid) ~= "string" then
		return
	end
	for _, j in ipairs(Balanceamento.JOIAS) do
		if j.portador == pid then
			local h = Alvos.humanoid(m)
			if h then
				vigiados[m] = true
				h.Died:Connect(function()
					aoMorrer(m, j.id)
				end)
			end
			return
		end
	end
end

function Joias.iniciar()
	if iniciado then
		return
	end
	iniciado = true
	local C = Balanceamento.JOIAS_COLETA
	local proximaVarredura = 0
	RunService.Heartbeat:Connect(function()
		local t = os.clock()
		-- a joia gira e sobe e desce
		for _, c in ipairs(caidas) do
			if c.parte.Parent then
				local base = c.parte.Position
				c.parte.CFrame = CFrame.new(base.X, base.Y + math.sin(t * 3) * 0.02, base.Z)
					* CFrame.Angles(0, t * 2, 0)
			end
		end
		if t < proximaVarredura then
			return
		end
		proximaVarredura = t + 0.2
		-- portadores novos (jogadores e bots)
		for _, m in ipairs(Alvos.todos()) do
			vigiar(m)
		end
		-- algum Titã encostou numa joia?
		local lista_titas = titas()
		for i = #caidas, 1, -1 do
			local c = caidas[i]
			if not c.parte.Parent then
				table.remove(caidas, i)
				continue
			end
			for _, tita in ipairs(lista_titas) do
				local r = Alvos.raiz(tita)
				if not r then
					continue
				end
				local perto = (r.Position - c.parte.Position).Magnitude <= C.raioPegar + r.Size.X
				local ehBot = Players:GetPlayerFromCharacter(tita) == nil
				if perto or (ehBot and t - c.desde >= C.botPegaEm) then
					if ehBot and not perto then
						Efeitos.feixe(c.parte.Position, r.Position, c.parte.Color, 0.6, 0.4)
					end
					Joias.dar(tita, c.id)
					c.parte:Destroy()
					table.remove(caidas, i)
					break
				end
			end
		end
	end)
end

return Joias
