"""Chama Psíquica, telepata de fogo cósmico (controle/dano).

Traje verde-esmeralda e dourado com faixa na cintura, longos cabelos ruivos
esvoaçantes, olhos dourados brilhantes e asas de chama psíquica laranja/ouro
flutuando atrás dos ombros e nas mãos.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, boca,
)

PELE = "#e8bfa6"
RUIVO = "#b83b1c"
RUIVO_CLARO = "#db522c"
VERDE = "#1d6e43"
VERDE_CLARO = "#2a9159"
VERDE_ESC = "#134a2c"
OURO = "#e8bd38"
OURO_ESC = "#b88e1d"
FOGO = "#ff7824"
SOL = "#ffe266"


def criar():
    c = Personagem(
        id="Fenix",
        nome="Chama Psíquica",
        titulo="Avatar do Fogo",
        papel="Controle",
        descricao="Telecinese absoluta alimentada por uma chama cósmica. Incendeia o campo com asas de fogo vivo.",
        semente=122,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=VERDE,
        cintura=VERDE,
        braco=VERDE,
        antebraco=OURO,
        mao=OURO,
        coxa=VERDE,
        canela=OURO,
        pe=OURO_ESC,
    )

    # ---------------- botas douradas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.36, 0.46), OURO_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), OURO, sim=True)
    c.bloco(P, (0.05, 1.1, -0.46), (0.95, 1.22, 0.46), OURO_ESC, sim=True)

    # ---------------- faixa dourada esvoaçante na cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), VERDE_ESC)
    c.bloco(P, (-1.06, 2.58, -0.57), (1.06, 2.86, 0.57), OURO)
    # ponta longa da faixa caindo ao lado esquerdo
    c.bloco(P, (-1.12, 1.48, -0.34), (-0.88, 2.6, 0.08), OURO)
    c.bloco(P, (-1.16, 1.38, -0.32), (-0.9, 1.54, 0.1), SOL, neon=True)

    # ---------------- tronco (emblema de ave de fogo dourada + asas de chama atrás!) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), VERDE)
    # emblema dourado de ave/asas no peito
    c.bloco(P, (-0.16, 3.12, -0.65), (0.16, 4.14, -0.58), OURO)
    c.bloco(P, (-0.82, 3.68, -0.65), (0.82, 3.96, -0.58), OURO)
    c.bloco(P, (-0.54, 3.44, -0.65), (0.54, 3.7, -0.58), OURO)
    c.bloco(P, (-0.1, 3.72, -0.68), (0.1, 3.94, -0.62), SOL, neon=True)
    # asas de fogo psíquico abrindo atrás dos ombros!
    for sx in (-1, 1):
        c.bloco(P, (sx * 0.54, 3.68, 0.72), (sx * 1.42, 4.18, 0.86), FOGO, neon=True)
        c.bloco(P, (sx * 1.22, 4.08, 0.76), (sx * 2.18, 4.66, 0.88), FOGO, neon=True)
        c.bloco(P, (sx * 1.88, 4.54, 0.8), (sx * 2.68, 5.14, 0.9), SOL, neon=True)
        c.bloco(P, (sx * 0.96, 3.24, 0.78), (sx * 1.76, 3.68, 0.88), SOL, neon=True)

    # ---------------- braços (luvas douradas + chamas nas mãos) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.03), VERDE_CLARO, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), OURO, sim=True)

    for parte, xf in (("RightHand", 1.4), ("LeftHand", -1.4)):
        c.bloco(parte, (xf - 0.3, 1.62, -0.36), (xf + 0.3, 1.98, 0.16), FOGO, neon=True)
        c.bloco(parte, (xf - 0.16, 1.5, -0.26), (xf + 0.16, 1.82, 0.04), SOL, neon=True)

    # ---------------- cabeça (olhos flamejantes + longos cabelos ruivos) ----------------
    P = "Head"
    c.bloco(P, (0.14, 4.94, -0.7), (0.42, 5.08, -0.64), SOL, neon=True, sim=True)
    boca(c, "#b35846", y=4.54, larg=0.26, alt=0.06)
    # cabelo ruivo longo e volumoso
    c.bloco(P, (-0.72, 5.38, -0.66), (0.72, 5.76, 0.74), RUIVO)
    c.bloco(P, (-0.74, 4.12, 0.14), (0.74, 5.6, 0.78), RUIVO)
    c.bloco(P, (-0.68, 3.74, 0.56), (0.68, 4.38, 0.86), RUIVO_CLARO)
    c.bloco(P, (0.54, 4.18, -0.68), (0.74, 5.44, 0.18), RUIVO_CLARO, sim=True)

    return c
