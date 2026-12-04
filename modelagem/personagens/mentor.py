"""Mentor Mental — alto detalhe + desgaste em 3 estágios.

Paletó com lapelas inclinadas, gravata, mãos abertas conjurando ondas psi,
rosto esculpido careca com ondas telepáticas nas têmporas, e painéis dourados
da cadeira levitante traseira que soltam faíscas/placas sob dano!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, rosto_esculpido, marcas_de_batalha

PELE = "#e3b89c"
PELE_ESC = "#c79a7f"
TERNO = "#2a3547"
TERNO_CLARO = "#3d4d66"
TERNO_ESC = "#1b222e"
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
        descricao="Amplifica aliados e paralisa inimigos com ondas telepáticas.",
        semente=120,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", SAPATO, "#3d2c25", "#17100d", x0=0.04, x1=0.96, y1=0.36)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), TERNO_ESC, sim=True)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), TERNO_ESC, sim=True)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), TERNO)
    c.bloco(P, (-1.04, 2.6, -0.55), (1.04, 2.84, 0.55), SAPATO)
    c.bloco(P, (-0.18, 2.58, -0.6), (0.18, 2.86, -0.54), OURO)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), CAMISA)
    c.bloco(P, (-0.1, 2.94, -0.63), (0.1, 4.18, -0.54), GRAVATA)
    c.caixa(P, (0.68, 3.58, -0.62), (0.68, 1.36, 0.14), TERNO_CLARO, rot=(4, -6, 6), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (0.48, 3.74, -0.68), (0.76, 3.92, -0.6), OURO, dano=1)
    c.bloco(P, (-1.02, 2.9, 0.42), (1.02, 4.28, 0.6), TERNO, dano=3)
    # encosto levitante dourado (alas laterais quebram em dano=1/2, núcleo psi permanece!)
    c.bloco(P, (-1.28, 2.75, 0.72), (1.28, 3.12, 0.94), OURO, dano=3)
    c.bloco(P, (1.02, 2.82, -0.18), (1.32, 3.1, 0.94), OURO, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.06, 2.86, -0.22), (1.28, 3.04, 0.06), PSI, neon=True, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (-0.98, 3.12, 0.8), (0.98, 4.46, 0.96), OURO_ESC, dano=2)
    c.bloco(P, (-0.42, 3.4, 0.94), (0.42, 4.16, 1.04), PSI, neon=True)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), CAMISA, sim=True)
    c.bloco(P, (1.0, 3.2, -0.43), (1.82, 4.3, 0.43), TERNO, sim=True, dano=3, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), TERNO, sim=True)
    c.bloco(P, (1.02, 2.32, -0.43), (1.78, 2.46, 0.43), CAMISA, sim=True)

    mao_aberta(c, "RightHand", 1.4, 2.3, PELE, "#f2ccb3", PELE_ESC, sim=True)
    for parte, xm in (("RightHand", 1.4), ("LeftHand", -1.4)):
        c.caixa(parte, (xm, 1.68, -0.32), (0.38, 0.28, 0.36), PSI, neon=True, rot=(14, 20, 12))

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#2a67a8", "#4d382c", cor_boca="#9e6954", z_frente=-0.64)
    c.caixa(P, (0.81, 5.1, -0.08), (0.1, 0.32, 0.32), PSI, neon=True, rot=(0, 14, 0), sim=True)
    c.caixa(P, (0.96, 5.1, -0.08), (0.08, 0.52, 0.52), BRILHO, neon=True, rot=(0, 14, 0), sim=True)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
