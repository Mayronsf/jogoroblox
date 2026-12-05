--!strict
-- Bonecos de treino: alvos parados que mostram o dano por segundo e voltam à vida cheia
-- depois de 4 s sem apanhar. Usados no Campo de Treino e no teste do Studio.
--
-- Lado do boneco: "Boneco" (inimigo de todos), "Heroi" (aliado dos heróis) ou
-- "Vilao" (inimigo dos heróis: serve para testar as regras de controle no chefão).

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Dano = require(script.Parent.Dano)

local Bonecos = {}

local VIDA = 100000

type Sessao = { inicio: number, ultimo: number, total: number }
local sessoes: { [Model]: Sessao } = {}
local ativos: { [Model]: boolean } = {}

export type Opcoes = {
	escala: number?,
	pai: Instance?,
	rotulo: string?, -- texto fixo embaixo do nome (ex.: "40 m")
}

function Bonecos.criar(nome: string, lado: string, cor: Color3, cf: CFrame, opcoes: Opcoes?): Model
	local op: Opcoes = opcoes or {}
	local s = op.escala or 1
	local m = Instance.new("Model")
	m.Name = nome

	local METAL = Color3.fromRGB(110, 116, 128)
	local ESCURO = Color3.fromRGB(42, 45, 54)

	local function bloco(n: string, tamanho: Vector3, offset: CFrame, c: Color3, material: Enum.Material?): Part
		local p = Instance.new("Part")
		p.Name = n
		p.Size = tamanho * s
		p.Color = c
		p.Material = material or Enum.Material.Metal
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.CFrame = cf * CFrame.new(offset.Position * s) * offset.Rotation
		p.Anchored = true
		p.Parent = m
		return p
	end
	local function luz(n: string, tamanho: Vector3, offset: CFrame): Part
		local p = bloco(n, tamanho, offset, cor, Enum.Material.Neon)
		p.CanCollide = false
		p.CastShadow = false
		return p
	end

	-- robô de treino: frente para -Z
	local raiz = bloco("HumanoidRootPart", Vector3.new(2, 2, 1), CFrame.new(0, 3.4, 0), cor)
	raiz.Transparency = 1
	raiz.CanCollide = false
	-- base sextavada com anel aceso
	local base = bloco("Base", Vector3.new(0.5, 4.2, 4.2), CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), ESCURO)
	base.Shape = Enum.PartType.Cylinder
	local anel = luz("AnelBase", Vector3.new(0.12, 4.5, 4.5), CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.rad(90)))
	anel.Shape = Enum.PartType.Cylinder
	anel.Transparency = 0.3
	-- pernas
	for _, x in ipairs({ -0.55, 0.55 }) do
		bloco("Perna", Vector3.new(0.75, 1.8, 0.8), CFrame.new(x, 1.4, 0), METAL)
		bloco("Joelho", Vector3.new(0.85, 0.35, 0.9), CFrame.new(x, 1.55, -0.05), ESCURO)
		bloco("Pe", Vector3.new(0.9, 0.4, 1.2), CFrame.new(x, 0.7, -0.15), ESCURO)
	end
	bloco("Quadril", Vector3.new(1.9, 0.6, 1), CFrame.new(0, 2.55, 0), ESCURO)
	-- tronco com placa colorida e núcleo
	bloco("Torso", Vector3.new(2.3, 2.2, 1.3), CFrame.new(0, 3.9, 0), METAL)
	bloco("Placa", Vector3.new(1.6, 1.3, 0.2), CFrame.new(0, 4.1, -0.7), cor:Lerp(Color3.new(0, 0, 0), 0.35))
	luz("Nucleo", Vector3.new(0.55, 0.55, 0.15), CFrame.new(0, 4.1, -0.82))
	bloco("Mochila", Vector3.new(1.5, 1.5, 0.5), CFrame.new(0, 4, 0.85), ESCURO)
	luz("Exaustor", Vector3.new(1.1, 0.15, 0.1), CFrame.new(0, 3.55, 1.12))
	-- ombros e braços
	for _, x in ipairs({ -1, 1 }) do
		bloco("Ombro", Vector3.new(0.95, 0.75, 1.1), CFrame.new(x * 1.6, 4.75, 0), ESCURO)
		bloco("Braco", Vector3.new(0.65, 1.9, 0.7), CFrame.new(x * 1.6, 3.6, 0), METAL)
		bloco("Mao", Vector3.new(0.75, 0.6, 0.8), CFrame.new(x * 1.6, 2.45, 0), ESCURO)
		luz("Faixa", Vector3.new(0.68, 0.12, 0.73), CFrame.new(x * 1.6, 3.2, 0))
	end
	-- cabeça com visor e antena
	bloco("Pescoco", Vector3.new(0.6, 0.35, 0.6), CFrame.new(0, 5.15, 0), ESCURO)
	bloco("Head", Vector3.new(1.4, 1.15, 1.25), CFrame.new(0, 5.85, 0), METAL)
	bloco("VisorFundo", Vector3.new(1.2, 0.45, 0.1), CFrame.new(0, 5.9, -0.66), Color3.fromRGB(15, 15, 20), Enum.Material.Glass)
	luz("Visor", Vector3.new(1.0, 0.14, 0.12), CFrame.new(0, 5.9, -0.7))
	bloco("Antena", Vector3.new(0.1, 0.7, 0.1), CFrame.new(0.45, 6.75, 0), ESCURO)
	luz("PontaAntena", Vector3.new(0.22, 0.22, 0.22), CFrame.new(0.45, 7.15, 0))
	m.PrimaryPart = raiz

	local h = Instance.new("Humanoid")
	h.RigType = Enum.HumanoidRigType.R6
	h.MaxHealth = VIDA
	h.Health = VIDA
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.BreakJointsOnDeath = false
	h.RequiresNeck = false
	h.Parent = m

	m:SetAttribute("Lado", lado)
	m:SetAttribute("Altura", 7.2 * s)
	m:SetAttribute("PersonagemNome", nome)
	m:SetAttribute("Boneco", true)

	local placa = Instance.new("BillboardGui")
	placa.Name = "Placa"
	-- tamanho em studs: fica pequeno de longe e não cobre a arena
	placa.Size = UDim2.fromScale(7 * s, 1.8 * s)
	placa.StudsOffset = Vector3.new(0, 4.6 * s, 0)
	placa.AlwaysOnTop = false
	placa.MaxDistance = 90
	placa.Adornee = raiz
	local texto = Instance.new("TextLabel")
	texto.Name = "Texto"
	texto.BackgroundTransparency = 0.35
	texto.BackgroundColor3 = Color3.fromRGB(15, 12, 20)
	texto.Size = UDim2.fromScale(1, 1)
	texto.Font = Enum.Font.GothamBold
	texto.TextColor3 = Color3.new(1, 1, 1)
	texto.TextScaled = true
	local cabecalho = if op.rotulo then nome .. " · " .. op.rotulo else nome
	texto.Text = cabecalho .. "\nbata para medir"
	texto.Parent = placa
	-- Parent na própria BasePart (raiz) para nunca aparecer órfã na origem (0,0,0) do Lobby com StreamingEnabled!
	placa.Parent = raiz
	m:SetAttribute("Cabecalho", cabecalho)

	m.Parent = op.pai or workspace
	CollectionService:AddTag(m, "Personagem")
	ativos[m] = true
	m.Destroying:Once(function()
		ativos[m] = nil
		sessoes[m] = nil
	end)
	return m
end

-- Move o boneco entre dois pontos, ida e volta (para testar mira e golpes teleguiados).
function Bonecos.andarEntre(m: Model, a: CFrame, b: CFrame, velocidade: number)
	local dist = (b.Position - a.Position).Magnitude
	local t = 0
	local conexao: RBXScriptConnection
	conexao = RunService.Heartbeat:Connect(function(dt)
		if not m.Parent then
			conexao:Disconnect()
			return
		end
		t += dt * velocidade / math.max(dist, 1)
		local f = (math.sin(t * math.pi) + 1) / 2
		m:PivotTo(a:Lerp(b, f))
	end)
end

Dano.aoAplicar:Connect(function(_atacante: Model?, alvo: Model, valor: number)
	if not ativos[alvo] then
		return
	end
	local t = os.clock()
	local s = sessoes[alvo]
	if not s or t - s.ultimo > 4 then
		s = { inicio = t, ultimo = t, total = 0 }
		sessoes[alvo] = s
	end
	s.ultimo = t
	s.total += valor
	-- pisca o visor e o núcleo de branco
	for _, nome in ipairs({ "Visor", "Nucleo" }) do
		local p = alvo:FindFirstChild(nome) :: BasePart?
		if p then
			local original = p:GetAttribute("CorOriginal") or p.Color
			p:SetAttribute("CorOriginal", original)
			p.Color = Color3.new(1, 1, 1)
			task.delay(0.08, function()
				p.Color = original :: Color3
			end)
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.25)
		local t = os.clock()
		for m in pairs(ativos) do
			local s = sessoes[m]
			if s then
				local placa = m:FindFirstChild("Placa", true)
				local texto = placa and placa:FindFirstChild("Texto") :: TextLabel?
				local h = m:FindFirstChildOfClass("Humanoid")
				local cab = m:GetAttribute("Cabecalho")
				if texto then
					local duracao = math.max(s.ultimo - s.inicio, 1)
					texto.Text =
						string.format("%s\n%.0f dano/s · total %.0f", tostring(cab), s.total / duracao, s.total)
				end
				if t - s.ultimo > 4 and h then
					h.Health = h.MaxHealth
				end
			end
		end
	end
end)

return Bonecos
