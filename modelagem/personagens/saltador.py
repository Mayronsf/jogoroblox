"""Saltador Azul — alto detalhe + desgaste em 3 estágios.

Pele azul-índigo, ombreiras pontudas anguladas, cauda curvada com seta violeta
brilhante, punhos articulados com florete e ombreiras/placas que rasgam com dano!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, rosto_esculpido, marcas_de_batalha

PELE = "#21428a"
PELE_CLARA = "#3262c7"
PELE_ESC = "#152b5c"
CABELO = "#121a36"
PRETO = "#181820"
VERMELHO = "#bd222b"
BRANCO = "#eceef2"
OURO = "#e6b83c"
PRATA = "#cfd6e2"
OLHO = "#ffe24d"
FUMACA = "#9e3dff"


def criar():
    c = Personagem(
        id="Saltador",
        nome="Saltador Azul",
        titulo="Acrobata Dimensional",
        papel="Mobilidade",
        descricao="Teletransporta em nuvens de enxofre violeta com o florete em riste.",
        semente=118,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", BRANCO, "#ffffff", PRETO, x0=0.04, x1=0.96, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), BRANCO, sim=True)
    c.bloco(P, (0.05, 1.08, -0.46), (0.95, 1.2, 0.46), VERMELHO, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), PRETO, sim=True)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), PRETO)
    c.bloco(P, (-0.36, 2.34, -0.55), (0.36, 2.86, -0.48), VERMELHO, dano=3)
    # cauda articulada inclinada com ponta triangular neon
    c.caixa(P, (0.0, 2.42, 0.84), (0.16, 0.16, 0.68), PELE, rot=(14, 0, 0))
    c.caixa(P, (0.0, 2.78, 1.22), (0.14, 0.58, 0.16), PELE, rot=(-24, 0, 0))
    c.caixa(P, (0.0, 3.12, 1.5), (0.14, 0.16, 0.52), PELE_CLARA, rot=(18, 0, 0))
    c.caixa(P, (0.0, 3.18, 1.84), (0.32, 0.18, 0.32), PELE_CLARA, rot=(0, 45, 0))
    c.caixa(P, (0.0, 3.22, 2.02), (0.18, 0.14, 0.18), FUMACA, neon=True, rot=(0, 45, 0))

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), PRETO)
    c.caixa(P, (0.48, 3.84, -0.62), (0.86, 0.68, 0.12), VERMELHO, rot=(5, -6, 10), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.34, 2.86, -0.63), (0.34, 3.48, -0.54), VERMELHO, dano=3)
    c.caixa(P, (0.0, 4.38, 0.44), (1.88, 0.4, 0.2), VERMELHO, rot=(14, 0, 0), dano=2)
    c.bloco(P, (0.7, 3.78, -0.65), (1.06, 4.38, 0.65), BRANCO, sim=True, dano=1, dano_sim=2)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), PRETO, sim=True)
    c.caixa(P, (1.48, 4.2, 0.0), (1.02, 0.5, 0.96), VERMELHO, rot=(0, 0, -12), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.56, 4.46, 0.0), (1.06, 0.16, 0.86), BRANCO, rot=(0, 0, -12), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), BRANCO, sim=True)
    c.bloco(P, (1.0, 2.82, -0.44), (1.8, 2.94, 0.44), VERMELHO, sim=True, dano=2, dano_sim=1)

    mao_fechada(c, "RightHand", 1.4, 2.3, BRANCO, "#ffffff", "#c4ccd9", sim=True)
    xs, ys = 1.4, 1.98
    c.bloco("RightHand", (xs - 0.05, ys - 0.05, -0.46), (xs + 0.05, ys + 0.05, 0.34), PRETO)
    c.caixa("RightHand", (xs, ys, -0.51), (0.34, 0.34, 0.14), OURO, rot=(0, 0, 45))
    c.bloco("RightHand", (xs - 0.035, ys - 0.035, -2.55), (xs + 0.035, ys + 0.05, -0.56), PRATA)
    c.bloco("RightHand", (xs - 0.025, ys - 0.025, -2.74), (xs + 0.025, ys + 0.04, -2.52), FUMACA, neon=True)

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, OLHO, CABELO, cor_boca="#0e1d42", z_frente=-0.64, neon_olho=True)
    c.caixa(P, (0.84, 5.04, 0.02), (0.44, 0.18, 0.16), PELE_CLARA, rot=(0, 0, 26), sim=True)
    c.bloco(P, (-0.7, 5.38, -0.68), (0.7, 5.76, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.72, 0.12), (0.72, 5.58, 0.74), CABELO)
    for x, y1, z0, z1 in ((-0.42, 5.96, -0.48, 0.18), (0.0, 6.02, -0.58, 0.24), (0.42, 5.94, -0.42, 0.24)):
        c.caixa(P, (x, (5.68 + y1) / 2, (z0 + z1) / 2), (0.32, y1 - 5.68, z1 - z0), CABELO, rot=(10, 0, 0))

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_CLARA, PELE_ESC))
    return c
