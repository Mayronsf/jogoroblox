"""Mentor Mental, telepata supremo (suporte/controle).

Terno clássico azul-petróleo/cinza com gravata azul e broche dourado, cabeça
careca expressiva e um aro/amplificador telepático dourado com ondas psíquicas
ciano flutuando atrás dos ombros e da cabeça (100% compatível com rig R15).
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, sobrancelhas, boca,
)

PELE = "#e3b89c"
TERNO = "#2a3547"
TERNO_CLARO = "#3b4a63"
TERNO_ESC = "#1c2430"
CAMISA = "#ebeef2"
GRAVATA = "#1e4b8a"
OURO = "#e0b341"
OURO_ESC = "#9e7822"
SAPATO = "#2b1f1a"
PSI = "#5ce6ff"
BRILHO = "#e0fbff"


def criar():
    c = Personagem(
        id="Mentor",
        nome="Mentor Mental",
        titulo="Mente Suprema",
        papel="Suporte",
        descricao="Amplifica aliados e paralisa inimigos à distância com ondas telepáticas impossíveis de bloquear.",
        semente=120,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=TERNO,
        cintura=TERNO,
        braco=TERNO,
        antebraco=TERNO,
        mao=PELE,
        coxa=TERNO_ESC,
        canela=TERNO_ESC,
        pe=SAPATO,
    )

    # ---------------- sapatos e calça social ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.36, 0.46), SAPATO, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), TERNO_ESC, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), TERNO_ESC, sim=True)

    # ---------------- cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.03), TERNO)
    c.bloco(P, (-1.04, 2.6, -0.55), (1.04, 2.84, 0.55), SAPATO)
    c.bloco(P, (-0.18, 2.58, -0.6), (0.18, 2.86, -0.54), OURO)

    # ---------------- tronco (paletó clássico + camisa + gravata + encosto levitante dourado!) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), TERNO)
    # camisa branca e gravata azul no centro do paletó
    c.bloco(P, (-0.36, 3.05, -0.62), (0.36, 4.28, -0.54), CAMISA)
    c.bloco(P, (-0.1, 2.94, -0.65), (0.1, 4.18, -0.58), GRAVATA)
    c.bloco(P, (0.34, 2.9, -0.64), (1.0, 4.26, -0.54), TERNO_CLARO, sim=True)     # lapelas
    c.bloco(P, (0.48, 3.74, -0.67), (0.76, 3.92, -0.6), OURO)                     # broche dourado
    # arco dorsal dourado levitante (remete à poltrona flutuante sem travar as pernas R15!)
    c.bloco(P, (-1.28, 2.75, 0.72), (1.28, 3.12, 0.94), OURO)                     # base traseira
    c.bloco(P, (1.02, 2.82, -0.18), (1.32, 3.1, 0.94), OURO, sim=True)            # apoios laterais
    c.bloco(P, (1.06, 2.86, -0.22), (1.28, 3.04, 0.06), PSI, neon=True, sim=True)
    c.bloco(P, (-0.98, 3.12, 0.8), (0.98, 4.46, 0.96), OURO_ESC)                  # encosto fino
    c.bloco(P, (-0.42, 3.4, 0.94), (0.42, 4.16, 1.04), PSI, neon=True)            # núcleo psíquico

    # ---------------- braços (punhos de camisa branca + anéis telepáticos) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), TERNO, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), TERNO, sim=True)
    c.bloco(P, (1.02, 2.32, -0.43), (1.78, 2.46, 0.43), CAMISA, sim=True)         # punho branco

    # ondas psíquicas ciano envolvendo as mãos
    for parte, xm in (("RightHand", 1.4), ("LeftHand", -1.4)):
        c.bloco(parte, (xm - 0.24, 1.66, -0.46), (xm + 0.24, 1.98, -0.02), PSI, neon=True)

    # ---------------- cabeça (careca expressiva + arco amplificador telepático brilhante) ----------------
    P = "Head"
    olhos(c, y=4.98, x=0.26, iris="#2a67a8", larg=0.22, alt=0.14)
    sobrancelhas(c, "#4d382c", y=5.16, x=0.26, larg=0.28)
    boca(c, "#9e6954", y=4.54, larg=0.28, alt=0.06)
    # ondas telepáticas flutuando ao lado das têmporas!
    c.bloco(P, (0.76, 4.94, -0.24), (0.86, 5.26, 0.08), PSI, neon=True, sim=True)
    c.bloco(P, (0.92, 4.84, -0.34), (1.0, 5.36, 0.18), BRILHO, neon=True, sim=True)

    return c
