"""Escudo Astral, protetora de campos de força do Quarteto (suporte).

Uniforme azul-celeste e branco combinando com o Quarteto, longos cabelos loiros
e escudos/campos de força ciano-translúcidos brilhando ao redor das mãos.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, sobrancelhas, boca,
)

PELE = "#ebd0b7"
LOIRO = "#edd06b"
LOIRO_ESC = "#c7a842"
AZUL = "#1e74c4"
AZUL_CLARO = "#3594eb"
AZUL_ESC = "#134d85"
BRANCO = "#eef2f7"
BRANCO_ESC = "#cad3e0"
CAMPO = "#8cf5ff"
BRILHO = "#ebfeff"


def criar():
    c = Personagem(
        id="Invisivel",
        nome="Escudo Astral",
        titulo="Barreira Invisível",
        papel="Suporte",
        descricao="Fica invisível para flanquear e ergue barreiras de força indestrutíveis ao redor dos aliados.",
        semente=126,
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
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.36, 0.46), BRANCO_ESC, sim=True)
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.08, 0.48), AZUL_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), BRANCO, sim=True)
    c.bloco(P, (0.04, 1.06, -0.46), (0.96, 1.18, 0.46), AZUL_ESC, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), AZUL, sim=True)

    # ---------------- cinto ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), AZUL)
    c.bloco(P, (-1.05, 2.58, -0.56), (1.05, 2.86, 0.56), BRANCO)
    c.bloco(P, (-0.2, 2.52, -0.62), (0.2, 2.88, -0.54), CAMPO, neon=True)

    # ---------------- tronco ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), AZUL)
    c.bloco(P, (-1.04, 4.02, -0.63), (1.04, 4.34, 0.63), BRANCO)
    c.bloco(P, (-0.36, 3.44, -0.66), (0.36, 4.14, -0.58), BRANCO)
    c.bloco(P, (-0.26, 3.54, -0.69), (0.26, 4.04, -0.62), AZUL_ESC)
    for dx, dy in ((-0.11, 0.11), (0.11, 0.11), (-0.11, -0.11), (0.11, -0.11)):
        c.bloco(P, (dx - 0.06, 3.79 + dy - 0.06, -0.72), (dx + 0.06, 3.79 + dy + 0.06, -0.66), CAMPO, neon=True)

    # ---------------- braços (discos de campo de força nas mãos!) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.03), AZUL_CLARO, sim=True)
    c.bloco(P, (1.0, 4.0, -0.44), (1.82, 4.32, 0.44), BRANCO, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.0, 2.3, -0.41), (1.8, 3.14, 0.41), BRANCO, sim=True)
    c.bloco(P, (0.98, 2.94, -0.44), (1.82, 3.08, 0.44), AZUL_ESC, sim=True)

    # campo de força brilhante na mão esquerda e esfera psi na direita
    P = "LeftHand"
    xl, yl, zl = -1.4, 2.02, -0.68
    c.bloco(P, (xl - 0.56, yl - 0.56, zl - 0.04), (xl + 0.56, yl + 0.56, zl + 0.04), CAMPO, neon=True)
    c.bloco(P, (xl - 0.28, yl - 0.28, zl - 0.07), (xl + 0.28, yl + 0.28, zl + 0.07), BRILHO, neon=True)

    P = "RightHand"
    xr, yr, zr = 1.4, 1.9, -0.46
    c.bloco(P, (xr - 0.26, yr - 0.26, zr - 0.26), (xr + 0.26, yr + 0.26, zr + 0.26), CAMPO, neon=True)

    # ---------------- cabeça (cabelo loiro longo + olhos azuis) ----------------
    P = "Head"
    olhos(c, y=4.94, x=0.26, iris="#2275c2", larg=0.24, alt=0.16)
    sobrancelhas(c, LOIRO_ESC, y=5.14, x=0.26, larg=0.26)
    boca(c, "#c27065", y=4.54, larg=0.24, alt=0.06)
    c.bloco(P, (-0.72, 5.38, -0.66), (0.72, 5.76, 0.74), LOIRO)
    c.bloco(P, (-0.74, 4.1, 0.14), (0.74, 5.6, 0.78), LOIRO)
    c.bloco(P, (-0.68, 3.76, 0.56), (0.68, 4.38, 0.86), LOIRO_ESC)
    c.bloco(P, (0.54, 4.2, -0.68), (0.74, 5.44, 0.18), LOIRO, sim=True)

    return c
