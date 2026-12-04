"""Mente Elástica, estrategista e líder do Quarteto (controle).

Uniforme azul-celeste com gola alta, cinto, luvas e botas brancas, emblema
geométrico de 4 segmentos no peito, cabelo castanho com têmporas grisalhas e
antebraços/punhos alongáveis estilizados.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, sobrancelhas, boca,
)

PELE = "#e0b090"
CABELO = "#4a3324"
GRISALHO = "#b8c0cc"
AZUL = "#1e74c4"
AZUL_CLARO = "#3594eb"
AZUL_ESC = "#134d85"
BRANCO = "#eef2f7"
BRANCO_ESC = "#cad3e0"
CIANO = "#7df0ff"


def criar():
    c = Personagem(
        id="Elastico",
        nome="Mente Elástica",
        titulo="Gênio Maleável",
        papel="Controle",
        descricao="Alonga o próprio corpo para agarrar inimigos à distância e calcula contra-ataques impossíveis.",
        semente=125,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=AZUL,
        cintura=AZUL,
        braco=AZUL,
        antebraco=BRANCO,
        mao=BRANCO,
        coxa=AZUL,
        canela=BRANCO,
        pe=BRANCO_ESC,
    )

    # ---------------- botas brancas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.38, 0.46), BRANCO_ESC, sim=True)
    c.bloco(P, (0.04, 0.0, -0.78), (0.96, 0.08, 0.48), AZUL_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), BRANCO, sim=True)
    c.bloco(P, (0.04, 1.06, -0.46), (0.96, 1.18, 0.46), AZUL_ESC, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), AZUL, sim=True)

    # ---------------- cinto branco ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), AZUL)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), BRANCO)
    c.bloco(P, (-0.22, 2.52, -0.62), (0.22, 2.88, -0.54), AZUL_ESC)

    # ---------------- tronco (uniforme azul-celeste + gola branca + emblema do Quarteto) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), AZUL)
    c.bloco(P, (-1.04, 4.02, -0.63), (1.04, 4.34, 0.63), BRANCO)                  # gola/ombros brancos
    c.bloco(P, (-0.36, 3.44, -0.66), (0.36, 4.14, -0.58), BRANCO)                 # medalhão branco
    c.bloco(P, (-0.26, 3.54, -0.69), (0.26, 4.04, -0.62), AZUL_ESC)
    # 4 pontos/quadrantes luminosos no peito (emblema original do Quarteto)
    for dx, dy in ((-0.11, 0.11), (0.11, 0.11), (-0.11, -0.11), (0.11, -0.11)):
        c.bloco(P, (dx - 0.06, 3.79 + dy - 0.06, -0.72), (dx + 0.06, 3.79 + dy + 0.06, -0.66), CIANO, neon=True)

    # ---------------- braços (luvas brancas longas + punhos reforçados) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.03), AZUL_CLARO, sim=True)
    c.bloco(P, (1.0, 4.0, -0.44), (1.82, 4.32, 0.44), BRANCO, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.0, 2.3, -0.41), (1.8, 3.14, 0.41), BRANCO, sim=True)
    c.bloco(P, (0.98, 2.94, -0.44), (1.82, 3.08, 0.44), AZUL_ESC, sim=True)

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.05), BRANCO, sim=True)                              # punhos elásticos largos

    # ---------------- cabeça (cabelo castanho com têmporas grisalhas + cavanhaque leve) ----------------
    P = "Head"
    olhos(c, y=4.98, x=0.26, iris="#2a5780", larg=0.22, alt=0.14)
    sobrancelhas(c, CABELO, y=5.16, x=0.26, larg=0.28)
    boca(c, "#8f5c47", y=4.54, larg=0.3, alt=0.06)
    c.bloco(P, (-0.7, 5.38, -0.68), (0.7, 5.74, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.72, 0.1), (0.72, 5.56, 0.74), CABELO)
    c.bloco(P, (0.58, 4.86, -0.4), (0.74, 5.38, 0.14), GRISALHO, sim=True)        # têmporas grisalhas

    return c
