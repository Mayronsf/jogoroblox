"""Dama dos Ventos, controladora climática.

Traje negro-grafite com detalhes dourados e prateados, capa clara esvoaçante,
pele escura rica, longo cabelo branco-platinado, tiara prateada na testa, olhos
brancos brilhantes e arcos elétricos azul-celestes nas duas mãos.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, boca,
)

PELE = "#633f2b"
CABELO = "#eef2f7"
CABELO_ESC = "#cbd4e0"
PRETO = "#1b1c24"
GRAFITE = "#313340"
OURO = "#e0b341"
PRATA = "#d5dce6"
CAPA = "#dde6f0"
CAPA_ESC = "#b8c7d9"
RAIO = "#82e8ff"
OLHO = "#f2fbff"


def criar():
    c = Personagem(
        id="Tempesta",
        nome="Dama dos Ventos",
        titulo="Senhora do Clima",
        papel="Controle",
        descricao="Alça voo nos ventos e convoca tempestades inteiras sobre o campo de batalha.",
        semente=116,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=PRETO,
        cintura=PRETO,
        braco=PRETO,
        antebraco=PRETO,
        mao=PELE,
        coxa=PRETO,
        canela=PRETO,
        pe=PRETO,
    )

    # ---------------- botas altas escuras com filete dourado ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.36, 0.46), PRETO, sim=True)
    c.bloco(P, (0.08, 0.24, -0.76), (0.92, 0.34, -0.45), OURO, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), PRETO, sim=True)
    c.bloco(P, (0.05, 1.06, -0.46), (0.95, 1.18, 0.46), OURO, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), GRAFITE, sim=True)
    c.bloco(P, (0.86, 1.4, -0.18), (0.99, 2.24, 0.18), OURO, sim=True)

    # ---------------- cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), PRETO)
    c.bloco(P, (-1.05, 2.58, -0.56), (1.05, 2.84, 0.56), OURO)
    c.bloco(P, (-0.18, 2.52, -0.62), (0.18, 2.88, -0.54), RAIO, neon=True)

    # ---------------- tronco (traje negro + raios dourados + capa branca alada) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), PRETO)
    c.bloco(P, (-0.84, 3.55, -0.64), (0.84, 4.24, -0.54), GRAFITE)
    # adorno dourado em V no peito e broches da capa
    c.bloco(P, (-0.12, 3.05, -0.66), (0.12, 4.1, -0.58), OURO)
    c.bloco(P, (0.62, 3.98, -0.68), (0.98, 4.3, -0.56), OURO, sim=True)
    # capa clara larga em camadas (asas de vento)
    c.bloco(P, (-1.18, 3.05, 0.58), (1.18, 4.32, 0.7), CAPA)
    c.bloco(P, (-1.34, 1.85, 0.64), (1.34, 3.15, 0.76), CAPA_ESC)
    c.bloco(P, (-1.46, 0.78, 0.7), (1.46, 1.98, 0.82), CAPA)
    c.bloco(P, (-1.48, 0.72, 0.7), (1.48, 0.84, 0.85), OURO)

    # ---------------- braços (braceletes dourados + raios nas mãos) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), GRAFITE, sim=True)
    c.bloco(P, (0.98, 3.94, -0.46), (1.92, 4.38, 0.46), OURO, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), PRETO, sim=True)
    c.bloco(P, (0.98, 2.34, -0.45), (1.82, 2.54, 0.45), OURO, sim=True)

    # relâmpagos crepitando em torno das duas mãos
    for parte, xr in (("RightHand", 1.4), ("LeftHand", -1.4)):
        c.bloco(parte, (xr - 0.34, 1.62, -0.42), (xr + 0.34, 1.94, 0.14), RAIO, neon=True)
        c.bloco(parte, (xr - 0.14, 1.42, -0.56), (xr + 0.14, 2.08, -0.26), OLHO, neon=True)

    # ---------------- cabeça (olhos brancos + tiara prateada + longo cabelo platinado) ----------------
    P = "Head"
    c.bloco(P, (0.14, 4.92, -0.71), (0.42, 5.06, -0.64), OLHO, neon=True, sim=True)
    boca(c, "#854a3c", y=4.54, larg=0.26, alt=0.06)
    # cabelo branco-platinado volumoso descendo pelas costas e laterais
    c.bloco(P, (-0.72, 5.38, -0.66), (0.72, 5.78, 0.74), CABELO)
    c.bloco(P, (-0.76, 4.05, 0.12), (0.76, 5.6, 0.8), CABELO)
    c.bloco(P, (-0.72, 3.65, 0.56), (0.72, 4.3, 0.88), CABELO_ESC)
    c.bloco(P, (0.54, 4.18, -0.66), (0.76, 5.44, 0.18), CABELO, sim=True)
    # tiara prateada com pico central
    c.bloco(P, (-0.74, 5.26, -0.74), (0.74, 5.42, -0.6), PRATA)
    c.bloco(P, (-0.14, 5.26, -0.78), (0.14, 5.62, -0.66), OURO)
    c.bloco(P, (-0.07, 5.34, -0.81), (0.07, 5.52, -0.72), RAIO, neon=True)

    return c
