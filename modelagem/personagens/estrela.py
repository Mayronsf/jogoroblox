"""Sentinela da Estrela — alto detalhe + desgaste progressivo em 3 estágios.

Placas táticas inclinadas azul/branco/vermelho, escudo redondo com 8 lados,
punhos com dedos individuais, e capacete com asas que estilhaça em 25% HP
revelando o rosto esculpido e o cabelo loiro do capitão!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes, rosto_esculpido, marcas_de_batalha

PELE = "#e0b090"
PELE_ESC = "#c29272"
LOIRO = "#d9b45b"
LOIRO_ESC = "#a38336"
AZUL = "#1c3f7a"
AZUL_CLARO = "#2e61b5"
AZUL_ESC = "#11284f"
VERMELHO = "#b82328"
VERMELHO_ESC = "#801519"
BRANCO = "#eceef2"
COURO = "#5c3b24"
COURO_ESC = "#3b2415"
PRATA = "#d5dce6"


def criar():
    c = Personagem(
        id="Estrela",
        nome="Sentinela da Estrela",
        titulo="Primeiro Escudo",
        papel="Tanque",
        descricao="Líder incansável na linha de frente. Em batalha pesada, perde placas táticas e o capacete.",
        semente=113,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.42, 4.0), cotovelo=(1.44, 3.15), pulso=(1.44, 2.3),
        quadril=(0.52, 2.3), joelho=(0.52, 1.3), tornozelo=(0.52, 0.4),
    )

    bota_chanfrada(c, "RightFoot", VERMELHO_ESC, VERMELHO, COURO_ESC, x0=0.04, x1=0.98, y1=0.4)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.96, 1.32, 0.43), AZUL_ESC, sim=True)
    c.bloco(P, (0.06, 0.4, -0.46), (0.98, 1.08, 0.46), VERMELHO_ESC, sim=True)
    c.bloco(P, (0.04, 0.96, -0.48), (1.0, 1.12, 0.48), VERMELHO, sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.52, 1.24, -0.52), (0.68, 0.28, 0.14), AZUL_CLARO, rot=(8, 0, 0), sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.98, 2.32, 0.45), AZUL, sim=True)
    c.bloco(P, (0.9, 1.48, -0.2), (1.02, 2.24, 0.2), VERMELHO, sim=True, dano=2, dano_sim=1)

    P = "LowerTorso"
    c.bloco(P, (-1.02, 2.26, -0.52), (1.02, 2.86, 0.52), AZUL_ESC)
    c.bloco(P, (-1.08, 2.54, -0.58), (1.08, 2.86, 0.58), COURO)
    c.bloco(P, (-0.22, 2.5, -0.64), (0.22, 2.88, -0.55), PRATA)
    for x, d in ((-0.72, 1), (-0.42, 2), (0.42, 2), (0.72, 1)):
        c.bloco(P, (x - 0.12, 2.42, -0.64), (x + 0.12, 2.78, -0.54), COURO_ESC, dano=d)

    P = "UpperTorso"
    c.bloco(P, (-1.02, 2.85, -0.56), (1.02, 4.3, 0.56), AZUL_ESC)
    # listras abdominais (caem parcialmente em dano=2/3)
    c.bloco(P, (-0.98, 2.86, -0.63), (0.98, 3.48, -0.54), BRANCO, dano=3)
    for x, d in ((-0.72, 2), (0.0, 3), (0.72, 2)):
        c.bloco(P, (x - 0.16, 2.86, -0.65), (x + 0.16, 3.48, -0.56), VERMELHO, dano=d)
    # placas peitorais inclinadas + estrela prateada
    c.caixa(P, (0.52, 3.88, -0.63), (0.94, 0.78, 0.14), AZUL_CLARO, rot=(6, -6, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.0, 3.88, -0.7), (0.26, 0.56, 0.1), PRATA, rot=(0, 0, 0))
    c.caixa(P, (0.0, 3.88, -0.71), (0.56, 0.26, 0.1), PRATA, rot=(0, 0, 0))
    c.caixa(P, (0.0, 3.88, -0.71), (0.4, 0.4, 0.1), PRATA, rot=(0, 0, 45))
    c.bloco(P, (0.52, 3.48, -0.67), (0.72, 4.32, 0.64), COURO, sim=True, dano=1, dano_sim=2)

    P = "RightUpperArm"
    c.bloco(P, (1.04, 3.15, -0.38), (1.82, 4.28, 0.38), AZUL, sim=True)
    c.caixa(P, (1.48, 4.14, 0.0), (0.98, 0.48, 0.96), AZUL_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.02, 3.36, -0.44), (1.84, 3.52, 0.44), BRANCO, sim=True, dano=2, dano_sim=3)

    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.4), (1.82, 3.15, 0.4), BRANCO, sim=True)
    c.bloco(P, (1.0, 2.28, -0.45), (1.86, 2.86, 0.45), VERMELHO_ESC, sim=True)
    c.bloco(P, (0.98, 2.78, -0.47), (1.88, 2.9, 0.47), VERMELHO, sim=True, dano=2, dano_sim=1)

    mao_fechada(c, "RightHand", 1.44, 2.3, VERMELHO_ESC, VERMELHO, "#5e0e12", cor_guarda=COURO,
                sim=True, dano_guarda=2, dano_guarda_sim=3)

    # escudo redondo no antebraço esquerdo (nunca quebra — liga indestrutível!)
    P = "LeftLowerArm"
    x0, x1 = -2.08, -1.92
    cy, cz = 2.66, 0.0
    c.bloco(P, (x1, cy - 0.14, -0.22), (-1.8, cy + 0.14, 0.22), COURO_ESC)
    for ang in (0, 45):
        c.caixa(P, ((x0 + x1) / 2, cy, cz), (0.14, 1.56, 1.56), VERMELHO, rot=(ang, 0, 0))
        c.caixa(P, (x0 - 0.02, cy, cz), (0.08, 1.2, 1.2), BRANCO, rot=(ang, 0, 0))
        c.caixa(P, (x0 - 0.05, cy, cz), (0.08, 0.88, 0.88), VERMELHO, rot=(ang, 0, 0))
        c.caixa(P, (x0 - 0.08, cy, cz), (0.08, 0.56, 0.56), AZUL_CLARO, rot=(ang, 0, 0))
    c.caixa(P, (x0 - 0.12, cy, cz), (0.08, 0.36, 0.12), PRATA, rot=(0, 0, 0))
    c.caixa(P, (x0 - 0.12, cy, cz), (0.08, 0.12, 0.36), PRATA, rot=(0, 0, 0))

    # cabeça: rosto detalhado + cabelo loiro sob o capacete (capacete quebra em 25% HP!)
    P = "Head"
    c.bloco(P, (-0.62, 4.3, -0.62), (0.62, 5.54, 0.62), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#1e5296", LOIRO_ESC, z_frente=-0.62)
    c.bloco(P, (-0.62, 5.32, -0.6), (0.62, 5.56, 0.62), LOIRO)
    c.caixa(P, (0.0, 5.58, -0.08), (0.9, 0.12, 0.88), LOIRO, rot=(4, 0, 0))
    # capacete azul com asas (asas quebram em dano=1/2, capacete em dano=3!)
    c.bloco(P, (-0.7, 5.14, -0.71), (0.7, 5.72, 0.72), AZUL, dano=3)
    c.bloco(P, (-0.72, 4.44, -0.35), (0.72, 5.56, 0.74), AZUL, dano=3)
    c.bloco(P, (0.54, 4.44, -0.69), (0.72, 5.16, -0.3), AZUL_CLARO, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.68, 4.3, -0.68), (0.68, 4.4, -0.35), COURO, dano=3)
    c.bloco(P, (-0.1, 5.3, -0.75), (0.1, 5.56, -0.68), PRATA, dano=3)
    c.caixa(P, (0.78, 5.3, 0.14), (0.12, 0.28, 0.64), BRANCO, rot=(18, 0, 0), sim=True, dano=1, dano_sim=2)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
