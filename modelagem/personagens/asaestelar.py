"""Asa Estelar, capitão voador alado (segundo Capitão — estilo Sam).

Traje tático branco, azul-marinho e vermelho com estrela no peito, óculos
táticos de visor vermelho, grandes asas mecânicas abertas nas costas com
propulsor azul e o escudo redondo tricolor no antebraço esquerdo.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, boca,
)

PELE = "#704832"
CABELO = "#181519"
BRANCO = "#eceff5"
BRANCO_ESC = "#c5cdd9"
AZUL = "#1b3a73"
AZUL_CLARO = "#2955a3"
VERMELHO = "#c4242b"
METAL = "#737d8c"
METAL_ESC = "#3f4652"
VISOR = "#ff3842"
JATO = "#6be8ff"
PRATA = "#d5dce6"


def criar():
    c = Personagem(
        id="AsaEstelar",
        nome="Asa Estelar",
        titulo="Capitão Alado",
        papel="Mobilidade",
        descricao="Cruza o céu em alta velocidade com asas de liga leve e mergulha com o escudo em impacto supersônico.",
        semente=119,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=BRANCO,
        cintura=AZUL,
        braco=BRANCO,
        antebraco=AZUL,
        mao=AZUL,
        coxa=AZUL,
        canela=AZUL,
        pe=METAL_ESC,
    )

    # ---------------- botas táticas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.4, 0.48), METAL_ESC, sim=True)
    c.bloco(P, (0.08, 0.24, -0.78), (0.92, 0.36, -0.45), VERMELHO, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), AZUL, sim=True)
    c.bloco(P, (0.16, 1.06, -0.52), (0.84, 1.36, -0.38), BRANCO, sim=True)        # joelheira branca
    c.bloco(P, (0.06, 0.56, -0.46), (0.94, 0.68, 0.46), VERMELHO, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), AZUL, sim=True)
    c.bloco(P, (0.86, 1.44, -0.2), (1.0, 2.24, 0.2), BRANCO, sim=True)

    # ---------------- cinturão ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), AZUL)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), VERMELHO)
    c.bloco(P, (-0.22, 2.52, -0.62), (0.22, 2.88, -0.54), PRATA)

    # ---------------- tronco (peitoral branco com V vermelho/azul + ASAS MECÂNICAS!) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), BRANCO)
    # painéis azuis no abdômen e V vermelho no peito
    c.bloco(P, (-0.98, 2.86, -0.63), (0.98, 3.44, -0.54), AZUL)
    c.bloco(P, (-0.98, 3.44, -0.64), (0.98, 4.28, -0.54), BRANCO)
    c.bloco(P, (0.46, 3.44, -0.66), (0.96, 4.24, -0.58), VERMELHO, sim=True)
    # estrela prateada central
    c.bloco(P, (-0.12, 3.6, -0.69), (0.12, 4.14, -0.6), AZUL_CLARO)
    c.bloco(P, (-0.26, 3.78, -0.69), (0.26, 3.96, -0.6), AZUL_CLARO)
    # mochila propulsora + GRANDES ASAS MECÂNICAS ABERTAS EM DEGRAUS!
    c.bloco(P, (-0.64, 3.06, 0.58), (0.64, 4.24, 0.94), METAL_ESC)
    c.bloco(P, (-0.34, 2.82, 0.68), (0.34, 3.12, 0.88), JATO, neon=True)          # propulsor central
    for sx in (-1, 1):
        # 4 painéis de penas metálicas abrindo para os lados e para cima (escalonados em Z sem z-fighting)
        c.bloco(P, (sx * 0.62, 3.74, 0.72), (sx * 1.68, 4.26, 0.88), METAL)
        c.bloco(P, (sx * 1.48, 3.92, 0.75), (sx * 2.62, 4.52, 0.85), BRANCO)
        c.bloco(P, (sx * 2.38, 4.14, 0.77), (sx * 3.46, 4.82, 0.83), VERMELHO)
        c.bloco(P, (sx * 1.24, 3.42, 0.78), (sx * 2.32, 3.88, 0.84), METAL)
        c.bloco(P, (sx * 2.1, 3.62, 0.79), (sx * 3.06, 4.12, 0.83), BRANCO_ESC)
        c.bloco(P, (sx * 1.6, 4.38, 0.72), (sx * 2.48, 4.54, 0.9), JATO, neon=True)  # faixa de energia na asa

    # ---------------- braços ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), BRANCO, sim=True)
    c.bloco(P, (0.98, 3.88, -0.46), (1.9, 4.36, 0.46), VERMELHO, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), AZUL, sim=True)
    c.bloco(P, (0.98, 2.34, -0.45), (1.82, 2.52, 0.45), VERMELHO, sim=True)

    # ---------------- escudo redondo no antebraço esquerdo ----------------
    P = "LeftLowerArm"
    x0, x1 = -2.06, -1.9
    cy, cz = 2.66, 0.0
    c.bloco(P, (x1, cy - 0.14, -0.22), (-1.78, cy + 0.14, 0.22), METAL_ESC)
    c.bloco(P, (x0, cy - 0.94, cz - 0.56), (x1, cy + 0.94, cz + 0.56), VERMELHO)
    c.bloco(P, (x0, cy - 0.56, cz - 0.94), (x1, cy + 0.56, cz + 0.94), VERMELHO)
    c.bloco(P, (x0, cy - 0.76, cz - 0.76), (x1, cy + 0.76, cz + 0.76), VERMELHO)
    c.bloco(P, (x0 - 0.03, cy - 0.72, cz - 0.42), (x0 + 0.02, cy + 0.72, cz + 0.42), BRANCO)
    c.bloco(P, (x0 - 0.03, cy - 0.42, cz - 0.72), (x0 + 0.02, cy + 0.42, cz + 0.72), BRANCO)
    c.bloco(P, (x0 - 0.03, cy - 0.58, cz - 0.58), (x0 + 0.02, cy + 0.58, cz + 0.58), BRANCO)
    c.bloco(P, (x0 - 0.06, cy - 0.52, cz - 0.32), (x0 - 0.01, cy + 0.52, cz + 0.32), VERMELHO)
    c.bloco(P, (x0 - 0.06, cy - 0.32, cz - 0.52), (x0 - 0.01, cy + 0.32, cz + 0.52), VERMELHO)
    c.bloco(P, (x0 - 0.09, cy - 0.32, cz - 0.32), (x0 - 0.04, cy + 0.32, cz + 0.32), AZUL_CLARO)
    c.bloco(P, (x0 - 0.13, cy - 0.2, cz - 0.07), (x0 - 0.07, cy + 0.2, cz + 0.07), PRATA)
    c.bloco(P, (x0 - 0.13, cy - 0.07, cz - 0.2), (x0 - 0.07, cy + 0.07, cz + 0.2), PRATA)

    # ---------------- cabeça (capuz branco aberto no topo + óculos táticos vermelhos + cavanhaque) ----------------
    P = "Head"
    boca(c, "#402619", y=4.54, larg=0.3, alt=0.06)
    c.bloco(P, (-0.34, 4.34, -0.7), (0.34, 4.46, -0.62), CABELO)                  # cavanhaque curto
    # capuz branco-azul envolvendo bochechas e nuca com cabelo curto no topo
    c.bloco(P, (-0.71, 4.44, -0.35), (0.71, 5.42, 0.73), BRANCO)
    c.bloco(P, (0.54, 4.44, -0.69), (0.71, 5.2, -0.3), BRANCO_ESC, sim=True)
    c.bloco(P, (-0.64, 5.44, -0.62), (0.64, 5.74, 0.66), CABELO)                  # cabelo curto
    # óculos táticos vermelhos brilhantes
    c.bloco(P, (-0.72, 4.88, -0.76), (0.72, 5.2, -0.62), METAL_ESC)
    c.bloco(P, (0.08, 4.92, -0.8), (0.62, 5.16, -0.7), VISOR, neon=True, sim=True)

    return c
