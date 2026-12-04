"""Face Branca — alto detalhe + desgaste em 3 estágios.

Jaqueta bomber inclinada sobre traje azul/amarelo, mãos abertas articuladas com
brilho ciano de metamorfose, rosto branco-pálido liso sem cabelo com olhos
vazios e desgaste da jaqueta sob dano revelando energia mutante!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, marcas_de_batalha

BRANCO = "#eef0f5"
BRANCO_SOMBRA = "#c8ced9"
JAQUETA = "#754c2e"
JAQUETA_CLARO = "#94633e"
JAQUETA_ESC = "#4d301b"
AZUL = "#1c468c"
AZUL_CLARO = "#2b61bd"
AMARELO = "#e8be2c"
AMARELO_ESC = "#b89218"
MORFO = "#8ce6ff"


def criar():
    c = Personagem(
        id="Camaleao",
        nome="Face Branca",
        titulo="Metamorfo Tático",
        papel="Controle",
        descricao="Assume a forma e os movimentos de qualquer aliado ou inimigo.",
        semente=124,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", AMARELO_ESC, AMARELO, "#59430a", x0=0.04, x1=0.96, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), AMARELO, sim=True)
    c.bloco(P, (0.04, 1.06, -0.46), (0.96, 1.18, 0.46), AMARELO_ESC, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), AZUL, sim=True)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), AMARELO)
    c.bloco(P, (-0.22, 2.52, -0.62), (0.22, 2.86, -0.54), AZUL)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), AZUL)
    c.bloco(P, (-0.46, 3.68, -0.62), (0.46, 4.02, -0.52), AMARELO)
    c.caixa(P, (0.76, 3.6, -0.63), (0.58, 1.34, 0.14), JAQUETA_CLARO, rot=(4, -6, 6), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.98, 2.92, 0.52), (0.98, 4.24, 0.66), JAQUETA_ESC, dano=3)
    c.caixa(P, (0.0, 4.34, 0.44), (1.84, 0.34, 0.22), JAQUETA_ESC, rot=(14, 0, 0), dano=2)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), AZUL, sim=True)
    c.bloco(P, (1.0, 3.2, -0.43), (1.82, 4.28, 0.43), JAQUETA, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (1.46, 4.14, 0.0), (0.94, 0.44, 0.94), JAQUETA_ESC, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), AZUL_CLARO, sim=True)
    c.bloco(P, (1.0, 2.48, -0.43), (1.82, 3.14, 0.43), JAQUETA, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (0.98, 2.32, -0.45), (1.82, 2.5, 0.45), AZUL_CLARO, sim=True)

    mao_aberta(c, "RightHand", 1.4, 2.3, AMARELO, "#f5d04c", AMARELO_ESC, sim=True)
    c.caixa("RightHand", (1.4, 1.66, -0.3), (0.36, 0.24, 0.34), MORFO, neon=True, rot=(12, 18, 10), sim=True)

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), BRANCO)
    c.bloco(P, (0.14, 4.94, -0.7), (0.44, 5.1, -0.64), BRANCO_SOMBRA, sim=True, var=False)
    c.bloco(P, (0.18, 4.97, -0.72), (0.4, 5.07, -0.67), MORFO, neon=True, sim=True)
    c.bloco(P, (-0.22, 4.54, -0.69), (0.22, 4.6, -0.64), BRANCO_SOMBRA)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (BRANCO, BRANCO_SOMBRA))
    return c
