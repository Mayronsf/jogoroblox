"""Garra Selvagem — alto detalhe + desgaste em 3 estágios.

Placas anguladas amarelo/azul com listras negras, punhos articulados com 3
garras metálicas em cada mão, e desgaste progressivo que rasga ombreiras e a
máscara pontiaguda em 25% HP, revelando o rosto feroz e o cabelo preto espetado!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes, rosto_esculpido, marcas_de_batalha

PELE = "#d9a27e"
PELE_ESC = "#ba8260"
CABELO = "#181820"
AMARELO = "#e6b822"
AMARELO_ESC = "#b88e14"
AZUL = "#1d3d78"
AZUL_CLARO = "#2d5cb0"
AZUL_ESC = "#12274d"
PRETO = "#181820"
VERMELHO = "#b52424"
GARRA = "#d4dce8"
GARRA_BRILHO = "#f2f7ff"
OLHO = "#f2f6ff"


def criar():
    c = Personagem(
        id="Garra",
        nome="Garra Selvagem",
        titulo="Fera Indestrutível",
        papel="Dano",
        descricao="Regenera ferimentos e luta com três garras retráteis em cada punho. Sob dano crítico, a máscara rasga expondo o rosto selvagem.",
        escala=0.96,
        semente=114,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", AZUL_ESC, AZUL, PRETO, x0=0.04, x1=0.96, y1=0.4)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), AZUL, sim=True)
    c.bloco(P, (0.04, 1.06, -0.47), (0.96, 1.24, 0.47), PRETO, sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.96, 1.2, 0.0), (0.12, 0.36, 0.34), AZUL_CLARO, rot=(0, 0, -14), sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), AMARELO, sim=True)
    pinstripes(c, P, 0.88, 1.56, 0.0, 3, (0.0, 0.28, 0.0), (0.24, 0.11, 0.96), PRETO,
               dano=2, dano_sim=1)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), AZUL_ESC)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), VERMELHO)
    c.bloco(P, (-0.24, 2.52, -0.63), (0.24, 2.9, -0.55), PRETO)
    c.bloco(P, (-0.16, 2.6, -0.66), (0.16, 2.82, -0.6), AMARELO)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), PELE)                           # peito sob traje rasgado
    c.bloco(P, (-1.04, 2.88, -0.58), (1.04, 4.28, 0.58), AMARELO, dano=3)
    c.caixa(P, (0.52, 3.84, -0.63), (0.92, 0.72, 0.12), AMARELO, rot=(6, -6, 0), sim=True, dano=2, dano_sim=3)
    for y, dx, d in ((3.06, 0.52, 2), (3.44, 0.44, 1), (3.82, 0.36, 2)):
        c.caixa(P, (dx + 0.24, y, 0.0), (0.56, 0.13, 1.24), PRETO, rot=(0, 0, -10), sim=True, dano=d)
    c.bloco(P, (-0.86, 4.18, -0.63), (0.86, 4.38, 0.63), AZUL, dano=2)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), PELE, sim=True)
    c.caixa(P, (1.46, 4.16, 0.0), (0.98, 0.52, 0.96), AZUL, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.48, 3.9, 0.0), (1.0, 0.09, 0.98), PRETO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.37), (1.76, 3.15, 0.37), PELE, sim=True)
    c.bloco(P, (1.0, 2.3, -0.43), (1.8, 2.56, 0.43), AZUL, sim=True)
    c.bloco(P, (0.98, 2.52, -0.45), (1.82, 2.62, 0.45), PRETO, sim=True, dano=2, dano_sim=1)

    mao_fechada(c, "RightHand", 1.4, 2.3, AZUL, AZUL_CLARO, AZUL_ESC, cor_junta="#7f8896", sim=True)
    # 3 garras metálicas saindo entre os nós dos dedos no dorso externo da mão,
    # alinhadas com o braço (-Y em repouso; apontam para frente quando ataca!)
    c.bloco("RightHand", (1.72, 1.82, -0.24), (1.84, 2.02, 0.24), "#6f7785", sim=True)
    for zc in (-0.16, 0.0, 0.16):
        c.caixa("RightHand", (1.82, 1.32, zc), (0.04, 1.06, 0.075), GARRA, rot=(5, 0, 0), sim=True)
        c.caixa("RightHand", (1.82, 0.74, zc - 0.04), (0.03, 0.22, 0.055), GARRA_BRILHO,
                neon=True, rot=(8, 0, 0), sim=True)

    # cabeça: rosto selvagem com costeletas + máscara pontiaguda que rasga em 25% HP!
    P = "Head"
    c.bloco(P, (-0.62, 4.3, -0.62), (0.62, 5.54, 0.62), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#261c15", CABELO, cor_boca="#7d4a36", z_frente=-0.62)
    c.bloco(P, (0.5, 4.38, -0.64), (0.66, 5.36, 0.64), CABELO, sim=True)              # costeletas
    c.bloco(P, (-0.64, 5.36, -0.62), (0.64, 5.66, 0.64), CABELO)
    c.caixa(P, (0.54, 5.64, -0.1), (0.28, 0.34, 0.86), CABELO, rot=(0, 0, -24), sim=True)  # cabelo espetado!
    # máscara amarela e abas negras (abas caem em dano=2, máscara em dano=3!)
    c.bloco(P, (-0.7, 4.92, -0.7), (0.7, 5.7, 0.72), AMARELO, dano=3)
    c.bloco(P, (-0.72, 4.44, 0.02), (0.72, 5.56, 0.74), AMARELO_ESC, dano=3)
    c.bloco(P, (0.06, 4.86, -0.74), (0.72, 5.26, -0.58), PRETO, sim=True, dano=3)
    c.caixa(P, (0.31, 5.04, -0.76), (0.34, 0.18, 0.08), OLHO, neon=True, rot=(0, 0, 10), sim=True, dano=3)
    c.caixa(P, (0.86, 5.64, -0.16), (0.24, 1.18, 0.56), PRETO, rot=(-16, 0, -18), sim=True, dano=2, dano_sim=3)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
