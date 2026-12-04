"""Arauto do Trovão — armadura nórdica de alto detalhe + quebra em 3 estágios.

Armadura cinza-aço com 6 discos prateados angulados, botas chanfradas, capa
vermelha escalonada que rasga conforme sofre dano, rosto detalhado com barba
loira esculpida, punhos com dedos individuais e machado-martelo tempestuoso!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes, rosto_esculpido

PELE = "#e0b090"
PELE_ESC = "#c49272"
LOIRO = "#d9ad5b"
LOIRO_CLARO = "#ebd17c"
LOIRO_ESC = "#9e7732"
ACO = "#494f5c"
ACO_CLARO = "#7c8699"
ACO_ESC = "#292d36"
PRATA = "#c4cde0"
CAPA = "#a61c24"
CAPA_ESC = "#731117"
MADEIRA = "#634128"
RAIO = "#6eeeff"
BRILHO = "#e6fcff"


def criar():
    c = Personagem(
        id="Arauto",
        nome="Arauto do Trovão",
        titulo="Guerreiro da Tempestade",
        papel="Dano",
        descricao="Empunha uma arma forjada no coração de uma estrela. Conforme perde vida, sua armadura racha e os raios tomam conta do corpo.",
        semente=106,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.42, 4.0), cotovelo=(1.44, 3.15), pulso=(1.44, 2.3),
        quadril=(0.52, 2.3), joelho=(0.52, 1.3), tornozelo=(0.52, 0.4),
    )

    bota_chanfrada(c, "RightFoot", ACO_ESC, ACO, "#191c22", PRATA, x0=0.04, x1=0.98, y1=0.4,
                   dano_placa=2, dano_placa_sim=3)

    P = "RightLowerLeg"
    c.bloco(P, (0.1, 0.4, -0.42), (0.94, 1.32, 0.42), ACO_ESC, sim=True)
    c.caixa(P, (0.52, 0.84, -0.48), (0.7, 0.68, 0.14), ACO_CLARO, rot=(6, 0, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.52, 1.28, -0.54), (0.68, 0.36, 0.16), PRATA, rot=(10, 0, 0), sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.46), (0.98, 2.32, 0.46), ACO_ESC, sim=True)
    c.caixa(P, (0.96, 1.82, 0.0), (0.12, 0.68, 0.56), ACO_CLARO, rot=(0, 0, -4), sim=True, dano=1, dano_sim=2)

    P = "LowerTorso"
    c.bloco(P, (-1.02, 2.26, -0.52), (1.02, 2.86, 0.52), ACO_ESC)
    c.bloco(P, (-1.06, 2.58, -0.57), (1.06, 2.86, 0.57), ACO, dano=3)
    c.caixa(P, (0.0, 2.7, -0.63), (0.54, 0.36, 0.12), PRATA, dano=2)
    c.bloco(P, (-0.12, 2.62, -0.68), (0.12, 2.8, -0.6), RAIO, neon=True)

    P = "UpperTorso"
    c.bloco(P, (-1.02, 2.85, -0.56), (1.02, 4.3, 0.56), ACO_ESC)                      # malha interna escura
    c.bloco(P, (-0.08, 3.12, -0.62), (0.08, 4.08, -0.52), RAIO, neon=True)            # relâmpago no peito
    c.bloco(P, (-1.06, 2.9, -0.6), (1.06, 4.28, 0.6), ACO, dano=3)
    # 6 discos metálicos nórdicos inclinados (caem progressivamente!)
    for y, d1, d2 in ((3.18, 2, 3), (3.6, 1, 2), (4.02, 2, 3)):
        c.caixa(P, (0.54, y, -0.65), (0.38, 0.28, 0.12), PRATA, rot=(4, -6, 0), sim=True, dano=d1, dano_sim=d2)
        c.caixa(P, (0.54, y, -0.69), (0.2, 0.14, 0.08), ACO_CLARO, rot=(4, -6, 0), sim=True, dano=d1, dano_sim=d2)
    # broches nos ombros e capa vermelha inclinada (rasga em 3 estágios!)
    c.caixa(P, (0.82, 4.14, -0.65), (0.36, 0.36, 0.12), PRATA, rot=(0, 0, 45), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.0, 3.64, 0.72), (2.28, 1.44, 0.14), CAPA, rot=(8, 0, 0), dano=3)
    c.caixa(P, (0.0, 2.32, 0.86), (2.4, 1.4, 0.14), CAPA_ESC, rot=(10, 0, 0), dano=2)
    c.caixa(P, (0.0, 1.06, 1.0), (2.52, 1.36, 0.14), CAPA, rot=(12, 0, 0), dano=1)

    P = "RightUpperArm"
    c.bloco(P, (1.04, 3.15, -0.38), (1.82, 4.28, 0.38), PELE, sim=True)               # braço musculoso sob a cota
    c.bloco(P, (1.02, 3.2, -0.43), (1.84, 4.2, 0.43), ACO_CLARO, sim=True, dano=3, dano_sim=2)
    pinstripes(c, P, 1.84, 3.32, -0.22, 3, (0.0, 0.22, 0.0), (0.08, 0.1, 0.56), PRATA,
               dano=2, dano_sim=3)
    c.caixa(P, (1.5, 4.16, 0.0), (1.02, 0.52, 1.02), ACO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.52, 4.4, 0.0), (0.84, 0.14, 0.84), PRATA, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.06, 2.3, -0.38), (1.8, 3.15, 0.38), ACO_ESC, sim=True)
    c.bloco(P, (1.02, 2.36, -0.44), (1.84, 2.52, 0.44), PRATA, sim=True, dano=2, dano_sim=1)
    c.bloco(P, (1.02, 2.86, -0.44), (1.84, 2.98, 0.44), PRATA, sim=True, dano=2, dano_sim=1)

    # punhos esculpidos + MACHADO-MARTELO TEMPESTUOSO na direita
    mao_fechada(c, "RightHand", 1.44, 2.3, PELE, "#f0c4a3", PELE_ESC, sim=True)
    xh, yh = 1.44, 1.98
    c.bloco("RightHand", (xh - 0.08, yh - 0.08, -2.08), (xh + 0.08, yh + 0.08, 0.78), MADEIRA)
    c.bloco("RightHand", (xh - 0.1, yh - 0.1, 0.74), (xh + 0.1, yh + 0.1, 0.92), ACO_CLARO)
    zc = -2.02
    c.bloco("RightHand", (xh - 0.24, yh - 0.26, zc - 0.34), (xh + 0.24, yh + 0.26, zc + 0.34), ACO)
    c.bloco("RightHand", (xh - 0.34, yh + 0.26, zc - 0.36), (xh + 0.34, yh + 0.68, zc + 0.36), PRATA)
    c.caixa("RightHand", (xh, yh - 0.48, zc), (0.22, 0.56, 0.86), PRATA, rot=(4, 0, 0))
    c.caixa("RightHand", (xh, yh - 0.78, zc), (0.12, 0.22, 1.02), RAIO, neon=True, rot=(4, 0, 0))
    c.bloco("RightHand", (xh - 0.28, yh - 0.12, zc - 0.38), (xh + 0.28, yh + 0.12, zc + 0.38), RAIO, neon=True)
    c.bloco("RightHand", (xh - 0.38, yh + 0.38, zc - 0.12), (xh + 0.38, yh + 0.56, zc + 0.12), BRILHO, neon=True)

    # cabeça detalhada com barba esculpida e olhos de trovão
    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, RAIO, LOIRO_ESC, z_frente=-0.64, neon_olho=True)
    # barba cheia esculpida em camadas
    c.bloco(P, (-0.56, 4.3, -0.7), (0.56, 4.74, -0.54), LOIRO)
    c.bloco(P, (-0.36, 4.2, -0.72), (0.36, 4.44, -0.56), LOIRO_ESC)
    c.bloco(P, (-0.22, 4.54, -0.73), (0.22, 4.62, -0.68), PELE)
    # cabelo loiro em mechas inclinadas
    c.bloco(P, (-0.7, 5.38, -0.68), (0.7, 5.76, 0.72), LOIRO)
    c.bloco(P, (-0.72, 4.7, 0.12), (0.72, 5.58, 0.74), LOIRO_ESC)
    c.bloco(P, (0.58, 4.76, -0.42), (0.72, 5.4, 0.18), LOIRO, sim=True)
    c.caixa(P, (0.0, 5.82, -0.1), (0.96, 0.2, 0.96), LOIRO_CLARO, rot=(6, 0, 0))

    return c
