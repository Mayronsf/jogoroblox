"""Senhor Magnético — alto detalhe + armadura e elmo quebráveis em 3 estágios.

Placas anguladas bordô/roxo, capa pesada inclinada, mãos abertas conjurando
campos magnéticos magenta, e em 25% HP o elmo bordô estilhaça revelando o
cabelo branco-prateado e o rosto severo!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, rosto_esculpido

PELE = "#dfc0a8"
PELE_ESC = "#c2a188"
PRATA = "#d5dce6"
BORDO = "#8c192b"
BORDO_CLARO = "#ba253d"
BORDO_ESC = "#570d19"
ROXO = "#4c1f6e"
ROXO_CLARO = "#7032a3"
ROXO_ESC = "#2c1042"
MAGNETO_NEON = "#e05cff"
BRILHO = "#f7ccff"


def criar():
    c = Personagem(
        id="Magnetico",
        nome="Senhor Magnético",
        titulo="Mestre do Metal",
        papel="Controle",
        descricao="Dobra campos eletromagnéticos com as mãos nuas. Sob dano crítico, o elmo estilhaça expondo sua fúria.",
        semente=117,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.42, 4.0), cotovelo=(1.44, 3.15), pulso=(1.44, 2.3),
        quadril=(0.52, 2.3), joelho=(0.52, 1.3), tornozelo=(0.52, 0.4),
    )

    bota_chanfrada(c, "RightFoot", ROXO_ESC, ROXO, "#1c0a2b", BORDO_CLARO, x0=0.04, x1=0.98, y1=0.4)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.96, 1.32, 0.43), ROXO_ESC, sim=True)
    c.bloco(P, (0.06, 0.44, -0.46), (0.98, 1.2, 0.46), ROXO, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (0.52, 1.18, -0.52), (0.7, 0.24, 0.14), ROXO_CLARO, rot=(8, 0, 0), sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.98, 2.32, 0.45), BORDO, sim=True)

    P = "LowerTorso"
    c.bloco(P, (-1.02, 2.26, -0.52), (1.02, 2.86, 0.52), ROXO_ESC)
    c.caixa(P, (0.36, 2.68, -0.58), (0.78, 0.2, 0.1), ROXO_CLARO, rot=(0, 0, 14), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.24, 2.52, -0.63), (0.24, 2.88, -0.55), BORDO_CLARO)

    P = "UpperTorso"
    c.bloco(P, (-1.02, 2.85, -0.56), (1.02, 4.3, 0.56), BORDO_ESC)
    c.caixa(P, (0.52, 3.84, -0.64), (0.94, 0.78, 0.14), BORDO_CLARO, rot=(6, -6, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.72, 2.9, -0.64), (0.72, 3.48, -0.54), ROXO, dano=3)
    c.bloco(P, (-1.14, 4.02, -0.66), (1.14, 4.38, 0.68), ROXO, dano=3)
    c.caixa(P, (0.0, 4.68, 0.56), (2.16, 0.96, 0.2), ROXO_ESC, rot=(16, 0, 0), dano=3)
    c.caixa(P, (0.0, 5.1, 0.68), (2.22, 0.12, 0.22), BORDO_CLARO, rot=(16, 0, 0), dano=2)
    # capa roxa em camadas inclinadas
    c.caixa(P, (0.0, 3.66, 0.74), (2.3, 1.4, 0.16), ROXO, rot=(8, 0, 0), dano=3)
    c.caixa(P, (0.0, 2.38, 0.88), (2.44, 1.38, 0.16), ROXO_ESC, rot=(10, 0, 0), dano=2)
    c.caixa(P, (0.0, 1.14, 1.02), (2.56, 1.34, 0.16), ROXO, rot=(12, 0, 0), dano=1)
    c.caixa(P, (0.0, 0.5, 1.1), (2.6, 0.14, 0.18), BORDO_CLARO, rot=(12, 0, 0), dano=1)

    P = "RightUpperArm"
    c.bloco(P, (1.04, 3.15, -0.38), (1.82, 4.28, 0.38), BORDO, sim=True)
    c.caixa(P, (1.5, 4.16, 0.0), (1.02, 0.52, 1.0), ROXO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.4), (1.82, 3.15, 0.4), ROXO, sim=True)
    c.bloco(P, (1.0, 2.8, -0.46), (1.86, 2.96, 0.46), BORDO_CLARO, sim=True, dano=2, dano_sim=1)

    mao_aberta(c, "RightHand", 1.44, 2.3, ROXO, ROXO_CLARO, ROXO_ESC, sim=True)
    for parte, xm in (("RightHand", 1.44), ("LeftHand", -1.44)):
        ym, zm = 1.68, -0.32
        c.caixa(parte, (xm, ym, zm), (0.48, 0.48, 0.48), MAGNETO_NEON, neon=True, rot=(20, 28, 16))
        c.caixa(parte, (xm, ym, zm), (0.24, 0.24, 0.24), BRILHO, neon=True, rot=(0, 45, 0))

    # cabeça: cabelo prateado completo sob o elmo (elmo estilhaça em 25% HP!)
    P = "Head"
    c.bloco(P, (-0.62, 4.3, -0.62), (0.62, 5.54, 0.62), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#4b5a6e", PRATA, cor_boca="#8c6152", z_frente=-0.62)
    c.bloco(P, (-0.64, 5.34, -0.6), (0.64, 5.66, 0.66), PRATA)
    c.bloco(P, (-0.66, 4.5, 0.14), (0.66, 5.48, 0.68), PRATA)
    # elmo bordô/roxo quebrável
    c.bloco(P, (-0.72, 5.2, -0.72), (0.72, 5.76, 0.74), BORDO, dano=3)
    c.bloco(P, (-0.74, 4.36, -0.38), (0.74, 5.56, 0.76), BORDO, dano=3)
    c.caixa(P, (0.6, 4.84, -0.54), (0.28, 0.96, 0.44), BORDO_CLARO, rot=(0, 10, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.12, 4.96, -0.76), (0.12, 5.38, -0.64), ROXO_CLARO, dano=3)
    c.bloco(P, (-0.76, 5.26, -0.76), (0.76, 5.4, 0.76), ROXO_CLARO, dano=2)
    c.bloco(P, (-0.16, 5.72, -0.56), (0.16, 5.88, 0.62), ROXO, dano=2)

    return c
