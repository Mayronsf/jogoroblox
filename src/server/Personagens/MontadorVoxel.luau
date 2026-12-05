--!strict
-- MontadorVoxel: monta rigs R15 voxel 3D fiéis às medidas exatas de Dados.luau
-- para todos os 30 personagens quando os .fbx ainda não foram importados em
-- ServerStorage.ModelosPersonagens.
--
-- Assim a Vitrine 3D (Armário, Seleção, Tela do Tirano, Elenco pós-jogo e HUD de Combate)
-- e o gameplay (Treino e Partidas) já exibem os 30 heróis e vilões em 3D!

local Dados = require(script.Parent.Dados)
local ArmaduraQuebravel = require(script.Parent.ArmaduraQuebravel)

local MontadorVoxel = {}

type Estilo = {
	cabeca: Color3,
	torso: Color3,
	cinto: Color3,
	bracos: Color3,
	maos: Color3,
	pernas: Color3,
	botas: Color3,
	olhos: Color3?,
	cabelo: Color3?,
	capa: Color3?,
	capuz: Color3?,
	peito: Color3?,
	ombros: Color3?,
	manopla: Color3?,
	asas: Color3?,
	elmo: Color3?,
	material: Enum.Material?,
}

local PELE = Color3.fromRGB(224, 182, 148)
local PELE_CLARA = Color3.fromRGB(234, 196, 166)
local PELE_MORENA = Color3.fromRGB(168, 122, 88)
local PELE_ESCURA = Color3.fromRGB(108, 72, 52)
local OURO = Color3.fromRGB(218, 178, 74)
local PRATA = Color3.fromRGB(174, 182, 190)
local ACO = Color3.fromRGB(76, 84, 92)
local PRETO = Color3.fromRGB(26, 28, 34)
local BRANCO = Color3.fromRGB(236, 240, 246)
local VERMELHO = Color3.fromRGB(182, 34, 38)
local AZUL = Color3.fromRGB(36, 74, 152)
local AZUL_CLARO = Color3.fromRGB(52, 126, 214)
local VERDE_DOOM = Color3.fromRGB(26, 102, 52)

local ESTILOS: { [string]: Estilo } = {
	Soberano = {
		cabeca = PRATA,
		torso = VERDE_DOOM,
		cinto = Color3.fromRGB(118, 86, 44),
		bracos = ACO,
		maos = PRATA,
		pernas = ACO,
		botas = Color3.fromRGB(48, 54, 58),
		olhos = Color3.fromRGB(77, 255, 124),
		capa = VERDE_DOOM,
		capuz = VERDE_DOOM,
		ombros = PRATA,
		material = Enum.Material.Metal,
	},
	Tita = {
		cabeca = Color3.fromRGB(128, 88, 168),
		torso = OURO,
		cinto = Color3.fromRGB(164, 128, 52),
		bracos = Color3.fromRGB(122, 84, 160),
		maos = Color3.fromRGB(122, 84, 160),
		pernas = Color3.fromRGB(38, 36, 46),
		botas = OURO,
		olhos = Color3.fromRGB(180, 120, 255),
		elmo = OURO,
		ombros = OURO,
		manopla = Color3.fromRGB(228, 186, 68),
		material = Enum.Material.Metal,
	},
	ForjaSolar = {
		cabeca = VERMELHO,
		torso = VERMELHO,
		cinto = OURO,
		bracos = OURO,
		maos = VERMELHO,
		pernas = VERMELHO,
		botas = OURO,
		olhos = Color3.fromRGB(110, 240, 255),
		peito = Color3.fromRGB(110, 240, 255),
		ombros = VERMELHO,
		material = Enum.Material.Metal,
	},
	Tecelao = {
		cabeca = Color3.fromRGB(198, 32, 38),
		torso = Color3.fromRGB(198, 32, 38),
		cinto = Color3.fromRGB(30, 50, 122),
		bracos = Color3.fromRGB(198, 32, 38),
		maos = Color3.fromRGB(198, 32, 38),
		pernas = Color3.fromRGB(30, 50, 122),
		botas = Color3.fromRGB(198, 32, 38),
		olhos = BRANCO,
		peito = OURO,
	},
	Cronomante = {
		cabeca = PELE,
		torso = Color3.fromRGB(28, 54, 120),
		cinto = Color3.fromRGB(108, 72, 42),
		bracos = Color3.fromRGB(28, 54, 120),
		maos = PELE,
		pernas = Color3.fromRGB(22, 36, 74),
		botas = Color3.fromRGB(48, 36, 28),
		cabelo = Color3.fromRGB(38, 32, 30),
		capa = Color3.fromRGB(172, 28, 36),
		peito = Color3.fromRGB(70, 255, 130),
	},
	Corsario = {
		cabeca = Color3.fromRGB(122, 128, 138),
		torso = Color3.fromRGB(132, 36, 44),
		cinto = Color3.fromRGB(64, 48, 42),
		bracos = Color3.fromRGB(132, 36, 44),
		maos = Color3.fromRGB(54, 44, 42),
		pernas = Color3.fromRGB(48, 50, 58),
		botas = Color3.fromRGB(36, 32, 34),
		olhos = Color3.fromRGB(255, 64, 64),
		cabelo = Color3.fromRGB(128, 86, 46),
	},
	Arauto = {
		cabeca = PELE,
		torso = Color3.fromRGB(52, 60, 74),
		cinto = Color3.fromRGB(40, 44, 54),
		bracos = Color3.fromRGB(52, 60, 74),
		maos = PELE,
		pernas = Color3.fromRGB(38, 42, 52),
		botas = Color3.fromRGB(64, 52, 46),
		olhos = Color3.fromRGB(120, 220, 255),
		cabelo = Color3.fromRGB(220, 186, 98),
		capa = VERMELHO,
		peito = PRATA,
		ombros = PRATA,
	},
	Automato = {
		cabeca = Color3.fromRGB(168, 46, 74),
		torso = Color3.fromRGB(32, 120, 88),
		cinto = OURO,
		bracos = Color3.fromRGB(32, 120, 88),
		maos = OURO,
		pernas = Color3.fromRGB(32, 120, 88),
		botas = OURO,
		olhos = Color3.fromRGB(255, 228, 110),
		capa = Color3.fromRGB(224, 184, 66),
		peito = Color3.fromRGB(255, 218, 72),
	},
	DamaDoCaos = {
		cabeca = PELE_CLARA,
		torso = Color3.fromRGB(158, 22, 34),
		cinto = Color3.fromRGB(88, 16, 24),
		bracos = Color3.fromRGB(132, 20, 32),
		maos = Color3.fromRGB(255, 62, 74),
		pernas = Color3.fromRGB(42, 22, 28),
		botas = Color3.fromRGB(82, 18, 24),
		olhos = Color3.fromRGB(255, 58, 72),
		cabelo = Color3.fromRGB(136, 56, 36),
		elmo = Color3.fromRGB(178, 24, 38),
	},
	Colosso = {
		cabeca = VERMELHO,
		torso = VERMELHO,
		cinto = OURO,
		bracos = VERMELHO,
		maos = OURO,
		pernas = VERMELHO,
		botas = OURO,
		olhos = Color3.fromRGB(120, 240, 255),
		peito = Color3.fromRGB(120, 240, 255),
		ombros = OURO,
		material = Enum.Material.Metal,
	},
	Artilheiro = {
		cabeca = Color3.fromRGB(70, 74, 84),
		torso = Color3.fromRGB(58, 62, 70),
		cinto = Color3.fromRGB(110, 116, 126),
		bracos = Color3.fromRGB(70, 74, 84),
		maos = Color3.fromRGB(46, 50, 58),
		pernas = Color3.fromRGB(58, 62, 70),
		botas = Color3.fromRGB(108, 114, 124),
		olhos = Color3.fromRGB(255, 62, 62),
		peito = Color3.fromRGB(255, 62, 62),
		ombros = PRATA,
		material = Enum.Material.Metal,
	},
	Rapina = {
		cabeca = PELE,
		torso = Color3.fromRGB(54, 34, 86),
		cinto = PRETO,
		bracos = Color3.fromRGB(36, 34, 44),
		maos = PRETO,
		pernas = Color3.fromRGB(34, 34, 42),
		botas = PRETO,
		cabelo = Color3.fromRGB(96, 68, 44),
		peito = Color3.fromRGB(142, 78, 214),
	},
	Furia = {
		cabeca = Color3.fromRGB(66, 168, 72),
		torso = Color3.fromRGB(62, 164, 68),
		cinto = Color3.fromRGB(92, 46, 124),
		bracos = Color3.fromRGB(62, 164, 68),
		maos = Color3.fromRGB(56, 152, 62),
		pernas = Color3.fromRGB(92, 46, 124),
		botas = Color3.fromRGB(62, 164, 68),
		olhos = Color3.fromRGB(170, 255, 130),
		cabelo = PRETO,
	},
	Estrela = {
		cabeca = AZUL,
		torso = AZUL,
		cinto = Color3.fromRGB(116, 72, 44),
		bracos = AZUL,
		maos = VERMELHO,
		pernas = AZUL,
		botas = VERMELHO,
		peito = BRANCO,
		elmo = AZUL,
	},
	AsaEstelar = {
		cabeca = PELE_ESCURA,
		torso = BRANCO,
		cinto = AZUL,
		bracos = AZUL,
		maos = VERMELHO,
		pernas = AZUL,
		botas = VERMELHO,
		olhos = Color3.fromRGB(255, 70, 70),
		asas = Color3.fromRGB(186, 40, 44),
		peito = AZUL,
	},
	Garra = {
		cabeca = Color3.fromRGB(232, 188, 38),
		torso = Color3.fromRGB(232, 188, 38),
		cinto = VERMELHO,
		bracos = PELE,
		maos = AZUL,
		pernas = Color3.fromRGB(232, 188, 38),
		botas = AZUL,
		olhos = BRANCO,
		elmo = PRETO,
		ombros = AZUL,
	},
	RaioRubi = {
		cabeca = AZUL,
		torso = AZUL,
		cinto = Color3.fromRGB(234, 192, 44),
		bracos = AZUL,
		maos = Color3.fromRGB(234, 192, 44),
		pernas = AZUL,
		botas = Color3.fromRGB(234, 192, 44),
		olhos = Color3.fromRGB(255, 42, 42),
		cabelo = Color3.fromRGB(112, 72, 42),
		peito = Color3.fromRGB(234, 192, 44),
	},
	Tempesta = {
		cabeca = PELE_ESCURA,
		torso = PRETO,
		cinto = OURO,
		bracos = PRETO,
		maos = PELE_ESCURA,
		pernas = PRETO,
		botas = PRETO,
		olhos = BRANCO,
		cabelo = BRANCO,
		capa = Color3.fromRGB(224, 232, 242),
		ombros = OURO,
	},
	Magnetico = {
		cabeca = Color3.fromRGB(152, 26, 44),
		torso = Color3.fromRGB(152, 26, 44),
		cinto = Color3.fromRGB(108, 34, 128),
		bracos = Color3.fromRGB(152, 26, 44),
		maos = Color3.fromRGB(108, 34, 128),
		pernas = Color3.fromRGB(152, 26, 44),
		botas = Color3.fromRGB(108, 34, 128),
		olhos = Color3.fromRGB(210, 140, 255),
		elmo = Color3.fromRGB(152, 26, 44),
		capa = Color3.fromRGB(112, 30, 122),
	},
	Saltador = {
		cabeca = Color3.fromRGB(46, 62, 142),
		torso = VERMELHO,
		cinto = PRETO,
		bracos = PRETO,
		maos = BRANCO,
		pernas = PRETO,
		botas = VERMELHO,
		olhos = Color3.fromRGB(255, 224, 62),
		cabelo = Color3.fromRGB(24, 30, 68),
		ombros = VERMELHO,
	},
	Mentor = {
		cabeca = PELE,
		torso = Color3.fromRGB(46, 52, 64),
		cinto = Color3.fromRGB(32, 36, 44),
		bracos = Color3.fromRGB(46, 52, 64),
		maos = PELE,
		pernas = Color3.fromRGB(36, 40, 50),
		botas = PRETO,
		peito = BRANCO,
	},
	Baralho = {
		cabeca = PELE,
		torso = Color3.fromRGB(154, 42, 114),
		cinto = Color3.fromRGB(112, 72, 46),
		bracos = Color3.fromRGB(116, 76, 48),
		maos = PRETO,
		pernas = Color3.fromRGB(34, 38, 66),
		botas = Color3.fromRGB(54, 56, 66),
		olhos = Color3.fromRGB(255, 96, 196),
		cabelo = Color3.fromRGB(106, 62, 38),
		capa = Color3.fromRGB(116, 76, 48),
	},
	Fenix = {
		cabeca = PELE_CLARA,
		torso = Color3.fromRGB(34, 128, 66),
		cinto = OURO,
		bracos = Color3.fromRGB(34, 128, 66),
		maos = OURO,
		pernas = Color3.fromRGB(34, 128, 66),
		botas = OURO,
		olhos = Color3.fromRGB(255, 196, 54),
		cabelo = Color3.fromRGB(218, 78, 32),
		peito = OURO,
		asas = Color3.fromRGB(255, 148, 36),
	},
	Sifao = {
		cabeca = PELE_CLARA,
		torso = Color3.fromRGB(224, 186, 46),
		cinto = Color3.fromRGB(122, 76, 44),
		bracos = Color3.fromRGB(122, 76, 44),
		maos = Color3.fromRGB(46, 130, 62),
		pernas = Color3.fromRGB(46, 130, 62),
		botas = Color3.fromRGB(224, 186, 46),
		cabelo = Color3.fromRGB(118, 68, 36),
		peito = Color3.fromRGB(46, 130, 62),
	},
	Camaleao = {
		cabeca = Color3.fromRGB(50, 102, 184),
		torso = BRANCO,
		cinto = Color3.fromRGB(42, 48, 62),
		bracos = Color3.fromRGB(50, 102, 184),
		maos = Color3.fromRGB(50, 102, 184),
		pernas = BRANCO,
		botas = BRANCO,
		olhos = Color3.fromRGB(255, 198, 52),
		cabelo = Color3.fromRGB(178, 36, 36),
	},
	Elastico = {
		cabeca = PELE,
		torso = AZUL_CLARO,
		cinto = BRANCO,
		bracos = AZUL_CLARO,
		maos = BRANCO,
		pernas = AZUL_CLARO,
		botas = BRANCO,
		cabelo = Color3.fromRGB(64, 52, 46),
		peito = BRANCO,
		ombros = BRANCO,
	},
	Invisivel = {
		cabeca = PELE_CLARA,
		torso = AZUL_CLARO,
		cinto = BRANCO,
		bracos = AZUL_CLARO,
		maos = BRANCO,
		pernas = AZUL_CLARO,
		botas = BRANCO,
		cabelo = Color3.fromRGB(234, 206, 118),
		peito = BRANCO,
		ombros = BRANCO,
	},
	TochaHumano = {
		cabeca = PELE,
		torso = AZUL_CLARO,
		cinto = BRANCO,
		bracos = AZUL_CLARO,
		maos = BRANCO,
		pernas = AZUL_CLARO,
		botas = BRANCO,
		cabelo = Color3.fromRGB(232, 196, 86),
		peito = BRANCO,
		ombros = BRANCO,
	},
	Tocha = {
		cabeca = Color3.fromRGB(255, 150, 36),
		torso = Color3.fromRGB(255, 112, 24),
		cinto = Color3.fromRGB(255, 210, 66),
		bracos = Color3.fromRGB(255, 128, 28),
		maos = Color3.fromRGB(255, 220, 88),
		pernas = Color3.fromRGB(240, 92, 20),
		botas = Color3.fromRGB(255, 196, 52),
		olhos = BRANCO,
		material = Enum.Material.Neon,
	},
	Rocha = {
		cabeca = Color3.fromRGB(204, 114, 46),
		torso = Color3.fromRGB(204, 114, 46),
		cinto = AZUL_CLARO,
		bracos = Color3.fromRGB(196, 108, 42),
		maos = Color3.fromRGB(196, 108, 42),
		pernas = AZUL_CLARO,
		botas = Color3.fromRGB(196, 108, 42),
		olhos = Color3.fromRGB(112, 196, 255),
		material = Enum.Material.Slate,
	},
}

local PARTES_R15: { string } = {
	"Head", "UpperTorso", "LowerTorso",
	"LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightUpperArm", "RightLowerArm", "RightHand",
	"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
	"RightUpperLeg", "RightLowerLeg", "RightFoot",
}

local JUNTAS = {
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

local COLIDE_PARTE: { [string]: boolean } = { Head = true, UpperTorso = true, LowerTorso = true }

local function corDaParte(est: Estilo, nome: string): Color3
	if nome == "Head" then return est.cabeca
	elseif nome == "UpperTorso" then return est.torso
	elseif nome == "LowerTorso" then return est.cinto
	elseif nome == "LeftUpperArm" or nome == "RightUpperArm" or nome == "LeftLowerArm" or nome == "RightLowerArm" then return est.bracos
	elseif nome == "LeftHand" then return est.manopla or est.maos
	elseif nome == "RightHand" then return est.maos
	elseif nome == "LeftUpperLeg" or nome == "RightUpperLeg" or nome == "LeftLowerLeg" or nome == "RightLowerLeg" then return est.pernas
	else return est.botas end
end

local function detalheSoldado(modelo: Model, pai: BasePart, nome: string, tam: Vector3, offset: CFrame, cor: Color3, mat: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tam
	p.CFrame = pai.CFrame * offset
	p.Color = cor
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Anchored = false
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = modelo

	local w = Instance.new("WeldConstraint")
	w.Part0 = pai
	w.Part1 = p
	w.Parent = p
	return p
end

local SKINS_OVERRIDE: { [string]: { [string]: Estilo } } = {
	Soberano = {
		skin_monarca_ferro = {
			cabeca = BRANCO, torso = BRANCO, cinto = OURO, bracos = OURO, maos = BRANCO,
			pernas = BRANCO, botas = OURO, olhos = Color3.fromRGB(77, 255, 124),
			capa = BRANCO, capuz = BRANCO, ombros = OURO, material = Enum.Material.Metal,
		},
		skin_espectro_fenda = {
			cabeca = PRETO, torso = Color3.fromRGB(48, 22, 78), cinto = Color3.fromRGB(168, 72, 255),
			bracos = PRETO, maos = Color3.fromRGB(168, 72, 255), pernas = PRETO, botas = Color3.fromRGB(48, 22, 78),
			olhos = Color3.fromRGB(190, 92, 255), capa = Color3.fromRGB(36, 14, 58), capuz = Color3.fromRGB(36, 14, 58),
			ombros = Color3.fromRGB(168, 72, 255), material = Enum.Material.Metal,
		},
	},
	Tita = {
		skin_tita_guerra = {
			cabeca = Color3.fromRGB(118, 76, 156), torso = Color3.fromRGB(72, 64, 56), cinto = Color3.fromRGB(196, 48, 48),
			bracos = Color3.fromRGB(72, 64, 56), maos = Color3.fromRGB(196, 48, 48), pernas = PRETO, botas = OURO,
			olhos = Color3.fromRGB(255, 82, 82), elmo = Color3.fromRGB(218, 178, 74), ombros = Color3.fromRGB(196, 48, 48),
			manopla = Color3.fromRGB(240, 198, 74), material = Enum.Material.Metal,
		},
	},
	ForjaSolar = {
		skin_forja_real = {
			cabeca = PRATA, torso = PRATA, cinto = AZUL_CLARO, bracos = OURO, maos = PRATA,
			pernas = PRATA, botas = OURO, olhos = Color3.fromRGB(110, 240, 255),
			peito = Color3.fromRGB(110, 240, 255), ombros = OURO, material = Enum.Material.Metal,
		},
	},
}

function MontadorVoxel.montar(id: string, skinId: string?): Model
	local spec = Dados[id]
	if not spec then
		error("MontadorVoxel: personagem desconhecido '" .. tostring(id) .. "'")
	end
	local skinOverride = if skinId and SKINS_OVERRIDE[id] then SKINS_OVERRIDE[id][skinId] else nil
	local est: Estilo = skinOverride or ESTILOS[id] or {
		cabeca = PELE, torso = AZUL, cinto = PRETO, bracos = AZUL, maos = PELE, pernas = PRETO, botas = PRETO,
	}
	local matBase = est.material or Enum.Material.SmoothPlastic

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
	root.Parent = modelo
	modelo.PrimaryPart = root

	local partes: { [string]: BasePart } = { HumanoidRootPart = root }
	local centros: { [string]: Vector3 } = { HumanoidRootPart = spec.raiz }

	for _, nomeParte in ipairs(PARTES_R15) do
		local info = spec.partes[nomeParte]
		local p = Instance.new("Part")
		p.Name = nomeParte
		p.Size = info.tamanho
		p.CFrame = CFrame.new(info.centro)
		p.Color = corDaParte(est, nomeParte)
		p.Material = matBase
		p.Anchored = false
		p.CanCollide = COLIDE_PARTE[nomeParte] == true
		p.CanTouch = true
		p.CanQuery = true
		p.Massless = false
		p.CastShadow = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = modelo
		partes[nomeParte] = p
		centros[nomeParte] = info.centro
	end

	for _, j in ipairs(JUNTAS) do
		local posJunta = spec.juntas[j.nome]
		local p0 = partes[j.p0]
		local p1 = partes[j.p1]
		local off0 = posJunta - centros[j.p0]
		local off1 = posJunta - centros[j.p1]

		local a0 = Instance.new("Attachment")
		a0.Name = j.anexo
		a0.CFrame = CFrame.new(off0)
		a0.Parent = p0
		local a1 = Instance.new("Attachment")
		a1.Name = j.anexo
		a1.CFrame = CFrame.new(off1)
		a1.Parent = p1

		local motor = Instance.new("Motor6D")
		motor.Name = j.nome
		motor.Part0 = p0
		motor.Part1 = p1
		motor.C0 = CFrame.new(off0)
		motor.C1 = CFrame.new(off1)
		motor.Parent = p1
	end

	-- Detalhes voxel icônicos (olhos/visor, cabelo/capuz/elmo, capa, emblema peitoral, ombreiras, asas, manopla)
	local head = partes.Head
	local torso = partes.UpperTorso
	if head then
		local h = head.Size
		-- Olhos / Visor
		local corOlho = est.olhos or Color3.fromRGB(30, 34, 42)
		local matOlho = if est.olhos then Enum.Material.Neon else Enum.Material.SmoothPlastic
		if id == "RaioRubi" then
			detalheSoldado(modelo, head, "Visor", Vector3.new(h.X * 0.86, h.Y * 0.22, 0.12), CFrame.new(0, h.Y * 0.08, -h.Z * 0.51), corOlho, Enum.Material.Neon)
		else
			detalheSoldado(modelo, head, "OlhoE", Vector3.new(h.X * 0.24, h.Y * 0.14, 0.1), CFrame.new(-h.X * 0.22, h.Y * 0.08, -h.Z * 0.51), corOlho, matOlho)
			detalheSoldado(modelo, head, "OlhoD", Vector3.new(h.X * 0.24, h.Y * 0.14, 0.1), CFrame.new(h.X * 0.22, h.Y * 0.08, -h.Z * 0.51), corOlho, matOlho)
		end
		if est.cabelo then
			detalheSoldado(modelo, head, "CabeloTopo", Vector3.new(h.X * 1.06, h.Y * 0.28, h.Z * 1.06), CFrame.new(0, h.Y * 0.46, 0.02), est.cabelo)
			detalheSoldado(modelo, head, "CabeloTras", Vector3.new(h.X * 1.04, h.Y * 0.82, h.Z * 0.24), CFrame.new(0, 0.02, h.Z * 0.46), est.cabelo)
		end
		if est.capuz then
			detalheSoldado(modelo, head, "CapuzTopo", Vector3.new(h.X * 1.24, h.Y * 0.24, h.Z * 1.22), CFrame.new(0, h.Y * 0.52, 0.06), est.capuz, Enum.Material.Fabric)
			detalheSoldado(modelo, head, "CapuzE", Vector3.new(0.22, h.Y * 1.1, h.Z * 1.12), CFrame.new(-h.X * 0.58, 0.02, 0.04), est.capuz, Enum.Material.Fabric)
			detalheSoldado(modelo, head, "CapuzD", Vector3.new(0.22, h.Y * 1.1, h.Z * 1.12), CFrame.new(h.X * 0.58, 0.02, 0.04), est.capuz, Enum.Material.Fabric)
			detalheSoldado(modelo, head, "CapuzTras", Vector3.new(h.X * 1.24, h.Y * 1.1, 0.24), CFrame.new(0, 0.02, h.Z * 0.56), est.capuz, Enum.Material.Fabric)
		end
		if est.elmo then
			detalheSoldado(modelo, head, "ElmoTopo", Vector3.new(h.X * 1.14, h.Y * 0.28, h.Z * 1.14), CFrame.new(0, h.Y * 0.48, 0.02), est.elmo, Enum.Material.Metal)
		end
	end

	if torso then
		local t = torso.Size
		if est.peito then
			local emMat = if id == "ForjaSolar" or id == "Colosso" or id == "Artilheiro" or id == "Cronomante" or id == "Automato" then Enum.Material.Neon else Enum.Material.Metal
			detalheSoldado(modelo, torso, "EmblemaPeito", Vector3.new(t.X * 0.34, t.Y * 0.32, 0.14), CFrame.new(0, t.Y * 0.08, -t.Z * 0.52), est.peito, emMat)
		end
		if est.capa then
			detalheSoldado(modelo, torso, "Capa", Vector3.new(t.X * 1.12, t.Y * 2.25, 0.22), CFrame.new(0, -t.Y * 0.68, t.Z * 0.58) * CFrame.Angles(math.rad(6), 0, 0), est.capa, Enum.Material.Fabric)
		end
		if est.ombros then
			detalheSoldado(modelo, torso, "OmbreiraE", Vector3.new(t.X * 0.38, t.Y * 0.36, t.Z * 0.96), CFrame.new(-t.X * 0.62, t.Y * 0.36, 0), est.ombros, Enum.Material.Metal)
			detalheSoldado(modelo, torso, "OmbreiraD", Vector3.new(t.X * 0.38, t.Y * 0.36, t.Z * 0.96), CFrame.new(t.X * 0.62, t.Y * 0.36, 0), est.ombros, Enum.Material.Metal)
		end
		if est.asas then
			local asaMat = if id == "Fenix" then Enum.Material.Neon else Enum.Material.Metal
			detalheSoldado(modelo, torso, "AsaE", Vector3.new(t.X * 1.25, t.Y * 0.72, 0.18), CFrame.new(-t.X * 0.96, t.Y * 0.22, t.Z * 0.58) * CFrame.Angles(0, math.rad(18), math.rad(16)), est.asas, asaMat)
			detalheSoldado(modelo, torso, "AsaD", Vector3.new(t.X * 1.25, t.Y * 0.72, 0.18), CFrame.new(t.X * 0.96, t.Y * 0.22, t.Z * 0.58) * CFrame.Angles(0, math.rad(-18), math.rad(-16)), est.asas, asaMat)
		end
	end

	-- Joias luminosas na manopla do Titã
	if est.manopla and partes.LeftHand then
		local lh = partes.LeftHand
		local coresJoias = {
			Color3.fromRGB(170, 70, 255),
			Color3.fromRGB(70, 160, 255),
			Color3.fromRGB(255, 65, 65),
			Color3.fromRGB(255, 165, 45),
		}
		for i, cj in ipairs(coresJoias) do
			detalheSoldado(modelo, lh, "Joia_" .. i, Vector3.new(0.18, 0.18, 0.18), CFrame.new(-lh.Size.X * 0.45, -lh.Size.Y * 0.1 + (i - 2.5) * 0.22, -lh.Size.Z * 0.3), cj, Enum.Material.Neon)
		end
	end

	-- Peças Neon oficiais de Dados.luau (com posições e cores exatas!)
	for nomeNeon, nInfo in pairs(spec.neon) do
		local pai = partes[nInfo.parte]
		if pai then
			local np = Instance.new("Part")
			np.Name = nomeNeon
			np.Size = nInfo.tamanho
			np.CFrame = CFrame.new(nInfo.centro)
			np.Color = nInfo.cor
			np.Material = Enum.Material.Neon
			np.Anchored = false
			np.CanCollide = false
			np.CanTouch = false
			np.CanQuery = false
			np.Massless = true
			np.CastShadow = false
			if nInfo.nivel > 0 then
				np:SetAttribute("NivelDano", nInfo.nivel)
			end
			np.Parent = modelo
			local w = Instance.new("WeldConstraint")
			w.Part0 = pai
			w.Part1 = np
			w.Parent = np
		end
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.HipHeight = spec.alturaQuadril
	humanoid.AutoRotate = true
	humanoid.DisplayName = spec.nome
	local alturaOlhos = (spec.partes.Head.centro.Y + 0.2) - spec.raiz.Y
	humanoid.CameraOffset = Vector3.new(0, alturaOlhos - 1.5, -0.4)
	humanoid.Parent = modelo

	local animator = Instance.new("Animator")
	animator.Parent = humanoid

	ArmaduraQuebravel.conectar(modelo)
	return modelo
end

function MontadorVoxel.aplicarNoJogador(jogador: Player, id: string, destinoChao: CFrame?): Model
	local antigo = jogador.Character
	local spec = Dados[id]
	local alvoPivot: CFrame? = nil
	if destinoChao then
		alvoPivot = destinoChao * CFrame.new(0, spec.raiz.Y, 0)
	elseif antigo then
		local pivotAntigo = antigo:GetPivot()
		local humAntigo = antigo:FindFirstChildOfClass("Humanoid")
		local rootAntigo = antigo:FindFirstChild("HumanoidRootPart") :: BasePart?
		local alturaAntiga = if humAntigo and rootAntigo then humAntigo.HipHeight + rootAntigo.Size.Y / 2 else 3
		alvoPivot = pivotAntigo * CFrame.new(0, spec.raiz.Y - alturaAntiga, 0)
	end

	local skinEquip = jogador:GetAttribute("Skin_" .. id) :: string?
	local modelo = MontadorVoxel.montar(id, skinEquip)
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

return MontadorVoxel
