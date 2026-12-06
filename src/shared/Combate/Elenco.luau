--!strict
-- Ordem e grupos do elenco na tela de seleção, cores das funções e os golpes
-- planejados de quem ainda não tem kit pronto (aparecem como "em breve").
-- Nome, título e descrição vêm de Dados.luau (o servidor manda pela função Catalogo).

local Elenco = {}

export type Grupo = { nome: string, cor: Color3, ids: { string } }

Elenco.GRUPOS = {
	{ nome = "VILÕES", cor = Color3.fromRGB(230, 180, 70), ids = { "Tita", "Soberano" } },
	{
		nome = "VANGUARDA",
		cor = Color3.fromRGB(235, 90, 70),
		ids = {
			"ForjaSolar",
			"Tecelao",
			"Cronomante",
			"Corsario",
			"Arauto",
			"Automato",
			"DamaDoCaos",
			"Colosso",
			"Artilheiro",
			"Rapina",
			"Furia",
			"Estrela",
			"AsaEstelar",
		},
	},
	{
		nome = "OS DESPERTOS",
		cor = Color3.fromRGB(250, 200, 60),
		ids = { "Garra", "RaioRubi", "Tempesta", "Magnetico", "Saltador", "Mentor", "Baralho", "Fenix", "Sifao", "Camaleao" },
	},
	{
		nome = "CÍRCULO DOS QUATRO",
		cor = Color3.fromRGB(90, 160, 255),
		ids = { "Elastico", "Invisivel", "TochaHumano", "Rocha" },
	},
} :: { Grupo }

Elenco.CORES_FUNCAO = {
	Dano = Color3.fromRGB(240, 85, 70),
	Tanque = Color3.fromRGB(80, 150, 255),
	Controle = Color3.fromRGB(180, 110, 255),
	Suporte = Color3.fromRGB(90, 220, 130),
	Vilao = Color3.fromRGB(240, 190, 70),
} :: { [string]: Color3 }

Elenco.NOMES_FUNCAO = {
	Dano = "DANO",
	Tanque = "TANQUE",
	Controle = "CONTROLE",
	Suporte = "SUPORTE",
	Vilao = "CHEFÃO",
} :: { [string]: string }

-- Golpes do plano (toque / segurar) de quem ainda não tem kit no código.
Elenco.PLANEJADO = {
	Soberano = {
		Q = "Raio Arcano / Feixe contínuo",
		E = "Escudo de Ferro / Reflexão",
		R = "Servos de Ferro / Servo-bomba",
		C = "Passo Arcano / Prisão rúnica",
		V = "Poder roubado",
		G = "Cataclismo Arcano",
	},
	Tecelao = { Q = "Teia que prende / Puxão", E = "Balanço / Balanço longo", R = "Casulo" },
	Corsario = { Q = "Tiros elementais / Rajada", E = "Granada de gravidade / Arremesso longo", R = "Rajada dupla" },
	Arauto = { Q = "Arremessa a arma / Arma com raio", E = "Salto do Trovão / Queda mais alta", R = "Tempestade" },
	Automato = { Q = "Feixe da gema / Feixe contínuo", E = "Intangível / Desarmar", R = "Queda Densa" },
	DamaDoCaos = { Q = "Esfera do caos / Rajada carregada", E = "Suspender / Arremessar", R = "Explosão do caos" },
	Colosso = { Q = "Soco blindado / Carregado", E = "Barreira / Barreira grande", R = "Bombardeio" },
	Artilheiro = { Q = "Metralhadora / Rajada contínua", E = "Canhão de ombro / Tiro carregado", R = "Barragem" },
	Rapina = { Q = "Flecha explosiva / Perfurante", E = "Flecha de rede / Flecha-gancho", R = "Chuva de flechas" },
	Furia = { Q = "Pancada / Onda de choque", E = "Salto / Salto altíssimo", R = "Fúria" },
	Estrela = { Q = "Escudo arremessado / Ricochete", E = "Empurrão / Bloquear", R = "Grito de liderança" },
	AsaEstelar = { Q = "Mergulho / Carregado", E = "Escudo de asas / Proteger aliado", R = "Drone" },
	Garra = { Q = "Investida / Pulo no alvo", E = "Regeneração / Regeneração forte", R = "Frenesi" },
	RaioRubi = { Q = "Rajada óptica / Feixe contínuo", E = "Ricochete / Ricochete duplo", R = "Feixe total" },
	Tempesta = { Q = "Relâmpago / Em cadeia", E = "Rajada de vento / Tornado", R = "Furacão" },
	Magnetico = { Q = "Lâminas / Em círculo", E = "Puxar objeto / Arremessar", R = "Campo magnético" },
	Saltador = { Q = "Teleporte / Teleporte longo", E = "Atrás do alvo / Levar aliado", R = "Multi-teleporte" },
	Mentor = { Q = "Onda mental / Cone longo", E = "Ligação / Ligar todos", R = "Paralisia" },
	Baralho = { Q = "3 cartas / Carta carregada", E = "Bastão giratório / Salto", R = "Baralho inteiro" },
	Fenix = { Q = "Golpe telecinético / Arremessar", E = "Barreira / Em aliado", R = "Ascensão" },
	Sifao = { Q = "Soco voador / Investida aérea", E = "Drenar / Copiar golpe", R = "Investida de colosso" },
	Camaleao = { Q = "Disfarce / Disfarce de inimigo", E = "Copiar Q", R = "Golpe surpresa" },
	Elastico = { Q = "Soco esticado / Martelo", E = "Agarrar / Rede elástica", R = "Bola elástica" },
	Invisivel = { Q = "Invisível / Aliado invisível", E = "Cúpula / Cúpula grande", R = "Explosão de força" },
	TochaHumano = { Q = "Bola de fogo / Três bolas", E = "Muro de fogo", C = "Acender (vira Chama Viva)", R = "Supernova" },
	Rocha = { Q = "Soco de pedra / Carregado", E = "Agarrar e arremessar / Longe", R = "Terremoto" },
} :: { [string]: { [string]: string } }

return Elenco
