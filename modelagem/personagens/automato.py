"""Autômato Solar — androide sintético de alto detalhe + quebra em 3 estágios.

Placas geométricas anguladas verde, carmesim e prata, mãos abertas articuladas,
capa dourada inclinada que rasga com dano, e painéis externos que quebram em
75%/50%/25% HP revelando circuitos solares luminosos sob o corpo sintético!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, pinstripes

CARMESIM = "#9e2432"
CARMESIM_CLARO = "#c43446"
CARMESIM_ESC = "#69141f"
VERDE = "#1f664b"
VERDE_CLARO = "#2e916b"
VERDE_ESC = "#134230"
PRATA = "#8e99a6"
PRATA_CLARO = "#bac5d4"
OURO = "#e0b63d"
OURO_ESC = "#ad8520"
GEMA = "#fff066"
OLHO = "#a6f4ff"
CIRCUITO = "#ffca47"


def criar():
    c = Personagem(
        id="Automato",
        nome="Autômato Solar",
        titulo="Mente Sintética",
        papel="Controle",
        descricao="Altera sua densidade e dispara feixes pela gema solar. Ao sofrer dano, placas sintéticas se soltam revelando energia dourada interna.",
        semente=107,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", CARMESIM_ESC, CARMESIM_CLARO, "#380d14", OURO, x0=0.04, x1=0.96, y1=0.38,
                   dano_placa=2, dano_placa_sim=3)

    P = "RightLowerLeg"
    c.bloco(P, (0.1, 0.4, -0.42), (0.9, 1.32, 0.42), VERDE_ESC, sim=True)
    c.caixa(P, (0.5, 0.84, -0.47), (0.56, 0.72, 0.12), PRATA, rot=(5, 0, 0), sim=True, dano=2, dano_sim=1)
    c.caixa(P, (0.5, 1.24, -0.52), (0.62, 0.3, 0.14), CARMESIM, rot=(8, 0, 0), sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), VERDE, sim=True)
    c.caixa(P, (0.94, 1.82, 0.0), (0.12, 0.74, 0.44), CARMESIM, rot=(0, 0, -4), sim=True, dano=1, dano_sim=2)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), VERDE_ESC)
    c.caixa(P, (0.34, 2.66, -0.57), (0.76, 0.16, 0.1), OURO, rot=(0, 0, 16), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.22, 2.5, -0.6), (0.22, 2.84, -0.52), CARMESIM)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), VERDE_ESC)
    c.bloco(P, (-0.42, 3.36, -0.59), (0.42, 3.92, -0.5), CIRCUITO, neon=True)         # circuito interno
    c.bloco(P, (-1.04, 2.9, -0.58), (1.04, 4.28, 0.58), VERDE, dano=3)
    # placas geométricas em V no peito
    c.caixa(P, (0.48, 3.84, -0.64), (0.76, 0.66, 0.14), PRATA, rot=(6, -6, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.0, 3.6, -0.68), (0.28, 1.06, 0.1), CARMESIM, dano=3)
    c.caixa(P, (0.0, 3.88, -0.71), (0.48, 0.24, 0.1), OURO, rot=(0, 0, 45), dano=2)
    # capa dourada escalonada inclinada
    c.bloco(P, (-1.08, 4.1, -0.62), (1.08, 4.38, 0.66), OURO)
    c.caixa(P, (0.0, 3.62, 0.72), (2.22, 1.44, 0.14), OURO, rot=(8, 0, 0), dano=3)
    c.caixa(P, (0.0, 2.34, 0.86), (2.34, 1.4, 0.14), OURO_ESC, rot=(10, 0, 0), dano=2)
    c.caixa(P, (0.0, 1.12, 0.98), (2.44, 1.32, 0.14), OURO, rot=(12, 0, 0), dano=1)

    P = "RightUpperArm"
    c.bloco(P, (1.04, 3.15, -0.38), (1.78, 4.28, 0.38), CARMESIM, sim=True)
    c.caixa(P, (1.44, 4.14, 0.0), (0.96, 0.48, 0.96), OURO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.97, 3.24, -0.44), (1.83, 3.44, 0.44), VERDE, sim=True, dano=2, dano_sim=3)

    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.38), (1.76, 3.15, 0.38), VERDE_ESC, sim=True)
    c.bloco(P, (1.0, 2.34, -0.43), (1.8, 3.1, 0.43), VERDE_CLARO, sim=True, dano=3, dano_sim=2)
    c.bloco(P, (0.97, 2.34, -0.46), (1.83, 2.5, 0.46), OURO, sim=True, dano=2, dano_sim=1)
    pinstripes(c, P, 1.82, 2.74, -0.18, 3, (0.0, 0.0, 0.18), (0.06, 0.42, 0.06), PRATA_CLARO,
               dano=1, dano_sim=2)

    mao_aberta(c, "RightHand", 1.4, 2.3, CARMESIM, CARMESIM_CLARO, CARMESIM_ESC, sim=True)

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), CARMESIM)
    c.bloco(P, (0.56, 4.46, -0.35), (0.72, 5.42, 0.48), PRATA, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.7, 5.42, -0.58), (0.7, 5.68, 0.7), VERDE, dano=3)
    c.bloco(P, (-0.54, 4.42, 0.45), (0.54, 5.46, 0.72), VERDE_ESC)
    c.bloco(P, (0.48, 4.44, -0.7), (0.58, 5.38, -0.62), PRATA_CLARO, sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.28, 5.01, -0.69), (0.28, 0.12, 0.06), OLHO, neon=True, rot=(0, 0, 6), sim=True)
    c.bloco(P, (-0.22, 4.54, -0.7), (0.22, 4.6, -0.64), CARMESIM_ESC)
    c.caixa(P, (0.0, 5.34, -0.7), (0.28, 0.28, 0.12), OURO, rot=(0, 0, 45))
    c.caixa(P, (0.0, 5.34, -0.75), (0.18, 0.18, 0.08), GEMA, neon=True, rot=(0, 0, 45))

    return c
