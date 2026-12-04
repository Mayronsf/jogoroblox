"""Olho de Rapina, arqueiro tático de dano.

Traje tático preto-grafite com painéis roxos, aljava cheia de flechas atravessada
nas costas, protetor de antebraço, óculos táticos roxos, arco composto na mão
esquerda e flecha de ponta energizada na mão direita.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, sobrancelhas, boca,
)

PELE = "#e0b090"
CABELO = "#4a3324"
CABELO_CLARO = "#664733"
GRAFITE = "#25242e"
GRAFITE_CLARO = "#3d3b4a"
ROXO = "#632a8a"
ROXO_CLARO = "#843db5"
ROXO_ESC = "#3e1959"
COURO = "#473024"
PRATA = "#8c94a3"
NEON = "#c75cff"


def criar():
    c = Personagem(
        id="Rapina",
        nome="Olho de Rapina",
        titulo="Arqueiro Tático",
        papel="Dano",
        descricao="Nunca erra um disparo. Alterna entre flechas perfurantes, elétricas e explosivas a longa distância.",
        semente=111,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=GRAFITE,
        cintura=GRAFITE,
        braco=None,
        antebraco=None,
        mao=GRAFITE_CLARO,
        coxa=GRAFITE,
        canela=GRAFITE,
        pe=GRAFITE,
    )

    # ---------------- botas táticas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.38, 0.46), "#1b1a22", sim=True)
    c.bloco(P, (0.08, 0.24, -0.78), (0.92, 0.36, -0.45), ROXO_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), GRAFITE, sim=True)
    c.bloco(P, (0.16, 1.06, -0.52), (0.84, 1.36, -0.38), GRAFITE_CLARO, sim=True)  # joelheira
    c.bloco(P, (0.05, 0.56, -0.46), (0.95, 0.66, 0.46), ROXO, sim=True)            # faixa na bota

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), GRAFITE, sim=True)
    c.bloco(P, (0.86, 1.44, -0.22), (1.0, 2.24, 0.22), ROXO, sim=True)             # faixa lateral roxa
    c.bloco(P, (0.92, 1.66, -0.26), (1.06, 2.08, 0.26), COURO)                     # bolsa na coxa direita

    # ---------------- cinto tático ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.05, 2.54, -0.56), (1.05, 2.86, 0.56), COURO)
    c.bloco(P, (-0.22, 2.5, -0.62), (0.22, 2.88, -0.54), PRATA)
    c.bloco(P, (-0.1, 2.6, -0.64), (0.1, 2.78, -0.59), ROXO_CLARO)
    for x in (-0.72, 0.72):
        c.bloco(P, (x - 0.18, 2.38, -0.62), (x + 0.18, 2.74, -0.52), GRAFITE_CLARO)

    # ---------------- tronco (colete tático com V roxo + aljava de flechas nas costas) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), GRAFITE)
    # painéis roxos em V marcantes no peito
    c.bloco(P, (-0.98, 3.68, -0.64), (0.98, 4.28, -0.54), ROXO)
    c.bloco(P, (-0.64, 3.22, -0.64), (0.64, 3.72, -0.54), ROXO)
    c.bloco(P, (-0.34, 2.9, -0.64), (0.34, 3.26, -0.54), ROXO_CLARO)
    # correia diagonal da aljava atravessando o peito
    for i in range(6):
        t = i / 5.0
        x = -0.78 + t * 1.56
        y = 3.0 + t * 1.18
        c.bloco(P, (x - 0.16, y - 0.1, -0.68), (x + 0.16, y + 0.1, -0.56), GRAFITE_CLARO)
    c.bloco(P, (0.38, 3.76, -0.72), (0.64, 4.02, -0.62), PRATA)                    # fivela da alça
    # aljava tática cheia de flechas nas costas (inclinada em degraus)
    c.bloco(P, (-0.38, 2.95, 0.58), (0.26, 4.38, 0.94), GRAFITE_CLARO)
    c.bloco(P, (-0.42, 3.12, 0.6), (0.3, 3.3, 0.98), ROXO)
    c.bloco(P, (-0.42, 4.08, 0.6), (0.3, 4.26, 0.98), ROXO)
    # hastes e penas das flechas saindo acima do ombro direito
    for dx, dz in ((-0.2, 0.7), (0.0, 0.78), (0.18, 0.72), (-0.08, 0.86)):
        c.bloco(P, (dx - 0.03, 4.38, dz - 0.03), (dx + 0.03, 5.02, dz + 0.03), PRATA)
        c.bloco(P, (dx - 0.07, 4.86, dz - 0.07), (dx + 0.07, 5.08, dz + 0.07), NEON, neon=True)

    # ---------------- braços (assimétricos: manga comprida na esquerda, braço direito à mostra) ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 3.82, 0.38), PELE)                      # bíceps à mostra
    c.bloco(P, (0.98, 3.78, -0.44), (1.84, 4.34, 0.44), ROXO)                      # manga curta direita

    P = "LeftUpperArm"
    c.bloco(P, (-1.8, 3.15, -0.41), (-1.0, 4.3, 0.41), GRAFITE)                    # manga comprida esquerda
    c.bloco(P, (-1.88, 3.84, -0.46), (-0.98, 4.36, 0.46), ROXO)                    # ombreira do arco

    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.37), (1.76, 3.15, 0.37), PELE)
    c.bloco(P, (1.0, 2.34, -0.42), (1.8, 2.66, 0.42), GRAFITE_CLARO)               # protetor de pulso

    P = "LeftLowerArm"
    c.bloco(P, (-1.8, 2.3, -0.41), (-1.0, 3.15, 0.41), GRAFITE_CLARO)              # braçal protetor do arco
    c.bloco(P, (-1.84, 2.38, -0.45), (-0.98, 2.54, 0.45), ROXO_CLARO)

    P = "RightHand"
    c.bloco(P, (1.01, 1.85, -0.4), (1.79, 2.02, 0.4), PELE, sim=True)              # luvas sem dedos

    # ---------------- arco composto tático (mão esquerda) ----------------
    P = "LeftHand"
    xb, yb, zb = -1.48, 2.02, -0.56
    # empunhadura central
    c.bloco(P, (xb - 0.09, yb - 0.34, zb - 0.1), (xb + 0.09, yb + 0.34, zb + 0.1), GRAFITE_CLARO)
    c.bloco(P, (xb - 0.11, yb - 0.14, zb - 0.14), (xb + 0.11, yb + 0.14, zb + 0.14), ROXO_CLARO)
    # hastes recurvas superior e inferior (mais encorpadas e bem visíveis de frente)
    c.bloco(P, (xb - 0.08, yb + 0.34, zb - 0.06), (xb + 0.08, yb + 1.06, zb + 0.16), GRAFITE)
    c.bloco(P, (xb - 0.07, yb + 1.04, zb + 0.12), (xb + 0.07, yb + 1.62, zb + 0.38), ROXO_CLARO)
    c.bloco(P, (xb - 0.07, yb + 1.56, zb + 0.32), (xb + 0.07, yb + 1.84, zb + 0.62), PRATA)
    c.bloco(P, (xb - 0.08, yb - 1.06, zb - 0.06), (xb + 0.08, yb - 0.34, zb + 0.16), GRAFITE)
    c.bloco(P, (xb - 0.07, yb - 1.62, zb + 0.12), (xb + 0.07, yb - 1.04, zb + 0.38), ROXO_CLARO)
    c.bloco(P, (xb - 0.07, yb - 1.84, zb + 0.32), (xb + 0.07, yb - 1.56, zb + 0.62), PRATA)
    # corda esticada e mira neon
    c.bloco(P, (xb - 0.025, yb - 1.74, zb + 0.54), (xb + 0.025, yb + 1.74, zb + 0.6), "#dde2ec")
    c.bloco(P, (xb - 0.06, yb + 0.08, zb - 0.24), (xb + 0.06, yb + 0.22, zb - 0.1), NEON, neon=True)

    # ---------------- flecha energizada na mão direita ----------------
    P = "RightHand"
    xa, ya = 1.4, 2.02
    c.bloco(P, (xa - 0.035, ya - 0.035, -1.65), (xa + 0.035, ya + 0.035, 0.55), PRATA)
    c.bloco(P, (xa - 0.08, ya - 0.08, -1.88), (xa + 0.08, ya + 0.08, -1.62), NEON, neon=True)   # ponta
    c.bloco(P, (xa - 0.08, ya - 0.08, 0.36), (xa + 0.08, ya + 0.08, 0.58), ROXO_CLARO)           # penas

    # ---------------- cabeça (óculos táticos roxos + cabelo espetado) ----------------
    P = "Head"
    # óculos táticos escuros com lentes roxas brilhantes
    c.bloco(P, (-0.7, 4.9, -0.7), (0.7, 5.14, 0.15), GRAFITE)                     # haste lateral
    c.bloco(P, (0.06, 4.86, -0.74), (0.58, 5.18, -0.64), GRAFITE, sim=True)
    c.bloco(P, (0.11, 4.91, -0.77), (0.53, 5.13, -0.7), NEON, neon=True, sim=True)
    c.bloco(P, (-0.08, 4.96, -0.74), (0.08, 5.1, -0.66), GRAFITE_CLARO)           # ponte
    sobrancelhas(c, CABELO, y=5.24, x=0.3, larg=0.3)
    boca(c, "#8c5743", y=4.58, larg=0.3, alt=0.06)
    # cabelo castanho curto e espetado no topo
    c.bloco(P, (-0.7, 5.4, -0.68), (0.7, 5.74, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.78, 0.14), (0.72, 5.56, 0.74), CABELO)
    c.bloco(P, (0.58, 4.94, -0.32), (0.72, 5.44, 0.2), CABELO, sim=True)
    for x, y1, z0, z1 in ((-0.38, 5.92, -0.45, 0.18), (0.02, 6.0, -0.58, 0.26), (0.4, 5.9, -0.35, 0.28)):
        c.bloco(P, (x - 0.16, 5.66, z0), (x + 0.16, y1, z1), CABELO_CLARO)

    return c
