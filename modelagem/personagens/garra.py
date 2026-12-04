"""Garra Selvagem, lutador corpo a corpo feroz.

Traje clássico amarelo-ouro e azul-marinho com listras negras nas laterais,
máscara pontiaguda preta com abas longas viradas para cima e olhos brancos,
braços musculosos à mostra e 3 garras de metal saindo de cada punho.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, boca,
)

PELE = "#d9a27e"
AMARELO = "#e6b822"
AMARELO_ESC = "#b88e14"
AZUL = "#1d3d78"
AZUL_ESC = "#132952"
PRETO = "#181820"
VERMELHO = "#b52424"
GARRA = "#d4dce8"
GARRA_BRILHO = "#f2f7ff"
OLHO = "#f2f6ff"


def criar():
    c = Personagem(
        id="Garra",
        nome="Garra Selvagem",
        titulo="Fera Indestrutível",
        papel="Dano",
        descricao="Regenera ferimentos em segundos e corta até aço cósmico com as três garras retráteis em cada punho.",
        escala=0.96,
        semente=114,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=AMARELO,
        cintura=AZUL,
        braco=PELE,
        antebraco=PELE,
        mao=AZUL,
        coxa=AMARELO,
        canela=AZUL,
        pe=AZUL_ESC,
    )

    # ---------------- botas azuis com abas laterais ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.4, 0.46), AZUL_ESC, sim=True)
    c.bloco(P, (0.04, 0.0, -0.78), (0.96, 0.08, 0.48), PRETO, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.04), AZUL, sim=True)
    c.bloco(P, (0.04, 1.06, -0.47), (0.96, 1.24, 0.47), PRETO, sim=True)          # borda da bota
    c.bloco(P, (0.92, 1.02, -0.18), (1.04, 1.38, 0.18), AZUL, sim=True)           # ponta lateral

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), AMARELO, sim=True)
    for y in (1.52, 1.84, 2.14):
        c.bloco(P, (0.76, y, -0.5), (1.0, y + 0.12, 0.5), PRETO, sim=True)        # listras nas coxas

    # ---------------- cintura (cinto vermelho com fivela X) ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), AZUL)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), VERMELHO)
    c.bloco(P, (-0.24, 2.52, -0.63), (0.24, 2.9, -0.55), PRETO)                   # fivela
    c.bloco(P, (-0.16, 2.6, -0.66), (0.16, 2.82, -0.6), AMARELO)

    # ---------------- tronco (traje amarelo com listras pretas de tigre + ombreiras azuis) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), AMARELO)
    # 3 listras negras apontando para o centro nas laterais do peito
    for y, dx in ((3.06, 0.52), (3.44, 0.44), (3.82, 0.36)):
        c.bloco(P, (dx, y, -0.64), (1.05, y + 0.14, 0.64), PRETO, sim=True)
    c.bloco(P, (-0.86, 4.18, -0.63), (0.86, 4.38, 0.63), AZUL)                    # gola

    # ---------------- braços (bíceps à mostra + ombreiras azuis + 3 garras em cada punho!) ----------------
    P = "RightUpperArm"
    c.bloco(P, (0.96, 3.88, -0.48), (1.92, 4.4, 0.48), AZUL, sim=True)            # ombreira azul
    c.bloco(P, (1.0, 3.82, -0.5), (1.94, 3.9, 0.5), PRETO, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.0, 2.3, -0.42), (1.8, 2.56, 0.42), AZUL, sim=True)              # punho da luva
    c.bloco(P, (0.98, 2.52, -0.44), (1.82, 2.62, 0.44), PRETO, sim=True)

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.04), AZUL, sim=True)
    # base metálica nos nós dos dedos + 3 garras longas saindo para frente (-Z) em ambas as mãos!
    c.bloco(P, (1.06, 1.98, -0.46), (1.74, 2.18, -0.36), "#6f7785", sim=True)
    for dx in (-0.22, 0.0, 0.22):
        xg = 1.4 + dx
        c.bloco(P, (xg - 0.035, 2.02, -1.62), (xg + 0.035, 2.14, -0.44), GARRA, sim=True)
        c.bloco(P, (xg - 0.025, 2.04, -1.78), (xg + 0.025, 2.12, -1.58), GARRA_BRILHO, neon=True, sim=True)

    # ---------------- cabeça (máscara amarela com abas negras pontudas e olhos brancos) ----------------
    P = "Head"
    boca(c, "#7d4a36", y=4.52, larg=0.36, alt=0.07)
    # calota amarela da máscara
    c.bloco(P, (-0.7, 4.92, -0.7), (0.7, 5.7, 0.72), AMARELO)
    c.bloco(P, (-0.72, 4.44, 0.02), (0.72, 5.56, 0.74), AMARELO_ESC)
    # máscara preta em volta dos olhos e duas abas grandes erguidas nas laterais!
    c.bloco(P, (0.06, 4.86, -0.74), (0.72, 5.26, -0.58), PRETO, sim=True)
    c.bloco(P, (0.14, 4.94, -0.76), (0.48, 5.14, -0.68), OLHO, neon=True, sim=True)
    # abas pontiagudas icônicas subindo e abrindo para fora
    c.bloco(P, (0.64, 5.1, -0.66), (0.86, 5.58, -0.1), PRETO, sim=True)
    c.bloco(P, (0.74, 5.52, -0.52), (0.98, 5.96, 0.14), PRETO, sim=True)
    c.bloco(P, (0.84, 5.9, -0.32), (1.06, 6.24, 0.34), PRETO, sim=True)

    return c
