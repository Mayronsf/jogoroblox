"""Dama do Caos — feiticeira escarlate de alto detalhe + desgaste em 3 estágios.

Sobretudo escarlate com lapelas inclinadas, corpete esculpido, tiara pontiaguda
em relevo, mãos abertas conjurando com dedos individuais + energia caótica
neon, e desgaste progressivo nas camadas do sobretudo e ombreiras!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, pinstripes, rosto_esculpido, marcas_de_batalha

PELE = "#e8bfa6"
PELE_ESC = "#cc9f87"
CABELO = "#6b3826"
CABELO_CLARO = "#914d34"
ESCARLATE = "#9e1928"
ESCARLATE_CLARO = "#cc263a"
ESCARLATE_ESC = "#5e0e18"
CORPETE = "#26161e"
CAOS = "#ff2b4e"
CAOS_CLARO = "#ffa6b5"


def criar():
    c = Personagem(
        id="DamaDoCaos",
        nome="Dama do Caos",
        titulo="Tecelã do Caos",
        papel="Controle",
        descricao="Manipula magia caótica pura com as mãos nuas. Sob dano pesado, o caos domina o visual.",
        semente=108,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", CORPETE, ESCARLATE_ESC, "#140b10", x0=0.04, x1=0.96, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), CORPETE, sim=True)
    c.bloco(P, (0.06, 0.96, -0.46), (0.94, 1.08, 0.46), ESCARLATE, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), CORPETE, sim=True)
    c.caixa(P, (0.96, 1.76, 0.0), (0.14, 1.04, 0.94), ESCARLATE, rot=(0, 0, -6), sim=True, dano=1, dano_sim=2)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), CORPETE)
    c.caixa(P, (0.34, 2.68, -0.56), (0.76, 0.18, 0.1), ESCARLATE, rot=(0, 0, 16), sim=True, dano=2, dano_sim=3)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), CORPETE)
    pinstripes(c, P, -0.28, 3.52, -0.61, 3, (0.28, 0.0, 0.0), (0.06, 1.12, 0.08), ESCARLATE_CLARO, sim=False)
    # lapelas inclinadas do sobretudo escarlate
    c.caixa(P, (0.74, 3.6, -0.62), (0.56, 1.36, 0.14), ESCARLATE_CLARO, rot=(4, -6, 6), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.0, 4.44, 0.48), (1.82, 0.56, 0.18), ESCARLATE_ESC, rot=(16, 0, 0), dano=2)
    # cauda do sobretudo escalonada atrás
    c.caixa(P, (0.0, 3.56, 0.7), (2.12, 1.56, 0.14), ESCARLATE, rot=(8, 0, 0), dano=3)
    c.caixa(P, (0.0, 2.02, 0.84), (2.26, 1.48, 0.14), ESCARLATE_ESC, rot=(11, 0, 0), dano=1)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), ESCARLATE, sim=True)
    c.caixa(P, (1.46, 4.14, 0.0), (0.94, 0.44, 0.94), ESCARLATE_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), ESCARLATE_ESC, sim=True)
    c.bloco(P, (1.0, 2.32, -0.44), (1.8, 2.52, 0.44), CORPETE, sim=True)

    mao_aberta(c, "RightHand", 1.4, 2.3, PELE, "#f5d0ba", PELE_ESC, sim=True)
    for parte, xm in (("RightHand", 1.4), ("LeftHand", -1.4)):
        ym, zm = 1.72, -0.34
        c.caixa(parte, (xm, ym, zm), (0.46, 0.46, 0.46), CAOS, neon=True, rot=(20, 25, 15))
        c.caixa(parte, (xm, ym, zm), (0.24, 0.24, 0.24), CAOS_CLARO, neon=True, rot=(0, 45, 0))

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, CAOS, CABELO, cor_boca="#a3464b", z_frente=-0.64, neon_olho=True)
    c.bloco(P, (-0.7, 5.38, -0.66), (0.7, 5.74, 0.72), CABELO)
    c.bloco(P, (-0.74, 4.18, 0.14), (0.74, 5.58, 0.76), CABELO)
    c.caixa(P, (0.0, 4.12, 0.74), (1.36, 0.64, 0.28), CABELO_CLARO, rot=(10, 0, 0))
    c.bloco(P, (0.54, 4.15, -0.68), (0.74, 5.42, 0.18), CABELO_CLARO, sim=True)
    # tiara pontiaguda inclinada (parte quebra em dano=3)
    c.bloco(P, (-0.72, 5.26, -0.74), (0.72, 5.4, -0.6), ESCARLATE_CLARO, dano=3)
    c.bloco(P, (-0.18, 5.24, -0.78), (0.18, 5.62, -0.66), ESCARLATE_CLARO, dano=3)
    c.caixa(P, (0.42, 5.64, -0.72), (0.24, 0.56, 0.12), ESCARLATE_CLARO, rot=(0, 0, -10), sim=True,
            dano=2, dano_sim=3)
    c.caixa(P, (0.46, 5.96, -0.72), (0.14, 0.24, 0.1), CAOS, neon=True, rot=(0, 0, -10), sim=True,
            dano=2, dano_sim=3)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
