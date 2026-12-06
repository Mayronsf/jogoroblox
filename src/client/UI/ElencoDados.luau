--!strict
-- Ponte unificada entre o elenco real do combate (ReplicatedStorage.Combate.Elenco + Balanceamento)
-- e o sistema de Armário, Desbloqueio de Personagens, Emotes, Poses, Loja e Eras do Lobby.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local pastaCombate = ReplicatedStorage:FindFirstChild("Combate")
local ElencoCombate: any = nil
local Balanceamento: any = nil
if pastaCombate then
	local mElenco = pastaCombate:FindFirstChild("Elenco")
	local mBal = pastaCombate:FindFirstChild("Balanceamento")
	if mElenco and mElenco:IsA("ModuleScript") then
		pcall(function() ElencoCombate = require(mElenco) end)
	end
	if mBal and mBal:IsA("ModuleScript") then
		pcall(function() Balanceamento = require(mBal) end)
	end
end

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
	Grupo: string,
	Funcao: string,
	Descricao: string,
	CorAcento: Color3,
	CorFundo: Color3,
	Vida: number,
	Velocidade: number,
	Salto: number,
	EhTirano: boolean,
	BloqueadoPadrao: boolean,
	PrecoBilhetes: number,
	Skins: { SkinInfo },
}

-- Personagens bloqueados inicialmente (a grande maioria dos 29 já vem liberada!)
ElencoDados.BLOQUEADOS_INICIAIS = {
	Tita = 2500,
	Fenix = 2000,
	Magnetico = 1800,
	DamaDoCaos = 1600,
	TochaHumano = 1500,
	Sifao = 1400,
} :: { [string]: number }

-- Nomes amigáveis de fallback caso o catálogo do servidor ainda não tenha chegado
local NOMES_PADRAO: { [string]: string } = {
	Tita = "TITÃ ETERNO",
	Soberano = "SOBERANO DE FERRO",
	ForjaSolar = "FORJA SOLAR",
	Tecelao = "TECELÃO",
	Cronomante = "CRONOMANTE",
	Corsario = "CORSÁRIO",
	Arauto = "ARAUTO",
	Automato = "AUTÔMATO",
	DamaDoCaos = "DAMA DO CAOS",
	Colosso = "COLOSSO",
	Artilheiro = "ARTILHEIRO",
	Rapina = "OLHO DE RAPINA",
	Furia = "FÚRIA ESMERALDA",
	Estrela = "ESTRELA",
	AsaEstelar = "ASA ESTELAR",
	Garra = "GARRA",
	RaioRubi = "RAIO RUBI",
	Tempesta = "TEMPESTA",
	Magnetico = "MAGNÉTICO",
	Saltador = "SALTADOR",
	Mentor = "MENTOR",
	Baralho = "BARALHO",
	Fenix = "FÊNIX",
	Sifao = "SIFÃO",
	Camaleao = "CAMALEÃO",
	Elastico = "ELÁSTICO",
	Invisivel = "INVISÍVEL",
	TochaHumano = "TOCHA HUMANO",
	Rocha = "ROCHA",
}

local SKINS_ESPECIAIS: { [string]: { SkinInfo } } = {
	Soberano = {
		{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
		{ Id = "skin_monarca_ferro", Nome = "MONARCA IMPERIAL", Raridade = "ÉPICO", Desbloqueada = false, NaLoja = true },
		{ Id = "skin_espectro_fenda", Nome = "ESPECTRO DA FENDA", Raridade = "RARO", Desbloqueada = false, NaLoja = true },
	},
	Tita = {
		{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
		{ Id = "skin_tita_guerra", Nome = "ARMADURA DE GUERRA", Raridade = "ÉPICO", Desbloqueada = false, NaLoja = true },
	},
	ForjaSolar = {
		{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
		{ Id = "skin_forja_real", Nome = "FORJA REAL", Raridade = "RARO", Desbloqueada = false, NaLoja = true },
	},
}

-- Constrói a lista unificada dos 29 personagens reais do Ryan (com fallback seguro se Combate não carregou)
local function construirPersonagens(): { PersonagemInfo }
	local lista: { PersonagemInfo } = {}
	local grupos = if ElencoCombate and ElencoCombate.GRUPOS then ElencoCombate.GRUPOS else {
		{ nome = "VILÕES", cor = Color3.fromRGB(230, 180, 70), ids = { "Soberano", "Tita" } },
		{ nome = "VANGUARDA", cor = Color3.fromRGB(235, 90, 70), ids = { "ForjaSolar", "Tecelao", "Cronomante", "Corsario", "Arauto", "Automato", "DamaDoCaos", "Colosso", "Artilheiro", "Rapina", "Furia", "Estrela", "AsaEstelar" } },
		{ nome = "OS DESPERTOS", cor = Color3.fromRGB(250, 200, 60), ids = { "Garra", "RaioRubi", "Tempesta", "Magnetico", "Saltador", "Mentor", "Baralho", "Fenix", "Sifao", "Camaleao" } },
		{ nome = "CÍRCULO DOS QUATRO", cor = Color3.fromRGB(90, 160, 255), ids = { "Elastico", "Invisivel", "TochaHumano", "Rocha" } },
	}

	for _, g in ipairs(grupos) do
		for _, id in ipairs(g.ids) do
			local balP = if Balanceamento and Balanceamento.personagem then Balanceamento.personagem(id) else nil
			local funcaoRaw = if balP then balP.funcao else (if id == "Soberano" or id == "Tita" then "Vilao" else "Dano")
			local funcaoLabel = if ElencoCombate and ElencoCombate.NOMES_FUNCAO and ElencoCombate.NOMES_FUNCAO[funcaoRaw]
				then ElencoCombate.NOMES_FUNCAO[funcaoRaw]
				else string.upper(funcaoRaw)
			local corAcento = if balP and balP.cor then balP.cor
				elseif ElencoCombate and ElencoCombate.CORES_FUNCAO and ElencoCombate.CORES_FUNCAO[funcaoRaw] then ElencoCombate.CORES_FUNCAO[funcaoRaw]
				else g.cor
			local vida = if Balanceamento and Balanceamento.vida then Balanceamento.vida(id, 7) elseif funcaoRaw == "Vilao" then 7000 else 420
			local vel = if Balanceamento and Balanceamento.velocidade then Balanceamento.velocidade(id) else 17
			local preco = ElencoDados.BLOQUEADOS_INICIAIS[id] or 0

			local skins = SKINS_ESPECIAIS[id] or {
				{ Id = "classico", Nome = "CLÁSSICO", Raridade = "COMUM", Desbloqueada = true, NaLoja = false },
				{ Id = "skin_" .. string.lower(id) .. "_ouro", Nome = "EDIÇÃO BASTIÃO", Raridade = "RARO", Desbloqueada = false, NaLoja = true },
			}

			table.insert(lista, {
				Id = id,
				Nome = NOMES_PADRAO[id] or string.upper(id),
				Grupo = g.nome,
				Funcao = funcaoLabel,
				Descricao = "Campeão jogável do elenco oficial — treine seus combos na Arena de Treino atrás do selo central.",
				CorAcento = corAcento,
				CorFundo = corAcento:Lerp(Color3.fromRGB(10, 14, 13), 0.78),
				Vida = vida,
				Velocidade = vel,
				Salto = if balP and balP.voa then 65 else 50,
				EhTirano = (funcaoRaw == "Vilao"),
				BloqueadoPadrao = preco > 0,
				PrecoBilhetes = preco,
				Skins = skins,
			})
		end
	end
	return lista
end

ElencoDados.Personagens = construirPersonagens()

-- Catálogo de Emotes e Poses personalizadas (alguns por Bilhetes, alguns exclusivos por Robux!)
ElencoDados.Emotes = {
	{ Id = "emote_saudacao_bastiao", Nome = "SAUDAÇÃO DO BASTIÃO", Raridade = "COMUM", Desbloqueado = true, PrecoBilhetes = 0, SoRobux = 0 },
	{ Id = "emote_trono_soberano", Nome = "SENTAR NO TRONO ARCANO", Raridade = "ÉPICO", Desbloqueado = false, PrecoBilhetes = 0, SoRobux = 149 },
	{ Id = "emote_estalo_cosmico", Nome = "ESTALO CÓSMICO", Raridade = "ÉPICO", Desbloqueado = false, PrecoBilhetes = 0, SoRobux = 199 },
	{ Id = "emote_runas_gira", Nome = "CONJURAÇÃO ESMERALDA", Raridade = "RARO", Desbloqueado = false, PrecoBilhetes = 650, SoRobux = 0 },
}

ElencoDados.Poses = {
	{ Id = "pose_guardiao", Nome = "POSTURA DO GUARDIÃO", Raridade = "COMUM", Desbloqueado = true, PrecoBilhetes = 0, SoRobux = 0 },
	{ Id = "pose_monarca", Nome = "IMPOSIÇÃO DO MONARCA", Raridade = "ÉPICO", Desbloqueado = false, PrecoBilhetes = 0, SoRobux = 129 },
	{ Id = "pose_vitoria_solar", Nome = "ASCENSÃO SOLAR", Raridade = "RARO", Desbloqueado = false, PrecoBilhetes = 550, SoRobux = 0 },
	{ Id = "pose_manto_sombrio", Nome = "MANTO DA CATEDRAL", Raridade = "RARO", Desbloqueado = false, PrecoBilhetes = 700, SoRobux = 0 },
}

ElencoDados.ItensLoja = {
	Cosmeticos = {
		{ Id = "skin_monarca_ferro", Dono = "SOBERANO DE FERRO", Nome = "MONARCA IMPERIAL", Tipo = "APARÊNCIA", Raridade = "ÉPICO", Preco = 1200, SoRobux = 0, CorAcento = Color3.fromRGB(52, 232, 134), CorFundo = Color3.fromRGB(16, 44, 30) },
		{ Id = "skin_tita_guerra", Dono = "TITÃ ETERNO", Nome = "ARMADURA DE GUERRA", Tipo = "APARÊNCIA", Raridade = "ÉPICO", Preco = 1200, SoRobux = 0, CorAcento = Color3.fromRGB(172, 108, 245), CorFundo = Color3.fromRGB(36, 18, 52) },
		{ Id = "skin_forja_real", Dono = "FORJA SOLAR", Nome = "FORJA REAL", Tipo = "APARÊNCIA", Raridade = "RARO", Preco = 800, SoRobux = 0, CorAcento = Color3.fromRGB(228, 178, 72), CorFundo = Color3.fromRGB(48, 34, 16) },
	},
	Herois = {
		{ Id = "heroi_Tita", PersonagemId = "Tita", Dono = "VILÃO • CHEFÃO", Nome = "TITÃ ETERNO", Tipo = "DESBLOQUEAR", Raridade = "ÉPICO", Preco = 2500, SoRobux = 0, CorAcento = Color3.fromRGB(185, 112, 255), CorFundo = Color3.fromRGB(38, 18, 56) },
		{ Id = "heroi_Fenix", PersonagemId = "Fenix", Dono = "OS DESPERTOS • CONTROLE", Nome = "FÊNIX", Tipo = "DESBLOQUEAR", Raridade = "ÉPICO", Preco = 2000, SoRobux = 0, CorAcento = Color3.fromRGB(255, 136, 56), CorFundo = Color3.fromRGB(56, 24, 14) },
		{ Id = "heroi_Magnetico", PersonagemId = "Magnetico", Dono = "OS DESPERTOS • CONTROLE", Nome = "MAGNÉTICO", Tipo = "DESBLOQUEAR", Raridade = "RARO", Preco = 1800, SoRobux = 0, CorAcento = Color3.fromRGB(218, 68, 96), CorFundo = Color3.fromRGB(52, 16, 28) },
	},
	EmotesPoses = {
		{ Id = "emote_trono_soberano", Dono = "EMOTE EXCLUSIVO", Nome = "TRONO ARCANO", Tipo = "EXCLUSIVO ROBUX", Raridade = "ÉPICO", Preco = 0, SoRobux = 149, CorAcento = Color3.fromRGB(52, 232, 134), CorFundo = Color3.fromRGB(16, 46, 30) },
		{ Id = "emote_estalo_cosmico", Dono = "EMOTE EXCLUSIVO", Nome = "ESTALO CÓSMICO", Tipo = "EXCLUSIVO ROBUX", Raridade = "ÉPICO", Preco = 0, SoRobux = 199, CorAcento = Color3.fromRGB(246, 210, 92), CorFundo = Color3.fromRGB(48, 36, 14) },
		{ Id = "emote_runas_gira", Dono = "EMOTE DE LOBBY", Nome = "CONJURAÇÃO ESMERALDA", Tipo = "BILHETES", Raridade = "RARO", Preco = 650, SoRobux = 0, CorAcento = Color3.fromRGB(78, 242, 166), CorFundo = Color3.fromRGB(16, 44, 38) },
	},
	PacotesBilhetes = {
		{ Bilhetes = 400, Robux = 80 },
		{ Bilhetes = 1100, Robux = 200 },
		{ Bilhetes = 2400, Robux = 400 },
		{ Bilhetes = 5200, Robux = 800 },
	},
}

-- Alternância das 2 Eras oficiais (Soberano de Ferro <-> Titã Eterno) com objetivos fiéis à lore!
ElencoDados.Eras = {
	Soberano = {
		Id = "Soberano",
		NomeEra = "DIA DO JUÍZO",
		TiranoNome = "SOBERANO DE FERRO",
		Cor = Color3.fromRGB(58, 238, 142),
		Arenas = "Cidadela de Varnak • Mansão Mutante • Nova York",
		ObjetivoTirano = "Derrotar o Cronomante na Cidadela de Varnak, completar o Ritual dos 3 Altares e concluir a Coroação.",
		ObjetivoHerois = "Proteger o Cronomante e interromper o Ritual Arcano e a Coroação do Soberano de Ferro.",
	},
	Tita = {
		Id = "Tita",
		NomeEra = "ERA DOS ESTILHAÇOS",
		TiranoNome = "TITÃ ETERNO",
		Cor = Color3.fromRGB(188, 118, 255),
		Arenas = "Titã (3 Heróis) • Vale de Kiraha (Exército)",
		ObjetivoTirano = "Derrotar os heróis que carregam os 4 Estilhaços do Núcleo, pegar cada um e ascender [X] por 30 s.",
		ObjetivoHerois = "Proteger quem carrega um Estilhaço (◆) e derrubar o Titã antes ou durante a Ascensão.",
	},
}

ElencoDados.Changelog = {
	VersaoAtual = "VERSÃO 1.1.0",
	Data = "04 DEZ 2026",
	Resumo = "Integração dos 29 personagens do elenco, Arena de Treino com amigo, alternância Soberano/Titã e desbloqueio na Loja.",
	Notas = {
		{
			Titulo = "Atualização 1.1.0 — Elenco Completo & Treino",
			Secao = "NOVIDADES:",
			Itens = {
				"29 personagens integrados ao Armário [M] com prévia 3D ao vivo e sistema de desbloqueio (23 já liberados).",
				"Alternância automática entre as Eras: Dia do Juízo (Soberano de Ferro) e Guerra das Joias (Titã Eterno).",
				"Spawn no centro do selo verde brilhante + Portal da Arena de Treino atrás de você (Solo ou Convidar Amigo).",
				"Abas de Emotes e Poses personalizadas no Armário e na Loja (Bilhetes + exclusivos Robux).",
				"Kits de combate, combos, armadura quebrável em 3 estágios e câmera em 1ª pessoa do Ryan integrados.",
			},
		},
		{
			Titulo = "Atualização 1.0.0 — O Salão do Trono",
			Secao = "BASE DO LOBBY:",
			Itens = {
				"Salão Catedral em obsidiana, bronze antigo, vitrais escalonados, 8 Monólitos, Vitrines e Esferas Armilares.",
				"Interface Art Déco modular: Configurações, O Que Há de Novo, Jogadores [P], Como Jogar, Armário e Loja.",
			},
		},
	},
}

ElencoDados.SlidesTutorial = {
	{ Etapa = "COMO JOGAR", Titulo = "Um é", Destaque = "o Tirano", Descricao = "O jogo alterna entre o Soberano de Ferro (Dia do Juízo) e o Titã Eterno (Guerra das Joias). Um jogador vira o Tirano e o restante forma o esquadrão de heróis — vagas vazias são assumidas pela IA!", Tag1 = "Soberano ↔ Titã Eterno", Tag2 = "IA completa vagas vazias" },
	{ Etapa = "COMO JOGAR", Titulo = "Explore o", Destaque = "Salão do Trono", Descricao = "Você nasce no centro do selo verde: à sua frente está o Trono do Soberano, à esquerda o Placar de Líderes, à direita sua Chance de ser o Tirano e atrás de você o Portal da Arena de Treino.", Tag1 = "Esq: Placar • Dir: Chance", Tag2 = "Atrás: Arena de Treino" },
	{ Etapa = "COMO JOGAR", Titulo = "Treine Solo ou", Destaque = "com um Amigo", Descricao = "Vire para trás e use o Portal da Arena de Treino para testar os 29 personagens, combos, voo e quebra de guarda sozinho ou convidando um amigo da sala.", Tag1 = "[E] Treinar Solo", Tag2 = "[F] Convidar Amigo" },
	{ Etapa = "COMO JOGAR", Titulo = "Objetivos", Destaque = "Fiéis à Lore", Descricao = "Na Era dos Estilhaços, proteja quem carrega os 4 Estilhaços do Núcleo (◆) em Titã e no Vale de Kiraha antes da Ascensão [X]. Na Era do Soberano, impeça o Ritual Arcano e a Coroação!", Tag1 = "Frentes: Titã & Kiraha", Tag2 = "Varnak • Os Despertos • Nova York" },
	{ Etapa = "COMO JOGAR", Titulo = "Progrida ou", Destaque = "Desbloqueie Agora", Descricao = "A maioria dos 29 personagens já começa liberada. Acumule Bilhetes jogando para liberar heróis raros e skins na Loja [T], ou adiante com Bilhetes e Emotes/Poses exclusivos.", Tag1 = "[T] Loja & Bilheteira", Tag2 = "[M] Armário, Emotes e Poses" },
	{ Etapa = "COMO JOGAR", Titulo = "Pronto para", Destaque = "a Batalha!", Descricao = "Feche este guia para entrar direto no centro do círculo verde brilhante. Fique de olho no contador no topo — a próxima rodada já está chegando!", Tag1 = "[P] Jogadores na Sala", Tag2 = "Bom jogo!" },
}

return ElencoDados
