"""Ás Cinético, apostador de energia cinética (dano).

Sobretudo longo marrom aberto sobre armadura preta e magenta-rosa, capacete/faixa
facial metálica emoldurando o rosto, olhos vermelhos sobre fundo negro, cabelo
castanho despenteado, bastão de aço na direita e cartas energizadas rosa-neon na esquerda.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, boca,
)

PELE = "#e0b090"
CABELO = "#5c3624"
CABELO_CLARO = "#7d4b33"
CASACO = "#7a5438"
CASACO_ESC = "#573a25"
PRETO = "#1b1a24"
MAGENTA = "#a8246e"
PRATA = "#9ca4b3"
CINETICO = "#ff4dc4"
BRILHO = "#ffd4f2"
OLHO = "#ff2b3d"


def criar():
    c = Personagem(
        id="Baralho",
        nome="Ás Cinético",
        titulo="Apostador Cinético",
        papel="Dano",
        descricao="Carrega cartas com energia explosiva e luta com bastão metálico. Sempre aposta tudo na última jogada.",
        semente=121,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=PRETO,
        cintura=PRETO,
        braco=CASACO,
        antebraco=CASACO,
        mao=PRETO,
        coxa=PRETO,
        canela=PRETO,
        pe=PRETO,
    )

    # ---------------- botas blindadas com friso azul/prata ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.4, 0.46), PRETO, sim=True)
    c.bloco(P, (0.1, 0.24, -0.78), (0.9, 0.36, -0.45), PRATA, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.04), PRETO, sim=True)
    c.bloco(P, (0.18, 0.56, -0.52), (0.82, 1.24, -0.42), PRATA, sim=True)

    P = "RightUpperLeg"
    # abas longas do sobretudo marrom acompanhando as coxas
    c.bloco(P, (0.84, 1.15, -0.48), (1.03, 2.3, 0.48), CASACO, sim=True)
    c.bloco(P, (0.12, 1.15, 0.42), (0.98, 2.3, 0.56), CASACO_ESC, sim=True)

    # ---------------- cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.03), PRETO)
    c.bloco(P, (-1.05, 2.58, -0.56), (1.05, 2.86, 0.56), CASACO_ESC)
    c.bloco(P, (-0.22, 2.52, -0.62), (0.22, 2.88, -0.54), MAGENTA)

    # ---------------- tronco (colete magenta + sobretudo marrom longo) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), CASACO)
    # peitoral magenta aparecendo no meio do sobretudo aberto
    c.bloco(P, (-0.48, 2.88, -0.64), (0.48, 4.24, -0.54), MAGENTA)
    for y in (3.12, 3.48, 3.84):
        c.bloco(P, (-0.42, y, -0.67), (0.42, y + 0.14, -0.6), PRETO)              # placas horizontais
    c.bloco(P, (0.46, 2.88, -0.66), (1.04, 4.28, -0.54), CASACO, sim=True)        # lapelas do sobretudo
    c.bloco(P, (-0.94, 4.18, 0.1), (0.94, 4.62, 0.68), CASACO_ESC)                # gola erguida
    # costas do sobretudo longo
    c.bloco(P, (-1.06, 2.5, 0.58), (1.06, 4.3, 0.7), CASACO)
    c.bloco(P, (-1.12, 1.15, 0.64), (1.12, 2.65, 0.78), CASACO_ESC)

    # ---------------- braços (mangas do sobretudo + bastão + cartas brilhantes) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), CASACO, sim=True)
    c.bloco(P, (0.98, 3.88, -0.46), (1.9, 4.36, 0.46), CASACO_ESC, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), CASACO, sim=True)
    c.bloco(P, (0.98, 2.32, -0.45), (1.82, 2.52, 0.45), PRETO, sim=True)

    P = "RightHand"
    c.bloco(P, (1.01, 1.85, -0.4), (1.79, 2.02, 0.4), PELE, sim=True)             # luvas sem dedos

    # bastão metálico longo (mão direita)
    P = "RightHand"
    xb, zb = 1.4, -0.48
    c.bloco(P, (xb - 0.06, 0.12, zb - 0.06), (xb + 0.06, 4.92, zb + 0.06), PRATA)
    for y in (0.6, 1.8, 2.3, 4.4):
        c.bloco(P, (xb - 0.08, y, zb - 0.08), (xb + 0.08, y + 0.12, zb + 0.08), PRETO)
    c.bloco(P, (xb - 0.07, 4.86, zb - 0.07), (xb + 0.07, 5.04, zb + 0.07), CINETICO, neon=True)

    # leque de 3 cartas energizadas rosa-neon na mão esquerda!
    P = "LeftHand"
    xc, yc, zc = -1.4, 2.02, -0.62
    c.bloco(P, (xc - 0.14, yc - 0.24, zc - 0.03), (xc + 0.14, yc + 0.24, zc + 0.03), CINETICO, neon=True)
    c.bloco(P, (xc - 0.34, yc - 0.16, zc - 0.07), (xc - 0.06, yc + 0.3, zc - 0.01), BRILHO, neon=True)
    c.bloco(P, (xc + 0.06, yc - 0.16, zc - 0.07), (xc + 0.34, yc + 0.3, zc - 0.01), CINETICO, neon=True)

    # ---------------- cabeça (faixa metálica no rosto + olhos vermelhos/pretos + cabelo bagunçado) ----------------
    P = "Head"
    # olhos vermelhos sobre esclera negra (visual icônico!)
    c.bloco(P, (0.12, 4.92, -0.7), (0.44, 5.1, -0.64), PRETO, sim=True, var=False)
    c.bloco(P, (0.2, 4.96, -0.72), (0.36, 5.06, -0.67), OLHO, neon=True, sim=True)
    boca(c, "#8f5946", y=4.54, larg=0.3, alt=0.06)
    # faixa/capuz metálico preto em volta do rosto (deixando olhos, nariz e cabelo livres)
    c.bloco(P, (-0.71, 4.3, -0.35), (0.71, 5.38, 0.72), PRETO)
    c.bloco(P, (0.54, 4.32, -0.69), (0.72, 5.26, -0.3), PRETO, sim=True)
    c.bloco(P, (-0.68, 4.3, -0.7), (0.68, 4.44, -0.32), PRETO)                    # queixeira
    # cabelo castanho espesso e bagunçado no topo
    c.bloco(P, (-0.68, 5.38, -0.66), (0.68, 5.78, 0.72), CABELO)
    for x, y1, z0, z1 in ((-0.46, 5.98, -0.62, 0.18), (0.0, 6.02, -0.68, 0.24), (0.44, 5.94, -0.56, 0.22)):
        c.bloco(P, (x - 0.18, 5.7, z0), (x + 0.18, y1, z1), CABELO_CLARO)

    return c
