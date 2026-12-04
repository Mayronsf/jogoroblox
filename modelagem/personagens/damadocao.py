"""Dama do Caos, feiticeira escarlate de controle.

Sobretudo longo bordô-escarlate sobre corpete escuro detalhado, botas altas,
cabelo longo castanho-avermelhado, tiara pontiaguda escarlate na testa e esferas
de energia caótica vermelho-neon envolvendo ambas as mãos.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, sobrancelhas, boca,
)

PELE = "#e8bfa6"
CABELO = "#6b3826"
CABELO_CLARO = "#8c4a32"
ESCARLATE = "#9e1928"
ESCARLATE_CLARO = "#c72438"
ESCARLATE_ESC = "#610f19"
CORPETE = "#291820"
CAOS = "#ff2b4e"
CAOS_CLARO = "#ff99ab"


def criar():
    c = Personagem(
        id="DamaDoCaos",
        nome="Dama do Caos",
        titulo="Tecelã do Caos",
        papel="Controle",
        descricao="Manipula magia caótica pura com as mãos nuas. Levita inimigos e distorce a realidade ao redor.",
        semente=108,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=CORPETE,
        cintura=CORPETE,
        braco=ESCARLATE,
        antebraco=ESCARLATE_ESC,
        mao=PELE,
        coxa=CORPETE,
        canela=CORPETE,
        pe=CORPETE,
    )

    # ---------------- botas escuras com detalhes escarlates ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.36, 0.46), "#1c1217", sim=True)
    c.bloco(P, (0.08, 0.24, -0.76), (0.92, 0.34, -0.45), ESCARLATE_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), CORPETE, sim=True)
    c.bloco(P, (0.06, 0.96, -0.46), (0.94, 1.08, 0.46), ESCARLATE, sim=True)

    P = "RightUpperLeg"
    # abas do casaco longo escarlate acompanhando as pernas
    c.bloco(P, (0.82, 1.24, -0.48), (1.02, 2.3, 0.48), ESCARLATE, sim=True)
    c.bloco(P, (0.14, 1.26, 0.42), (0.98, 2.3, 0.56), ESCARLATE_ESC, sim=True)

    # ---------------- cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), CORPETE)
    c.bloco(P, (-1.04, 2.6, -0.56), (1.04, 2.86, 0.56), ESCARLATE)
    c.bloco(P, (-0.18, 2.54, -0.6), (0.18, 2.84, -0.54), ESCARLATE_CLARO)

    # ---------------- tronco (corpete + sobretudo escarlate + gola alta) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), ESCARLATE)
    # corpete escuro no centro com linhas verticais escarlates
    c.bloco(P, (-0.54, 2.86, -0.63), (0.54, 4.24, -0.54), CORPETE)
    for x in (-0.28, 0.0, 0.28):
        c.bloco(P, (x - 0.04, 2.94, -0.66), (x + 0.04, 4.1, -0.6), ESCARLATE_CLARO)
    # decote/gola estilizada e lapelas abertas do sobretudo
    c.bloco(P, (0.52, 2.88, -0.65), (1.04, 4.28, -0.54), ESCARLATE_CLARO, sim=True)
    c.bloco(P, (-0.88, 4.16, 0.12), (0.88, 4.62, 0.66), ESCARLATE_ESC)            # gola atrás
    # cauda longa do sobretudo escarlate nas costas
    c.bloco(P, (-1.04, 2.6, 0.58), (1.04, 4.3, 0.7), ESCARLATE)
    c.bloco(P, (-1.12, 1.28, 0.64), (1.12, 2.74, 0.78), ESCARLATE_ESC)
    c.bloco(P, (-1.14, 1.22, 0.66), (1.14, 1.34, 0.8), ESCARLATE_CLARO)

    # ---------------- braços (mangas escarlates + esferas de magia caótica nas mãos) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), ESCARLATE, sim=True)
    c.bloco(P, (1.0, 3.92, -0.46), (1.88, 4.36, 0.46), ESCARLATE_CLARO, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), ESCARLATE_ESC, sim=True)
    c.bloco(P, (1.0, 2.32, -0.44), (1.8, 2.52, 0.44), CORPETE, sim=True)          # luvas longas

    # auras e esferas de magia caótica brilhando em ambas as mãos
    for parte, xm in (("RightHand", 1.4), ("LeftHand", -1.4)):
        ym, zm = 1.88, -0.34
        c.bloco(parte, (xm - 0.34, ym - 0.34, zm - 0.34), (xm + 0.34, ym + 0.34, zm + 0.34), CAOS, neon=True)
        c.bloco(parte, (xm - 0.18, ym - 0.18, zm - 0.4), (xm + 0.18, ym + 0.18, zm + 0.4), CAOS_CLARO, neon=True)

    # ---------------- cabeça (cabelo longo castanho-ruivo + tiara pontiaguda escarlate) ----------------
    P = "Head"
    olhos(c, y=4.94, x=0.26, iris=CAOS, larg=0.24, alt=0.16, neon=True)
    sobrancelhas(c, CABELO, y=5.14, x=0.26, larg=0.28)
    boca(c, "#a3464b", y=4.54, larg=0.26, alt=0.06)
    # cabelo longo caindo pelos lados e pelas costas
    c.bloco(P, (-0.7, 5.38, -0.66), (0.7, 5.74, 0.72), CABELO)
    c.bloco(P, (-0.74, 4.18, 0.14), (0.74, 5.58, 0.76), CABELO)
    c.bloco(P, (-0.68, 3.85, 0.56), (0.68, 4.42, 0.84), CABELO_CLARO)
    c.bloco(P, (0.54, 4.15, -0.68), (0.74, 5.42, 0.18), CABELO_CLARO, sim=True)   # mechas frontais
    # tiara / coroa pontiaguda escarlate característica
    c.bloco(P, (-0.72, 5.26, -0.74), (0.72, 5.4, -0.6), ESCARLATE_CLARO)
    c.bloco(P, (-0.18, 5.24, -0.78), (0.18, 5.62, -0.66), ESCARLATE_CLARO)        # pico central
    c.bloco(P, (0.28, 5.36, -0.78), (0.56, 5.88, -0.66), ESCARLATE_CLARO, sim=True)  # chifres da tiara
    c.bloco(P, (0.36, 5.84, -0.78), (0.5, 6.06, -0.66), CAOS, neon=True, sim=True)

    return c
