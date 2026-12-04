"""Fúria Esmeralda, gigante tanque musculoso (escala 1,45x).

Colosso verde de ombros largos, trapézio alto, bíceps e punhos descomunais,
bermuda roxa rasgada em pontas irregulares, cabelo preto bagunçado, sobrancelhas
pesadas furiosas e olhos verdes brilhantes.
"""

from voxel import Personagem

VERDE = "#4b963b"
VERDE_CLARO = "#62b54e"
VERDE_ESC = "#326b26"
VERDE_SOMBRA = "#25521c"
ROXO = "#5a2b78"
ROXO_ESC = "#3d1c54"
ROXO_CLARO = "#733999"
CABELO = "#17171c"
CABELO_CLARO = "#282833"
OLHO = "#a8ff4d"
DENTE = "#ede9dc"


def criar():
    c = Personagem(
        id="Furia",
        nome="Fúria Esmeralda",
        titulo="Colosso Indomável",
        papel="Tanque",
        descricao="Quanto mais apanha, mais forte fica. Salta distâncias absurdas e destrói tudo ao redor com os punhos.",
        escala=1.45,
        semente=112,
    )
    # porte bem mais largo e musculoso
    c.esqueleto(
        raiz=2.55, cintura=2.92, pescoco=4.42,
        ombro=(1.7, 4.05), cotovelo=(1.76, 3.12), pulso=(1.76, 2.24),
        quadril=(0.6, 2.34), joelho=(0.6, 1.36), tornozelo=(0.6, 0.44),
    )

    # ---------------- pés descalços gigantes ----------------
    P = "RightFoot"
    c.bloco(P, (0.06, 0.0, -0.82), (1.14, 0.46, 0.54), VERDE, sim=True)
    # dedos largos na frente do pé
    for dx in (0.14, 0.42, 0.7, 0.94):
        c.bloco(P, (dx - 0.08, 0.0, -0.92), (dx + 0.08, 0.24, -0.78), VERDE_CLARO, sim=True)
    c.bloco(P, (0.08, 0.0, -0.84), (1.12, 0.07, 0.54), VERDE_SOMBRA, sim=True)

    # ---------------- canelas musculosas ----------------
    P = "RightLowerLeg"
    c.bloco(P, (0.12, 0.42, -0.5), (1.08, 1.38, 0.5), VERDE, sim=True)
    c.bloco(P, (0.2, 0.52, 0.42), (1.0, 1.24, 0.58), VERDE_CLARO, sim=True)       # panturrilha
    c.bloco(P, (0.24, 1.14, -0.56), (0.96, 1.46, -0.4), VERDE_ESC, sim=True)      # joelho

    # ---------------- coxas (bermuda roxa rasgada em pontas) ----------------
    P = "RightUpperLeg"
    c.bloco(P, (0.08, 1.34, -0.52), (1.12, 2.34, 0.52), VERDE, sim=True)
    # perna da bermuda rasgada com bainha irregular
    c.bloco(P, (0.05, 1.62, -0.57), (1.15, 2.36, 0.57), ROXO, sim=True)
    c.bloco(P, (0.08, 1.42, -0.58), (0.42, 1.66, -0.44), ROXO_ESC, sim=True)      # ponta rasgada 1
    c.bloco(P, (0.64, 1.48, -0.58), (1.08, 1.66, -0.44), ROXO_CLARO, sim=True)    # ponta rasgada 2
    c.bloco(P, (0.26, 1.45, 0.44), (0.86, 1.66, 0.58), ROXO_ESC, sim=True)        # rasgo atrás
    c.bloco(P, (1.06, 1.5, -0.34), (1.18, 1.66, 0.24), ROXO, sim=True)

    # ---------------- cintura da bermuda ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.2, 2.28, -0.62), (1.2, 2.94, 0.62), ROXO)
    c.bloco(P, (-1.22, 2.74, -0.64), (1.22, 2.94, 0.64), ROXO_ESC)                # cós esticado
    c.bloco(P, (-0.36, 2.66, -0.66), (0.36, 2.96, -0.58), ROXO_CLARO)

    # ---------------- tronco musculoso (peitoral largo, abdômen e trapézio) ----------------
    P = "UpperTorso"
    c.bloco(P, (-1.28, 2.92, -0.68), (1.28, 4.46, 0.68), VERDE)
    # trapézio alto atrás do pescoço (dá silhueta de gigante!)
    c.bloco(P, (-1.08, 4.42, -0.32), (1.08, 4.78, 0.68), VERDE_ESC)
    c.bloco(P, (-0.82, 4.72, -0.1), (0.82, 4.92, 0.58), VERDE)
    # peitoral saliente dividido no meio
    c.bloco(P, (0.08, 3.66, -0.82), (1.22, 4.38, -0.62), VERDE_CLARO, sim=True)
    # gomos do abdômen
    for y in (3.02, 3.32):
        c.bloco(P, (0.08, y, -0.76), (0.56, y + 0.22, -0.64), VERDE_CLARO, sim=True)
        c.bloco(P, (0.64, y, -0.74), (1.14, y + 0.22, -0.62), VERDE_ESC, sim=True)
    # musculatura dorsal larga nas costas
    c.bloco(P, (0.12, 3.55, 0.64), (1.18, 4.38, 0.82), VERDE_CLARO, sim=True)
    c.bloco(P, (-0.12, 3.05, 0.66), (0.12, 4.35, 0.74), VERDE_SOMBRA)             # sulco da coluna

    # ---------------- braços e punhos colossais ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.26, 3.12, -0.52), (2.22, 4.32, 0.52), VERDE, sim=True)          # bíceps enorme
    c.bloco(P, (1.2, 3.84, -0.6), (2.34, 4.56, 0.6), VERDE_CLARO, sim=True)       # deltoide gigantesco

    P = "RightLowerArm"
    c.bloco(P, (1.24, 2.24, -0.54), (2.26, 3.2, 0.54), VERDE, sim=True)           # antebraço grosso
    c.bloco(P, (1.36, 2.38, -0.6), (2.14, 3.04, -0.48), VERDE_CLARO, sim=True)

    P = "RightHand"
    c.bloco(P, (1.2, 1.62, -0.58), (2.3, 2.28, 0.58), VERDE_ESC, sim=True)        # punho gigante fechado
    c.bloco(P, (1.22, 1.88, -0.64), (2.28, 2.16, -0.14), VERDE_CLARO, sim=True)   # nós dos dedos

    # ---------------- cabeça (rosto furioso, maxilar largo, cabelo preto bagunçado) ----------------
    P = "Head"
    c.bloco(P, (-0.64, 4.4, -0.66), (0.64, 5.58, 0.64), VERDE)
    c.bloco(P, (-0.66, 4.4, -0.7), (0.66, 4.84, -0.5), VERDE_CLARO)               # maxilar forte
    # sobrancelhas pesadas bem carregadas
    c.bloco(P, (-0.62, 5.14, -0.76), (0.62, 5.34, -0.62), VERDE_ESC)
    c.bloco(P, (0.1, 5.16, -0.79), (0.54, 5.32, -0.7), CABELO, sim=True)
    # olhos brilhantes de fúria
    c.bloco(P, (0.14, 4.96, -0.72), (0.44, 5.12, -0.64), "#10240b", sim=True, var=False)
    c.bloco(P, (0.18, 4.99, -0.74), (0.4, 5.09, -0.67), OLHO, neon=True, sim=True)
    # boca rangendo os dentes
    c.bloco(P, (-0.42, 4.5, -0.74), (0.42, 4.7, -0.66), VERDE_SOMBRA)
    c.bloco(P, (-0.36, 4.54, -0.76), (0.36, 4.66, -0.7), DENTE, var=False)
    # cabelo preto grosso e desgrenhado
    c.bloco(P, (-0.7, 5.4, -0.68), (0.7, 5.8, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.64, 0.08), (0.72, 5.6, 0.74), CABELO)
    c.bloco(P, (0.58, 4.88, -0.34), (0.72, 5.44, 0.16), CABELO, sim=True)
    for x, y1, z0, z1 in ((-0.46, 5.96, -0.58, 0.16), (0.0, 6.02, -0.66, 0.24), (0.44, 5.94, -0.52, 0.22)):
        c.bloco(P, (x - 0.2, 5.7, z0), (x + 0.2, y1, z1), CABELO_CLARO)

    return c
