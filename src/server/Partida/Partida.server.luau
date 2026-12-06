--!strict
-- Orquestrador de Partidas Assimétricas (Tirano vs Esquadrão de Heróis + IA nas vagas vazias)
-- Alterna automaticamente entre as duas Eras:
--   • Era "Tita": Guerra das Joias (Frente 1: Titã [3 heróis + Cronomante] | Frente 2: Vale de Kiraha [Autômato + Tropa])
--   • Era "Soberano": Dia do Juízo (Frente 1: Cidadela de Varnak | Frente 2: Nova York & Mansão)
--
-- Fases: Lobby -> Selecao (22s) -> Batalha (180s) -> Elenco/CAST (14s) -> Lobby (próxima Era)
-- Comando de teste no Studio: /partida [Tita|Soberano] [heroi|tirano]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local TextChatService = game:GetService("TextChatService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local pastaCombate = ServerScriptService:WaitForChild("Combate")
local Escolha = require(pastaCombate:WaitForChild("Escolha"))
local Dano = require(pastaCombate:WaitForChild("Dano"))

local KitSoberano: any = nil
do
	local pastaKits = pastaCombate:FindFirstChild("Kits")
	local modSob = pastaKits and pastaKits:FindFirstChild("Soberano")
	if modSob and modSob:IsA("ModuleScript") then
		local ok, k = pcall(require, modSob)
		if ok then
			KitSoberano = k
		end
	end
end

local Dados: any = nil
do
	local ok, d = pcall(require, ServerScriptService:WaitForChild("Personagens"):WaitForChild("Dados"))
	if ok then
		Dados = d
	end
end

-- Remotos da Partida ------------------------------------------------------------------
local pastaRemotos = Instance.new("Folder")
pastaRemotos.Name = "PartidaRemotos"
local remEstado = Instance.new("RemoteEvent")
remEstado.Name = "Estado"
remEstado.Parent = pastaRemotos
local remEscolher = Instance.new("RemoteEvent")
remEscolher.Name = "EscolherHeroi"
remEscolher.Parent = pastaRemotos
local remPronto = Instance.new("RemoteEvent")
remPronto.Name = "TiranoPronto"
remPronto.Parent = pastaRemotos
local remPular = Instance.new("RemoteEvent")
remPular.Name = "PularElenco"
remPular.Parent = pastaRemotos
local remObjetivo = Instance.new("RemoteEvent")
remObjetivo.Name = "Objetivo"
remObjetivo.Parent = pastaRemotos
pastaRemotos.Parent = ReplicatedStorage

ReplicatedStorage:SetAttribute("FasePartida", "Lobby")

-- Definições das Eras e Frentes -------------------------------------------------------
local PRECO_HEROI: { [string]: number } = {
	Tita = 2500,
	Fenix = 2000,
	Magnetico = 1800,
	DamaDoCaos = 1600,
	TochaHumano = 1500,
	Sifao = 1400,
}

type FrenteDef = {
	id: string,
	nome: string,
	vagas: number,
	herois: { string },
	guardiao: string,
	cor: Color3,
}

type EraConfig = {
	id: string,
	nomeEra: string,
	tiranoId: string,
	tiranoNome: string,
	frente1: FrenteDef,
	frente2: FrenteDef,
	objetivosTirano: { { titulo: string, texto: string } },
	poderesTirano: { { tecla: string, nome: string, status: string, cor: Color3, possui: boolean } },
}

local ERAS: { [string]: EraConfig } = {
	Tita = {
		id = "Tita",
		nomeEra = "ERA DOS ESTILHAÇOS",
		tiranoId = "Tita",
		tiranoNome = "Titã Eterno",
		frente1 = {
			id = "Tita",
			nome = "TITÃ",
			vagas = 3,
			herois = { "ForjaSolar", "Tecelao", "Cronomante", "Corsario" },
			guardiao = "Cronomante",
			cor = Color3.fromRGB(235, 138, 66),
		},
		frente2 = {
			id = "ValeDeKiraha",
			nome = "VALE DE KIRAHA",
			vagas = 4,
			herois = { "Arauto", "Automato", "DamaDoCaos", "Colosso", "Artilheiro", "Furia", "Estrela", "AsaEstelar", "Rapina" },
			guardiao = "Automato",
			cor = Color3.fromRGB(82, 188, 245),
		},
		objetivosTirano = {
			{ titulo = "CAÇADA", texto = "4 heróis carregam Estilhaços do Núcleo (◆). Derrote-os e pegue." },
			{ titulo = "PODER", texto = "1 estilhaço libera o V, 2 liberam o G, 3 dão armadura." },
			{ titulo = "ASCENSÃO", texto = "Com os 4, aperte [X] e sobreviva 30 s para vencer." },
		},
		poderesTirano = {
			{ tecla = "Q", nome = "IMPACTO GRAVITACIONAL", status = "VOCÊ POSSUI", cor = Color3.fromRGB(40, 110, 220), possui = true },
			{ tecla = "E", nome = "PASSO ESTELAR", status = "VOCÊ POSSUI", cor = Color3.fromRGB(150, 235, 255), possui = true },
			{ tecla = "R", nome = "MIRAGEM", status = "VOCÊ POSSUI", cor = Color3.fromRGB(40, 110, 220), possui = true },
			{ tecla = "C", nome = "MARCA DO CAÇADOR", status = "VOCÊ POSSUI", cor = Color3.fromRGB(235, 250, 255), possui = true },
			{ tecla = "V", nome = "PULSO ESTÁTICO", status = "Precisa de 1 Estilhaço", cor = Color3.fromRGB(150, 235, 255), possui = false },
			{ tecla = "G", nome = "OLHO DO NÚCLEO", status = "Precisa de 2 Estilhaços", cor = Color3.fromRGB(150, 235, 255), possui = false },
		},
	},
	Soberano = {
		id = "Soberano",
		nomeEra = "DIA DO JUÍZO",
		tiranoId = "Soberano",
		tiranoNome = "Soberano de Ferro",
		frente1 = {
			id = "CidadelaDeVarnak",
			nome = "CIDADELA DE VARNAK",
			vagas = 3,
			herois = { "ForjaSolar", "Cronomante", "Elastico", "Invisivel", "TochaHumano", "Rocha" },
			guardiao = "Cronomante",
			cor = Color3.fromRGB(58, 224, 118),
		},
		frente2 = {
			id = "NovaYork",
			nome = "NOVA YORK & MANSÃO",
			vagas = 4,
			herois = { "Garra", "RaioRubi", "Tempesta", "Magnetico", "Saltador", "Fenix", "Tecelao", "Arauto", "Estrela" },
			guardiao = "Arauto",
			cor = Color3.fromRGB(218, 178, 96),
		},
		objetivosTirano = {
			{ titulo = "CIDADELA DE VARNAK", texto = "Derrote o Cronomante e absorva o poder supremo [F]." },
			{ titulo = "RITUAL ARCANO", texto = "Ative os 3 altares verdes (8 s cada) sem sofrer interrupção." },
			{ titulo = "COROAÇÃO", texto = "Sente-se no Trono da Coroação por 10 s para vencer." },
		},
		poderesTirano = {
			{ tecla = "Q", nome = "RAIO ARCANO", status = "ATIVO", cor = Color3.fromRGB(58, 224, 118), possui = true },
			{ tecla = "E", nome = "ESCUDO DE FERRO", status = "ATIVO", cor = Color3.fromRGB(98, 212, 168), possui = true },
			{ tecla = "R", nome = "SERVOS DE FERRO", status = "ATIVO", cor = Color3.fromRGB(168, 198, 182), possui = true },
			{ tecla = "C", nome = "PASSO ARCANO", status = "ATIVO", cor = Color3.fromRGB(72, 238, 152), possui = true },
			{ tecla = "V", nome = "PODER ROUBADO", status = "Derrote um herói para roubar", cor = Color3.fromRGB(218, 178, 96), possui = false },
			{ tecla = "G", nome = "CATACLISMO ARCANO", status = "Roube o Cronomante", cor = Color3.fromRGB(190, 92, 255), possui = false },
		},
	},
}

-- Estado ativo da partida -------------------------------------------------------------
local emPartida = false
local fase = "Lobby"
local eraCfg: EraConfig = ERAS.Soberano
local participantes: { Player } = {}
local tiranoJogador: Player? = nil
local escolhasJogador: { [Player]: { heroiId: string, frente: string } } = {}
local heroiTomadoPor: { [string]: string } = {}
local tiranoProntoFlag = false
local pulosElenco: { [Player]: boolean } = {}

type Estatistica = {
	id: string,
	nomeJogador: string,
	ehBot: boolean,
	ehTirano: boolean,
	frente: string,
	danoTirano: number,
	danoTropas: number,
	danoHerois: number,
}
local statsPorChave: { [string]: Estatistica } = {}

local pastaArenas: Folder? = nil
local botsAtivos: { { modelo: Model, lado: string, frente: string, chave: string, heroiId: string, ehTropa: boolean } } = {}

local ORIGEM_F1 = CFrame.new(0, 420, -6000)
local ORIGEM_F2 = CFrame.new(0, 420, -6500)

local function jogadorPossuiHeroi(plr: Player, heroiId: string): boolean
	if not PRECO_HEROI[heroiId] then
		return true
	end
	return plr:GetAttribute("Possui_heroi_" .. heroiId) == true
end

local function frenteDoHeroi(cfg: EraConfig, heroiId: string): string?
	if table.find(cfg.frente1.herois, heroiId) then
		return cfg.frente1.id
	elseif table.find(cfg.frente2.herois, heroiId) then
		return cfg.frente2.id
	end
	return nil
end

-- Construção das 2 Arenas de Combate da Era -------------------------------------------
local function limparArenas()
	table.clear(botsAtivos)
	if pastaArenas then
		pastaArenas:Destroy()
		pastaArenas = nil
	end
end

local function criarArenaTematica(pai: Folder, origem: CFrame, nome: string, corPiso: Color3, corAcento: Color3, corPilar: Color3, matPiso: Enum.Material)
	local f = Instance.new("Folder")
	f.Name = nome
	f.Parent = pai

	local function p(n: string, sz: Vector3, cf: CFrame, col: Color3, mat: Enum.Material, tr: number?): Part
		local part = Instance.new("Part")
		part.Name = n
		part.Size = sz
		part.CFrame = origem * cf
		part.Color = col
		part.Material = mat
		part.Anchored = true
		part.Transparency = tr or 0
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = f
		return part
	end

	-- Chão principal 180x180
	p("Piso", Vector3.new(180, 4, 180), CFrame.new(0, -2, 0), corPiso, matPiso)
	-- Anel central de combate
	local anel = p("AnelCentral", Vector3.new(0.18, 42, 42), CFrame.new(0, 0.08, 0) * CFrame.Angles(0, 0, math.rad(90)), corAcento, Enum.Material.Neon, 0.65)
	anel.Shape = Enum.PartType.Cylinder
	anel.CanCollide = false

	-- Muretas perimetrais + 8 pilares monumentais temáticos
	for _, s in ipairs({ -1, 1 }) do
		p("MuretaZ", Vector3.new(180, 7, 3), CFrame.new(0, 3.5, s * 91), corPilar, Enum.Material.Concrete)
		p("MuretaX", Vector3.new(3, 7, 184), CFrame.new(s * 91, 3.5, 0), corPilar, Enum.Material.Concrete)
		local frZ = p("FrisoZ", Vector3.new(180, 0.45, 3.2), CFrame.new(0, 7.2, s * 91), corAcento, Enum.Material.Neon)
		frZ.CanCollide = false
		local frX = p("FrisoX", Vector3.new(3.2, 0.45, 184), CFrame.new(s * 91, 7.2, 0), corAcento, Enum.Material.Neon)
		frX.CanCollide = false
	end

	for i = 1, 8 do
		local ang = (i / 8) * math.pi * 2
		local px, pz = math.cos(ang) * 72, math.sin(ang) * 72
		local inclinacao = if nome == "TITÃ" then math.rad((i % 2 == 0 and 12 or -10)) else 0
		p("Pilar_" .. i, Vector3.new(7, 34, 7), CFrame.new(px, 16, pz) * CFrame.Angles(inclinacao, ang, 0), corPilar, Enum.Material.Concrete)
		local faixa = p("Faixa_" .. i, Vector3.new(7.4, 1.2, 7.4), CFrame.new(px, 28, pz) * CFrame.Angles(inclinacao, ang, 0), corAcento, Enum.Material.Neon)
		faixa.CanCollide = false
	end

	-- Coberturas táticas no meio da arena
	for _, cpos in ipairs({ Vector3.new(-32, 3, -24), Vector3.new(32, 3, -24), Vector3.new(-32, 3, 24), Vector3.new(32, 3, 24) }) do
		p("Cobertura", Vector3.new(12, 6, 4), CFrame.new(cpos), corPilar, Enum.Material.Slate)
	end

	-- Holofotes dedicados em grade 4x4 a Y=24 para visibilidade cristalina nas 4 Arenas de Batalha
	for _, lx in ipairs({ -60, -20, 20, 60 }) do
		for _, lz in ipairs({ -60, -20, 20, 60 }) do
			local lamp = p("LuzArena", Vector3.new(2, 0.5, 2), CFrame.new(lx, 26, lz), corAcento, Enum.Material.Neon, 0.6)
			lamp.CanCollide = false
			local pl = Instance.new("PointLight")
			pl.Color = Color3.fromRGB(250, 244, 232)
			pl.Brightness = 4.6
			pl.Range = 64
			pl.Shadows = false
			pl.Parent = lamp
		end
	end

	return f
end

local function montarArenasDaEra(cfg: EraConfig)
	limparArenas()
	local root = Instance.new("Folder")
	root.Name = "ArenasPartida"
	root.Parent = workspace
	pastaArenas = root

	local mapasFixos = workspace:FindFirstChild("Mapas")
	if cfg.id == "Tita" then
		-- Se o mapa 3D permanente Workspace.Mapas.Tita já existe no Team Create, usa ele direto!
		if not (mapasFixos and mapasFixos:FindFirstChild("Tita")) then
			criarArenaTematica(root, ORIGEM_F1, "TITÃ", Color3.fromRGB(92, 48, 34), Color3.fromRGB(245, 148, 62), Color3.fromRGB(64, 34, 28), Enum.Material.Slate)
		end
		if not (mapasFixos and mapasFixos:FindFirstChild("ValeDeKiraha")) then
			criarArenaTematica(root, ORIGEM_F2, "VALE DE KIRAHA", Color3.fromRGB(58, 72, 46), Color3.fromRGB(72, 212, 255), Color3.fromRGB(48, 44, 52), Enum.Material.Grass)
		end
	else
		if not (mapasFixos and mapasFixos:FindFirstChild("CidadelaDeVarnak")) then
			criarArenaTematica(root, ORIGEM_F1, "CIDADELA DE VARNAK", Color3.fromRGB(24, 28, 30), Color3.fromRGB(52, 228, 122), Color3.fromRGB(34, 40, 42), Enum.Material.Concrete)
		end
		if not (mapasFixos and mapasFixos:FindFirstChild("NovaYork")) then
			criarArenaTematica(root, ORIGEM_F2, "NOVA YORK", Color3.fromRGB(42, 46, 52), Color3.fromRGB(218, 178, 96), Color3.fromRGB(56, 62, 72), Enum.Material.Concrete)
		end
	end
end

-- Criação de Bots IA (Heróis, Tirano IA e Tropas Invasoras) ---------------------------
local function criarBotIA(heroiId: string, lado: string, frente: string, cf: CFrame, ehTropa: boolean): Model?
	local modelo: Model?
	if ehTropa then
		-- Tropa invasora (Outrider / Servo de Ferro)
		local m = Instance.new("Model")
		m.Name = if eraCfg.id == "Tita" then "Tropa do Titã" else "Servo de Ferro"
		local corCorpo = if eraCfg.id == "Tita" then Color3.fromRGB(56, 42, 74) else Color3.fromRGB(64, 76, 70)
		local corOlho = if eraCfg.id == "Tita" then Color3.fromRGB(190, 96, 255) else Color3.fromRGB(72, 245, 132)
		local hrp = Instance.new("Part")
		hrp.Name = "HumanoidRootPart"
		hrp.Size = Vector3.new(2, 2, 1)
		hrp.Transparency = 1
		hrp.CFrame = cf * CFrame.new(0, 3, 0)
		hrp.Parent = m
		m.PrimaryPart = hrp
		local torso = Instance.new("Part")
		torso.Name = "UpperTorso"
		torso.Size = Vector3.new(2.2, 2.4, 1.2)
		torso.Color = corCorpo
		torso.Material = Enum.Material.Metal
		torso.CFrame = hrp.CFrame
		torso.Parent = m
		local wT = Instance.new("WeldConstraint")
		wT.Part0 = hrp; wT.Part1 = torso; wT.Parent = torso
		local head = Instance.new("Part")
		head.Name = "Head"
		head.Size = Vector3.new(1.3, 1.3, 1.3)
		head.Color = corCorpo
		head.Material = Enum.Material.Metal
		head.CFrame = hrp.CFrame * CFrame.new(0, 1.9, 0)
		head.Parent = m
		local wH = Instance.new("WeldConstraint")
		wH.Part0 = torso; wH.Part1 = head; wH.Parent = head
		local visor = Instance.new("Part")
		visor.Name = "Visor"
		visor.Size = Vector3.new(0.9, 0.25, 0.14)
		visor.Color = corOlho
		visor.Material = Enum.Material.Neon
		visor.CanCollide = false
		visor.CFrame = head.CFrame * CFrame.new(0, 0.1, -0.68)
		visor.Parent = m
		local wV = Instance.new("WeldConstraint")
		wV.Part0 = head; wV.Part1 = visor; wV.Parent = visor
		local hum = Instance.new("Humanoid")
		hum.MaxHealth = 180
		hum.Health = 180
		hum.WalkSpeed = 16
		hum.HipHeight = 2
		hum.DisplayName = m.Name
		hum.Parent = m
		modelo = m
	else
		modelo = Escolha.montarModelo(heroiId)
		if modelo then
			local spec = Dados and Dados[heroiId]
			local yOff = if spec then spec.raiz.Y else 3
			modelo:PivotTo(cf * CFrame.new(0, yOff, 0))
			local hum = modelo:FindFirstChildOfClass("Humanoid")
			if hum then
				local vidaMax = Balanceamento.vida(heroiId, 7)
				if lado == "Vilao" then
					vidaMax = math.max(1800, math.floor(vidaMax * 0.45)) -- equilibrado para testes solo/dupla
				end
				hum.MaxHealth = vidaMax
				hum.Health = vidaMax
				hum.WalkSpeed = Balanceamento.velocidade(heroiId)
				hum.DisplayName = "[IA] " .. (if spec then spec.nome else heroiId)
			end
		end
	end

	if not modelo or not pastaArenas then
		return nil
	end
	modelo:SetAttribute("Lado", lado)
	modelo:SetAttribute("PersonagemId", heroiId)
	modelo:SetAttribute("EhBotIA", true)
	modelo:SetAttribute("EhTropa", ehTropa)
	modelo:SetAttribute("Frente", frente)
	modelo.Parent = pastaArenas
	-- Etiqueta "Personagem" permite que Alvos.todos(), Ritual.luau, Joias.luau e golpes em área enxerguem os bots
	CollectionService:AddTag(modelo, "Personagem")

	local chave = "bot_" .. heroiId .. "_" .. tostring(#botsAtivos + 1)
	if not ehTropa then
		statsPorChave[chave] = {
			id = heroiId,
			nomeJogador = "bot",
			ehBot = true,
			ehTirano = (lado == "Vilao"),
			frente = frente,
			danoTirano = 0,
			danoTropas = 0,
			danoHerois = 0,
		}
	end
	table.insert(botsAtivos, {
		modelo = modelo,
		lado = lado,
		frente = frente,
		chave = chave,
		heroiId = heroiId,
		ehTropa = ehTropa,
	})
	return modelo
end

-- Envio de estado da seleção para todos os participantes ------------------------------
local function publicarSelecao(tempoRestante: number)
	local listaF1: { { id: string, jogador: string } } = {}
	local listaF2: { { id: string, jogador: string } } = {}
	local prontos = 0
	local totalHerois = 0

	for _, plr in ipairs(participantes) do
		if plr.Parent == Players and plr ~= tiranoJogador then
			totalHerois += 1
			local esc = escolhasJogador[plr]
			if esc then
				prontos += 1
				if esc.frente == eraCfg.frente1.id then
					table.insert(listaF1, { id = esc.heroiId, jogador = plr.DisplayName })
				else
					table.insert(listaF2, { id = esc.heroiId, jogador = plr.DisplayName })
				end
			end
		end
	end

	local payloadBase = {
		fase = "Selecao",
		tempo = tempoRestante,
		tempoTotal = 22,
		eraId = eraCfg.id,
		nomeEra = eraCfg.nomeEra,
		tiranoId = eraCfg.tiranoId,
		tiranoNome = eraCfg.tiranoNome,
		tiranoJogadorNome = if tiranoJogador then tiranoJogador.DisplayName else "IA • " .. eraCfg.tiranoNome,
		tiranoUserId = if tiranoJogador then tiranoJogador.UserId else 0,
		frente1 = {
			id = eraCfg.frente1.id,
			nome = eraCfg.frente1.nome,
			vagas = eraCfg.frente1.vagas,
			herois = eraCfg.frente1.herois,
			escolhidos = listaF1,
			faltamIA = math.max(0, eraCfg.frente1.vagas - #listaF1),
		},
		frente2 = {
			id = eraCfg.frente2.id,
			nome = eraCfg.frente2.nome,
			vagas = eraCfg.frente2.vagas,
			herois = eraCfg.frente2.herois,
			escolhidos = listaF2,
			faltamIA = math.max(0, eraCfg.frente2.vagas - #listaF2),
		},
		tomados = heroiTomadoPor,
		prontos = prontos,
		totalHerois = math.max(1, totalHerois),
		objetivosTirano = eraCfg.objetivosTirano,
		poderesTirano = eraCfg.poderesTirano,
		tiranoPronto = tiranoProntoFlag,
	}

	for _, plr in ipairs(participantes) do
		if plr.Parent == Players then
			local copia = table.clone(payloadBase)
			copia.voceEhTirano = (plr == tiranoJogador)
			local esc = escolhasJogador[plr]
			copia.suaEscolha = if esc then esc.heroiId else nil
			remEstado:FireClient(plr, copia)
		end
	end
end

-- Remotos do cliente durante a seleção / elenco ---------------------------------------
remEscolher.OnServerEvent:Connect(function(plr: Player, heroiId: unknown)
	if fase ~= "Selecao" or plr == tiranoJogador or typeof(heroiId) ~= "string" then
		return
	end
	if not table.find(participantes, plr) then
		return
	end
	local fr = frenteDoHeroi(eraCfg, heroiId)
	if not fr then
		return
	end
	if not jogadorPossuiHeroi(plr, heroiId) then
		return
	end
	if heroiTomadoPor[heroiId] and heroiTomadoPor[heroiId] ~= plr.DisplayName then
		return
	end
	-- Libera escolha anterior do mesmo jogador
	local anterior = escolhasJogador[plr]
	if anterior then
		heroiTomadoPor[anterior.heroiId] = nil
	end
	escolhasJogador[plr] = { heroiId = heroiId, frente = fr }
	heroiTomadoPor[heroiId] = plr.DisplayName
	publicarSelecao(0)
end)

remPronto.OnServerEvent:Connect(function(plr: Player)
	if fase == "Selecao" and plr == tiranoJogador then
		tiranoProntoFlag = true
	end
end)

remPular.OnServerEvent:Connect(function(plr: Player)
	if fase == "Elenco" then
		pulosElenco[plr] = true
	end
end)

-- Sorteio do Tirano ponderado por ChanceTirano ----------------------------------------
local function sortearTirano(lista: { Player }, forcarPapel: string?): Player?
	if #lista == 0 then
		return nil
	end
	if #lista == 1 then
		if forcarPapel == "tirano" then
			return lista[1]
		elseif forcarPapel == "heroi" then
			return nil -- Tirano será IA para o jogador testar como Herói!
		end
		-- Solo no Studio: alterna automaticamente entre ser Herói e Tirano
		local ultimoFoiTirano = lista[1]:GetAttribute("_UltimoFoiTirano") == true
		lista[1]:SetAttribute("_UltimoFoiTirano", not ultimoFoiTirano)
		return if ultimoFoiTirano then nil else lista[1]
	end
	local soma = 0
	for _, p in ipairs(lista) do
		soma += math.max(5, (p:GetAttribute("ChanceTirano") :: number?) or 12)
	end
	local alvo = math.random() * soma
	local acc = 0
	for _, p in ipairs(lista) do
		acc += math.max(5, (p:GetAttribute("ChanceTirano") :: number?) or 12)
		if alvo <= acc then
			return p
		end
	end
	return lista[1]
end

-- Loop completo de uma Partida --------------------------------------------------------
local function executarPartida(eraIdSolicitada: string?, forcarPapel: string?)
	if emPartida then
		return
	end
	-- Coleta jogadores no Lobby (ignora quem estiver treinando)
	local elegiveis: { Player } = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p:GetAttribute("Modo") ~= "Treino" then
			table.insert(elegiveis, p)
		end
	end
	if #elegiveis == 0 then
		return
	end

	emPartida = true
	participantes = elegiveis
	table.clear(escolhasJogador)
	table.clear(heroiTomadoPor)
	table.clear(statsPorChave)
	table.clear(pulosElenco)
	tiranoProntoFlag = false

	local lobbyEstado = ReplicatedStorage:FindFirstChild("LobbyEstado")
	local eraVal = lobbyEstado and lobbyEstado:FindFirstChild("EraAtual") :: StringValue?
	local eraId = if eraIdSolicitada and ERAS[eraIdSolicitada]
		then eraIdSolicitada
		elseif eraVal and ERAS[eraVal.Value] then eraVal.Value
		else "Soberano"
	eraCfg = ERAS[eraId]

	tiranoJogador = sortearTirano(participantes, forcarPapel)
	for _, p in ipairs(participantes) do
		p:SetAttribute("Modo", "Partida")
	end

	-- === FASE 1: SELEÇÃO (22s) ===
	fase = "Selecao"
	ReplicatedStorage:SetAttribute("FasePartida", "Selecao")

	for seg = 22, 0, -1 do
		publicarSelecao(seg)
		local todosHeroisProntos = true
		for _, p in ipairs(participantes) do
			if p.Parent == Players and p ~= tiranoJogador and not escolhasJogador[p] then
				todosHeroisProntos = false
				break
			end
		end
		local tiranoOk = (tiranoJogador == nil) or tiranoProntoFlag
		if todosHeroisProntos and tiranoOk and seg <= 19 then
			break
		end
		task.wait(1)
	end

	-- Atribui herói automático a quem não clicou em Confirmar
	for _, p in ipairs(participantes) do
		if p.Parent == Players and p ~= tiranoJogador and not escolhasJogador[p] then
			for _, hId in ipairs(eraCfg.frente1.herois) do
				if not heroiTomadoPor[hId] and jogadorPossuiHeroi(p, hId) then
					escolhasJogador[p] = { heroiId = hId, frente = eraCfg.frente1.id }
					heroiTomadoPor[hId] = p.DisplayName
					break
				end
			end
		end
	end

	-- === FASE 2: BATALHA ===
	fase = "Batalha"
	ReplicatedStorage:SetAttribute("FasePartida", "Batalha")
	montarArenasDaEra(eraCfg)

	local tiranoModelo: Model? = nil
	local contagemF1 = 0
	local contagemF2 = 0

	-- Teleporta jogadores reais
	for idx, p in ipairs(participantes) do
		if p.Parent ~= Players then continue end
		if p == tiranoJogador then
			p:SetAttribute("LadoForcado", "Vilao")
			p:SetAttribute("ArenaAtual", eraCfg.frente1.id)
			Escolha.aplicar(p, eraCfg.tiranoId, ORIGEM_F1 * CFrame.new(0, 1, -50))
			tiranoModelo = p.Character
			statsPorChave["plr_" .. p.UserId] = {
				id = eraCfg.tiranoId,
				nomeJogador = p.DisplayName,
				ehBot = false,
				ehTirano = true,
				frente = eraCfg.frente1.id,
				danoTirano = 0,
				danoTropas = 0,
				danoHerois = 0,
			}
		else
			p:SetAttribute("LadoForcado", "Heroi")
			local esc = escolhasJogador[p]
			local hId = if esc then esc.heroiId else eraCfg.frente1.herois[1]
			local fr = if esc then esc.frente else eraCfg.frente1.id
			p:SetAttribute("ArenaAtual", fr)
			local base = if fr == eraCfg.frente1.id then ORIGEM_F1 else ORIGEM_F2
			if fr == eraCfg.frente1.id then contagemF1 += 1 else contagemF2 += 1 end
			Escolha.aplicar(p, hId, base * CFrame.new((idx - 2) * 8, 1, 52))
			statsPorChave["plr_" .. p.UserId] = {
				id = hId,
				nomeJogador = p.DisplayName,
				ehBot = false,
				ehTirano = false,
				frente = fr,
				danoTirano = 0,
				danoTropas = 0,
				danoHerois = 0,
			}
		end
	end

	-- Se Tirano não for humano, spawna Tirano IA na Frente 1!
	if not tiranoModelo then
		tiranoModelo = criarBotIA(eraCfg.tiranoId, "Vilao", eraCfg.frente1.id, ORIGEM_F1 * CFrame.new(0, 0, -42), false)
	end

	-- IA completa vagas vazias da Frente 1 (sempre garantindo o Guardião da Joia/Lore!)
	local function preencherFrenteComIA(frenteDef: FrenteDef, atuais: number, origem: CFrame)
		local falta = math.max(0, frenteDef.vagas - atuais)
		local candidatos: { string } = {}
		if not heroiTomadoPor[frenteDef.guardiao] then
			table.insert(candidatos, frenteDef.guardiao)
		end
		for _, hId in ipairs(frenteDef.herois) do
			if not heroiTomadoPor[hId] and hId ~= frenteDef.guardiao then
				table.insert(candidatos, hId)
			end
		end
		for i = 1, math.min(falta, #candidatos) do
			local hId = candidatos[i]
			heroiTomadoPor[hId] = "bot"
			criarBotIA(hId, "Heroi", frenteDef.id, origem * CFrame.new((i - 2) * 10, 0, 26), false)
		end
	end

	preencherFrenteComIA(eraCfg.frente1, contagemF1, ORIGEM_F1)
	preencherFrenteComIA(eraCfg.frente2, contagemF2, ORIGEM_F2)

	-- Spawna 4 tropas invasoras na Frente 2 (Vale de Kiraha / Nova York)
	for i = 1, 4 do
		criarBotIA("Tropa", "Vilao", eraCfg.frente2.id, ORIGEM_F2 * CFrame.new((i - 2.5) * 12, 0, -32), true)
	end

	-- Notifica clientes que a Batalha começou (fecha tela de Seleção e abre barra de Objetivos)
	for _, p in ipairs(participantes) do
		if p.Parent == Players then
			remEstado:FireClient(p, {
				fase = "Batalha",
				eraId = eraCfg.id,
				nomeEra = eraCfg.nomeEra,
				tiranoNome = eraCfg.tiranoNome,
				frente1Nome = eraCfg.frente1.nome,
				frente2Nome = eraCfg.frente2.nome,
			})
		end
	end

	-- Loop de IA + rastreamento de vida/objetivos (máx 150s ou até Tirano cair)
	local joiaFrente1Tomada = false
	local vencedor = "Herois"
	local inicioBatalha = os.clock()
	local DURACAO_BATALHA = 150
	ReplicatedStorage:SetAttribute("CoroacaoConcluida", nil) -- Combate/Ritual.luau liga quando o Soberano é coroado
	ReplicatedStorage:SetAttribute("TempoExtraBatalha", nil) -- Combate/Ritual.luau soma tempo quando o Ritual começa
	local ultimoTickIA = 0

	-- Conecta rastreamento de dano no Tirano
	local humTirano = tiranoModelo and tiranoModelo:FindFirstChildOfClass("Humanoid")
	local ultimaVidaTirano = if humTirano then humTirano.Health else 1000
	if humTirano then
		humTirano.HealthChanged:Connect(function(novaVida: number)
			local diff = ultimaVidaTirano - novaVida
			ultimaVidaTirano = novaVida
			if diff > 0 then
				-- Credita ao jogador herói mais próximo do Tirano (ou bot)
				local rT = tiranoModelo and tiranoModelo:FindFirstChild("HumanoidRootPart") :: BasePart?
				local melhorChave: string? = nil
				local melhorDist = math.huge
				for _, p in ipairs(participantes) do
					if p ~= tiranoJogador and p.Character then
						local rp = p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
						if rp and rT then
							local d = (rp.Position - rT.Position).Magnitude
							if d < melhorDist then
								melhorDist = d
								melhorChave = "plr_" .. p.UserId
							end
						end
					end
				end
				if melhorChave and statsPorChave[melhorChave] then
					statsPorChave[melhorChave].danoTirano += math.floor(diff)
				end
			end
		end)
	end

	while fase == "Batalha" do
		local decorrido = os.clock() - inicioBatalha
		local extra = ReplicatedStorage:GetAttribute("TempoExtraBatalha")
		local duracao = DURACAO_BATALHA + (if typeof(extra) == "number" then extra else 0)
		local restante = math.max(0, math.floor(duracao - decorrido))

		-- Verifica vitória/derrota
		if not humTirano or humTirano.Health <= 0 or not tiranoModelo or not tiranoModelo.Parent then
			vencedor = "Herois"
			break
		end
		if restante <= 0 then
			vencedor = "Herois"
			break
		end
		if ReplicatedStorage:GetAttribute("CoroacaoConcluida") == true then
			vencedor = "Tirano"
			break
		end

		-- IA simples e responsiva a cada 0.6s
		if os.clock() - ultimoTickIA >= 0.6 then
			ultimoTickIA = os.clock()
			for _, bot in ipairs(botsAtivos) do
				local m = bot.modelo
				local h = m and m:FindFirstChildOfClass("Humanoid")
				local r = m and m:FindFirstChild("HumanoidRootPart") :: BasePart?
				if not m or not m.Parent or not h or h.Health <= 0 or not r then
					continue
				end

				-- Comportamento exclusivo do bot Soberano de Ferro:
				--   1. Coroação (ir até TronoCoroacao e permanecer nele)
				--   2. Ritual Arcano (ir a cada AltarRitual1..3 ainda não ativado e aguardar em cima)
				--   3. Absorver o Cronomante caído via Soberano.tentarAbsorver(m)
				if bot.heroiId == "Soberano" then
					local efeitos = workspace:FindFirstChild("Efeitos")

					-- 1. Coroação: se o trono surgiu, vai até ele e permanece lá
					local trono = efeitos and efeitos:FindFirstChild("TronoCoroacao")
					if trono and trono:IsA("Model") and trono.PrimaryPart then
						local posTrono = trono.PrimaryPart.Position
						local distXZ = ((r.Position - posTrono) * Vector3.new(1, 0, 1)).Magnitude
						if distXZ > 3.5 then
							h:MoveTo(posTrono)
						else
							h:MoveTo(r.Position)
							-- Se um herói (jogador ou bot) estiver contestando perto do trono, bate sem sair do lugar
							local bateu = false
							local function baterSePerto(ch: Model?)
								if bateu or not ch or ch == m or not ch.Parent then return end
								local cr = ch:FindFirstChild("HumanoidRootPart") :: BasePart?
								local chHum = ch:FindFirstChildOfClass("Humanoid")
								if cr and chHum and chHum.Health > 0 and ch:GetAttribute("Lado") ~= "Vilao" then
									if (cr.Position - r.Position).Magnitude <= 10 then
										Dano.aplicar(m, ch, 34)
										local st = statsPorChave[bot.chave]
										if st then st.danoHerois += 34 end
										bateu = true
									end
								end
							end
							for _, p in ipairs(participantes) do
								baterSePerto(p.Character)
							end
							for _, outro in ipairs(botsAtivos) do
								baterSePerto(outro.modelo)
							end
						end
						continue
					end

					-- 2. Ritual: se já é Feiticeiro Supremo, vai ao altar pendente mais próximo e para em cima
					if m:GetAttribute("FeiticeiroSupremo") == true and efeitos then
						local melhorAltar: BasePart? = nil
						local menorDistAltar = math.huge
						for n = 1, 3 do
							local altar = efeitos:FindFirstChild("AltarRitual" .. tostring(n))
							if altar and altar:IsA("BasePart") then
								local lbl = altar:FindFirstChildWhichIsA("TextLabel", true)
								local ativado = lbl ~= nil and lbl.Text == "ALTAR ATIVADO"
								if not ativado then
									local dAltar = ((r.Position - altar.Position) * Vector3.new(1, 0, 1)).Magnitude
									if dAltar < menorDistAltar then
										menorDistAltar = dAltar
										melhorAltar = altar
									end
								end
							end
						end
						if melhorAltar then
							if menorDistAltar > 3.5 then
								h:MoveTo(melhorAltar.Position)
							else
								h:MoveTo(r.Position)
							end
							continue
						end
					end

					-- 3. Roubar o Cronomante caído (vida 0) para liberar FeiticeiroSupremo e iniciar o Ritual
					if m:GetAttribute("FeiticeiroSupremo") ~= true and KitSoberano and KitSoberano.tentarAbsorver then
						local corpoCronoPos: Vector3? = nil
						local distCorpo = math.huge
						local function checarCorpoCronomante(cand: Model?)
							if not cand or not cand.Parent or cand:GetAttribute("PersonagemId") ~= "Cronomante" then
								return
							end
							local ch = cand:FindFirstChildOfClass("Humanoid")
							if not ch or ch.Health > 0 then
								return
							end
							local cr = cand:FindFirstChild("HumanoidRootPart") :: BasePart?
								or cand:FindFirstChild("UpperTorso") :: BasePart?
							if cr then
								local d = (cr.Position - r.Position).Magnitude
								if d < distCorpo and d <= 120 then
									distCorpo = d
									corpoCronoPos = cr.Position
								end
							end
						end
						for _, p in ipairs(participantes) do
							checarCorpoCronomante(p.Character)
						end
						for _, outro in ipairs(botsAtivos) do
							checarCorpoCronomante(outro.modelo)
						end
						if corpoCronoPos then
							if distCorpo <= 10 then
								if KitSoberano.tentarAbsorver(m) then
									h:MoveTo(r.Position)
									continue
								end
							else
								h:MoveTo(corpoCronoPos)
								continue
							end
						end
					end
				end

				-- Encontra inimigo mais próximo na mesma arena (< 160 studs)
				-- (Soberano IA ainda sem FeiticeiroSupremo dá prioridade ao Cronomante vivo!)
				local alvoPos: Vector3? = nil
				local alvoModel: Model? = nil
				local menorD = 160
				local focarCrono = (bot.heroiId == "Soberano" and m:GetAttribute("FeiticeiroSupremo") ~= true)
				local achouCrono = false

				local function considerar(candidato: Model?)
					if not candidato or candidato == m or not candidato.Parent then return end
					local ch = candidato:FindFirstChildOfClass("Humanoid")
					local cr = candidato:FindFirstChild("HumanoidRootPart") :: BasePart?
					if not ch or ch.Health <= 0 or not cr then return end
					local cLado = candidato:GetAttribute("Lado")
					if cLado == bot.lado then return end
					local d = (cr.Position - r.Position).Magnitude
					if d >= 160 then return end
					local ehCrono = focarCrono and candidato:GetAttribute("PersonagemId") == "Cronomante"
					if ehCrono and not achouCrono then
						achouCrono = true
						menorD = d
						alvoPos = cr.Position
						alvoModel = candidato
					elseif (ehCrono or not achouCrono) and d < menorD then
						menorD = d
						alvoPos = cr.Position
						alvoModel = candidato
					end
				end

				for _, p in ipairs(participantes) do
					if p.Character then
						considerar(p.Character)
					end
				end
				for _, outro in ipairs(botsAtivos) do
					considerar(outro.modelo)
				end

				if alvoPos and alvoModel then
					h:MoveTo(alvoPos)
					if menorD <= 10 then
						local danoBot = if bot.lado == "Vilao" and not bot.ehTropa then 34 elseif bot.ehTropa then 14 else 22
						Dano.aplicar(m, alvoModel, danoBot)
						local st = statsPorChave[bot.chave]
						if st then
							if bot.lado == "Vilao" then
								st.danoHerois += danoBot
							elseif alvoModel:GetAttribute("EhTropa") == true then
								st.danoTropas += danoBot
							else
								st.danoTirano += danoBot
							end
						end
					end
				end
			end

			-- Verifica se Cronomante caiu na Frente 1 (Era Titã) para avançar objetivo!
			if not joiaFrente1Tomada and eraCfg.id == "Tita" then
				local cronoVivo = false
				for _, bot in ipairs(botsAtivos) do
					if bot.heroiId == "Cronomante" then
						local h = bot.modelo:FindFirstChildOfClass("Humanoid")
						if h and h.Health > 0 then cronoVivo = true end
					end
				end
				for _, p in ipairs(participantes) do
					if escolhasJogador[p] and escolhasJogador[p].heroiId == "Cronomante" and p.Character then
						local h = p.Character:FindFirstChildOfClass("Humanoid")
						if h and h.Health > 0 then cronoVivo = true end
					end
				end
				if not cronoVivo then
					joiaFrente1Tomada = true
					if tiranoModelo then
						-- os Estilhaços do Núcleo caem de quem os carregava (Combate/Estilhacos.luau)
					end
				end
			end

			-- Atualiza HUD de objetivo
			local efeitosHud = workspace:FindFirstChild("Efeitos")
			local temTrono = efeitosHud ~= nil and efeitosHud:FindFirstChild("TronoCoroacao") ~= nil
			local emRitual = tiranoModelo ~= nil and tiranoModelo:GetAttribute("FeiticeiroSupremo") == true
			local textoObj = if eraCfg.id == "Tita"
				then (if joiaFrente1Tomada
					then "JOIA DA ERA TOMADA! PROTEJAM O AUTÔMATO NO VALE DE KIRAHA!"
					else "TITÃ: PROTEJAM O CRONOMANTE  •  VALE DE KIRAHA: DETENHAM A TROPA")
				elseif temTrono then "COROAÇÃO! FIQUEM PERTO DO TRONO PARA IMPEDIR O SOBERANO!"
				elseif emRitual then "RITUAL ARCANO! INTERROMPAM OS 3 ALTARES VERDES DO SOBERANO!"
				else "CIDADELA DE VARNAK & NOVA YORK: PROTEJAM O CRONOMANTE E DETENHAM O SOBERANO"

			for _, p in ipairs(participantes) do
				if p.Parent == Players then
					remObjetivo:FireClient(p, {
						tempo = restante,
						texto = textoObj,
						tiranoVida = math.ceil(humTirano.Health),
						tiranoVidaMax = math.ceil(humTirano.MaxHealth),
						tiranoNome = eraCfg.tiranoNome,
					})
				end
			end
		end

		task.wait(0.2)
	end

	-- === FASE 3: ELENCO / CAST PÓS-PARTIDA (14s, pulável) ===
	fase = "Elenco"
	ReplicatedStorage:SetAttribute("FasePartida", "Elenco")

	local listaCast: { Estatistica } = {}
	local maiorDano = -1
	local idxMVP = 0
	for _, st in pairs(statsPorChave) do
		table.insert(listaCast, st)
	end
	table.sort(listaCast, function(a, b)
		if a.ehTirano ~= b.ehTirano then
			return a.ehTirano
		end
		return (a.danoTirano + a.danoTropas) > (b.danoTirano + b.danoTropas)
	end)
	for i, st in ipairs(listaCast) do
		if not st.ehTirano then
			local total = st.danoTirano + st.danoTropas
			if total > maiorDano then
				maiorDano = total
				idxMVP = i
			end
		end
	end

	local elencoPayload: { any } = {}
	for i = 1, math.min(8, #listaCast) do
		local st = listaCast[i]
		table.insert(elencoPayload, {
			id = st.id,
			nomeJogador = st.nomeJogador,
			ehBot = st.ehBot,
			ehTirano = st.ehTirano,
			danoTirano = st.danoTirano,
			danoTropas = st.danoTropas,
			danoHerois = st.danoHerois,
			mvp = (i == idxMVP),
		})
	end

	-- Distribui recompensas em Bilhetes e estatísticas de vitória
	for _, p in ipairs(participantes) do
		if p.Parent ~= Players then continue end
		local ganhou = (vencedor == "Tirano" and p == tiranoJogador) or (vencedor == "Herois" and p ~= tiranoJogador)
		local premio = if ganhou then 350 else 150
		local bil = (p:GetAttribute("Bilhetes") :: number?) or 1750
		p:SetAttribute("Bilhetes", bil + premio)
		if ganhou then
			if p == tiranoJogador then
				p:SetAttribute("VitoriasTirano", ((p:GetAttribute("VitoriasTirano") :: number?) or 0) + 1)
			else
				p:SetAttribute("VitoriasHeroi", ((p:GetAttribute("VitoriasHeroi") :: number?) or 0) + 1)
			end
			p:SetAttribute("SerieVitorias", ((p:GetAttribute("SerieVitorias") :: number?) or 0) + 1)
		else
			p:SetAttribute("SerieVitorias", 0)
		end

		remEstado:FireClient(p, {
			fase = "Elenco",
			vencedor = vencedor,
			premio = premio,
			eraNome = eraCfg.nomeEra,
			tiranoNome = eraCfg.tiranoNome,
			elenco = elencoPayload,
		})
	end

	for _ = 1, 14 do
		local todosPularam = true
		for _, p in ipairs(participantes) do
			if p.Parent == Players and not pulosElenco[p] then
				todosPularam = false
				break
			end
		end
		if todosPularam then
			break
		end
		task.wait(1)
	end

	-- === RETORNO AO LOBBY + ALTERNA PARA A PRÓXIMA ERA ===
	limparArenas()
	fase = "Lobby"
	ReplicatedStorage:SetAttribute("FasePartida", "Lobby")

	if eraVal then
		eraVal.Value = if eraCfg.id == "Soberano" then "Tita" else "Soberano"
	end

	for _, p in ipairs(participantes) do
		if p.Parent == Players then
			p:SetAttribute("Modo", nil)
			p:SetAttribute("ArenaAtual", nil)
			p:SetAttribute("Personagem", nil)
			p:SetAttribute("LadoForcado", nil)
			remEstado:FireClient(p, { fase = "Lobby" })
			p:LoadCharacter()
		end
	end

	emPartida = false
end

-- Escuta respawn durante a Batalha: herói que cair volta para a própria Arena (nunca pro Lobby)
local function conectarRespawnPartida(plr: Player)
	plr.CharacterAdded:Connect(function(c: Model)
		if fase ~= "Batalha" or plr:GetAttribute("Modo") ~= "Partida" then
			return
		end
		if c:GetAttribute("PersonagemId") ~= nil or plr == tiranoJogador then
			return
		end
		local esc = escolhasJogador[plr]
		local hId = if esc then esc.heroiId else eraCfg.frente1.herois[1]
		local fr = if esc then esc.frente else eraCfg.frente1.id
		local base = if fr == eraCfg.frente1.id then ORIGEM_F1 else ORIGEM_F2
		task.defer(function()
			if fase == "Batalha" and plr.Character == c then
				plr:SetAttribute("LadoForcado", "Heroi")
				Escolha.aplicar(plr, hId, base * CFrame.new(math.random(-14, 14), 0, 38))
			end
		end)
	end)
end
Players.PlayerAdded:Connect(conectarRespawnPartida)
for _, p in ipairs(Players:GetPlayers()) do
	conectarRespawnPartida(p)
end

-- Escuta o gatilho do cronômetro do Lobby ---------------------------------------------
task.spawn(function()
	local lobbyEstado = ReplicatedStorage:WaitForChild("LobbyEstado", 20)
	local iniciar = lobbyEstado and lobbyEstado:WaitForChild("IniciarPartida", 20)
	if iniciar and iniciar:IsA("BindableEvent") then
		iniciar.Event:Connect(function(eraId: string?)
			task.spawn(executarPartida, eraId, nil)
		end)
	end
end)

-- Comando de teste instantâneo no Studio: /partida [Tita|Soberano] [heroi|tirano] -----
if RunService:IsStudio() then
	local cmd = Instance.new("TextChatCommand")
	cmd.Name = "TestePartida"
	cmd.PrimaryAlias = "/partida"
	cmd.Parent = TextChatService
	cmd.Triggered:Connect(function(_src: TextSource, msg: string)
		local partes = string.split(msg, " ")
		local eraArg = partes[2]
		local papelArg = partes[3]
		task.spawn(executarPartida, eraArg, papelArg)
	end)
end
