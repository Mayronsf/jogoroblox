--!strict
-- Todos os números do combate num lugar só. Mude aqui para balancear: os golpes leem
-- tudo deste arquivo, então não precisa mexer no código de cada personagem.
--
-- Unidades: dano em pontos de vida, tempos em segundos, distâncias em studs.

local Balanceamento = {}

-- Regras gerais -----------------------------------------------------------------------

-- Tempo apertando uma tecla para virar "segurar" em vez de "toque".
Balanceamento.TEMPO_SEGURAR = 0.3

-- Vida dos vilões: base + um tanto por herói na partida.
Balanceamento.VILAO_VIDA_BASE = 1000
Balanceamento.VILAO_VIDA_POR_HEROI = 900

Balanceamento.VOO = {
	propulsores = 100, -- tamanho da barra
	gastoPorSegundo = 12.5, -- 100 / 12.5 = 8 s de voo seguidos
	recargaPorSegundo = 20, -- enche em 5 s
	esperaNoChao = 1, -- tempo no chão antes de começar a recarregar
	perdaPorGolpe = 15, -- tomar golpe voando tira isso da barra
	minimoParaReativar = 30, -- depois de esgotar, só volta a voar com 30
	multDanoNoAr = 0.85, -- golpes à distância saem 15% mais fracos do ar
	quedaPlanando = 16, -- velocidade de queda quando a barra zera
}

Balanceamento.ESPECIAL = {
	danoCausadoParaEncher = 600,
	danoRecebidoParaEncher = 200,
	multQuemVoa = 0.85, -- quem voa enche 15% mais devagar
}

-- Prender, atordoar, suspender e paralisar no vilão.
Balanceamento.CONTROLE_VILAO = {
	multDuracao = 0.5,
	imunidade = 6,
}

Balanceamento.CURA = {
	maxPorVez = 0.25, -- fração da vida máxima
	janela = 8, -- depois de curado, a próxima cura nessa janela...
	multNaJanela = 0.5, -- ...vale metade
}

Balanceamento.ESQUIVA = {
	recarga = 3,
	velocidade = 70,
	duracao = 0.22,
}

-- Bloqueio (F): corta o dano de frente enquanto a guarda aguenta.
Balanceamento.BLOQUEIO = {
	guarda = 100, -- quanto de dano (antes da redução) a guarda segura
	reducao = 0.75, -- corta 75% do dano de frente
	regenPorSegundo = 25, -- volta quando não está bloqueando
	esperaRegen = 1, -- segundos sem bloquear antes de voltar
	lentidao = 0.5, -- anda na metade da velocidade bloqueando
	atordoadoAoQuebrar = 1.2,
}

-- Ataque pesado (M2): lento, lança para cima e quebra a guarda.
Balanceamento.PESADO = {
	recarga = 2.5,
	preparo = 0.3, -- tempo até o golpe sair
	multDano = 0.85, -- em cima do dano do clique carregado da função
	lancar = 48, -- força para cima
}

-- Combo: cada acerto em até 2 s soma 1; cada ponto dá +3% de dano, até +30%.
Balanceamento.COMBO = {
	janela = 2,
	bonusPorAcerto = 0.03,
	bonusMax = 0.3,
	zeraComGolpeDe = 30, -- levar um golpe desse tamanho zera o seu combo
	multNoAr = 1.2, -- bater em quem foi lançado (no ar sem voar)
	janelaSequencia = 1.5, -- tempo entre uma tecla e outra para valer como sequência
}

-- Combos de sequência de cada personagem (só para mostrar; a regra fica no kit).
Balanceamento.SEQUENCIAS = {
	ForjaSolar = {
		{ nome = "QUEIMA-ROUPA", teclas = "Clique ×3 → Q", efeito = "repulsor colado: +60% e empurra longe" },
		{ nome = "RASTREIO", teclas = "Q acerta → E", efeito = "todos os mísseis vão em quem levou o repulsor" },
	},
	Cronomante = {
		{ nome = "PORTAL BLINDADO", teclas = "E → Q", efeito = "quem passa no portal ganha escudo por 8 s" },
		{ nome = "SEGUNDA CHANCE", teclas = "apanhar → R", efeito = "voltou 15%+ de vida: ganha escudo de 40" },
	},
	Tita = {
		{ nome = "ESMAGAR", teclas = "Shift → Q", efeito = "área maior, +30% de dano, atordoa" },
		{ nome = "CAÇADA", teclas = "E → C", efeito = "marca todos num raio de 18" },
	},
	Tecelao = {
		{ nome = "BALANÇO-TEIA", teclas = "E → Q", efeito = "solta 3 teias em leque" },
		{ nome = "CHUTE BALANÇADO", teclas = "Q acerta → E", efeito = "balança até quem ficou preso e chuta" },
	},
	Corsario = {
		{ nome = "CENTRO DE MASSA", teclas = "E → Q", efeito = "tiros teleguiados e +30% de dano" },
		{ nome = "TIRO EM MOVIMENTO", teclas = "Shift → Q", efeito = "4 tiros de uma vez" },
	},
	Arauto = {
		{ nome = "RAIO DO ALTO", teclas = "E → Q", efeito = "a arma atordoa por 1 s" },
		{ nome = "TROVÃO RETORNADO", teclas = "Q → E", efeito = "a queda tem área maior e +50% de dano" },
	},
	Garra = {
		{ nome = "BOTE", teclas = "Shift → Q", efeito = "investida +50% e atordoa" },
		{ nome = "SEDE DE SANGUE", teclas = "Q acerta → E", efeito = "cura dobrada" },
	},
	Rocha = {
		{ nome = "AVALANCHE", teclas = "M2 → Q", efeito = "+50% em quem está no ar e joga no chão" },
		{ nome = "ARREMESSO DE ROCHA", teclas = "Q → E", efeito = "onde o arremessado cai, explode" },
	},
	Automato = {
		{ nome = "FEIXE FANTASMA", teclas = "E → Q", efeito = "o feixe atravessa todos na linha, +20%" },
		{ nome = "PASSO FANTASMA", teclas = "Shift → E", efeito = "intangível dura o dobro e cura 30" },
	},
	DamaDoCaos = {
		{ nome = "CAOS SUSPENSO", teclas = "E → Q", efeito = "esfera em quem está suspenso: dano dobrado" },
		{ nome = "ONDA DO CAOS", teclas = "Q → E", efeito = "suspende todos em volta do alvo" },
	},
	Colosso = {
		{ nome = "ARÍETE", teclas = "E → Q", efeito = "soco com barreira: empurra o dobro e atordoa" },
		{ nome = "INVESTIDA BLINDADA", teclas = "Shift → Q", efeito = "avança e soca na chegada" },
	},
	Artilheiro = {
		{ nome = "MARCA E DISPARA", teclas = "Q acerta → E", efeito = "canhão teleguiado no alvo, +30%" },
		{ nome = "RECUO TÁTICO", teclas = "Shift → E", efeito = "dispara dois canhões" },
	},
	Rapina = {
		{ nome = "ALVO FÁCIL", teclas = "E → Q", efeito = "flecha explosiva em quem está preso: +60%" },
		{ nome = "TIRO RÁPIDO", teclas = "Shift → Q", efeito = "3 flechas em leque" },
	},
	Estrela = {
		{ nome = "ESCUDO NA CARA", teclas = "E → Q", efeito = "escudo arremessado +50% e atordoa" },
		{ nome = "INVESTIDA DE ESCUDO", teclas = "Shift → E", efeito = "avança e empurra quem estiver no caminho" },
	},
	AsaEstelar = {
		{ nome = "COBERTURA", teclas = "Q → E", efeito = "o escudo de asas vai também nos aliados perto" },
		{ nome = "ASAS DE AÇO", teclas = "E → Q", efeito = "mergulho com escudo atordoa" },
	},
	RaioRubi = {
		{ nome = "TABELA", teclas = "Q acerta → E", efeito = "o ricochete sai de quem levou a rajada, +40%" },
		{ nome = "OLHAR FULMINANTE", teclas = "Shift → Q", efeito = "a rajada atordoa" },
	},
	Tempesta = {
		{ nome = "TEMPESTADE PERFEITA", teclas = "E → Q", efeito = "relâmpago dobra em quem está no ar" },
		{ nome = "VENTO CARREGADO", teclas = "Q → E", efeito = "a rajada de vento atordoa" },
	},
	Magnetico = {
		{ nome = "ÍMÃ", teclas = "E → Q", efeito = "as lâminas vão atrás de quem foi puxado" },
		{ nome = "TEMPESTADE DE AÇO", teclas = "Shift → Q", efeito = "6 lâminas de uma vez" },
	},
	Saltador = {
		{ nome = "PISCADA", teclas = "Q → E", efeito = "o golpe pelas costas dá 50% a mais" },
		{ nome = "FUGA", teclas = "E → Q", efeito = "o teleporte depois do golpe dá escudo" },
	},
	Mentor = {
		{ nome = "SOBRECARGA", teclas = "E → Q", efeito = "a onda dá 60% a mais em quem está ligado" },
		{ nome = "ECO MENTAL", teclas = "Q → E", efeito = "a ligação pega o alvo e o mais perto dele" },
	},
	Baralho = {
		{ nome = "CASA CHEIA", teclas = "E → Q", efeito = "as cartas explodem maiores" },
		{ nome = "ÁS NA MANGA", teclas = "Shift → Q", efeito = "sai a carta carregada no máximo" },
	},
	Fenix = {
		{ nome = "FORÇA FÊNIX", teclas = "E → Q", efeito = "com a barreira, o golpe atordoa" },
		{ nome = "ESCUDO REFLETOR", teclas = "Q → E", efeito = "a barreira devolve 30% do dano" },
	},
	Sifao = {
		{ nome = "DRENO TOTAL", teclas = "E → Q", efeito = "o soco cura metade do dano" },
		{ nome = "PUNHO DE AÇO", teclas = "Shift → Q", efeito = "o soco quebra a guarda e dá 40% a mais" },
	},
	Camaleao = {
		{ nome = "EMBOSCADA", teclas = "Q → E", efeito = "o golpe copiado sai do disfarce com 50% a mais" },
		{ nome = "TROCA DE PELE", teclas = "E → Q", efeito = "o disfarce dura o dobro" },
	},
	Elastico = {
		{ nome = "ESTILINGUE", teclas = "E → Q", efeito = "o soco em quem foi agarrado dá 60% a mais e lança" },
		{ nome = "ABRAÇO", teclas = "Q → E", efeito = "o agarrão alcança o dobro" },
	},
	Invisivel = {
		{ nome = "ATAQUE FANTASMA", teclas = "Q → E", efeito = "a cúpula nasce empurrando com dano" },
		{ nome = "BOLHA", teclas = "E → Q", efeito = "todos dentro da cúpula ficam invisíveis" },
	},
	Furia = {
		{ nome = "TERREMOTO", teclas = "E → Q", efeito = "caiu do salto e bateu no chão: onda 50% maior" },
		{ nome = "ESMAGA", teclas = "Shift → Q", efeito = "a pancada atordoa por 1 s" },
	},
	TochaHumano = {
		{ nome = "PAVIO", teclas = "Q → C", efeito = "acende explodindo em volta" },
	},
	Tocha = {
		{ nome = "COMETA", teclas = "E → Q", efeito = "as bolas de fogo saem em dobro" },
		{ nome = "CHAMA AZUL", teclas = "Shift → Q", efeito = "o lança-chamas queima o dobro" },
	},
} :: { [string]: { { nome: string, teclas: string, efeito: string } } }

-- Soberano: armadura quebra em fases (fração da vida).
Balanceamento.SOBERANO = {
	fases = { 0.75, 0.5, 0.25 }, -- fase 2: 5 servos · fase 3: levita · fase 4: arcano puro
	multRecargaFase4 = 0.75, -- recargas 25% mais rápidas
	janelaRoubo = 5, -- segundos para absorver o herói derrotado
	alcanceRoubo = 10,
	tempoRoubo = 1.0, -- fica parado absorvendo
}

Balanceamento.COMBO_RESET = 1.0 -- parou de bater por 1 s, o combo volta ao primeiro golpe

-- Funções -------------------------------------------------------------------------------

export type Funcao = {
	vida: number,
	velocidade: number,
	combo: { number },
	intervalo: number, -- tempo mínimo entre golpes do combo
	carregado: number, -- clique segurado
}

Balanceamento.FUNCOES = {
	Dano = { vida = 400, velocidade = 16, combo = { 12, 12, 18 }, intervalo = 0.45, carregado = 36 },
	Tanque = { vida = 650, velocidade = 14, combo = { 15, 15, 22 }, intervalo = 0.6, carregado = 44 },
	Controle = { vida = 380, velocidade = 17, combo = { 9, 9, 14 }, intervalo = 0.45, carregado = 28 },
	Suporte = { vida = 350, velocidade = 16, combo = { 8, 8, 12 }, intervalo = 0.45, carregado = 24 },
	Vilao = { vida = 0, velocidade = 16, combo = { 22, 22, 32 }, intervalo = 0.5, carregado = 40 },
} :: { [string]: Funcao }

Balanceamento.MULT_VIDA_VOO = 0.9 -- quem voa tem 10% menos vida

-- Personagens ---------------------------------------------------------------------------

export type Personagem = {
	funcao: string,
	voa: boolean?,
	velocidade: number?, -- substitui a velocidade da função
	combo: { number }?, -- substitui o combo da função
	carregado: number?,
	tempoEspecial: number?, -- segundos para o R encher sozinho, sem bater
	vooVelocidade: number?,
	vooGasto: number?, -- multiplicador do gasto de propulsores
	tema: string?, -- tema do painel (HudTemas)
	cor: Color3?, -- cor principal no painel
}

local P: { [string]: Personagem } = {
	-- Vilões
	Soberano = { funcao = "Vilao", tema = "Soberano", cor = Color3.fromRGB(90, 220, 120) },
	Tita = {
		funcao = "Vilao",
		velocidade = 15,
		combo = { 30, 30, 45 },
		carregado = 25,
		tema = "Tita",
		cor = Color3.fromRGB(170, 120, 235),
	},

	-- Dano
	ForjaSolar = {
		funcao = "Dano",
		voa = true,
		tempoEspecial = 60,
		vooVelocidade = 70,
		vooGasto = 1.25,
		tema = "Forja",
		cor = Color3.fromRGB(255, 150, 50),
	},
	Corsario = { funcao = "Dano", voa = true, tempoEspecial = 60 },
	Arauto = { funcao = "Dano", voa = true, tempoEspecial = 70, vooVelocidade = 45, vooGasto = 0.8 },
	RaioRubi = { funcao = "Dano", tempoEspecial = 65 },
	Rapina = { funcao = "Dano", tempoEspecial = 60 },
	Artilheiro = { funcao = "Dano", tempoEspecial = 70, tema = "Forja" },
	Garra = { funcao = "Dano", tempoEspecial = 55 },
	Baralho = { funcao = "Dano", tempoEspecial = 60 },
	Sifao = { funcao = "Dano", voa = true, tempoEspecial = 60 },
	TochaHumano = { funcao = "Dano", tempoEspecial = 70 },
	Tocha = { funcao = "Dano", voa = true, tempoEspecial = 70, vooVelocidade = 70, vooGasto = 1.25 },

	-- Tanque
	Colosso = {
		funcao = "Tanque",
		voa = true,
		tempoEspecial = 70,
		vooVelocidade = 40,
		vooGasto = 0.8,
		tema = "Forja",
	},
	Furia = { funcao = "Tanque", tempoEspecial = 60 },
	Estrela = { funcao = "Tanque", tempoEspecial = 60 },
	Rocha = { funcao = "Tanque", tempoEspecial = 65 },
	Automato = { funcao = "Tanque", voa = true, tempoEspecial = 60 },

	-- Controle
	Tecelao = { funcao = "Controle", velocidade = 19, tempoEspecial = 60 },
	DamaDoCaos = { funcao = "Controle", voa = true, tempoEspecial = 65 },
	Tempesta = { funcao = "Controle", voa = true, tempoEspecial = 70 },
	Magnetico = { funcao = "Controle", voa = true, tempoEspecial = 65 },
	Mentor = { funcao = "Controle", tempoEspecial = 70 },
	Elastico = { funcao = "Controle", tempoEspecial = 60 },
	Saltador = { funcao = "Controle", velocidade = 19, tempoEspecial = 55 },
	Camaleao = { funcao = "Controle", tempoEspecial = 50 },

	-- Suporte
	Cronomante = {
		funcao = "Suporte",
		voa = true,
		tempoEspecial = 90,
		tema = "Cronomante",
		cor = Color3.fromRGB(255, 160, 60),
	},
	Invisivel = { funcao = "Suporte", tempoEspecial = 60 },
	Fenix = { funcao = "Suporte", voa = true, tempoEspecial = 120 },
	AsaEstelar = { funcao = "Suporte", voa = true, tempoEspecial = 60, vooVelocidade = 65, vooGasto = 1.25 },
}
Balanceamento.PERSONAGENS = P

-- Golpes --------------------------------------------------------------------------------
-- Cada tecla tem "toque" e, se tiver o campo `segurar`, uma versão segurando.
-- `cargas`: quantas vezes seguidas dá para usar; cada carga volta em `recarga` segundos.
-- `especial = true`: precisa da barra do especial cheia (o R dos heróis).
-- `joia`: só funciona se o Titã tiver essa joia.

export type Golpe = {
	nome: string,
	segurar: string?, -- nome da versão segurando
	recarga: number,
	cargas: number?,
	especial: boolean?,
	joia: string?,
	segurarMax: number?, -- tempo máximo segurando
	[string]: any, -- números próprios do golpe (dano, alcance, duração...)
}

export type Kit = { [string]: Golpe }

Balanceamento.KITS = {
	ForjaSolar = {
		Q = {
			nome = "Repulsor",
			segurar = "Raio",
			recarga = 6,
			cargas = 3,
			dano = 30,
			velocidade = 160,
			alcance = 160,
			danoRaio = 8, -- por pulso
			intervaloRaio = 0.2,
			segurarMax = 2.5,
			alcanceRaio = 90,
		},
		E = {
			nome = "Mísseis",
			segurar = "Travar mira",
			recarga = 10,
			misseis = 3,
			dano = 20,
			velocidade = 75,
			alcance = 140,
			travarIntervalo = 0.4,
			segurarMax = 1.5,
		},
		R = {
			nome = "Unifeixe",
			recarga = 0,
			especial = true,
			danoTotal = 180,
			pulsos = 6,
			duracao = 1.2,
			alcance = 130,
			largura = 3,
		},
	},

	Cronomante = {
		Q = {
			nome = "Escudo rúnico",
			segurar = "Escudo no aliado",
			recarga = 12,
			escudo = 120,
			duracao = 6,
			alcanceAliado = 60,
			segurarMax = 1.5,
		},
		E = {
			nome = "Portal",
			segurar = "Portal do time",
			recarga = 15,
			alcance = 60,
			duracao = 5,
			duracaoTime = 12,
			segurarMax = 1.0,
		},
		R = {
			nome = "Voltar no Tempo",
			recarga = 0,
			especial = true,
			segundos = 4,
		},
	},

	Soberano = {
		Q = {
			nome = "Raio Arcano",
			segurar = "Feixe contínuo",
			recarga = 4,
			cargas = 3,
			dano = 24,
			velocidade = 160,
			alcance = 180,
			danoRaio = 7, -- por pulso
			intervaloRaio = 0.2,
			alcanceRaio = 110,
			segurarMax = 3,
		},
		E = {
			nome = "Escudo de Ferro",
			segurar = "Reflexão",
			recarga = 12,
			reducao = 0.6,
			duracao = 3,
			reflexao = 0.5,
			segurarMax = 2.5,
		},
		R = {
			nome = "Servos de Ferro",
			segurar = "Servo-bomba",
			recarga = 22,
			servos = 3,
			servosFase2 = 5,
			vidaServo = 80,
			danoServo = 8,
			duracaoServo = 20,
			danoBomba = 70,
			raioBomba = 9,
			segurarMax = 1.0,
		},
		C = {
			nome = "Passo Arcano",
			segurar = "Prisão rúnica",
			recarga = 10,
			distancia = 28,
			raioPrisao = 7,
			alcancePrisao = 70,
			duracaoPrisao = 4,
			presoPor = 1.5,
			segurarMax = 1.0,
		},
		V = {
			nome = "Poder roubado",
			recarga = 20,
			requer = "PoderRoubado",
			semRequisito = "Derrote um herói e segure F em cima dele para roubar o poder",
			dano = 80, -- quando o herói roubado ainda não tem kit: rajada genérica
			raio = 12,
		},
		G = {
			nome = "Cataclismo Arcano",
			recarga = 90,
			requer = "FeiticeiroSupremo",
			semRequisito = "Só roubando o poder do Cronomante",
			dano = 90,
			aviso = 2.5, -- segundos de círculo no chão antes de explodir
			raio = 10,
		},
	},

	Tita = {
		Shift = {
			nome = "Investida",
			recarga = 5,
			dano = 30,
			velocidade = 65,
			duracao = 0.35,
		},
		Q = {
			nome = "Joia da Força",
			segurar = "Onda de força",
			joia = "Forca",
			recarga = 7,
			dano = 70,
			raio = 9,
			danoOnda = 50,
			alcanceOnda = 60,
			segurarMax = 1.2,
		},
		E = {
			nome = "Joia do Vazio",
			segurar = "Puxar herói",
			joia = "Vazio",
			recarga = 9,
			distancia = 25,
			alcancePuxar = 60,
			segurarMax = 1.0,
		},
		R = {
			nome = "Joia da Ilusão",
			segurar = "Cópias falsas",
			joia = "Ilusao",
			recarga = 14,
			raio = 14,
			lentidao = 0.4,
			duracao = 4,
			alcance = 70,
			copias = 2,
			duracaoCopias = 8,
			segurarMax = 1.0,
		},
		C = {
			nome = "Joia do Espírito",
			segurar = "Sugar vida",
			joia = "Espirito",
			recarga = 16,
			multDano = 1.5,
			duracao = 5,
			alcance = 80,
			sugarPorSegundo = 15,
			raioSugar = 15,
			segurarMax = 3,
		},
		V = {
			nome = "Joia da Era",
			segurar = "Voltar a vida",
			joia = "Era",
			recarga = 25,
			raio = 20, -- toque: para o tempo dos heróis em volta
			atordoa = 1.5,
			cura = 500, -- segurar: volta a vida
			segurarMax = 1.0,
		},
		G = {
			nome = "Joia do Pensamento",
			segurar = "Revelar heróis",
			joia = "Pensamento",
			recarga = 20,
			alcance = 70, -- toque: confunde um herói (controles invertidos)
			dano = 40,
			invertido = 3,
			raioRevelar = 150, -- segurar: revela e marca todos
			duracaoRevelar = 6,
			multRevelar = 1.2,
			segurarMax = 1.0,
		},
	},
	-- Lote 1 de heróis ------------------------------------------------------------------

	Tecelao = {
		Q = {
			nome = "Teia que prende",
			segurar = "Puxão",
			recarga = 7,
			cargas = 2,
			dano = 12,
			presoPor = 1.5,
			velocidade = 130,
			alcance = 90,
			alcancePuxao = 60,
			danoPuxao = 10,
			forcaPuxao = 75,
			segurarMax = 1.0,
		},
		E = {
			nome = "Balanço",
			segurar = "Balanço longo",
			recarga = 5,
			cargas = 2,
			forca = 70,
			forcaLonga = 115,
			segurarMax = 1.0,
			danoChute = 30, -- combo CHUTE BALANÇADO
		},
		R = {
			nome = "Casulo",
			recarga = 0,
			especial = true,
			dano = 40,
			raio = 7,
			presoPor = 3.5,
			velocidade = 110,
			alcance = 100,
		},
	},

	Corsario = {
		Q = {
			nome = "Tiros elementais",
			segurar = "Rajada",
			recarga = 3,
			dano = 14,
			danoRajada = 6,
			intervaloRajada = 0.15,
			velocidade = 170,
			alcance = 140,
			segurarMax = 2.0,
		},
		E = {
			nome = "Granada de gravidade",
			segurar = "Arremesso longo",
			recarga = 11,
			dano = 20,
			raio = 10,
			lento = 0.5,
			duracaoLento = 2,
			velocidade = 70,
			velocidadeLonga = 120,
			alcance = 60,
			alcanceLongo = 120,
			segurarMax = 1.0,
		},
		R = {
			nome = "Rajada dupla",
			recarga = 0,
			especial = true,
			tiros = 12,
			dano = 14,
			duracao = 1.5,
			velocidade = 190,
			alcance = 150,
		},
	},

	Arauto = {
		Q = {
			nome = "Arremessa a arma",
			segurar = "Arma com raio",
			recarga = 6,
			dano = 28,
			danoVolta = 12,
			danoCadeia = 15,
			saltos = 2,
			alcanceCadeia = 22,
			velocidade = 120,
			alcance = 80,
			segurarMax = 1.2,
		},
		E = {
			nome = "Salto do Trovão",
			segurar = "Queda mais alta",
			recarga = 10,
			dano = 25,
			raio = 9,
			forca = 70,
			forcaAlta = 105,
			segurarMax = 1.0,
		},
		R = {
			nome = "Tempestade",
			recarga = 0,
			especial = true,
			raios = 8,
			dano = 25,
			raio = 40,
			duracao = 3,
			atordoa = 0.5,
		},
	},

	Garra = {
		Q = {
			nome = "Investida",
			segurar = "Pulo no alvo",
			recarga = 6,
			dano = 22,
			distancia = 26,
			danoPulo = 35,
			alcancePulo = 45,
			segurarMax = 1.0,
		},
		E = {
			nome = "Regeneração",
			segurar = "Regeneração forte",
			recarga = 14,
			cura = 60,
			duracao = 4,
			curaForte = 120,
			duracaoForte = 5,
			lentoForte = 0.6,
			segurarMax = 1.0,
		},
		R = {
			nome = "Frenesi",
			recarga = 0,
			especial = true,
			cortes = 8,
			dano = 15,
			raio = 8,
			duracao = 2.4,
		},
	},

	Rocha = {
		Q = {
			nome = "Soco de pedra",
			segurar = "Carregado",
			recarga = 4,
			dano = 30,
			danoExtra = 35, -- a mais com a carga cheia
			empurrao = 60,
			segurarMax = 1.5,
		},
		E = {
			nome = "Agarrar e arremessar",
			segurar = "Longe",
			recarga = 9,
			dano = 20,
			danoLonge = 25,
			forca = 70,
			forcaLonge = 110,
			danoQueda = 20, -- combo ARREMESSO DE ROCHA
			raioQueda = 8,
			segurarMax = 1.0,
		},
		R = {
			nome = "Terremoto",
			recarga = 0,
			especial = true,
			dano = 30,
			aneis = { 10, 16, 22 },
			atordoa = 0.6,
		},
	},
	-- Lote 2 de heróis ------------------------------------------------------------------

	Automato = {
		Q = {
			nome = "Feixe da gema",
			segurar = "Feixe contínuo",
			recarga = 5,
			dano = 26,
			alcance = 90,
			danoFeixe = 7,
			intervaloFeixe = 0.2,
			segurarMax = 2.5,
		},
		E = {
			nome = "Intangível",
			segurar = "Desarmar",
			recarga = 12,
			reducao = 0.8,
			duracao = 2.5,
			alcanceDesarmar = 45,
			danoDesarmar = 15,
			atordoa = 1.0,
			segurarMax = 1.0,
		},
		R = {
			nome = "Queda Densa",
			recarga = 0,
			especial = true,
			dano = 70,
			raio = 11,
			atordoa = 1.0,
		},
	},

	DamaDoCaos = {
		Q = {
			nome = "Esfera do caos",
			segurar = "Rajada carregada",
			recarga = 4,
			dano = 22,
			danoExtra = 40,
			raioCarregado = 6,
			velocidade = 110,
			alcance = 110,
			segurarMax = 1.5,
		},
		E = {
			nome = "Suspender",
			segurar = "Arremessar",
			recarga = 11,
			alcance = 55,
			suspensoPor = 1.5,
			danoArremesso = 25,
			forcaArremesso = 95,
			raioOnda = 9, -- combo ONDA DO CAOS
			segurarMax = 1.0,
		},
		R = {
			nome = "Explosão do caos",
			recarga = 0,
			especial = true,
			dano = 60,
			raio = 16,
			lento = 0.5,
			duracaoLento = 3,
		},
	},

	Colosso = {
		Q = {
			nome = "Soco blindado",
			segurar = "Carregado",
			recarga = 5,
			dano = 32,
			danoExtra = 40,
			empurrao = 70,
			segurarMax = 1.5,
		},
		E = {
			nome = "Barreira",
			segurar = "Barreira grande",
			recarga = 14,
			escudo = 150,
			duracao = 5,
			escudoTime = 90,
			raioTime = 16,
			segurarMax = 1.0,
		},
		R = {
			nome = "Bombardeio",
			recarga = 0,
			especial = true,
			misseis = 10,
			dano = 22,
			raio = 12,
			raioMissil = 5,
			alcance = 120,
			duracao = 2,
		},
	},

	Artilheiro = {
		Q = {
			nome = "Metralhadora",
			segurar = "Rajada contínua",
			recarga = 4,
			dano = 6,
			tiros = 5,
			danoRajada = 5,
			intervaloRajada = 0.1,
			velocidade = 200,
			alcance = 130,
			segurarMax = 2.5,
		},
		E = {
			nome = "Canhão de ombro",
			segurar = "Tiro carregado",
			recarga = 8,
			dano = 35,
			danoExtra = 45,
			raio = 5,
			raioCarregado = 8,
			velocidade = 120,
			alcance = 140,
			segurarMax = 1.5,
		},
		R = {
			nome = "Barragem",
			recarga = 0,
			especial = true,
			misseis = 16,
			dano = 15,
			alcance = 80,
			velocidade = 80,
			duracao = 2,
		},
	},

	Rapina = {
		Q = {
			nome = "Flecha explosiva",
			segurar = "Perfurante",
			recarga = 4,
			cargas = 2,
			dano = 24,
			danoArea = 12,
			raio = 4,
			velocidade = 160,
			alcance = 140,
			danoPerfurante = 20,
			danoExtra = 30,
			alcancePerfurante = 140,
			segurarMax = 1.5,
		},
		E = {
			nome = "Flecha de rede",
			segurar = "Flecha-gancho",
			recarga = 10,
			raio = 5,
			presoPor = 2,
			velocidade = 120,
			alcance = 90,
			alcanceGancho = 70,
			segurarMax = 1.0,
		},
		R = {
			nome = "Chuva de flechas",
			recarga = 0,
			especial = true,
			flechas = 20,
			dano = 8,
			raio = 12,
			alcance = 110,
			duracao = 2,
			lento = 0.4,
		},
	},
	-- Lote 3 de heróis ------------------------------------------------------------------

	Estrela = {
		Q = {
			nome = "Escudo arremessado",
			segurar = "Ricochete",
			recarga = 5,
			dano = 24,
			danoVolta = 10,
			danoRicochete = 20,
			saltos = 2,
			alcanceRicochete = 25,
			velocidade = 120,
			alcance = 80,
			segurarMax = 1.0,
		},
		E = {
			nome = "Empurrão",
			segurar = "Bloquear",
			recarga = 7,
			dano = 15,
			empurrao = 80,
			atordoa = 0.4,
			reducaoBloqueio = 0.7,
			segurarMax = 3.0,
		},
		R = {
			nome = "Grito de liderança",
			recarga = 0,
			especial = true,
			raio = 25,
			escudo = 80,
			cura = 40,
			duracao = 6,
		},
	},

	AsaEstelar = {
		Q = {
			nome = "Mergulho",
			segurar = "Carregado",
			recarga = 6,
			dano = 20,
			danoExtra = 30,
			raio = 6,
			raioCarregado = 9,
			forca = 95,
			segurarMax = 1.2,
		},
		E = {
			nome = "Escudo de asas",
			segurar = "Proteger aliado",
			recarga = 12,
			escudo = 100,
			duracao = 4,
			alcanceAliado = 60,
			raioCobertura = 12, -- combo COBERTURA
			segurarMax = 1.0,
		},
		R = {
			nome = "Drone",
			recarga = 0,
			especial = true,
			duracao = 10,
			dano = 8,
			intervaloTiro = 0.6,
			alcance = 50,
			cura = 5,
			raioCura = 15,
		},
	},

	RaioRubi = {
		Q = {
			nome = "Rajada óptica",
			segurar = "Feixe contínuo",
			recarga = 4,
			dano = 24,
			empurrao = 40,
			alcance = 100,
			danoFeixe = 8,
			intervaloFeixe = 0.2,
			segurarMax = 2.5,
		},
		E = {
			nome = "Ricochete",
			segurar = "Ricochete duplo",
			recarga = 8,
			dano = 18,
			alcance = 100,
			alcanceSalto = 25,
			segurarMax = 1.0,
		},
		R = {
			nome = "Feixe total",
			recarga = 0,
			especial = true,
			danoTotal = 150,
			pulsos = 10,
			duracao = 2,
			largura = 4,
			alcance = 110,
		},
	},

	Tempesta = {
		Q = {
			nome = "Relâmpago",
			segurar = "Em cadeia",
			recarga = 5,
			dano = 26,
			raio = 4,
			alcance = 100,
			danoCadeia = 16,
			saltos = 3,
			alcanceCadeia = 22,
			segurarMax = 1.0,
		},
		E = {
			nome = "Rajada de vento",
			segurar = "Tornado",
			recarga = 9,
			dano = 10,
			empurrao = 90,
			alcanceVento = 18,
			duracaoTornado = 4,
			raioTornado = 7,
			danoTornado = 6,
			alcance = 60,
			segurarMax = 1.0,
		},
		R = {
			nome = "Furacão",
			recarga = 0,
			especial = true,
			raio = 20,
			duracao = 4,
			dano = 10,
			intervalo = 0.5,
			lento = 0.5,
		},
	},

	Magnetico = {
		Q = {
			nome = "Lâminas",
			segurar = "Em círculo",
			recarga = 5,
			dano = 12,
			laminas = 3,
			velocidade = 140,
			alcance = 100,
			danoCirculo = 8,
			raioCirculo = 6,
			duracaoCirculo = 3,
			segurarMax = 1.0,
		},
		E = {
			nome = "Puxar",
			segurar = "Arremessar sucata",
			recarga = 9,
			dano = 12,
			alcance = 60,
			forca = 75,
			presoPor = 0.6,
			danoSucata = 35,
			raioSucata = 5,
			velocidadeSucata = 90,
			segurarMax = 1.0,
		},
		R = {
			nome = "Campo magnético",
			recarga = 0,
			especial = true,
			raio = 18,
			duracao = 5,
			dano = 8,
			intervalo = 0.5,
			lento = 0.6,
			danoFinal = 30,
		},
	},

	Saltador = {
		Q = {
			nome = "Teleporte",
			segurar = "Teleporte longo",
			recarga = 4,
			alcance = 22,
			alcanceLongo = 50,
			dano = 10,
			raio = 5,
			segurarMax = 1.0,
		},
		E = {
			nome = "Atrás do alvo",
			segurar = "Levar aliado",
			recarga = 8,
			alcance = 40,
			dano = 24,
			atordoa = 0.5,
			alcanceAliado = 60,
			escudoAliado = 40,
			segurarMax = 1.0,
		},
		R = {
			nome = "Multi-teleporte",
			recarga = 0,
			especial = true,
			saltos = 6,
			alcance = 35,
			dano = 20,
			intervalo = 0.25,
		},
	},

	Mentor = {
		Q = {
			nome = "Onda mental",
			segurar = "Cone longo",
			recarga = 5,
			dano = 18,
			largura = 12,
			alcance = 18,
			lento = 0.4,
			danoLongo = 24,
			larguraLonga = 7,
			alcanceLongo = 40,
			atordoa = 0.4,
			segurarMax = 1.0,
		},
		E = {
			nome = "Ligação",
			segurar = "Ligar todos",
			recarga = 10,
			alcance = 60,
			duracao = 6,
			mult = 1.25,
			raioTodos = 20,
			segurarMax = 1.0,
		},
		R = {
			nome = "Paralisia",
			recarga = 0,
			especial = true,
			raio = 22,
			dano = 30,
			atordoa = 2.5,
		},
	},

	Baralho = {
		Q = {
			nome = "3 cartas",
			segurar = "Carta carregada",
			recarga = 4,
			dano = 14,
			raio = 3,
			velocidade = 110,
			alcance = 90,
			danoCarregada = 20,
			danoExtra = 30,
			raioCarregada = 7,
			segurarMax = 1.5,
		},
		E = {
			nome = "Bastão giratório",
			segurar = "Salto",
			recarga = 7,
			dano = 18,
			raio = 7,
			empurrao = 55,
			danoSalto = 26,
			raioSalto = 8,
			segurarMax = 1.0,
		},
		R = {
			nome = "Baralho inteiro",
			recarga = 0,
			especial = true,
			cartas = 20,
			duracao = 2,
			dano = 9,
			alcance = 60,
			raio = 3,
		},
	},

	Fenix = {
		Q = {
			nome = "Golpe telecinético",
			segurar = "Arremessar",
			recarga = 5,
			dano = 20,
			alcance = 60,
			empurrao = 60,
			danoArremesso = 34,
			suspenso = 0.8,
			segurarMax = 1.0,
		},
		E = {
			nome = "Barreira",
			segurar = "Em aliado",
			recarga = 10,
			escudo = 90,
			escudoAliado = 120,
			duracao = 4,
			alcance = 60,
			segurarMax = 1.0,
		},
		R = {
			nome = "Ascensão",
			recarga = 0,
			especial = true,
			duracao = 6,
			raio = 20,
			cura = 12,
			dano = 10,
			intervalo = 0.5,
			reducao = 0.5,
		},
	},

	Sifao = {
		Q = {
			nome = "Soco voador",
			segurar = "Investida aérea",
			recarga = 5,
			dano = 26,
			danoExtra = 24,
			raio = 6,
			forca = 95,
			segurarMax = 1.5,
		},
		E = {
			nome = "Drenar",
			segurar = "Copiar golpe",
			recarga = 9,
			alcance = 30,
			pulsos = 5,
			dano = 6,
			intervalo = 0.4,
			duracaoCopia = 3,
			reducaoCopia = 0.5,
			maxCopia = 40,
			segurarMax = 1.0,
		},
		R = {
			nome = "Investida de colosso",
			recarga = 0,
			especial = true,
			distancia = 40,
			largura = 6,
			dano = 60,
			empurrao = 90,
			atordoa = 0.6,
		},
	},

	Camaleao = {
		Q = {
			nome = "Disfarce",
			segurar = "Disfarce de inimigo",
			recarga = 8,
			duracao = 4,
			duracaoInimigo = 4,
			bonus = 1.5,
			segurarMax = 1.0,
		},
		E = {
			nome = "Copiar Q",
			recarga = 9,
			alcance = 60,
			danoPadrao = 22,
		},
		R = {
			nome = "Golpe surpresa",
			recarga = 0,
			especial = true,
			alcance = 40,
			dano = 70,
			atordoa = 1,
			disfarce = 3,
		},
	},

	Elastico = {
		Q = {
			nome = "Soco esticado",
			segurar = "Martelo",
			recarga = 4,
			dano = 20,
			alcance = 18,
			largura = 3,
			empurrao = 50,
			danoMartelo = 34,
			alcanceMartelo = 20,
			raioMartelo = 6,
			atordoa = 0.6,
			segurarMax = 1.0,
		},
		E = {
			nome = "Agarrar",
			segurar = "Rede elástica",
			recarga = 8,
			dano = 10,
			alcance = 25,
			presoPor = 1,
			raioRede = 7,
			alcanceRede = 40,
			presoRede = 1.5,
			segurarMax = 1.0,
		},
		R = {
			nome = "Bola elástica",
			recarga = 0,
			especial = true,
			duracao = 4,
			pulos = 6,
			raio = 7,
			dano = 22,
			empurrao = 60,
			reducao = 0.5,
		},
	},

	Invisivel = {
		Q = {
			nome = "Invisível",
			segurar = "Aliado invisível",
			recarga = 9,
			duracao = 4,
			reducao = 0.3,
			alcance = 60,
			escudoAliado = 40,
			segurarMax = 1.0,
		},
		E = {
			nome = "Cúpula",
			segurar = "Cúpula grande",
			recarga = 10,
			raio = 8,
			duracao = 4,
			raioGrande = 14,
			duracaoGrande = 3,
			reducao = 0.5,
			empurrao = 60,
			segurarMax = 1.0,
		},
		R = {
			nome = "Explosão de força",
			recarga = 0,
			especial = true,
			raio = 18,
			dano = 60,
			empurrao = 90,
			atordoa = 0.8,
			escudo = 60,
		},
	},

	TochaHumano = {
		Q = {
			nome = "Bola de fogo",
			segurar = "Três bolas",
			recarga = 4,
			dano = 22,
			raio = 4,
			velocidade = 110,
			alcance = 90,
			segurarMax = 1.0,
		},
		E = {
			nome = "Muro de fogo",
			recarga = 8,
			comprimento = 16,
			largura = 4,
			duracao = 4,
			dano = 8,
			intervalo = 0.5,
		},
		C = {
			nome = "Acender",
			recarga = 8,
			danoPavio = 25,
			raioPavio = 8,
		},
		R = {
			nome = "Supernova",
			recarga = 0,
			especial = true,
			raio = 25,
			dano = 120,
			carga = 1,
		},
	},

	Furia = {
		Q = {
			nome = "Pancada",
			segurar = "Onda de choque",
			recarga = 5,
			dano = 30,
			empurrao = 60,
			danoOnda = 35,
			raioOnda = 12,
			lento = 0.5,
			segurarMax = 1.0,
		},
		E = {
			nome = "Salto",
			segurar = "Salto altíssimo",
			recarga = 7,
			dano = 28,
			raio = 8,
			danoAlto = 40,
			raioAlto = 12,
			atordoa = 0.6,
			segurarMax = 1.0,
		},
		R = {
			nome = "Fúria",
			recarga = 0,
			especial = true,
			duracao = 8,
			reducao = 0.5,
			velocidade = 1.3,
			raio = 10,
			dano = 15,
			intervalo = 1,
		},
	},

	Tocha = {
		Q = {
			nome = "Bolas de fogo",
			segurar = "Lança-chamas",
			recarga = 3,
			dano = 16,
			raio = 3,
			velocidade = 140,
			alcance = 100,
			danoChama = 7,
			intervaloChama = 0.2,
			alcanceChama = 30,
			segurarMax = 2.5,
		},
		E = {
			nome = "Rastro de fogo",
			recarga = 7,
			distancia = 30,
			largura = 5,
			dano = 20,
			duracaoRastro = 3,
			danoRastro = 6,
			intervalo = 0.5,
		},
		C = {
			nome = "Apagar",
			recarga = 8,
		},
		R = {
			nome = "Supernova",
			recarga = 0,
			especial = true,
			raio = 25,
			dano = 120,
			carga = 1,
		},
	},
} :: { [string]: Kit }

-- Joias do Titã, na ordem do painel. As 4 primeiras ele já começa com.
Balanceamento.JOIAS = {
	{ id = "Forca", nome = "Força", tecla = "Q", cor = Color3.fromRGB(150, 70, 255) },
	{ id = "Vazio", nome = "Vazio", tecla = "E", cor = Color3.fromRGB(70, 150, 255) },
	{ id = "Ilusao", nome = "Ilusão", tecla = "R", cor = Color3.fromRGB(235, 50, 60) },
	{ id = "Espirito", nome = "Espírito", tecla = "C", cor = Color3.fromRGB(255, 150, 40) },
	{ id = "Era", nome = "Era", tecla = "V", cor = Color3.fromRGB(60, 220, 110), portador = "Cronomante" },
	{ id = "Pensamento", nome = "Pensamento", tecla = "G", cor = Color3.fromRGB(255, 220, 60), portador = "Automato" },
}
Balanceamento.JOIAS_INICIAIS = "Forca,Vazio,Ilusao,Espirito"

-- Vitória do Soberano: Ritual Arcano (3 altares) e Coroação (trono).
Balanceamento.RITUAL = {
	distanciaAltares = 40, -- studs do ponto onde ele roubou o Cronomante
	raioAltar = 6, -- precisa estar a isso do altar
	tempoAltar = 8, -- segundos em cada altar
	danoInterrompe = 80, -- levou isso no altar: o altar volta a zero
	raioTrono = 5,
	tempoCoroacao = 10,
	raioContestar = 15, -- herói a isso do trono pausa a contagem
	tempoExtra = 60, -- segundos a mais na batalha da Partida quando o Ritual começa
}

-- Joias que caem no chão quando o portador morre (o Titã precisa ir pegar).
Balanceamento.JOIAS_COLETA = {
	raioPegar = 6, -- studs: o Titã encosta e pega
	botPegaEm = 2, -- segundos: Titã da IA puxa a joia sozinho
}

-- Ordem das teclas no painel.
Balanceamento.TECLAS = { "Q", "E", "R", "C", "V", "G", "X", "F" }

-- Consultas -----------------------------------------------------------------------------

function Balanceamento.personagem(id: string?): Personagem
	return (id and P[id]) or { funcao = "Dano" }
end

function Balanceamento.funcao(id: string?): Funcao
	local p = Balanceamento.personagem(id)
	return Balanceamento.FUNCOES[p.funcao] or Balanceamento.FUNCOES.Dano
end

function Balanceamento.ehVilao(id: string?): boolean
	return Balanceamento.personagem(id).funcao == "Vilao"
end

function Balanceamento.vida(id: string?, herois: number): number
	local p = Balanceamento.personagem(id)
	if p.funcao == "Vilao" then
		return Balanceamento.VILAO_VIDA_BASE + Balanceamento.VILAO_VIDA_POR_HEROI * math.max(herois, 1)
	end
	local vida = Balanceamento.funcao(id).vida
	if p.voa then
		vida = math.floor(vida * Balanceamento.MULT_VIDA_VOO)
	end
	return vida
end

function Balanceamento.velocidade(id: string?): number
	return Balanceamento.personagem(id).velocidade or Balanceamento.funcao(id).velocidade
end

function Balanceamento.combo(id: string?): { number }
	return Balanceamento.personagem(id).combo or Balanceamento.funcao(id).combo
end

function Balanceamento.carregado(id: string?): number
	return Balanceamento.personagem(id).carregado or Balanceamento.funcao(id).carregado
end

function Balanceamento.kit(id: string?): Kit
	return (id and Balanceamento.KITS[id]) or {}
end

return Balanceamento
