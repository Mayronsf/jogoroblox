"""Ás Cinético — alto detalhe + desgaste em 3 estágios.

Sobretudo longo inclinado marrom, placas magenta com filetes pretos, punhos
com dedos segurando bastão de aço e leque de 3 cartas rosa-neon, e capuz
facial preto que rasga em 25% HP revelando o rosto inteiro!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes, rosto_esculpido, marcas_de_batalha

PELE = "#e0b090"
PELE_ESC = "#c29272"
CABELO = "#5c3624"
CABELO_CLARO = "#804d35"
CASACO = "#7a5438"
CASACO_CLARO = "#966947"
CASACO_ESC = "#523622"
PRETO = "#1b1a24"
MAGENTA = "#a8246e"
PRATA = "#a6aebd"
CINETICO = "#ff4dc4"
BRILHO = "#ffd4f2"
OLHO = "#ff2b3d"


def criar():
    c = Personagem(
        id="Baralho",
        nome="Ás Cinético",
        titulo="Apostador Cinético",
        papel="Dano",
        descricao="Carrega cartas com energia explosiva e luta com bastão de aço.",
        semente=121,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", PRETO, "#2c2a38", "#100f14", PRATA, x0=0.04, x1=0.96, y1=0.4)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), PRETO, sim=True)
    c.caixa(P, (0.5, 0.9, -0.5), (0.64, 0.68, 0.12), PRATA, rot=(6, 0, 0), sim=True, dano=2, dano_sim=1)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), PRETO, sim=True)
    c.caixa(P, (0.96, 1.72, 0.0), (0.14, 1.14, 0.96), CASACO, rot=(0, 0, -6), sim=True, dano=1, dano_sim=2)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), PRETO)
    c.bloco(P, (-1.05, 2.58, -0.56), (1.05, 2.86, 0.56), CASACO_ESC)
    c.bloco(P, (-0.22, 2.52, -0.62), (0.22, 2.88, -0.54), MAGENTA)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), PRETO)
    c.bloco(P, (-0.48, 2.88, -0.64), (0.48, 4.24, -0.54), MAGENTA)
    pinstripes(c, P, 0.0, 3.16, -0.67, 3, (0.0, 0.34, 0.0), (0.84, 0.12, 0.08), PRETO, sim=False)
    c.caixa(P, (0.76, 3.6, -0.63), (0.58, 1.38, 0.14), CASACO_CLARO, rot=(4, -6, 6), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.0, 4.44, 0.48), (1.88, 0.52, 0.2), CASACO_ESC, rot=(16, 0, 0), dano=2)
    c.caixa(P, (0.0, 3.46, 0.72), (2.14, 1.66, 0.14), CASACO, rot=(8, 0, 0), dano=3)
    c.caixa(P, (0.0, 1.88, 0.88), (2.28, 1.56, 0.14), CASACO_ESC, rot=(11, 0, 0), dano=1)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), PRETO, sim=True)
    c.bloco(P, (1.0, 3.2, -0.43), (1.82, 4.28, 0.43), CASACO, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (1.46, 4.14, 0.0), (0.96, 0.44, 0.94), CASACO_ESC, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), CASACO, sim=True)
    c.bloco(P, (0.98, 2.32, -0.45), (1.82, 2.52, 0.45), PRETO, sim=True)

    mao_fechada(c, "RightHand", 1.4, 2.3, PRETO, PELE, PELE_ESC, sim=True)
    xb, zb = 1.4, -0.48
    c.bloco("RightHand", (xb - 0.06, 0.12, zb - 0.06), (xb + 0.06, 4.92, zb + 0.06), PRATA)
    for y in (0.6, 1.8, 2.3, 4.4):
        c.bloco("RightHand", (xb - 0.08, y, zb - 0.08), (xb + 0.08, y + 0.12, zb + 0.08), PRETO)
    c.bloco("RightHand", (xb - 0.07, 4.86, zb - 0.07), (xb + 0.07, 5.04, zb + 0.07), CINETICO, neon=True)

    # leque de 3 cartas energizadas inclinadas na mão esquerda!
    P = "LeftHand"
    xc, yc, zc = -1.4, 1.98, -0.62
    c.caixa(P, (xc, yc, zc), (0.28, 0.48, 0.05), CINETICO, neon=True, rot=(0, 0, 0))
    c.caixa(P, (xc - 0.22, yc + 0.06, zc - 0.04), (0.28, 0.46, 0.05), BRILHO, neon=True, rot=(0, 0, 22))
    c.caixa(P, (xc + 0.22, yc + 0.06, zc - 0.04), (0.28, 0.46, 0.05), CINETICO, neon=True, rot=(0, 0, -22))

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, OLHO, CABELO, cor_boca="#8f5946", z_frente=-0.64, neon_olho=True)
    # capuz facial preto (rasga em 25% HP revelando o rosto todo!)
    c.bloco(P, (-0.71, 4.3, -0.35), (0.71, 5.38, 0.72), PRETO, dano=3)
    c.bloco(P, (0.54, 4.32, -0.69), (0.72, 5.26, -0.3), PRETO, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.68, 4.3, -0.7), (0.68, 4.44, -0.32), PRETO, dano=3)
    c.bloco(P, (-0.68, 5.38, -0.66), (0.68, 5.78, 0.72), CABELO)
    for x, y1, z0, z1 in ((-0.46, 5.98, -0.62, 0.18), (0.0, 6.02, -0.68, 0.24), (0.44, 5.94, -0.56, 0.22)):
        c.caixa(P, (x, (5.7 + y1) / 2, (z0 + z1) / 2), (0.34, y1 - 5.7, z1 - z0), CABELO_CLARO, rot=(10, 0, 0))

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
