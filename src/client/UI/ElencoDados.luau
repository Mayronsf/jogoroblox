--!strict
-- Dados 100% originais do elenco, loja, changelog e tutorial de "Dia do Juízo — O Último Bastião".

local ElencoDados = {}

export type SkinInfo = {
	Id: string,
	Nome: string,
	Raridade: "COMUM" | "RARO" | "ÉPICO",
	Desbloqueada: boolean,
	NaLoja: boolean,
}

export type PersonagemInfo = {
	Id: string,
	Nome: string,
	Funcao: string,
	Descricao: string,
	CorAcento: Color3,
	CorFundo: Color3,
	Vida: number,
	Velocidade: number,
	Salto: number,
	EhTirano: boolean,
	Skins: { SkinInfo },
}

ElencoDados.Personagens = {
	{
		Id = "soberano",
		Nome = "SOBERANO DO JUÍZO",
		Funcao = "CHEFÃO",
		Descricao = "O tirano da catedral esmeralda. Empunha o poder da Fenda para subjugar os heróis e reclamar o Trono Vazio.",
		CorAcento = Color3.fromRGB(52, 232, 134),
		CorFundo = Color3.fromRGB(16, 46, 30),
		Vida = 7000,
		Velocidade = 15,
		Salto = 50,
		EhTirano = true,
		Skins = {
			{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
			{ Id = "monarca_ferro", Nome = "MONARCA DE FERRO", Raridade = "ÉPICO", Desbloqueada = false, NaLoja = true },
			{ Id = "espectro_fenda", Nome = "ESPECTRO DA FENDA", Raridade = "RARO", Desbloqueada = false, NaLoja = true },
		},
	},
	{
		Id = "vanguarda",
		Nome = "VANGUARDA ÔMEGA",
		Funcao = "DANO",
		Descricao = "Armadura de placas solares forjada para voo de alta velocidade, rajadas concentradas e reconstrução rápida.",
		CorAcento = Color3.fromRGB(228, 168, 62),
		CorFundo = Color3.fromRGB(54, 34, 16),
		Vida = 390,
		Velocidade = 18,
		Salto = 60,
		EhTirano = false,
		Skins = {
			{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
			{ Id = "forja_real", Nome = "FORJA REAL", Raridade = "RARO", Desbloqueada = false, NaLoja = true },
		},
	},
	{
		Id = "oraculo",
		Nome = "ORÁCULO DA FENDA",
		Funcao = "CONTROLE",
		Descricao = "Guardião das runas temporais. Abre fendas táticas, conjura escudos geométricos e protege o selo da catedral.",
		CorAcento = Color3.fromRGB(78, 224, 188),
		CorFundo = Color3.fromRGB(16, 44, 46),
		Vida = 440,
		Velocidade = 15,
		Salto = 50,
		EhTirano = false,
		Skins = {
			{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
			{ Id = "astralis", Nome = "ASTRALIS", Raridade = "ÉPICO", Desbloqueada = false, NaLoja = true },
		},
	},
	{
		Id = "tempestade",
		Nome = "TEMPESTADE RÚNICA",
		Funcao = "DANO",
		Descricao = "Guerreiro dos céus armado com um machado forjado em estrelas. Invoca relâmpagos de impacto em área.",
		CorAcento = Color3.fromRGB(98, 182, 245),
		CorFundo = Color3.fromRGB(18, 34, 54),
		Vida = 520,
		Velocidade = 17,
		Salto = 55,
		EhTirano = false,
		Skins = {
			{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
			{ Id = "trovoada", Nome = "ARMADURA TROVOADA", Raridade = "RARO", Desbloqueada = false, NaLoja = true },
		},
	},
	{
		Id = "bastiao",
		Nome = "BASTIÃO TITÂNICO",
		Funcao = "TANQUE",
		Descricao = "Colosso mecânico construído para segurar a linha de frente contra o avanço do Soberano e suas sentinelas.",
		CorAcento = Color3.fromRGB(216, 124, 56),
		CorFundo = Color3.fromRGB(52, 26, 16),
		Vida = 780,
		Velocidade = 13,
		Salto = 42,
		EhTirano = false,
		Skins = {
			{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
			{ Id = "obsidiana", Nome = "NÚCLEO OBSIDIANA", Raridade = "ÉPICO", Desbloqueada = false, NaLoja = true },
		},
	},
	{
		Id = "sombra",
		Nome = "SOMBRA CINÉTICA",
		Funcao = "AGILIDADE",
		Descricao = "Batedor acrobático com cabos de energia esmeralda. Atravessa arenas em segundos e desarma ataques pesados.",
		CorAcento = Color3.fromRGB(84, 232, 146),
		CorFundo = Color3.fromRGB(16, 48, 34),
		Vida = 340,
		Velocidade = 22,
		Salto = 72,
		EhTirano = false,
		Skins = {
			{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
			{ Id = "noturno", Nome = "TRAJE NOTURNO", Raridade = "RARO", Desbloqueada = false, NaLoja = true },
		},
	},
	{
		Id = "feiticeira",
		Nome = "FEITICEIRA CARMESIM",
		Funcao = "CONTROLE",
		Descricao = "Manipula distorções gravitacionais e rajadas arcanas capazes de imobilizar inimigos no meio do ar.",
		CorAcento = Color3.fromRGB(224, 72, 96),
		CorFundo = Color3.fromRGB(54, 16, 26),
		Vida = 380,
		Velocidade = 16,
		Salto = 52,
		EhTirano = false,
		Skins = {
			{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
			{ Id = "eclipse", Nome = "ECLIPSE RUBRO", Raridade = "ÉPICO", Desbloqueada = false, NaLoja = true },
		},
	},
	{
		Id = "automato",
		Nome = "AUTÔMATO SOLAR",
		Funcao = "SUPORTE",
		Descricao = "Entidade sintética alimentada por um cristal prismático. Sustenta aliados e atravessa barreiras sólidas.",
		CorAcento = Color3.fromRGB(242, 212, 92),
		CorFundo = Color3.fromRGB(48, 42, 16),
		Vida = 460,
		Velocidade = 17,
		Salto = 54,
		EhTirano = false,
		Skins = {
			{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
			{ Id = "espectral", Nome = "PRISMA BRANCO", Raridade = "RARO", Desbloqueada = false, NaLoja = true },
		},
	},
} :: { PersonagemInfo }

ElencoDados.ItensLoja = {
	Cosmeticos = {
		{
			Id = "skin_monarca_ferro",
			Dono = "SOBERANO DO JUÍZO",
			Nome = "MONARCA DE FERRO",
			Tipo = "APARÊNCIA",
			Raridade = "ÉPICO",
			Preco = 1200,
			CorAcento = Color3.fromRGB(52, 232, 134),
			CorFundo = Color3.fromRGB(16, 44, 30),
		},
		{
			Id = "skin_forja_real",
			Dono = "VANGUARDA ÔMEGA",
			Nome = "FORJA REAL",
			Tipo = "APARÊNCIA",
			Raridade = "RARO",
			Preco = 800,
			CorAcento = Color3.fromRGB(228, 178, 72),
			CorFundo = Color3.fromRGB(48, 34, 16),
		},
	},
	Herois = {
		{
			Id = "heroi_sentinela_vazio",
			Dono = "CLASSE: CONTROLE",
			Nome = "SENTINELA DO VAZIO",
			Tipo = "NOVO HERÓI",
			Raridade = "ÉPICO",
			Preco = 2000,
			CorAcento = Color3.fromRGB(92, 238, 186),
			CorFundo = Color3.fromRGB(16, 40, 42),
		},
		{
			Id = "heroi_paladino_ouro",
			Dono = "CLASSE: TANQUE",
			Nome = "PALADINO DOURADO",
			Tipo = "NOVO HERÓI",
			Raridade = "RARO",
			Preco = 1500,
			CorAcento = Color3.fromRGB(238, 198, 92),
			CorFundo = Color3.fromRGB(48, 38, 16),
		},
	},
	PacotesBilhetes = {
		{ Bilhetes = 400, Robux = 80 },
		{ Bilhetes = 1100, Robux = 200 },
		{ Bilhetes = 2400, Robux = 400 },
		{ Bilhetes = 5200, Robux = 800 },
	},
}

ElencoDados.Changelog = {
	VersaoAtual = "VERSÃO 1.0.0",
	Data = "04 DEZ 2026",
	Resumo = "Lançamento do Salão do Trono, 8 Monólitos Rúnicos e Interface Art Déco do Dia do Juízo.",
	Notas = {
		{
			Titulo = "Atualização 1.0.0 — O Salão do Trono",
			Secao = "NOVIDADES:",
			Itens = {
				"Novo Lobby Catedral em obsidiana, bronze antigo e vitrais esmeralda com feixes volumétricos.",
				"Selo rúnico verde central e 8 Monólitos que acendem conforme os jogadores entram na sala.",
				"Painel interativo 'Chance de Ser o Tirano' e Quadro Duplo de Ranking na nave principal.",
				"Nova interface Art Déco completa: Configurações, Jogadores, Como Jogar, Armário e Loja.",
				"4 Vitrines de Relíquias originais e 2 Esferas Armilares ladeando a escadaria do Trono Vazio.",
			},
		},
		{
			Titulo = "Prévia 0.9.5 — Fundação Técnica",
			Secao = "AJUSTES:",
			Itens = {
				"Sincronização cliente/servidor para contagem regressiva da próxima rodada.",
				"Suporte automático à opção de movimento reduzido nas animações do ambiente.",
				"Otimização de iluminação Future, névoa atmosférica e desempenho de partículas.",
			},
		},
	},
}

ElencoDados.SlidesTutorial = {
	{
		Etapa = "COMO JOGAR",
		Titulo = "Um é",
		Destaque = "o Tirano",
		Descricao = "A cada rodada, um jogador é escolhido pelo Trono Vazio para se tornar o Soberano do Juízo. Todos os outros são heróis e precisam detê-lo.",
		Tag1 = "1 Soberano do Juízo",
		Tag2 = "Até 7 Heróis na arena",
	},
	{
		Etapa = "COMO JOGAR",
		Titulo = "Acenda os",
		Destaque = "8 Monólitos",
		Descricao = "No Salão do Trono, cada jogador conectado ilumina um dos 8 monólitos rúnicos ao redor do selo central. Vagas vazias podem ser preenchidas por bots.",
		Tag1 = "Partidas 1 vs 7",
		Tag2 = "Bots inteligentes nas vagas livres",
	},
	{
		Etapa = "COMO JOGAR",
		Titulo = "Aumente sua",
		Destaque = "Chance do Trono",
		Descricao = "Use o painel 'Chance de Ser o Tirano' na parede direita do salão ou acumule partidas como herói para subir sua probabilidade de assumir o Trono.",
		Tag1 = "Painel interativo [E]",
		Tag2 = "Acumula a cada rodada",
	},
	{
		Etapa = "COMO JOGAR",
		Titulo = "Escolha seu",
		Destaque = "Campeão Original",
		Descricao = "Antes da batalha começar, selecione entre classes de Dano, Tanque, Controle, Agilidade e Suporte — cada uma com habilidades e mobilidade únicas.",
		Tag1 = "Classes complementares",
		Tag2 = "Habilidades em Q, E, R e Espaço",
	},
	{
		Etapa = "COMO JOGAR",
		Titulo = "Conquiste",
		Destaque = "Bilhetes e Visuais",
		Descricao = "Cause dano, proteja aliados e vença rodadas para ganhar Bilhetes. Resgate aparências épicas e novos campeões na Loja [T] e equipe no Armário [M].",
		Tag1 = "[T] Loja do Bastião",
		Tag2 = "[M] Armário e Coleção",
	},
	{
		Etapa = "COMO JOGAR",
		Titulo = "Prepare-se para",
		Destaque = "o Dia do Juízo",
		Descricao = "Explore as vitrines de relíquias, confira o ranking dos melhores jogadores e fique atento ao contador no topo — a próxima rodada começa em breve.",
		Tag1 = "[P] Lista de Jogadores",
		Tag2 = "Boa sorte no Bastião!",
	},
}

return ElencoDados
