"""Soberano do Destino, o tirano chefe (tema Doomsday).

Vilão jogável em escala R15 normal (~6,0 studs). Armadura de aço polido rebitado,
capuz e túnica verde-esmeralda profundos, capa pesada presa por dois broches
dourados no peito, máscara metálica severa com fendas e olhos verdes brilhantes,
cinturão de couro com coldre/bolsas e energia arcana verde envolvendo as manoplas.
"""

from voxel import Personagem

ACO = "#9aa4b0"
ACO_CLARO = "#c2ccd6"
ACO_ESC = "#5d6570"
FERRO = "#373c45"
VERDE = "#1d5c3a"
VERDE_CLARO = "#2a7d4f"
VERDE_ESC = "#123b25"
COURO = "#4f311f"
OURO = "#d4a644"
OURO_ESC = "#8f6b22"
ARCANO = "#4dff7c"
ARCANO_CLARO = "#d4ffdf"


def criar():
    c = Personagem(
        id="Soberano",
        nome="Soberano de Ferro",
        titulo="Monarca de Ferro",
        papel="Tirano",
        descricao="Armadura de aço arcano, capa esmeralda e vontade absoluta. Dobra ciência e feitiçaria para reescrever o mundo.",
        escala=1.0,
        semente=101,
    )
    c.esqueleto(
        raiz=2.6, cintura=2.95, pescoco=4.42,
        ombro=(1.54, 4.08), cotovelo=(1.56, 3.18), pulso=(1.56, 2.34),
        quadril=(0.56, 2.35), joelho=(0.56, 1.38), tornozelo=(0.56, 0.45),
    )

    # ---------------- pés (botas blindadas de aço) ----------------
    P = "RightFoot"
    c.bloco(P, (0.08, 0.0, -0.66), (1.04, 0.45, 0.5), ACO_ESC, sim=True)
    c.bloco(P, (0.12, 0.04, -0.84), (1.0, 0.34, -0.58), ACO, sim=True)            # biqueira
    c.bloco(P, (0.1, 0.32, -0.76), (1.02, 0.39, -0.52), ACO_CLARO, sim=True)
    c.bloco(P, (0.06, 0.0, -0.86), (1.06, 0.1, 0.52), FERRO, sim=True)            # sola pesada

    # ---------------- canelas (grevas de aço articuladas) ----------------
    P = "RightLowerLeg"
    c.bloco(P, (0.12, 0.42, -0.45), (1.0, 1.38, 0.45), ACO_ESC, sim=True)
    c.bloco(P, (0.16, 0.5, -0.52), (0.96, 1.28, -0.32), ACO, sim=True)
    c.bloco(P, (0.48, 0.54, -0.55), (0.64, 1.24, -0.48), ACO_CLARO, sim=True)     # quilha central
    c.bloco(P, (0.1, 0.44, -0.48), (1.02, 0.58, 0.48), FERRO, sim=True)
    c.bloco(P, (0.18, 1.18, -0.6), (0.94, 1.56, -0.36), ACO_CLARO, sim=True)      # joelheira
    c.bloco(P, (0.4, 1.26, -0.64), (0.72, 1.48, -0.56), FERRO, sim=True)

    # ---------------- coxas ----------------
    P = "RightUpperLeg"
    c.bloco(P, (0.1, 1.36, -0.47), (1.02, 2.36, 0.47), ACO_ESC, sim=True)
    c.bloco(P, (0.12, 1.48, -0.52), (1.0, 2.1, -0.34), ACO, sim=True)
    c.bloco(P, (0.96, 1.54, -0.32), (1.08, 2.32, 0.32), ACO_CLARO, sim=True)

    # ---------------- quadril (túnica verde, cinturão de couro e fivela) ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.12, 2.3, -0.56), (1.12, 2.95, 0.56), VERDE_ESC)
    c.bloco(P, (-1.16, 2.66, -0.6), (1.16, 2.95, 0.6), COURO)                     # cinturão
    c.bloco(P, (-0.3, 2.58, -0.68), (0.3, 3.0, -0.58), OURO)                      # fivela
    c.bloco(P, (-0.16, 2.68, -0.71), (0.16, 2.9, -0.64), VERDE_ESC)
    # bolsas táticas no cinto
    c.bloco(P, (0.58, 2.48, -0.67), (0.96, 2.88, -0.55), COURO, sim=True)
    c.bloco(P, (0.64, 2.74, -0.7), (0.9, 2.84, -0.62), OURO_ESC, sim=True)
    # saia/túnica verde esmeralda caindo na frente e atrás
    c.bloco(P, (-0.56, 1.32, -0.62), (0.56, 2.64, -0.52), VERDE)
    c.bloco(P, (-0.58, 1.28, -0.64), (0.58, 1.4, -0.52), OURO_ESC)
    c.bloco(P, (-0.14, 1.46, -0.65), (0.14, 2.52, -0.58), VERDE_CLARO)
    c.bloco(P, (-0.98, 1.65, 0.52), (0.98, 2.66, 0.62), VERDE_ESC)

    # ---------------- tronco (túnica sobre armadura + broches dourados + capa pesada) ----------------
    P = "UpperTorso"
    c.bloco(P, (-1.18, 2.95, -0.58), (1.18, 4.42, 0.58), VERDE)
    # placas de aço visíveis nos ombros e laterais da túnica
    c.bloco(P, (-1.2, 3.05, -0.61), (-0.84, 4.35, 0.61), ACO_ESC)
    c.bloco(P, (0.84, 3.05, -0.61), (1.2, 4.35, 0.61), ACO_ESC)
    # peitoral reforçado de túnica verde em relevo com faixas de aço
    c.bloco(P, (-0.82, 3.0, -0.65), (0.82, 4.32, -0.54), VERDE)
    c.bloco(P, (-0.72, 3.45, -0.68), (0.72, 4.18, -0.6), VERDE_CLARO)
    # alça diagonal de couro e medalhões dourados que prendem a capa
    c.bloco(P, (0.62, 3.92, -0.74), (1.06, 4.34, -0.58), OURO, sim=True)          # broches redondos
    c.bloco(P, (0.72, 4.02, -0.77), (0.96, 4.24, -0.68), OURO_ESC, sim=True)
    # corrente dourada ligando os dois broches no peito
    c.bloco(P, (-0.64, 4.04, -0.72), (0.64, 4.14, -0.64), OURO)
    # núcleo arcano sutil sob o colar
    c.bloco(P, (-0.12, 3.68, -0.71), (0.12, 3.92, -0.65), ARCANO, neon=True)
    # manto cobrindo o topo dos ombros e descendo em capa longa e larga atrás
    c.bloco(P, (-1.18, 4.2, -0.64), (1.18, 4.48, 0.7), VERDE_ESC)
    c.bloco(P, (-1.26, 2.8, 0.62), (1.26, 4.44, 0.76), VERDE)
    c.bloco(P, (-1.34, 1.5, 0.7), (1.34, 2.95, 0.84), VERDE_ESC)
    c.bloco(P, (-1.4, 0.35, 0.78), (1.4, 1.65, 0.92), VERDE)
    c.bloco(P, (-1.42, 0.28, 0.78), (1.42, 0.42, 0.95), OURO_ESC)                 # barra da capa
    for x in (-0.7, 0.0, 0.7):
        c.bloco(P, (x - 0.1, 0.5, 0.92), (x + 0.1, 4.2, 0.96), VERDE_ESC)         # pregas

    # ---------------- braços (armadura de aço integral + energia arcana verde) ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.16, 3.16, -0.42), (1.96, 4.18, 0.42), ACO, sim=True)
    # ombreira pesada de aço com camada verde por cima
    c.bloco(P, (1.06, 3.84, -0.6), (2.18, 4.54, 0.6), ACO_CLARO, sim=True)
    c.bloco(P, (1.1, 3.62, -0.56), (2.16, 3.88, 0.56), ACO_ESC, sim=True)
    c.bloco(P, (1.08, 4.34, -0.52), (2.02, 4.6, 0.52), VERDE, sim=True)           # manto no ombro
    c.bloco(P, (1.16, 3.3, -0.46), (1.98, 3.44, 0.46), FERRO, sim=True)           # junta do bíceps

    P = "RightLowerArm"
    c.bloco(P, (1.14, 2.34, -0.44), (1.98, 3.22, 0.44), ACO, sim=True)
    c.bloco(P, (1.11, 2.38, -0.47), (2.01, 2.54, 0.47), ACO_CLARO, sim=True)      # punho largo
    c.bloco(P, (1.11, 2.94, -0.47), (2.01, 3.08, 0.47), FERRO, sim=True)
    # veios arcanos nos antebraços
    c.bloco(P, (1.46, 2.58, -0.5), (1.66, 2.88, -0.44), ARCANO, neon=True, sim=True)

    P = "RightHand"
    c.bloco(P, (1.15, 1.86, -0.45), (1.97, 2.36, 0.45), ACO_ESC, sim=True)
    c.bloco(P, (1.14, 2.1, -0.49), (1.98, 2.28, -0.1), ACO_CLARO, sim=True)
    # aura/chama arcana verde na mão direita
    c.bloco(P, (1.28, 1.56, -0.54), (1.84, 1.9, -0.02), ARCANO, neon=True)
    c.bloco(P, (1.42, 1.44, -0.42), (1.7, 1.72, -0.14), ARCANO_CLARO, neon=True)
    # aura menor na mão esquerda
    c.bloco("LeftHand", (-1.78, 1.62, -0.46), (-1.34, 1.9, -0.06), ARCANO, neon=True)

    # ---------------- cabeça (máscara de ferro severa + capuz esmeralda profundo) ----------------
    P = "Head"
    # rosto metálico de aço
    c.bloco(P, (-0.58, 4.44, -0.62), (0.58, 5.56, 0.56), ACO)
    # sobrancelha metálica carrancuda
    c.bloco(P, (-0.56, 5.14, -0.68), (0.56, 5.32, -0.56), ACO_CLARO)
    # fendas escuras dos olhos com brilho arcano verde
    c.bloco(P, (0.1, 4.94, -0.66), (0.44, 5.14, -0.58), "#090c0a", var=False, sim=True)
    c.bloco(P, (0.14, 4.98, -0.68), (0.38, 5.1, -0.62), ARCANO, neon=True, sim=True)
    # nariz metálico e placa facial com grade na boca
    c.bloco(P, (-0.08, 4.78, -0.7), (0.08, 5.16, -0.58), ACO_CLARO)
    c.bloco(P, (-0.46, 4.48, -0.67), (0.46, 4.82, -0.58), ACO_ESC)
    for x in (-0.3, -0.14, 0.0, 0.14, 0.3):
        c.bloco(P, (x - 0.035, 4.52, -0.7), (x + 0.035, 4.78, -0.64), FERRO)      # grade da boca
    # rebites nas laterais da máscara
    for y in (4.62, 5.02, 5.36):
        c.bloco(P, (0.52, y - 0.04, -0.66), (0.6, y + 0.04, -0.58), FERRO, sim=True)
    # capuz verde esmeralda fundo e estruturado envolvendo toda a cabeça
    c.bloco(P, (-0.78, 5.42, -0.84), (0.78, 5.88, 0.78), VERDE)                   # aba superior projetada
    c.bloco(P, (-0.8, 4.38, -0.64), (0.8, 5.58, 0.8), VERDE)                      # laterais e fundo
    c.bloco(P, (0.58, 4.4, -0.78), (0.82, 5.54, -0.42), VERDE_CLARO, sim=True)    # borda frontal do capuz
    c.bloco(P, (-0.74, 5.42, -0.86), (0.74, 5.52, -0.74), VERDE_CLARO)            # dobra frontal
    c.bloco(P, (-0.64, 5.82, -0.45), (0.64, 6.02, 0.86), VERDE_ESC)               # topo do capuz
    c.bloco(P, (-0.42, 5.4, 0.72), (0.42, 5.9, 1.02), VERDE)                      # cauda traseira do capuz

    return c
