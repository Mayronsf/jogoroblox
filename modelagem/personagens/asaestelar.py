"""Asa Estelar — capitão alado de alto detalhe + desgaste em 3 estágios.

Placas táticas branco/azul/vermelho, grandes asas mecânicas inclinadas com
penas destacáveis sob dano, escudo redondo de 8 lados, punhos com dedos e
óculos táticos vermelhos que estilhaçam em 25% HP!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, rosto_esculpido, marcas_de_batalha

PELE = "#704832"
PELE_ESC = "#543523"
CABELO = "#181519"
BRANCO = "#eceff5"
BRANCO_ESC = "#c5cdd9"
AZUL = "#1b3a73"
AZUL_CLARO = "#2955a3"
VERMELHO = "#c4242b"
METAL = "#737d8c"
METAL_ESC = "#3f4652"
VISOR = "#ff3842"
JATO = "#6be8ff"
PRATA = "#d5dce6"


def criar():
    c = Personagem(
        id="AsaEstelar",
        nome="Asa Estelar",
        titulo="Capitão Alado",
        papel="Mobilidade",
        descricao="Cruza o céu com asas mecânicas e escudo. Sob fogo pesado, as penas externas das asas e o visor estilhaçam.",
        semente=119,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.42, 4.0), cotovelo=(1.44, 3.15), pulso=(1.44, 2.3),
        quadril=(0.52, 2.3), joelho=(0.52, 1.3), tornozelo=(0.52, 0.4),
    )

    bota_chanfrada(c, "RightFoot", METAL_ESC, VERMELHO, "#1a1d24", BRANCO, x0=0.04, x1=0.98, y1=0.4)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.96, 1.32, 0.43), AZUL, sim=True)
    c.caixa(P, (0.52, 1.22, -0.51), (0.68, 0.3, 0.14), BRANCO, rot=(8, 0, 0), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.06, 0.56, -0.46), (0.98, 0.68, 0.46), VERMELHO, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.98, 2.32, 0.45), AZUL, sim=True)
    c.bloco(P, (0.88, 1.44, -0.2), (1.02, 2.24, 0.2), BRANCO, sim=True, dano=2)

    P = "LowerTorso"
    c.bloco(P, (-1.02, 2.26, -0.52), (1.02, 2.86, 0.52), AZUL)
    c.caixa(P, (0.36, 2.68, -0.58), (0.76, 0.2, 0.1), VERMELHO, rot=(0, 0, 14), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.22, 2.52, -0.62), (0.22, 2.88, -0.54), PRATA)

    P = "UpperTorso"
    c.bloco(P, (-1.02, 2.85, -0.56), (1.02, 4.3, 0.56), AZUL)
    c.caixa(P, (0.52, 3.88, -0.63), (0.94, 0.82, 0.14), BRANCO, rot=(6, -6, 0), sim=True, dano=3)
    c.caixa(P, (0.72, 3.86, -0.67), (0.52, 0.78, 0.1), VERMELHO, rot=(6, -6, 8), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.0, 3.88, -0.7), (0.24, 0.52, 0.1), AZUL_CLARO)
    c.caixa(P, (0.0, 3.88, -0.7), (0.52, 0.24, 0.1), AZUL_CLARO)
    # mochila + asas mecânicas com penas que quebram progressivamente!
    c.bloco(P, (-0.64, 3.06, 0.58), (0.64, 4.24, 0.94), METAL_ESC)
    c.bloco(P, (-0.34, 2.82, 0.68), (0.34, 3.12, 0.88), JATO, neon=True)
    for sx, d_ext, d_med in ((-1, 2, 3), (1, 1, 2)):
        c.caixa(P, (sx * 1.15, 4.0, 0.8), (1.1, 0.52, 0.14), METAL, rot=(0, sx * -8, sx * 8))
        c.caixa(P, (sx * 2.05, 4.24, 0.84), (1.16, 0.58, 0.11), BRANCO, rot=(0, sx * -10, sx * 12), dano=d_med)
        c.caixa(P, (sx * 2.94, 4.52, 0.88), (1.1, 0.64, 0.08), VERMELHO, rot=(0, sx * -12, sx * 14), dano=d_ext)
        c.caixa(P, (sx * 1.78, 3.66, 0.86), (1.08, 0.44, 0.09), METAL, rot=(0, sx * -10, sx * 10), dano=d_med)
        c.caixa(P, (sx * 2.58, 3.9, 0.89), (0.98, 0.48, 0.07), BRANCO_ESC, rot=(0, sx * -12, sx * 12), dano=d_ext)
        c.caixa(P, (sx * 2.04, 4.48, 0.84), (0.88, 0.14, 0.14), JATO, neon=True,
                rot=(0, sx * -10, sx * 12), dano=d_med)

    P = "RightUpperArm"
    c.bloco(P, (1.04, 3.15, -0.38), (1.82, 4.28, 0.38), BRANCO, sim=True)
    c.caixa(P, (1.48, 4.14, 0.0), (0.98, 0.48, 0.96), VERMELHO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.4), (1.82, 3.15, 0.4), AZUL, sim=True)
    c.bloco(P, (1.0, 2.34, -0.45), (1.86, 2.52, 0.45), VERMELHO, sim=True, dano=2, dano_sim=1)

    mao_fechada(c, "RightHand", 1.44, 2.3, AZUL, AZUL_CLARO, "#11244a", sim=True)

    # escudo redondo de 8 lados no antebraço esquerdo
    P = "LeftLowerArm"
    x0, x1 = -2.08, -1.92
    cy, cz = 2.66, 0.0
    c.bloco(P, (x1, cy - 0.14, -0.22), (-1.8, cy + 0.14, 0.22), METAL_ESC)
    for ang in (0, 45):
        c.caixa(P, ((x0 + x1) / 2, cy, cz), (0.14, 1.52, 1.52), VERMELHO, rot=(ang, 0, 0))
        c.caixa(P, (x0 - 0.02, cy, cz), (0.08, 1.16, 1.16), BRANCO, rot=(ang, 0, 0))
        c.caixa(P, (x0 - 0.05, cy, cz), (0.08, 0.84, 0.84), VERMELHO, rot=(ang, 0, 0))
        c.caixa(P, (x0 - 0.08, cy, cz), (0.08, 0.54, 0.54), AZUL_CLARO, rot=(ang, 0, 0))
    c.caixa(P, (x0 - 0.12, cy, cz), (0.08, 0.34, 0.11), PRATA)
    c.caixa(P, (x0 - 0.12, cy, cz), (0.08, 0.11, 0.34), PRATA)

    # cabeça: rosto detalhado + capuz branco e óculos vermelhos que quebram em dano=3!
    P = "Head"
    c.bloco(P, (-0.62, 4.3, -0.62), (0.62, 5.54, 0.62), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#261812", CABELO, cor_boca="#402619", z_frente=-0.62)
    c.bloco(P, (-0.34, 4.34, -0.68), (0.34, 4.46, -0.6), CABELO)
    c.bloco(P, (-0.64, 5.44, -0.62), (0.64, 5.74, 0.66), CABELO)
    c.bloco(P, (-0.71, 4.44, -0.35), (0.71, 5.42, 0.73), BRANCO, dano=3)
    c.bloco(P, (0.54, 4.44, -0.69), (0.71, 5.2, -0.3), BRANCO_ESC, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.72, 4.88, -0.76), (0.72, 5.2, -0.62), METAL_ESC, dano=3)
    c.bloco(P, (0.08, 4.92, -0.8), (0.62, 5.16, -0.7), VISOR, neon=True, sim=True, dano=3)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
