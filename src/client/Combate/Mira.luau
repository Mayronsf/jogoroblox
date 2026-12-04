--!strict
-- Alvo travado (trava de mira). A câmera segue esse alvo e os golpes miram nele.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Mira = {}

Mira.alvo = nil :: Model?

local jogador = Players.LocalPlayer

local function lado(m: Model): string
	local l = m:GetAttribute("Lado")
	return if typeof(l) == "string" then l else "Heroi"
end

function Mira.vivo(m: Model?): boolean
	if not m or not m.Parent then
		return false
	end
	local h = m:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

-- Mesma regra do servidor (Alvos.inimigos).
function Mira.inimigo(m: Model): boolean
	local eu = jogador.Character
	if not eu or m == eu then
		return false
	end
	local a, b = lado(eu), lado(m)
	if a == "Boneco" or b == "Boneco" then
		return true
	end
	return a ~= b
end

-- Todos os personagens que dá para travar.
function Mira.candidatos(): { Model }
	local lista: { Model } = {}
	local vistos: { [Model]: boolean } = {}
	local function add(m: Instance)
		if m:IsA("Model") and not vistos[m] and Mira.vivo(m) and Mira.inimigo(m) then
			vistos[m] = true
			table.insert(lista, m)
		end
	end
	for _, f in ipairs(workspace:GetChildren()) do
		add(f)
	end
	for _, m in ipairs(CollectionService:GetTagged("Personagem")) do
		add(m)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			add(p.Character)
		end
	end
	return lista
end

-- Ponto para mirar no alvo (meio do peito).
function Mira.ponto(m: Model): Vector3?
	local r = m:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not r then
		return nil
	end
	return r.Position + Vector3.new(0, r.Size.Y * 0.3, 0)
end

-- Posição do alvo travado, se ainda vale.
function Mira.posicaoTravada(): Vector3?
	local a = Mira.alvo
	if a and Mira.vivo(a) then
		return Mira.ponto(a)
	end
	return nil
end

return Mira
