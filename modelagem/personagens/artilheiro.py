"""Artilheiro Blindado, armadura militar tática de dano (inspirado no card cinza).

Armadura pesada cinza-chumbo, preto tático e prata com visor vermelho brilhante,
reator vermelho no peito, blindagem angular e um canhão giratório articulado
montado sobre o ombro direito.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao,
)

CHUMBO = "#343840"
CHUMBO_ESC = "#1f2229"
PRATA = "#8f98a6"
PRATA_ESC = "#5d6573"
VISOR = "#ff3333"
BRILHO = "#ff9999"


def criar():
    c = Personagem(
        id="Artilheiro",
        nome="Artilheiro Blindado",
        titulo="Arsenal Pesado",
        papel="Dano",
        descricao="Armadura militar carregada de munição pesada e canhão automatizado no ombro. Chuva constante de fogo.",
        semente=110,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=CHUMBO,
        tronco=CHUMBO,
        cintura=CHUMBO_ESC,
        braco=CHUMBO,
        antebraco=CHUMBO,
        mao=CHUMBO_ESC,
        coxa=CHUMBO,
        canela=CHUMBO,
        pe=CHUMBO_ESC,
    )

    # ---------------- pés e pernas blindadas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.78), (0.96, 0.42, 0.48), CHUMBO, sim=True)
    c.bloco(P, (0.1, 0.24, -0.82), (0.9, 0.38, -0.46), PRATA, sim=True)
    c.bloco(P, (0.04, 0.0, -0.8), (0.96, 0.09, 0.5), CHUMBO_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.04), CHUMBO, sim=True)
    c.bloco(P, (0.16, 0.5, -0.52), (0.84, 1.18, -0.42), PRATA_ESC, sim=True)
    c.bloco(P, (0.16, 1.12, -0.57), (0.84, 1.44, -0.38), PRATA, sim=True)         # joelheira tática

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.04), CHUMBO, sim=True)
    c.bloco(P, (0.14, 1.48, -0.54), (0.86, 2.2, -0.44), PRATA_ESC, sim=True)
    c.bloco(P, (0.92, 1.54, -0.28), (1.04, 2.18, 0.28), PRATA, sim=True)

    # ---------------- cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), CHUMBO_ESC)
    c.bloco(P, (-0.78, 2.5, -0.59), (0.78, 2.86, -0.48), PRATA_ESC)
    c.bloco(P, (-0.24, 2.56, -0.62), (0.24, 2.84, -0.54), PRATA)

    # ---------------- tronco (blindagem angular + reator vermelho + canhão de ombro!) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.05), CHUMBO)
    c.bloco(P, (-0.98, 3.44, -0.66), (0.98, 4.28, -0.54), PRATA_ESC)
    c.bloco(P, (0.48, 3.6, -0.69), (0.96, 4.22, -0.6), PRATA, sim=True)
    for y in (2.94, 3.18):
        c.bloco(P, (-0.6, y, -0.65), (0.6, y + 0.16, -0.56), CHUMBO_ESC)
    # reator vermelho central
    c.bloco(P, (-0.34, 3.56, -0.7), (0.34, 4.1, -0.6), CHUMBO_ESC)
    c.bloco(P, (-0.22, 3.66, -0.73), (0.22, 4.0, -0.64), VISOR, neon=True)
    c.bloco(P, (-0.1, 3.76, -0.75), (0.1, 3.9, -0.68), BRILHO, neon=True)
    # mochila de munição e propulsores nas costas
    c.bloco(P, (-0.86, 3.04, 0.58), (0.86, 4.28, 0.96), CHUMBO_ESC)
    c.bloco(P, (-0.62, 3.24, 0.92), (0.62, 4.06, 1.06), PRATA_ESC)
    # CANHÃO GIRATÓRIO MONTADO NO OMBRO DIREITO (marca registrada!)
    c.bloco(P, (0.54, 4.12, 0.62), (0.86, 4.92, 0.92), PRATA_ESC)                 # braço articulado
    c.bloco(P, (0.72, 4.74, 0.42), (1.28, 5.14, 0.88), CHUMBO)                    # suporte
    c.bloco(P, (0.78, 4.78, -0.78), (1.28, 5.26, 0.56), CHUMBO_ESC)               # corpo do canhão
    c.bloco(P, (0.86, 4.86, -1.68), (1.2, 5.18, -0.76), PRATA)                    # canos giratórios
    c.bloco(P, (0.84, 4.84, -1.42), (1.22, 5.2, -1.3), CHUMBO)                    # anel estabilizador
    c.bloco(P, (0.92, 4.92, -1.74), (1.14, 5.12, -1.64), VISOR, neon=True)        # mira/boca quente

    # ---------------- braços (metralhadoras embutidas nos antebraços) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), PRATA_ESC, sim=True)
    c.bloco(P, (0.98, 3.84, -0.52), (1.96, 4.46, 0.52), CHUMBO, sim=True)         # ombreira pesada
    c.bloco(P, (1.02, 4.38, -0.46), (1.92, 4.5, 0.46), PRATA, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.05), CHUMBO, sim=True)
    c.bloco(P, (1.0, 2.38, -0.46), (1.84, 2.54, 0.46), PRATA, sim=True)
    # metralhadora dupla acoplada na lateral externa dos antebraços
    c.bloco(P, (1.8, 2.4, -0.34), (2.02, 3.04, 0.16), PRATA_ESC, sim=True)
    c.bloco(P, (1.86, 2.08, -0.26), (1.98, 2.42, -0.06), PRATA, sim=True)         # cano

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.04), CHUMBO_ESC, sim=True)
    c.bloco(P, (1.16, 1.8, -0.22), (1.64, 1.88, 0.22), VISOR, neon=True, sim=True)

    # ---------------- cabeça (capacete tático cinza/prata com olhos vermelhos) ----------------
    P = "Head"
    bloco(c, P, inflar(CABECA, 0.04), CHUMBO)
    c.bloco(P, (-0.54, 4.42, -0.73), (0.54, 5.48, -0.62), PRATA)                  # placa facial prata
    c.bloco(P, (-0.22, 5.34, -0.75), (0.22, 5.52, -0.66), CHUMBO_ESC)
    c.bloco(P, (0.12, 4.96, -0.76), (0.44, 5.1, -0.68), CHUMBO_ESC, sim=True, var=False)
    c.bloco(P, (0.15, 4.99, -0.78), (0.41, 5.07, -0.71), VISOR, neon=True, sim=True)
    c.bloco(P, (-0.34, 4.54, -0.76), (0.34, 4.64, -0.68), CHUMBO_ESC)             # respirador
    c.bloco(P, (0.66, 4.72, -0.28), (0.74, 5.18, 0.28), PRATA, sim=True)

    return c
