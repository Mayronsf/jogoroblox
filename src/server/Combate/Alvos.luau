--!strict
-- Quem é inimigo de quem e quem está dentro de uma área.
-- Lado de cada personagem: atributo "Lado" no Model ("Vilao", "Heroi" ou "Boneco").
-- Sem atributo conta como "Heroi". O "Boneco" de teste é inimigo de todo mundo.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Alvos = {}

local pastaEfeitos = workspace:FindFirstChild("Efeitos") or Instance.new("Folder")
pastaEfeitos.Name = "Efeitos"
pastaEfeitos.Parent = workspace
Alvos.pastaEfeitos = pastaEfeitos :: Folder

function Alvos.lado(modelo: Model): string
	local l = modelo:GetAttribute("Lado")
	return if typeof(l) == "string" then l else "Heroi"
end

function Alvos.inimigos(a: Model, b: Model): boolean
	if a == b then
		return false
	end
	local la, lb = Alvos.lado(a), Alvos.lado(b)
	if la == "Boneco" or lb == "Boneco" then
		return true
	end
	return la ~= lb
end

function Alvos.aliados(a: Model, b: Model): boolean
	return a ~= b and not Alvos.inimigos(a, b)
end

function Alvos.humanoid(modelo: Model): Humanoid?
	return modelo:FindFirstChildOfClass("Humanoid")
end

function Alvos.vivo(modelo: Model?): boolean
	if not modelo or not modelo.Parent then
		return false
	end
	local h = Alvos.humanoid(modelo)
	return h ~= nil and h.Health > 0
end

function Alvos.raiz(modelo: Model): BasePart?
	return modelo:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- Sobe dos pedaços (mão, armadura, acessório) até o Model que tem Humanoid.
function Alvos.personagemDe(inst: Instance?): Model?
	local atual = inst
	while atual and atual ~= workspace do
		if atual:IsA("Model") and atual:FindFirstChildOfClass("Humanoid") then
			return atual
		end
		atual = atual.Parent
	end
	return nil
end

function Alvos.jogadorDe(modelo: Model): Player?
	return Players:GetPlayerFromCharacter(modelo)
end

-- Todos os personagens vivos do jogo (jogadores, bots, bonecos, cópias).
function Alvos.todos(): { Model }
	local lista: { Model } = {}
	local vistos: { [Model]: boolean } = {}
	for _, filho in ipairs(workspace:GetChildren()) do
		if filho:IsA("Model") and Alvos.vivo(filho) then
			table.insert(lista, filho)
			vistos[filho] = true
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if c and not vistos[c] and Alvos.vivo(c) then
			table.insert(lista, c)
			vistos[c] = true
		end
	end
	-- bonecos e bots dentro de pastas (ex.: Campo de Treino) usam a etiqueta "Personagem"
	for _, m in ipairs(CollectionService:GetTagged("Personagem")) do
		if m:IsA("Model") and not vistos[m] and Alvos.vivo(m) then
			table.insert(lista, m)
			vistos[m] = true
		end
	end
	return lista
end

local function filtrar(lista: { Model }, dono: Model, quem: string): { Model }
	local saida: { Model } = {}
	for _, m in ipairs(lista) do
		if quem == "inimigos" and Alvos.inimigos(dono, m) then
			table.insert(saida, m)
		elseif quem == "aliados" and Alvos.aliados(dono, m) then
			table.insert(saida, m)
		elseif quem == "todos" then
			table.insert(saida, m)
		end
	end
	return saida
end

-- Personagens com a raiz dentro de uma esfera. quem: "inimigos", "aliados" ou "todos".
function Alvos.naEsfera(centro: Vector3, raio: number, dono: Model, quem: string?): { Model }
	local dentro: { Model } = {}
	for _, m in ipairs(Alvos.todos()) do
		local r = Alvos.raiz(m)
		if r then
			-- conta o tamanho do alvo para não errar gigantes como o Titã
			local folga = math.max(r.Size.X, r.Size.Z) * 0.5
			if (r.Position - centro).Magnitude <= raio + folga then
				table.insert(dentro, m)
			end
		end
	end
	return filtrar(dentro, dono, quem or "inimigos")
end

-- Personagens com a raiz dentro de uma caixa orientada.
function Alvos.naCaixa(cf: CFrame, tamanho: Vector3, dono: Model, quem: string?): { Model }
	local dentro: { Model } = {}
	local meio = tamanho / 2
	for _, m in ipairs(Alvos.todos()) do
		local r = Alvos.raiz(m)
		if r then
			local folga = r.Size / 2
			local p = cf:PointToObjectSpace(r.Position)
			if
				math.abs(p.X) <= meio.X + folga.X
				and math.abs(p.Y) <= meio.Y + folga.Y
				and math.abs(p.Z) <= meio.Z + folga.Z
			then
				table.insert(dentro, m)
			end
		end
	end
	return filtrar(dentro, dono, quem or "inimigos")
end

-- Personagens perto de uma linha (feixes que atravessam todo mundo).
function Alvos.naLinha(origem: Vector3, fim: Vector3, largura: number, dono: Model, quem: string?): { Model }
	local dentro: { Model } = {}
	local eixo = fim - origem
	local comp = eixo.Magnitude
	if comp < 0.01 then
		return dentro
	end
	local dir = eixo / comp
	for _, m in ipairs(Alvos.todos()) do
		local r = Alvos.raiz(m)
		if r then
			local rel = r.Position - origem
			local t = math.clamp(rel:Dot(dir), 0, comp)
			local perto = origem + dir * t
			local folga = math.max(r.Size.X, r.Size.Y) * 0.5
			if (r.Position - perto).Magnitude <= largura + folga then
				table.insert(dentro, m)
			end
		end
	end
	return filtrar(dentro, dono, quem or "inimigos")
end

-- O personagem mais perto de onde o jogador mira (ângulo pequeno + distância).
function Alvos.maisPertoDaMira(
	origem: Vector3,
	mira: Vector3,
	alcance: number,
	dono: Model,
	quem: string?,
	ignorar: { [Model]: boolean }?
): Model?
	local dir = mira - origem
	if dir.Magnitude < 0.01 then
		return nil
	end
	dir = dir.Unit
	local melhor: Model? = nil
	local melhorNota = math.huge
	for _, m in ipairs(filtrar(Alvos.todos(), dono, quem or "inimigos")) do
		local r = Alvos.raiz(m)
		if r and not (ignorar and ignorar[m]) then
			local rel = r.Position - origem
			local dist = rel.Magnitude
			if dist <= alcance and dist > 0.01 then
				local cos = rel.Unit:Dot(dir)
				if cos > 0.8 then -- cone de ~37 graus
					local nota = (1 - cos) * 200 + dist * 0.2
					if nota < melhorNota then
						melhorNota = nota
						melhor = m
					end
				end
			end
		end
	end
	return melhor
end

-- RaycastParams que ignora o dono e os efeitos visuais.
function Alvos.parametros(ignorar: { Instance }): RaycastParams
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local lista = table.clone(ignorar)
	table.insert(lista, pastaEfeitos)
	p.FilterDescendantsInstances = lista
	p.IgnoreWater = true
	return p
end

return Alvos
