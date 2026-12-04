"""Raio Rubi, estrategista de disparos ópticos.

Traje azul-cobalto ajustado com cinturão e faixas amarelas cruzadas no peito,
luvas e botas amarelas, cabelo castanho aberto no topo do capuz azul e visor
dourado com fenda rubi neon brilhando intensamente.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, boca,
)

PELE = "#e0b090"
CABELO = "#4f3422"
CABELO_CLARO = "#6e4931"
AZUL = "#1c438c"
AZUL_CLARO = "#2b5db8"
AZUL_ESC = "#122b5c"
AMARELO = "#e8be2c"
AMARELO_ESC = "#b89218"
OURO = "#d9a938"
RUBI = "#ff2638"
BRILHO = "#ffa6ad"


def criar():
    c = Personagem(
        id="RaioRubi",
        nome="Raio Rubi",
        titulo="Estrategista Óptico",
        papel="Dano",
        descricao="Libera feixes concussivos de pura energia rubi pelo visor tático. Coordena o esquadrão com precisão cirúrgica.",
        semente=115,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=AZUL,
        cintura=AZUL,
        braco=AZUL,
        antebraco=AZUL,
        mao=AMARELO,
        coxa=AZUL,
        canela=AMARELO,
        pe=AMARELO_ESC,
    )

    # ---------------- botas amarelas altas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.4, 0.46), AMARELO_ESC, sim=True)
    c.bloco(P, (0.04, 0.0, -0.78), (0.96, 0.08, 0.48), AZUL_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.04), AMARELO, sim=True)
    c.bloco(P, (0.04, 1.08, -0.47), (0.96, 1.24, 0.47), AMARELO_ESC, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), AZUL, sim=True)
    c.bloco(P, (0.04, 1.88, -0.49), (0.96, 2.04, 0.49), AMARELO, sim=True)        # faixa na coxa

    # ---------------- cinturão amarelo com bolsas e emblema ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), AMARELO)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), AMARELO_ESC)
    c.bloco(P, (-0.24, 2.52, -0.63), (0.24, 2.9, -0.55), "#1b1d26")
    c.bloco(P, (-0.14, 2.6, -0.66), (0.14, 2.82, -0.6), RUBI, neon=True)          # fivela rubi
    c.bloco(P, (0.58, 2.44, -0.62), (0.94, 2.82, -0.54), AMARELO, sim=True)

    # ---------------- tronco (traje azul com suspensório amarelo diagonal e medalhão) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), AZUL)
    c.bloco(P, (-0.96, 3.0, -0.61), (0.96, 4.24, -0.54), AZUL_CLARO)
    # faixa tática amarela diagonal do ombro direito até o quadril esquerdo
    for i in range(6):
        t = i / 5.0
        x = -0.82 + t * 1.64
        y = 3.02 + t * 1.18
        c.bloco(P, (x - 0.16, y - 0.1, -0.66), (x + 0.16, y + 0.1, -0.56), AMARELO)
        c.bloco(P, (x - 0.14, y - 0.09, 0.56), (x + 0.14, y + 0.09, 0.64), AMARELO_ESC)
    # broche circular tático no peito esquerdo
    c.bloco(P, (-0.72, 3.74, -0.69), (-0.36, 4.1, -0.6), AMARELO)
    c.bloco(P, (-0.64, 3.82, -0.72), (-0.44, 4.02, -0.64), RUBI, neon=True)

    # ---------------- braços (luvas amarelas longas) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), AZUL_CLARO, sim=True)
    c.bloco(P, (1.0, 3.88, -0.45), (1.84, 4.34, 0.45), AZUL, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), AMARELO, sim=True)
    c.bloco(P, (0.98, 2.82, -0.46), (1.82, 2.98, 0.46), AMARELO_ESC, sim=True)

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.03), AMARELO, sim=True)

    # ---------------- cabeça (capuz azul com cabelo exposto no topo + visor rubi icônico!) ----------------
    P = "Head"
    boca(c, "#9e624b", y=4.54, larg=0.3, alt=0.06)
    # capuz azul cobrindo bochechas, nuca e testa lateral (topo aberto para o cabelo!)
    c.bloco(P, (-0.71, 4.44, -0.35), (0.71, 5.44, 0.73), AZUL)
    c.bloco(P, (0.54, 4.44, -0.69), (0.71, 5.26, -0.3), AZUL_CLARO, sim=True)
    c.bloco(P, (-0.7, 5.18, -0.71), (0.7, 5.46, -0.42), AZUL)
    # cabelo castanho espesso saindo aberto no topo do capuz
    c.bloco(P, (-0.64, 5.44, -0.62), (0.64, 5.82, 0.68), CABELO)
    c.bloco(P, (-0.48, 5.76, -0.52), (0.48, 5.94, 0.46), CABELO_CLARO)
    # VISOR DOURADO COM FENDA RUBI NEON DE PONTA A PONTA!
    c.bloco(P, (-0.74, 4.86, -0.82), (0.74, 5.24, -0.6), OURO)
    c.bloco(P, (-0.66, 4.94, -0.86), (0.66, 5.16, -0.76), RUBI, neon=True)
    c.bloco(P, (-0.54, 5.01, -0.89), (0.54, 5.09, -0.82), BRILHO, neon=True)
    c.bloco(P, (0.66, 4.9, -0.68), (0.78, 5.2, 0.08), OURO, sim=True)             # travas laterais

    return c
