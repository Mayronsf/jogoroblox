"""Autômato Solar, androide sintético de controle.

Corpo biomecânico verde-esmeralda, carmesim e dourado com placas geométricas
no peito, rosto sintético vermelho com linhas metálicas, gema solar amarela
brilhante na testa e capa dourada esvoaçante.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao,
)

CARMESIM = "#9e2432"
CARMESIM_CLARO = "#bf3444"
VERDE = "#1f664b"
VERDE_CLARO = "#2d8a67"
VERDE_ESC = "#144532"
PRATA = "#8e99a6"
OURO = "#e0b63d"
OURO_ESC = "#b08922"
GEMA = "#fff066"
OLHO = "#a6f4ff"


def criar():
    c = Personagem(
        id="Automato",
        nome="Autômato Solar",
        titulo="Mente Sintética",
        papel="Controle",
        descricao="Atravessa paredes alterando sua densidade e dispara feixes concentrados pela gema solar na testa.",
        semente=107,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=CARMESIM,
        tronco=VERDE,
        cintura=VERDE_ESC,
        braco=VERDE,
        antebraco=CARMESIM,
        mao=CARMESIM,
        coxa=VERDE,
        canela=VERDE_ESC,
        pe=CARMESIM,
    )

    # ---------------- pés e pernas sintéticas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.38, 0.46), CARMESIM, sim=True)
    c.bloco(P, (0.14, 0.24, -0.78), (0.86, 0.36, -0.45), OURO, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), VERDE, sim=True)
    c.bloco(P, (0.28, 0.5, -0.48), (0.72, 1.24, -0.4), PRATA, sim=True)
    c.bloco(P, (0.22, 1.1, -0.52), (0.78, 1.36, -0.38), CARMESIM, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), VERDE, sim=True)
    c.bloco(P, (0.86, 1.44, -0.22), (0.99, 2.24, 0.22), CARMESIM, sim=True)

    # ---------------- cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.03), VERDE_ESC)
    c.bloco(P, (-1.04, 2.58, -0.55), (1.04, 2.84, 0.55), OURO)
    c.bloco(P, (-0.24, 2.48, -0.59), (0.24, 2.86, -0.52), CARMESIM)

    # ---------------- tronco (placas geométricas + capa dourada) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), VERDE)
    # painel peitoral em V prateado + verde claro
    c.bloco(P, (-0.82, 3.45, -0.63), (0.82, 4.24, -0.54), PRATA)
    c.bloco(P, (-0.58, 3.0, -0.63), (0.58, 3.55, -0.54), VERDE_CLARO)
    c.bloco(P, (-0.16, 3.04, -0.66), (0.16, 4.18, -0.58), CARMESIM)
    c.bloco(P, (-0.28, 3.74, -0.68), (0.28, 4.02, -0.6), OURO)
    # gola e capa dourada esvoaçante
    c.bloco(P, (-1.08, 4.1, -0.62), (1.08, 4.38, 0.66), OURO)
    c.bloco(P, (-1.1, 2.95, 0.58), (1.1, 4.32, 0.7), OURO)
    c.bloco(P, (-1.18, 1.75, 0.66), (1.18, 3.06, 0.78), OURO_ESC)
    c.bloco(P, (-1.22, 0.68, 0.74), (1.22, 1.88, 0.86), OURO)
    c.bloco(P, (-0.24, 0.9, 0.84), (0.24, 4.15, 0.9), OURO_ESC)                    # linha central da capa

    # ---------------- braços ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), CARMESIM, sim=True)
    c.bloco(P, (0.98, 3.88, -0.46), (1.88, 4.36, 0.46), OURO, sim=True)           # ombro dourado
    c.bloco(P, (0.95, 3.24, -0.45), (1.85, 3.44, 0.45), VERDE, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), VERDE_CLARO, sim=True)
    c.bloco(P, (0.97, 2.34, -0.45), (1.83, 2.5, 0.45), OURO, sim=True)

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.03), CARMESIM_CLARO, sim=True)

    # ---------------- cabeça (rosto sintético carmesim + placas metálicas + gema solar) ----------------
    P = "Head"
    bloco(c, P, inflar(CABECA, 0.03), CARMESIM)
    # placas metálicas prateadas nas laterais e topo da cabeça (visual de androide)
    c.bloco(P, (0.56, 4.46, -0.35), (0.72, 5.42, 0.48), PRATA, sim=True)
    c.bloco(P, (-0.7, 5.42, -0.58), (0.7, 5.68, 0.7), VERDE)
    c.bloco(P, (-0.54, 4.42, 0.45), (0.54, 5.46, 0.72), VERDE_ESC)
    # linhas geométricas sutis no rosto
    c.bloco(P, (0.48, 4.44, -0.7), (0.58, 5.38, -0.62), PRATA, sim=True)
    # olhos brilhantes ciano-claros
    c.bloco(P, (0.14, 4.94, -0.72), (0.42, 5.08, -0.66), OLHO, neon=True, sim=True)
    c.bloco(P, (-0.22, 4.54, -0.71), (0.22, 4.6, -0.65), "#6e1520")               # boca
    # Gema Solar brilhante encravada na testa!
    c.bloco(P, (-0.16, 5.2, -0.74), (0.16, 5.5, -0.64), OURO)
    c.bloco(P, (-0.11, 5.25, -0.78), (0.11, 5.45, -0.69), GEMA, neon=True)

    return c
