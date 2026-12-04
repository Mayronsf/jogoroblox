"""Fúria Esmeralda — colosso musculoso de alto detalhe + fúria/rasgos em 3 estágios (1,45x).

Músculos angulados em relevo, punhos descomunais com dedos articulados, pés
descalços com dedos, e conforme perde vida (75% -> 50% -> 25%) a bermuda roxa
rasga ainda mais e o corpo vai se enchendo de cortes e ferimentos.
"""

from voxel import Personagem
from personagens._detalhes import mao_fechada, marcas_de_batalha

VERDE = "#4b963b"
VERDE_CLARO = "#64bd50"
VERDE_ESC = "#326b26"
VERDE_SOMBRA = "#224a19"
ROXO = "#5a2b78"
ROXO_ESC = "#3b1b52"
ROXO_CLARO = "#783ca1"
CABELO = "#17171c"
CABELO_CLARO = "#282833"
OLHO = "#b5ff4d"
GAMA = "#8cff3b"
DENTE = "#ede9dc"


def criar():
    c = Personagem(
        id="Furia",
        nome="Fúria Esmeralda",
        titulo="Colosso Indomável",
        papel="Tanque",
        descricao="Quanto mais apanha, mais furioso fica. Conforme perde vida, a bermuda rasga e o corpo se enche de ferimentos, mas ele não para.",
        escala=1.45,
        semente=112,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.92, pescoco=4.42,
        ombro=(1.7, 4.05), cotovelo=(1.76, 3.12), pulso=(1.76, 2.24),
        quadril=(0.6, 2.34), joelho=(0.6, 1.36), tornozelo=(0.6, 0.44),
    )

    P = "RightFoot"
    c.bloco(P, (0.06, 0.0, -0.82), (1.14, 0.46, 0.54), VERDE, sim=True)
    for dx in (0.14, 0.42, 0.7, 0.94):
        c.bloco(P, (dx - 0.08, 0.0, -0.92), (dx + 0.08, 0.24, -0.78), VERDE_CLARO, sim=True)
    c.bloco(P, (0.08, 0.0, -0.84), (1.12, 0.07, 0.54), VERDE_SOMBRA, sim=True)

    P = "RightLowerLeg"
    c.bloco(P, (0.12, 0.42, -0.5), (1.08, 1.38, 0.5), VERDE, sim=True)
    c.caixa(P, (0.6, 0.88, 0.48), (0.8, 0.72, 0.16), VERDE_CLARO, rot=(-8, 0, 0), sim=True)
    c.caixa(P, (0.6, 1.28, -0.52), (0.72, 0.34, 0.16), VERDE_ESC, rot=(8, 0, 0), sim=True)

    # coxas + bermuda roxa que vai rasgando em 75% -> 50% -> 25%!
    P = "RightUpperLeg"
    c.bloco(P, (0.08, 1.34, -0.52), (1.12, 2.34, 0.52), VERDE, sim=True)
    c.bloco(P, (0.05, 1.88, -0.57), (1.15, 2.36, 0.57), ROXO, sim=True)               # base da bermuda
    c.bloco(P, (0.05, 1.62, -0.57), (1.15, 1.9, 0.57), ROXO, sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.26, 1.54, -0.52), (0.34, 0.28, 0.14), ROXO_ESC, rot=(0, 0, 12), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (0.86, 1.56, -0.52), (0.42, 0.24, 0.14), ROXO_CLARO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.26, 1.45, 0.44), (0.86, 1.66, 0.58), ROXO_ESC, sim=True, dano=1)

    P = "LowerTorso"
    c.bloco(P, (-1.2, 2.28, -0.62), (1.2, 2.94, 0.62), ROXO)
    c.bloco(P, (-1.22, 2.74, -0.64), (1.22, 2.94, 0.64), ROXO_ESC, dano=3)
    c.bloco(P, (-0.36, 2.66, -0.66), (0.36, 2.96, -0.58), ROXO_CLARO, dano=2)

    # tronco musculoso (os músculos ficam; o dano vira ferimento)
    P = "UpperTorso"
    c.bloco(P, (-1.28, 2.92, -0.68), (1.28, 4.46, 0.68), VERDE)
    c.bloco(P, (-1.08, 4.42, -0.32), (1.08, 4.78, 0.68), VERDE_ESC)
    c.bloco(P, (-0.82, 4.72, -0.1), (0.82, 4.92, 0.58), VERDE)
    # peitoral em relevo
    c.caixa(P, (0.66, 4.02, -0.78), (1.14, 0.72, 0.16), VERDE_CLARO, rot=(6, -6, 0), sim=True)
    for y in (3.02, 3.32):
        c.bloco(P, (0.08, y, -0.76), (0.56, y + 0.22, -0.64), VERDE_CLARO, sim=True)
        c.bloco(P, (0.64, y, -0.74), (1.14, y + 0.22, -0.62), VERDE_ESC, sim=True)
    c.caixa(P, (0.66, 3.96, 0.74), (1.06, 0.82, 0.16), VERDE_CLARO, rot=(-6, 6, 0), sim=True)
    c.bloco(P, (-0.12, 3.05, 0.66), (0.12, 4.35, 0.74), VERDE_SOMBRA)

    P = "RightUpperArm"
    c.bloco(P, (1.26, 3.12, -0.52), (2.22, 4.32, 0.52), VERDE, sim=True)
    c.caixa(P, (1.8, 4.2, 0.0), (1.14, 0.74, 1.2), VERDE_CLARO, rot=(0, 0, -8), sim=True)
    c.bloco(P, (2.2, 3.36, -0.22), (2.32, 4.02, 0.22), VERDE_CLARO, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.24, 2.24, -0.54), (2.26, 3.2, 0.54), VERDE, sim=True)
    c.caixa(P, (1.76, 2.72, -0.56), (0.78, 0.66, 0.12), VERDE_CLARO, rot=(4, 0, 0), sim=True)

    mao_fechada(c, "RightHand", 1.76, 2.26, VERDE, VERDE_CLARO, VERDE_ESC, sim=True, escala_x=1.45)

    P = "Head"
    c.bloco(P, (-0.64, 4.4, -0.66), (0.64, 5.58, 0.64), VERDE)
    c.bloco(P, (-0.66, 4.4, -0.7), (0.66, 4.84, -0.5), VERDE_CLARO)
    c.caixa(P, (0.32, 5.24, -0.72), (0.58, 0.2, 0.14), VERDE_ESC, rot=(0, 0, 10), sim=True)
    c.caixa(P, (0.32, 5.24, -0.76), (0.44, 0.12, 0.08), CABELO, rot=(0, 0, 10), sim=True)
    c.bloco(P, (0.14, 4.96, -0.72), (0.44, 5.12, -0.64), "#10240b", sim=True, var=False)
    c.bloco(P, (0.18, 4.99, -0.74), (0.4, 5.09, -0.67), OLHO, neon=True, sim=True)
    c.bloco(P, (-0.42, 4.5, -0.74), (0.42, 4.7, -0.66), VERDE_SOMBRA)
    c.bloco(P, (-0.36, 4.54, -0.76), (0.36, 4.66, -0.7), DENTE, var=False)
    c.bloco(P, (-0.7, 5.4, -0.68), (0.7, 5.8, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.64, 0.08), (0.72, 5.6, 0.74), CABELO)
    c.bloco(P, (0.58, 4.88, -0.34), (0.72, 5.44, 0.16), CABELO, sim=True)
    for x, y1, z0, z1 in ((-0.46, 5.96, -0.58, 0.16), (0.0, 6.02, -0.66, 0.24), (0.44, 5.94, -0.52, 0.22)):
        c.caixa(P, (x, (5.7 + y1) / 2, (z0 + z1) / 2), (0.38, y1 - 5.7, z1 - z0), CABELO_CLARO, rot=(10, 0, 0))

    # ferimentos, cortes e arranhões vão aparecendo em 75% / 50% / 25%
    marcas_de_batalha(c, (VERDE, VERDE_CLARO, VERDE_ESC, VERDE_SOMBRA), extra=True)
    return c
