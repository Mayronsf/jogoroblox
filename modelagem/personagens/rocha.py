"""Montanha Viva — gigante rochoso de alto detalhe + pedras lascando em 3 estágios (1,35x).

Placas de rocha terracota inclinadas e rachadas, punhos colossais de pedra com
dedos individuais, sobrancelha pesada de pedra e desgaste progressivo em
75%/50%/25% HP onde grandes lascas de rocha saltam fora expondo fissuras
escuras e brasa profunda!
"""

from voxel import Personagem
from personagens._detalhes import mao_fechada

PEDRA = "#cf6d2b"
PEDRA_CLARA = "#eb8e46"
PEDRA_ESC = "#994b1a"
FENDA = "#4d2208"
AZUL = "#1e74c4"
AZUL_ESC = "#114475"
BRANCO = "#eef2f7"
OLHO = "#66c7ff"
MAGMA = "#ff6e1f"


def criar():
    c = Personagem(
        id="Rocha",
        nome="Montanha Viva",
        titulo="Punho de Pedra",
        papel="Tanque",
        descricao="Pele de rocha maciça. Sob impactos extremos, lascas de pedra saltam fora expondo fissuras profundas.",
        escala=1.35,
        semente=128,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.92, pescoco=4.42,
        ombro=(1.68, 4.04), cotovelo=(1.74, 3.12), pulso=(1.74, 2.24),
        quadril=(0.6, 2.34), joelho=(0.6, 1.36), tornozelo=(0.6, 0.44),
    )

    P = "RightFoot"
    c.bloco(P, (0.06, 0.0, -0.82), (1.14, 0.48, 0.54), PEDRA, sim=True)
    for dx in (0.16, 0.46, 0.76, 0.98):
        c.bloco(P, (dx - 0.09, 0.0, -0.92), (dx + 0.09, 0.28, -0.78), PEDRA_CLARA, sim=True)
    c.bloco(P, (0.06, 0.0, -0.84), (1.14, 0.08, 0.54), FENDA, sim=True)

    P = "RightLowerLeg"
    c.bloco(P, (0.12, 0.44, -0.48), (1.08, 1.38, 0.48), PEDRA_ESC, sim=True)
    c.caixa(P, (0.6, 0.88, -0.54), (0.82, 0.64, 0.14), PEDRA_CLARA, rot=(6, 0, 0), sim=True, dano=2, dano_sim=1)
    c.caixa(P, (0.6, 1.3, -0.58), (0.8, 0.36, 0.16), PEDRA, rot=(10, 0, 0), sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.44, -0.56), (1.14, 2.36, 0.56), AZUL, sim=True)
    c.bloco(P, (0.05, 1.42, -0.58), (1.15, 1.54, 0.58), AZUL_ESC, sim=True, dano=2, dano_sim=3)

    P = "LowerTorso"
    c.bloco(P, (-1.2, 2.28, -0.62), (1.2, 2.94, 0.62), AZUL)
    c.bloco(P, (-1.24, 2.66, -0.66), (1.24, 2.94, 0.66), BRANCO, dano=3)
    c.bloco(P, (-0.32, 2.58, -0.72), (0.32, 2.98, -0.6), AZUL_ESC)
    c.bloco(P, (-0.18, 2.68, -0.75), (0.18, 2.88, -0.66), BRANCO)

    # tronco: rocha profunda com fissuras + grandes placas externas que lascam sob dano!
    P = "UpperTorso"
    c.bloco(P, (-1.24, 2.92, -0.64), (1.24, 4.46, 0.64), FENDA)
    c.bloco(P, (0.42, 3.74, -0.68), (0.86, 4.02, -0.58), MAGMA, neon=True, sim=True)  # fissura quente interna
    c.bloco(P, (-1.22, 4.42, -0.34), (1.22, 4.74, 0.66), PEDRA_ESC)
    # placas rochosas inclinadas (estilhaçam em estágios!)
    c.caixa(P, (0.65, 4.04, -0.74), (1.16, 0.72, 0.18), PEDRA, rot=(6, -6, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.65, 4.06, -0.82), (0.94, 0.54, 0.1), PEDRA_CLARA, rot=(6, -6, 0), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.06, 2.98, -0.76), (0.64, 3.6, -0.54), PEDRA_CLARA, sim=True, dano=3, dano_sim=2)
    c.bloco(P, (0.7, 3.0, -0.74), (1.24, 3.6, -0.54), PEDRA_ESC, sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.64, 4.02, 0.72), (1.14, 0.76, 0.18), PEDRA_CLARA, rot=(-6, 6, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (0.08, 2.98, 0.56), (1.18, 3.56, 0.76), PEDRA, sim=True, dano=3)

    P = "RightUpperArm"
    c.bloco(P, (1.26, 3.12, -0.48), (2.2, 4.32, 0.48), PEDRA_ESC, sim=True)
    c.caixa(P, (1.78, 4.24, 0.0), (1.18, 0.78, 1.24), PEDRA_CLARA, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.28, 3.24, -0.58), (2.18, 3.78, 0.58), PEDRA, sim=True, dano=3, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.26, 2.24, -0.5), (2.24, 3.2, 0.5), PEDRA_ESC, sim=True)
    c.caixa(P, (1.76, 2.72, -0.58), (0.86, 0.68, 0.14), PEDRA_CLARA, rot=(4, 0, 0), sim=True, dano=2, dano_sim=1)

    mao_fechada(c, "RightHand", 1.74, 2.26, PEDRA, PEDRA_CLARA, PEDRA_ESC, cor_guarda=PEDRA_CLARA,
                sim=True, dano_guarda=1, dano_guarda_sim=2, escala_x=1.45)

    P = "Head"
    c.bloco(P, (-0.64, 4.4, -0.66), (0.64, 5.54, 0.64), PEDRA)
    c.bloco(P, (-0.54, 5.44, -0.54), (0.54, 5.66, 0.54), PEDRA_CLARA, dano=2)
    c.caixa(P, (0.0, 5.26, -0.7), (1.36, 0.24, 0.28), PEDRA_CLARA, rot=(10, 0, 0))
    c.bloco(P, (0.14, 4.94, -0.71), (0.44, 5.12, -0.64), FENDA, sim=True, var=False)
    c.bloco(P, (0.18, 4.98, -0.73), (0.4, 5.08, -0.67), OLHO, neon=True, sim=True)
    c.bloco(P, (-0.66, 4.4, -0.72), (0.66, 4.78, -0.52), PEDRA_ESC)
    c.bloco(P, (-0.36, 4.52, -0.75), (0.36, 4.64, -0.68), FENDA)

    return c
