"""Olho de Rapina — arqueiro tático de alto detalhe + desgaste em 3 estágios.

Colete tático com placas roxas inclinadas, aljava cheia de flechas, punhos com
dedos segurando arco composto curvo e flecha energizada, e desgaste progressivo
que solta ombreiras, joelheiras e os óculos táticos roxos em 25% HP!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes, rosto_esculpido, marcas_de_batalha

PELE = "#e0b090"
PELE_ESC = "#c29272"
CABELO = "#4a3324"
CABELO_CLARO = "#6b4a34"
GRAFITE = "#25242e"
GRAFITE_CLARO = "#3d3b4a"
ROXO = "#632a8a"
ROXO_CLARO = "#8a42bd"
ROXO_ESC = "#3e1959"
COURO = "#473024"
PRATA = "#98a1b0"
NEON = "#c75cff"


def criar():
    c = Personagem(
        id="Rapina",
        nome="Olho de Rapina",
        titulo="Arqueiro Tático",
        papel="Dano",
        descricao="Nunca erra um disparo. Em combate pesado, perde proteções táticas e os óculos de mira.",
        semente=111,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", GRAFITE, ROXO_ESC, "#14131a", x0=0.04, x1=0.96, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), GRAFITE, sim=True)
    c.caixa(P, (0.5, 1.2, -0.5), (0.68, 0.3, 0.14), GRAFITE_CLARO, rot=(8, 0, 0), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.05, 0.56, -0.46), (0.95, 0.66, 0.46), ROXO, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), GRAFITE, sim=True)
    c.bloco(P, (0.86, 1.44, -0.22), (1.0, 2.24, 0.22), ROXO, sim=True, dano=2)
    c.bloco(P, (0.92, 1.66, -0.26), (1.06, 2.08, 0.26), COURO, dano=1)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), GRAFITE)
    c.bloco(P, (-1.05, 2.54, -0.56), (1.05, 2.86, 0.56), COURO)
    c.bloco(P, (-0.22, 2.5, -0.62), (0.22, 2.88, -0.54), PRATA)
    for x, d in ((-0.72, 1), (0.72, 2)):
        c.bloco(P, (x - 0.18, 2.38, -0.62), (x + 0.18, 2.74, -0.52), GRAFITE_CLARO, dano=d)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), GRAFITE)
    c.caixa(P, (0.48, 3.84, -0.63), (0.86, 0.66, 0.14), ROXO, rot=(5, -6, 8), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.34, 2.9, -0.64), (0.34, 3.44, -0.54), ROXO_CLARO, dano=3)
    c.caixa(P, (0.0, 3.6, -0.67), (1.82, 0.2, 0.1), GRAFITE_CLARO, rot=(0, 0, 38), dano=2)
    c.bloco(P, (0.38, 3.76, -0.72), (0.64, 4.02, -0.62), PRATA, dano=2)
    # aljava com flechas nas costas
    c.caixa(P, (-0.06, 3.66, 0.76), (0.64, 1.42, 0.36), GRAFITE_CLARO, rot=(0, 0, -14))
    for dx, dz in ((-0.2, 0.7), (0.0, 0.78), (0.18, 0.72)):
        c.bloco(P, (dx - 0.03, 4.38, dz - 0.03), (dx + 0.03, 5.02, dz + 0.03), PRATA)
        c.bloco(P, (dx - 0.07, 4.86, dz - 0.07), (dx + 0.07, 5.08, dz + 0.07), NEON, neon=True)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), PELE)
    c.caixa(P, (1.44, 4.08, 0.0), (0.94, 0.54, 0.92), ROXO, rot=(0, 0, -8), dano=1)

    P = "LeftUpperArm"
    c.bloco(P, (-1.8, 3.15, -0.4), (-1.0, 4.28, 0.4), GRAFITE)
    c.caixa(P, (-1.46, 4.12, 0.0), (0.94, 0.52, 0.94), ROXO, rot=(0, 0, 8), dano=2)

    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.37), (1.76, 3.15, 0.37), PELE)
    c.bloco(P, (1.0, 2.34, -0.42), (1.8, 2.66, 0.42), GRAFITE_CLARO, dano=2)

    P = "LeftLowerArm"
    c.bloco(P, (-1.8, 2.3, -0.4), (-1.0, 3.15, 0.4), GRAFITE_CLARO)
    c.bloco(P, (-1.84, 2.38, -0.45), (-0.98, 2.54, 0.45), ROXO_CLARO, dano=1)

    mao_fechada(c, "RightHand", 1.4, 2.3, GRAFITE_CLARO, PELE, PELE_ESC, sim=True)

    # arco composto tático inclinado (mão esquerda)
    P = "LeftHand"
    xb, yb, zb = -1.48, 2.02, -0.56
    c.bloco(P, (xb - 0.09, yb - 0.34, zb - 0.1), (xb + 0.09, yb + 0.34, zb + 0.1), GRAFITE_CLARO)
    c.bloco(P, (xb - 0.11, yb - 0.14, zb - 0.14), (xb + 0.11, yb + 0.14, zb + 0.14), ROXO_CLARO)
    c.caixa(P, (xb, yb + 0.72, zb + 0.08), (0.14, 0.82, 0.16), GRAFITE, rot=(-16, 0, 0))
    c.caixa(P, (xb, yb + 1.4, zb + 0.32), (0.12, 0.7, 0.14), ROXO_CLARO, rot=(-28, 0, 0))
    c.caixa(P, (xb, yb - 0.72, zb + 0.08), (0.14, 0.82, 0.16), GRAFITE, rot=(16, 0, 0))
    c.caixa(P, (xb, yb - 1.4, zb + 0.32), (0.12, 0.7, 0.14), ROXO_CLARO, rot=(28, 0, 0))
    c.bloco(P, (xb - 0.025, yb - 1.66, zb + 0.5), (xb + 0.025, yb + 1.66, zb + 0.56), "#dde2ec")
    c.bloco(P, (xb - 0.06, yb + 0.08, zb - 0.24), (xb + 0.06, yb + 0.22, zb - 0.1), NEON, neon=True)

    # flecha energizada na direita
    P = "RightHand"
    xa, ya = 1.4, 2.0
    c.bloco(P, (xa - 0.035, ya - 0.035, -1.65), (xa + 0.035, ya + 0.035, 0.55), PRATA)
    c.bloco(P, (xa - 0.08, ya - 0.08, -1.88), (xa + 0.08, ya + 0.08, -1.62), NEON, neon=True)
    c.bloco(P, (xa - 0.08, ya - 0.08, 0.36), (xa + 0.08, ya + 0.08, 0.58), ROXO_CLARO)

    # cabeça: rosto detalhado + óculos táticos roxos que quebram em 25% HP!
    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#3c546e", CABELO, z_frente=-0.64)
    c.bloco(P, (-0.7, 4.9, -0.7), (0.7, 5.14, 0.15), GRAFITE, dano=3)
    c.bloco(P, (0.06, 4.86, -0.74), (0.58, 5.18, -0.64), GRAFITE, sim=True, dano=3)
    c.bloco(P, (0.11, 4.91, -0.77), (0.53, 5.13, -0.7), NEON, neon=True, sim=True, dano=3)
    c.bloco(P, (-0.7, 5.4, -0.68), (0.7, 5.74, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.78, 0.14), (0.72, 5.56, 0.74), CABELO)
    c.caixa(P, (0.0, 5.84, -0.14), (0.98, 0.22, 0.86), CABELO_CLARO, rot=(10, 0, 0))

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
