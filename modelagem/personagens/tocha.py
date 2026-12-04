"""Chama Viva, voador flamejante do Quarteto (dano/mobilidade).

Corpo envolvido em fogo vivo laranja, vermelho-brasa e amarelo-sol sobre o corte
do uniforme do Quarteto, labaredas neon erguidas no topo da cabeça, nos ombros,
antebraços e pés.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao,
)

LARANJA = "#f26419"
LARANJA_CLARO = "#ff9124"
BRASA = "#c92a14"
AMARELO = "#ffd438"
SOL = "#fff280"
NEON_FOGO = "#ff8c24"
OLHO = "#fffbe0"


def criar():
    c = Personagem(
        id="Tocha",
        nome="Chama Viva",
        titulo="Supernova Voadora",
        papel="Dano",
        descricao="Inflama o próprio corpo em temperaturas solares, deixa rastros de fogo no céu e explode em supernova.",
        semente=127,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=LARANJA_CLARO,
        tronco=LARANJA,
        cintura=BRASA,
        braco=LARANJA,
        antebraco=LARANJA_CLARO,
        mao=AMARELO,
        coxa=LARANJA,
        canela=BRASA,
        pe=BRASA,
    )

    # ---------------- pernas e chamas nos pés ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.38, 0.48), BRASA, sim=True)
    c.bloco(P, (0.24, 0.04, 0.42), (0.76, 0.32, 0.68), SOL, neon=True, sim=True)  # rastro de fogo

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), LARANJA, sim=True)
    c.bloco(P, (0.14, 0.56, -0.49), (0.86, 1.18, 0.49), BRASA, sim=True)
    c.bloco(P, (0.36, 0.66, 0.48), (0.64, 1.24, 0.62), NEON_FOGO, neon=True, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), LARANJA_CLARO, sim=True)

    # ---------------- cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), BRASA)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), AMARELO)

    # ---------------- tronco (chamas vivas + emblema incandescente no peito) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), LARANJA)
    # linhas de calor no tronco
    c.bloco(P, (-0.86, 2.94, -0.63), (0.86, 4.24, -0.54), LARANJA_CLARO)
    c.bloco(P, (-0.36, 3.44, -0.66), (0.36, 4.14, -0.58), BRASA)
    for dx, dy in ((-0.11, 0.11), (0.11, 0.11), (-0.11, -0.11), (0.11, -0.11)):
        c.bloco(P, (dx - 0.06, 3.79 + dy - 0.06, -0.71), (dx + 0.06, 3.79 + dy + 0.06, -0.64), SOL, neon=True)
    # línguas de fogo saindo pelas costas
    for x, h in ((-0.52, 4.65), (0.0, 4.92), (0.52, 4.65)):
        c.bloco(P, (x - 0.14, 3.6, 0.58), (x + 0.14, h, 0.8), NEON_FOGO, neon=True)
        c.bloco(P, (x - 0.08, h - 0.12, 0.64), (x + 0.08, h + 0.28, 0.86), SOL, neon=True)

    # ---------------- braços (labaredas nos ombros e punhos em chamas) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.03), LARANJA, sim=True)
    c.bloco(P, (1.16, 4.3, -0.22), (1.68, 4.68, 0.22), NEON_FOGO, neon=True, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), AMARELO, sim=True)
    c.bloco(P, (1.76, 2.48, -0.14), (1.94, 3.04, 0.14), NEON_FOGO, neon=True, sim=True)

    P = "RightHand"
    c.bloco(P, (1.02, 1.72, -0.44), (1.78, 2.3, 0.44), SOL, neon=True, sim=True)

    # ---------------- cabeça (rosto de fogo + labaredas altas no topo!) ----------------
    P = "Head"
    c.bloco(P, (0.14, 4.94, -0.7), (0.44, 5.1, -0.64), OLHO, neon=True, sim=True)
    c.bloco(P, (-0.28, 4.54, -0.7), (0.28, 4.66, -0.64), SOL, neon=True)
    # coroa de labaredas vivas subindo da cabeça
    c.bloco(P, (-0.66, 5.56, -0.62), (0.66, 5.88, 0.62), NEON_FOGO, neon=True)
    for x, z, h in ((-0.4, -0.2, 6.26), (0.0, -0.1, 6.48), (0.4, -0.2, 6.24), (-0.24, 0.28, 6.32), (0.26, 0.26, 6.28)):
        c.bloco(P, (x - 0.14, 5.82, z - 0.14), (x + 0.14, h, z + 0.14), NEON_FOGO, neon=True)
        c.bloco(P, (x - 0.07, h - 0.08, z - 0.07), (x + 0.07, h + 0.22, z + 0.07), SOL, neon=True)

    return c
