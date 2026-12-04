--!strict
-- Monta um personagem jogável em rig R15 a partir das MeshParts importadas do .fbx
-- (gerado por modelagem/gerar.py) usando as medidas exatas de Dados.luau.
--
-- Fluxo no Studio:
--   1. Importe cada arquivo de modelagem/saida/fbx/<Id>.fbx pelo 3D Importer.
--   2. Coloque o Model importado dentro de uma pasta (ex.: ServerStorage.ModelosPersonagens)
--      com o mesmo nome do id em Dados.luau ("Soberano", "ForjaSolar", ...).
--   3. Chame Montador.montar("ForjaSolar", ServerStorage.ModelosPersonagens.ForjaSolar).

local Dados = require(script.Parent.Dados)

local Montador = {}

type JuntaDef = {
	nome: string,
	p0: string,
	p1: string,
	anexo: string,
}

local PARTES_R15: { string } = {
	"Head",
	"UpperTorso",
	"LowerTorso",
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
	"LeftUpperLeg",
	"LeftLowerLeg",
	"LeftFoot",
	"RightUpperLeg",
	"RightLowerLeg",
	"RightFoot",
}

local JUNTAS: { JuntaDef } = {
	{ nome = "Root", p0 = "HumanoidRootPart", p1 = "LowerTorso", anexo = "RootRigAttachment" },
	{ nome = "Waist", p0 = "LowerTorso", p1 = "UpperTorso", anexo = "WaistRigAttachment" },
	{ nome = "Neck", p0 = "UpperTorso", p1 = "Head", anexo = "NeckRigAttachment" },
	{ nome = "LeftShoulder", p0 = "UpperTorso", p1 = "LeftUpperArm", anexo = "LeftShoulderRigAttachment" },
	{ nome = "LeftElbow", p0 = "LeftUpperArm", p1 = "LeftLowerArm", anexo = "LeftElbowRigAttachment" },
	{ nome = "LeftWrist", p0 = "LeftLowerArm", p1 = "LeftHand", anexo = "LeftWristRigAttachment" },
	{ nome = "RightShoulder", p0 = "UpperTorso", p1 = "RightUpperArm", anexo = "RightShoulderRigAttachment" },
	{ nome = "RightElbow", p0 = "RightUpperArm", p1 = "RightLowerArm", anexo = "RightElbowRigAttachment" },
	{ nome = "RightWrist", p0 = "RightLowerArm", p1 = "RightHand", anexo = "RightWristRigAttachment" },
	{ nome = "LeftHip", p0 = "LowerTorso", p1 = "LeftUpperLeg", anexo = "LeftHipRigAttachment" },
	{ nome = "LeftKnee", p0 = "LeftUpperLeg", p1 = "LeftLowerLeg", anexo = "LeftKneeRigAttachment" },
	{ nome = "LeftAnkle", p0 = "LeftLowerLeg", p1 = "LeftFoot", anexo = "LeftAnkleRigAttachment" },
	{ nome = "RightHip", p0 = "LowerTorso", p1 = "RightUpperLeg", anexo = "RightHipRigAttachment" },
	{ nome = "RightKnee", p0 = "RightUpperLeg", p1 = "RightLowerLeg", anexo = "RightKneeRigAttachment" },
	{ nome = "RightAnkle", p0 = "RightLowerLeg", p1 = "RightFoot", anexo = "RightAnkleRigAttachment" },
}

local COLIDE_PARTE: { [string]: boolean } = {
	Head = true,
	UpperTorso = true,
	LowerTorso = true,
}

local function encontrarMalha(origem: Instance, nome: string): BasePart
	local encontrada = origem:FindFirstChild(nome, true)
	if not encontrada or not encontrada:IsA("BasePart") then
		error(string.format("Montador: malha '%s' não encontrada em '%s'", nome, origem:GetFullName()))
	end
	return encontrada
end

local function prepararParteBase(original: BasePart, nome: string, centro: Vector3, tamanho: Vector3): BasePart
	local clone = original:Clone()
	clone.Name = nome
	clone.Anchored = false
	clone.CanCollide = COLIDE_PARTE[nome] == true
	clone.CanTouch = true
	clone.CanQuery = true
	clone.Massless = false
	clone.CastShadow = true
	clone.Size = tamanho
	clone.CFrame = CFrame.new(centro)
	return clone
end

local function prepararNeon(
	original: BasePart,
	nome: string,
	info: Dados.Neon,
	partePai: BasePart
): BasePart
	local clone = original:Clone()
	clone.Name = nome
	-- SurfaceAppearance sobrescreve Material.Neon e Color; removemos nas peças emissivas
	for _, filho in ipairs(clone:GetChildren()) do
		if filho:IsA("SurfaceAppearance") then
			filho:Destroy()
		end
	end
	clone.Material = Enum.Material.Neon
	clone.Color = info.cor
	clone.Anchored = false
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	clone.Massless = true
	clone.CastShadow = false
	clone.Size = info.tamanho
	clone.CFrame = CFrame.new(info.centro)

	local solda = Instance.new("WeldConstraint")
	solda.Name = "Solda_" .. nome
	solda.Part0 = partePai
	solda.Part1 = clone
	solda.Parent = clone

	return clone
end

local function criarAnexo(parte: BasePart, nome: string, offset: Vector3)
	local att = Instance.new("Attachment")
	att.Name = nome
	att.CFrame = CFrame.new(offset)
	att.Parent = parte
end

function Montador.listar(): { string }
	local ids: { string } = {}
	for id in pairs(Dados) do
		table.insert(ids, id)
	end
	table.sort(ids)
	return ids
end

function Montador.obterDados(id: string): Dados.Personagem?
	return Dados[id]
end

function Montador.montar(id: string, origem: Instance): Model
	local spec = Dados[id]
	if not spec then
		error(string.format("Montador: personagem desconhecido '%s'", id))
	end

	local modelo = Instance.new("Model")
	modelo.Name = id
	modelo:SetAttribute("PersonagemId", id)
	modelo:SetAttribute("PersonagemNome", spec.nome)
	modelo:SetAttribute("PersonagemPapel", spec.papel)
	modelo:SetAttribute("PersonagemEscala", spec.escala)

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = spec.tamanhoRaiz
	root.CFrame = CFrame.new(spec.raiz)
	root.Transparency = 1
	root.Anchored = false
	root.CanCollide = false
	root.CanTouch = true
	root.CanQuery = true
	root.RootPriority = 127
	root.TopSurface = Enum.SurfaceType.Smooth
	root.BottomSurface = Enum.SurfaceType.Smooth
	root.Parent = modelo
	modelo.PrimaryPart = root

	local partes: { [string]: BasePart } = {
		HumanoidRootPart = root,
	}
	local centros: { [string]: Vector3 } = {
		HumanoidRootPart = spec.raiz,
	}

	for _, nomeParte in ipairs(PARTES_R15) do
		local info = spec.partes[nomeParte]
		if not info then
			error(string.format("Montador: dados sem a parte '%s' em '%s'", nomeParte, id))
		end
		local malha = encontrarMalha(origem, nomeParte)
		local parte = prepararParteBase(malha, nomeParte, info.centro, info.tamanho)
		parte.Parent = modelo
		partes[nomeParte] = parte
		centros[nomeParte] = info.centro
	end

	for _, j in ipairs(JUNTAS) do
		local posJunta = spec.juntas[j.nome]
		local p0 = partes[j.p0]
		local p1 = partes[j.p1]
		local off0 = posJunta - centros[j.p0]
		local off1 = posJunta - centros[j.p1]

		criarAnexo(p0, j.anexo, off0)
		criarAnexo(p1, j.anexo, off1)

		local motor = Instance.new("Motor6D")
		motor.Name = j.nome
		motor.Part0 = p0
		motor.Part1 = p1
		motor.C0 = CFrame.new(off0)
		motor.C1 = CFrame.new(off1)
		motor.Parent = p1
	end

	for nomeNeon, info in pairs(spec.neon) do
		local partePai = partes[info.parte]
		if not partePai then
			error(string.format("Montador: neon '%s' aponta para parte inexistente '%s'", nomeNeon, info.parte))
		end
		local malha = encontrarMalha(origem, nomeNeon)
		local peca = prepararNeon(malha, nomeNeon, info, partePai)
		peca.Parent = modelo
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.HipHeight = spec.alturaQuadril
	humanoid.AutoRotate = true
	humanoid.DisplayName = spec.nome
	humanoid.Parent = modelo

	local animator = Instance.new("Animator")
	animator.Parent = humanoid

	return modelo
end

function Montador.aplicarNoJogador(jogador: Player, id: string, pastaModelos: Instance, destinoChao: CFrame?): Model
	local origem = pastaModelos:FindFirstChild(id)
	if not origem then
		error(string.format("Montador: modelo '%s' não encontrado em '%s'", id, pastaModelos:GetFullName()))
	end

	local antigo = jogador.Character
	local spec = Dados[id]
	local alvoPivot: CFrame? = nil
	if destinoChao then
		alvoPivot = destinoChao * CFrame.new(0, spec.raiz.Y, 0)
	elseif antigo then
		local pivotAntigo = antigo:GetPivot()
		local humAntigo = antigo:FindFirstChildOfClass("Humanoid")
		local rootAntigo = antigo:FindFirstChild("HumanoidRootPart") :: BasePart?
		local alturaAntiga = if humAntigo and rootAntigo
			then humAntigo.HipHeight + rootAntigo.Size.Y / 2
			else 3
		alvoPivot = pivotAntigo * CFrame.new(0, spec.raiz.Y - alturaAntiga, 0)
	end

	local modelo = Montador.montar(id, origem)
	modelo.Name = jogador.Name
	if alvoPivot then
		modelo:PivotTo(alvoPivot)
	end

	jogador.Character = modelo
	modelo.Parent = workspace

	if antigo and antigo.Parent then
		antigo:Destroy()
	end

	return modelo
end

return Montador
