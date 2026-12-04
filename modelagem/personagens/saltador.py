"""Saltador Azul, teletransportador acrobático.

Pele azul-índigo, traje clássico preto e vermelho em V com ombreiras brancas,
cabelo azul-escuro arrepiado, olhos amarelos brilhantes, orelhas pontudas,
cauda longa com ponta triangular nas costas e florete prateado na mão direita.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, boca,
)

PELE = "#21428a"
PELE_CLARA = "#2f5bb8"
CABELO = "#121a36"
PRETO = "#181820"
VERMELHO = "#bd222b"
BRANCO = "#eceef2"
OURO = "#e6b83c"
PRATA = "#cfd6e2"
OLHO = "#ffe24d"
FUMACA = "#9e3dff"


def criar():
    c = Personagem(
        id="Saltador",
        nome="Saltador Azul",
        titulo="Acrobata Dimensional",
        papel="Mobilidade",
        descricao="Desaparece numa nuvem de enxofre violeta e reaparece atrás do alvo com o florete em riste.",
        semente=118,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=PRETO,
        cintura=PRETO,
        braco=PRETO,
        antebraco=BRANCO,
        mao=BRANCO,
        coxa=PRETO,
        canela=BRANCO,
        pe=BRANCO,
    )

    # ---------------- botas brancas leves ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.36, 0.46), BRANCO, sim=True)
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.08, 0.48), PRETO, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), BRANCO, sim=True)
    c.bloco(P, (0.05, 1.08, -0.46), (0.95, 1.2, 0.46), VERMELHO, sim=True)

    # ---------------- cintura + CAUDA AZUL PONTIAGUDA ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.03), PRETO)
    c.bloco(P, (-0.36, 2.34, -0.55), (0.36, 2.86, -0.48), VERMELHO)
    # cauda articulada em degraus saindo da base das costas e subindo curvada
    c.bloco(P, (-0.09, 2.28, 0.5), (0.09, 2.46, 1.12), PELE)
    c.bloco(P, (-0.08, 2.42, 1.04), (0.08, 2.95, 1.24), PELE)
    c.bloco(P, (-0.08, 2.88, 1.18), (0.08, 3.22, 1.62), PELE_CLARA)
    # ponta triangular / seta da cauda
    c.bloco(P, (-0.22, 2.94, 1.56), (0.22, 3.2, 1.84), PELE_CLARA)
    c.bloco(P, (-0.1, 3.0, 1.82), (0.1, 3.14, 2.02), FUMACA, neon=True)

    # ---------------- tronco (peitoral vermelho em V + ombreiras brancas erguidas) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), PRETO)
    c.bloco(P, (-0.98, 3.68, -0.63), (0.98, 4.28, -0.54), VERMELHO)
    c.bloco(P, (-0.64, 3.22, -0.63), (0.64, 3.72, -0.54), VERMELHO)
    c.bloco(P, (-0.34, 2.86, -0.63), (0.34, 3.26, -0.54), VERMELHO)
    # gola em V alta vermelha e branca
    c.bloco(P, (-0.94, 4.18, 0.14), (0.94, 4.54, 0.64), VERMELHO)
    c.bloco(P, (0.7, 3.78, -0.65), (1.06, 4.38, 0.65), BRANCO, sim=True)          # faixas dos ombros

    # ---------------- braços (ombreiras pontudas brancas + luvas brancas + florete) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.03), PRETO, sim=True)
    c.bloco(P, (0.98, 3.92, -0.48), (1.98, 4.44, 0.48), VERMELHO, sim=True)       # ombreira vermelha
    c.bloco(P, (1.02, 4.38, -0.42), (2.06, 4.54, 0.42), BRANCO, sim=True)         # aba branca

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.03), BRANCO, sim=True)
    c.bloco(P, (1.0, 2.82, -0.44), (1.8, 2.94, 0.44), VERMELHO, sim=True)

    # florete de esgrimista na mão direita
    P = "RightHand"
    xs, ys = 1.4, 2.02
    c.bloco(P, (xs - 0.05, ys - 0.05, -0.46), (xs + 0.05, ys + 0.05, 0.34), PRETO)
    c.bloco(P, (xs - 0.2, ys - 0.2, -0.58), (xs + 0.2, ys + 0.2, -0.44), OURO)    # guarda de cesto
    c.bloco(P, (xs - 0.035, ys - 0.035, -2.55), (xs + 0.035, ys + 0.05, -0.56), PRATA)
    c.bloco(P, (xs - 0.025, ys - 0.025, -2.74), (xs + 0.025, ys + 0.04, -2.52), FUMACA, neon=True)

    # ---------------- cabeça (pele azul, olhos amarelos, orelhas pontudas, cabelo escuro) ----------------
    P = "Head"
    c.bloco(P, (0.14, 4.94, -0.7), (0.44, 5.1, -0.64), OLHO, neon=True, sim=True)
    boca(c, "#0e1d42", y=4.54, larg=0.34, alt=0.06)
    # orelhas pontudas élficas nas laterais
    c.bloco(P, (0.65, 4.88, -0.1), (0.94, 5.12, 0.14), PELE_CLARA, sim=True)
    c.bloco(P, (0.9, 5.02, -0.06), (1.08, 5.2, 0.1), PELE_CLARA, sim=True)
    # cabelo azul-escuro arrepiado
    c.bloco(P, (-0.7, 5.38, -0.68), (0.7, 5.76, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.72, 0.12), (0.72, 5.58, 0.74), CABELO)
    for x, y1, z0, z1 in ((-0.42, 5.96, -0.48, 0.18), (0.0, 6.02, -0.58, 0.24), (0.42, 5.94, -0.42, 0.24)):
        c.bloco(P, (x - 0.16, 5.68, z0), (x + 0.16, y1, z1), CABELO)

    return c
