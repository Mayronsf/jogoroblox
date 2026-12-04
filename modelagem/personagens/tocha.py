"""Chama Viva (Forma em Chamas) — alto detalhe + desgaste/supernova em 3 estágios.

Corpo flamejante com labaredas inclinadas, mãos abertas incandescentes e
crostas de brasa externa que rompem em 75%/50%/25% revelando o núcleo branco-solar!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta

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
        descricao="Inflama o corpo em temperaturas solares. Sob dano pesado, a crosta de brasa estilhaça expondo o núcleo solar.",
        semente=127,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", BRASA, LARANJA, "#7a1608", x0=0.04, x1=0.96, y1=0.38)
    c.bloco("RightFoot", (0.24, 0.04, 0.42), (0.76, 0.32, 0.68), SOL, neon=True, sim=True)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), LARANJA, sim=True)
    c.bloco(P, (0.14, 0.56, -0.49), (0.86, 1.18, 0.49), BRASA, sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.5, 0.96, 0.56), (0.26, 0.6, 0.14), NEON_FOGO, neon=True, rot=(-16, 0, 0), sim=True)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), LARANJA_CLARO, sim=True)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), BRASA)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), AMARELO, dano=3)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), LARANJA)
    c.bloco(P, (-0.54, 3.24, -0.6), (0.54, 4.12, -0.5), SOL, neon=True)               # núcleo solar exposto em 25%!
    c.caixa(P, (0.5, 3.74, -0.63), (0.9, 0.96, 0.12), LARANJA_CLARO, rot=(5, -6, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.36, 3.44, -0.68), (0.36, 4.14, -0.58), BRASA, dano=3)
    for dx, dy in ((-0.11, 0.11), (0.11, 0.11), (-0.11, -0.11), (0.11, -0.11)):
        c.bloco(P, (dx - 0.06, 3.79 + dy - 0.06, -0.72), (dx + 0.06, 3.79 + dy + 0.06, -0.64), SOL, neon=True)
    for x, h in ((-0.52, 4.65), (0.0, 4.92), (0.52, 4.65)):
        c.caixa(P, (x, (3.6 + h) / 2, 0.72), (0.28, h - 3.6, 0.2), NEON_FOGO, neon=True, rot=(-12, 0, 0))
        c.caixa(P, (x, h + 0.08, 0.78), (0.16, 0.36, 0.16), SOL, neon=True, rot=(-16, 0, 0))

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), LARANJA, sim=True)
    c.caixa(P, (1.42, 4.5, 0.0), (0.46, 0.42, 0.44), NEON_FOGO, neon=True, rot=(0, 0, -14), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), AMARELO, sim=True)
    c.caixa(P, (1.84, 2.76, 0.0), (0.18, 0.56, 0.24), NEON_FOGO, neon=True, rot=(0, 0, -10), sim=True)

    mao_aberta(c, "RightHand", 1.4, 2.3, AMARELO, SOL, LARANJA_CLARO, sim=True)
    c.caixa("RightHand", (1.4, 1.66, -0.26), (0.4, 0.34, 0.38), SOL, neon=True, rot=(16, 22, 12), sim=True)

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), LARANJA_CLARO)
    c.caixa(P, (0.29, 5.02, -0.69), (0.3, 0.14, 0.08), OLHO, neon=True, rot=(0, 0, 8), sim=True)
    c.bloco(P, (-0.28, 4.54, -0.7), (0.28, 4.66, -0.64), SOL, neon=True)
    c.bloco(P, (-0.66, 5.56, -0.62), (0.66, 5.88, 0.62), NEON_FOGO, neon=True)
    for x, z, h in ((-0.4, -0.2, 6.26), (0.0, -0.1, 6.48), (0.4, -0.2, 6.24), (-0.24, 0.28, 6.32), (0.26, 0.26, 6.28)):
        c.caixa(P, (x, (5.82 + h) / 2, z), (0.28, h - 5.82, 0.28), NEON_FOGO, neon=True, rot=(8, 0, 0))
        c.caixa(P, (x, h + 0.06, z + 0.04), (0.14, 0.3, 0.14), SOL, neon=True, rot=(12, 0, 0))

    return c
