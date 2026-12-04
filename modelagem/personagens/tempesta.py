"""Dama dos Ventos — alto detalhe + desgaste em 3 estágios.

Capa branca alada inclinada em camadas que rasgam com dano, ombreiras douradas,
mãos abertas com dedos conjurando relâmpagos, tiara prateada e longos cabelos
branco-platinados!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, rosto_esculpido, marcas_de_batalha

PELE = "#633f2b"
PELE_ESC = "#4a2e1f"
CABELO = "#eef2f7"
CABELO_ESC = "#cbd4e0"
PRETO = "#1b1c24"
GRAFITE = "#313340"
OURO = "#e0b341"
PRATA = "#d5dce6"
CAPA = "#dde6f0"
CAPA_ESC = "#b8c7d9"
RAIO = "#82e8ff"
OLHO = "#f2fbff"


def criar():
    c = Personagem(
        id="Tempesta",
        nome="Dama dos Ventos",
        titulo="Senhora do Clima",
        papel="Controle",
        descricao="Alça voo nos ventos e convoca tempestades inteiras sobre o campo de batalha.",
        semente=116,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", PRETO, GRAFITE, "#0f1014", OURO, x0=0.04, x1=0.96, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), PRETO, sim=True)
    c.bloco(P, (0.05, 1.06, -0.46), (0.95, 1.18, 0.46), OURO, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), GRAFITE, sim=True)
    c.bloco(P, (0.86, 1.4, -0.18), (0.99, 2.24, 0.18), OURO, sim=True, dano=1, dano_sim=2)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), PRETO)
    c.caixa(P, (0.34, 2.68, -0.56), (0.76, 0.18, 0.1), OURO, rot=(0, 0, 14), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.18, 2.52, -0.62), (0.18, 2.88, -0.54), RAIO, neon=True)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), PRETO)
    c.caixa(P, (0.48, 3.84, -0.62), (0.82, 0.68, 0.12), GRAFITE, rot=(5, -6, 0), sim=True, dano=3)
    c.caixa(P, (0.0, 3.6, -0.66), (0.24, 1.04, 0.1), OURO, dano=2)
    c.caixa(P, (0.82, 4.14, -0.66), (0.36, 0.36, 0.12), OURO, rot=(0, 0, 45), sim=True, dano=2, dano_sim=3)
    # capa branca alada inclinada em camadas (rasga em 3 estágios)
    c.caixa(P, (0.0, 3.66, 0.72), (2.36, 1.38, 0.14), CAPA, rot=(8, 0, 0), dano=3)
    c.caixa(P, (0.0, 2.46, 0.86), (2.68, 1.36, 0.14), CAPA_ESC, rot=(10, 0, 0), dano=2)
    c.caixa(P, (0.0, 1.32, 1.0), (2.92, 1.26, 0.14), CAPA, rot=(12, 0, 0), dano=1)
    c.caixa(P, (0.0, 0.72, 1.08), (2.96, 0.12, 0.16), OURO, rot=(12, 0, 0), dano=1)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), GRAFITE, sim=True)
    c.caixa(P, (1.46, 4.16, 0.0), (0.98, 0.46, 0.96), OURO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), PRETO, sim=True)
    c.bloco(P, (0.98, 2.34, -0.45), (1.82, 2.54, 0.45), OURO, sim=True, dano=2, dano_sim=1)

    mao_aberta(c, "RightHand", 1.4, 2.3, PELE, "#7a5038", PELE_ESC, sim=True)
    for parte, xr in (("RightHand", 1.4), ("LeftHand", -1.4)):
        c.caixa(parte, (xr, 1.66, -0.26), (0.48, 0.24, 0.44), RAIO, neon=True, rot=(14, 24, 18))
        c.caixa(parte, (xr, 1.56, -0.32), (0.2, 0.48, 0.2), OLHO, neon=True, rot=(-16, 12, 12))

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, OLHO, CABELO, cor_boca="#854a3c", z_frente=-0.64, neon_olho=True)
    c.bloco(P, (-0.72, 5.38, -0.66), (0.72, 5.78, 0.74), CABELO)
    c.bloco(P, (-0.76, 4.05, 0.12), (0.76, 5.6, 0.8), CABELO)
    c.caixa(P, (0.0, 3.96, 0.78), (1.44, 0.68, 0.3), CABELO_ESC, rot=(10, 0, 0))
    c.bloco(P, (0.54, 4.18, -0.66), (0.76, 5.44, 0.18), CABELO, sim=True)
    c.bloco(P, (-0.74, 5.26, -0.74), (0.74, 5.42, -0.6), PRATA, dano=2)
    c.bloco(P, (-0.14, 5.26, -0.78), (0.14, 5.62, -0.66), OURO, dano=3)
    c.bloco(P, (-0.07, 5.34, -0.81), (0.07, 5.52, -0.72), RAIO, neon=True, dano=3)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
