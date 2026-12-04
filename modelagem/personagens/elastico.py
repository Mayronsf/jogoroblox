"""Mente Elástica — alto detalhe + desgaste em 3 estágios.

Uniforme azul-celeste/branco com placas inclinadas, botas chanfradas, rosto
detalhado com têmporas grisalhas, punhos alongáveis com dedos individuais e
camadas externas que rasgam sob dano!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, rosto_esculpido, marcas_de_batalha

PELE = "#e0b090"
PELE_ESC = "#c29272"
CABELO = "#4a3324"
GRISALHO = "#b8c0cc"
AZUL = "#1e74c4"
AZUL_CLARO = "#3594eb"
AZUL_ESC = "#114475"
BRANCO = "#eef2f7"
BRANCO_ESC = "#c4cedb"
CIANO = "#7df0ff"


def criar():
    c = Personagem(
        id="Elastico",
        nome="Mente Elástica",
        titulo="Gênio Maleável",
        papel="Controle",
        descricao="Alonga o próprio corpo para agarrar inimigos à distância.",
        semente=125,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", BRANCO_ESC, BRANCO, AZUL_ESC, x0=0.04, x1=0.96, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), BRANCO, sim=True)
    c.bloco(P, (0.04, 1.06, -0.46), (0.96, 1.18, 0.46), AZUL_ESC, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), AZUL, sim=True)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), AZUL_ESC)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), BRANCO, dano=3)
    c.bloco(P, (-0.22, 2.52, -0.62), (0.22, 2.88, -0.54), AZUL_ESC)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), AZUL_ESC)
    c.caixa(P, (0.5, 3.74, -0.62), (0.92, 0.94, 0.12), AZUL, rot=(5, -6, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-1.04, 4.02, -0.63), (1.04, 4.34, 0.63), BRANCO, dano=3)
    c.bloco(P, (-0.36, 3.44, -0.66), (0.36, 4.14, -0.58), BRANCO)
    c.bloco(P, (-0.26, 3.54, -0.69), (0.26, 4.04, -0.62), AZUL_ESC)
    for dx, dy in ((-0.11, 0.11), (0.11, 0.11), (-0.11, -0.11), (0.11, -0.11)):
        c.bloco(P, (dx - 0.06, 3.79 + dy - 0.06, -0.72), (dx + 0.06, 3.79 + dy + 0.06, -0.66), CIANO, neon=True)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), AZUL_CLARO, sim=True)
    c.caixa(P, (1.44, 4.14, 0.0), (0.94, 0.4, 0.92), BRANCO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.0, 2.3, -0.41), (1.8, 3.14, 0.41), BRANCO, sim=True)
    c.bloco(P, (0.98, 2.94, -0.44), (1.82, 3.08, 0.44), AZUL_ESC, sim=True, dano=2, dano_sim=1)

    mao_fechada(c, "RightHand", 1.4, 2.3, BRANCO, "#ffffff", BRANCO_ESC, sim=True, escala_x=1.15)

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#2a5780", CABELO, cor_boca="#8f5c47", z_frente=-0.64)
    c.bloco(P, (-0.7, 5.38, -0.68), (0.7, 5.74, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.72, 0.1), (0.72, 5.56, 0.74), CABELO)
    c.bloco(P, (0.58, 4.86, -0.4), (0.74, 5.38, 0.14), GRISALHO, sim=True)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
