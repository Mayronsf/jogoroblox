"""Senhor Magnético, mestre dos campos magnéticos.

Traje bordô-carmesim e roxo-escuro, elmo metálico icônico com recorte frontal em
T deixando o rosto severo e os cabelos brancos visíveis, gola alta e capa longa
roxa e anéis de energia magnética magenta flutuando ao redor das mãos.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, sobrancelhas, boca,
)

PELE = "#dfc0a8"
PRATA = "#cfd6e0"
BORDO = "#8c192b"
BORDO_CLARO = "#b5243b"
BORDO_ESC = "#5e0e1b"
ROXO = "#4c1f6e"
ROXO_CLARO = "#6a2e99"
ROXO_ESC = "#2e1145"
MAGNETO_NEON = "#e05cff"
BRILHO = "#f7ccff"


def criar():
    c = Personagem(
        id="Magnetico",
        nome="Senhor Magnético",
        titulo="Mestre do Metal",
        papel="Controle",
        descricao="Arranca aço do chão e dobra campos eletromagnéticos para esmagar e repelir qualquer adversário.",
        semente=117,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=BORDO,
        cintura=ROXO,
        braco=BORDO,
        antebraco=ROXO,
        mao=ROXO,
        coxa=BORDO,
        canela=ROXO,
        pe=ROXO_ESC,
    )

    # ---------------- botas roxas altas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.4, 0.46), ROXO_ESC, sim=True)
    c.bloco(P, (0.08, 0.24, -0.78), (0.92, 0.36, -0.45), BORDO_CLARO, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.04), ROXO, sim=True)
    c.bloco(P, (0.04, 1.06, -0.47), (0.96, 1.2, 0.47), ROXO_CLARO, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), BORDO, sim=True)

    # ---------------- cinturão ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), ROXO)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), ROXO_CLARO)
    c.bloco(P, (-0.24, 2.52, -0.62), (0.24, 2.88, -0.55), BORDO_CLARO)

    # ---------------- tronco (peitoral bordô com placas roxas + capa longa roxa) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), BORDO)
    c.bloco(P, (-0.98, 3.45, -0.64), (0.98, 4.28, -0.54), BORDO_CLARO)
    c.bloco(P, (-0.72, 2.9, -0.64), (0.72, 3.48, -0.54), ROXO)
    # ombreira-manto e gola alta da capa roxa
    c.bloco(P, (-1.14, 4.02, -0.66), (1.14, 4.38, 0.68), ROXO)
    c.bloco(P, (-1.06, 4.22, 0.14), (1.06, 5.14, 0.7), ROXO_ESC)
    c.bloco(P, (-1.1, 5.04, 0.1), (1.1, 5.18, 0.74), BORDO_CLARO)
    # capa pesada escalonada atrás
    c.bloco(P, (-1.14, 3.0, 0.58), (1.14, 4.32, 0.72), ROXO)
    c.bloco(P, (-1.22, 1.75, 0.66), (1.22, 3.12, 0.8), ROXO_ESC)
    c.bloco(P, (-1.28, 0.52, 0.74), (1.28, 1.88, 0.88), ROXO)
    c.bloco(P, (-1.3, 0.45, 0.74), (1.3, 0.58, 0.92), BORDO_CLARO)

    # ---------------- braços (luvas roxas + anéis magnéticos nas mãos) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), BORDO, sim=True)
    c.bloco(P, (0.98, 3.88, -0.48), (1.94, 4.38, 0.48), ROXO, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), ROXO, sim=True)
    c.bloco(P, (0.98, 2.8, -0.46), (1.82, 2.96, 0.46), BORDO_CLARO, sim=True)

    for parte, xm in (("RightHand", 1.4), ("LeftHand", -1.4)):
        ym, zm = 1.88, -0.34
        c.bloco(parte, (xm - 0.36, ym - 0.36, zm - 0.36), (xm + 0.36, ym + 0.36, zm + 0.36), MAGNETO_NEON, neon=True)
        c.bloco(parte, (xm - 0.16, ym - 0.16, zm - 0.42), (xm + 0.16, ym + 0.16, zm + 0.42), BRILHO, neon=True)

    # ---------------- cabeça (elmo bordô/roxo icônico com recorte frontal + rosto severo) ----------------
    P = "Head"
    olhos(c, y=4.98, x=0.24, iris="#4b5a6e", larg=0.22, alt=0.14)
    sobrancelhas(c, PRATA, y=5.14, x=0.24, larg=0.26)
    boca(c, "#8c6152", y=4.54, larg=0.3, alt=0.06)
    # calota e laterais do elmo bordô com faixas roxas
    c.bloco(P, (-0.72, 5.2, -0.72), (0.72, 5.76, 0.74), BORDO)                    # topo e testa
    c.bloco(P, (-0.74, 4.36, -0.38), (0.74, 5.56, 0.76), BORDO)                   # nuca e laterais
    c.bloco(P, (0.46, 4.36, -0.76), (0.74, 5.32, -0.32), BORDO_CLARO, sim=True)   # bochecheiras avançadas
    c.bloco(P, (-0.12, 4.96, -0.76), (0.12, 5.38, -0.64), ROXO_CLARO)             # nasal/recorte em V
    c.bloco(P, (-0.76, 5.26, -0.76), (0.76, 5.4, 0.76), ROXO_CLARO)               # faixa horizontal do elmo
    c.bloco(P, (-0.16, 5.72, -0.56), (0.16, 5.88, 0.62), ROXO)                    # crista do elmo
    # mechas de cabelo branco aparecendo na nuca
    c.bloco(P, (-0.52, 4.24, 0.64), (0.52, 4.46, 0.8), PRATA)

    return c
