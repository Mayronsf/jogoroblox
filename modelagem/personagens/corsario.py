"""Corsário Estelar — alto detalhe + desgaste progressivo em 3 estágios.

Sobretudo vinho com lapelas inclinadas, botas a jato chanfradas, punhos com
dedos segurando pistolas duplas, e máscara espacial que estilhaça em 25% HP
revelando o rosto humano!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes, rosto_esculpido, marcas_de_batalha

PELE = "#e0b090"
PELE_ESC = "#c29272"
VINHO = "#7a232b"
VINHO_CLARO = "#a3333d"
VINHO_ESC = "#4f151b"
CALCA = "#2c313d"
COURO = "#472f22"
METAL = "#848d9c"
METAL_ESC = "#444a54"
CABELO = "#96653a"
VISOR = "#ff3838"
TIRO = "#ff8533"


def criar():
    c = Personagem(
        id="Corsario",
        nome="Corsário Estelar",
        titulo="Fora-da-Lei Estelar",
        papel="Dano",
        descricao="Atravessa galáxias com botas a jato e duas pistolas elementais. Sua máscara espacial desativa sob dano crítico.",
        semente=105,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", COURO, "#5e3e2d", "#241710", METAL, x0=0.04, x1=0.96, y1=0.4)
    c.bloco("RightFoot", (0.28, 0.06, 0.44), (0.72, 0.24, 0.56), TIRO, neon=True, sim=True)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), CALCA, sim=True)
    c.bloco(P, (0.06, 0.4, -0.46), (0.94, 0.96, 0.46), COURO, sim=True)
    c.caixa(P, (0.5, 1.18, -0.5), (0.68, 0.28, 0.14), METAL_ESC, rot=(8, 0, 0), sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), CALCA, sim=True)
    c.caixa(P, (0.96, 1.82, 0.0), (0.14, 0.94, 0.96), VINHO, rot=(0, 0, -5), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.16, 1.48, 0.42), (0.96, 2.28, 0.54), VINHO_ESC, sim=True, dano=2)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), CALCA)
    c.bloco(P, (-1.06, 2.54, -0.56), (1.06, 2.86, 0.56), COURO)
    c.bloco(P, (-0.22, 2.5, -0.62), (0.22, 2.86, -0.54), METAL)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), "#363c4a")                      # camisa interna
    c.bloco(P, (-1.04, 2.9, -0.58), (1.04, 4.28, 0.58), VINHO, dano=3)
    c.caixa(P, (0.68, 3.6, -0.63), (0.66, 1.36, 0.14), VINHO_CLARO, rot=(4, -6, 4), sim=True, dano=2, dano_sim=3)
    pinstripes(c, P, 0.66, 3.34, -0.69, 3, (0.0, 0.34, 0.0), (0.38, 0.09, 0.07), METAL_ESC,
               rot=(4, -6, 4), dano=1, dano_sim=2)
    c.caixa(P, (0.0, 4.34, 0.42), (1.76, 0.36, 0.24), VINHO_ESC, rot=(14, 0, 0), dano=2)
    c.bloco(P, (-0.42, 3.35, 0.66), (0.42, 4.02, 0.88), METAL_ESC)
    c.bloco(P, (-0.28, 3.16, 0.7), (0.28, 3.36, 0.84), TIRO, neon=True)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), "#363c4a", sim=True)
    c.bloco(P, (1.0, 3.2, -0.43), (1.82, 4.28, 0.43), VINHO, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (1.46, 4.14, 0.0), (0.94, 0.42, 0.94), VINHO_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), VINHO_ESC, sim=True)
    c.bloco(P, (1.0, 2.34, -0.43), (1.8, 2.48, 0.43), COURO, sim=True)

    mao_fechada(c, "RightHand", 1.4, 2.3, COURO, "#5e3e2d", "#2e1e15", sim=True)
    for parte, xg in (("RightHand", 1.4), ("LeftHand", -1.4)):
        yg = 1.98
        c.bloco(parte, (xg - 0.07, yg - 0.2, -0.34), (xg + 0.07, yg + 0.06, -0.14), COURO)
        c.bloco(parte, (xg - 0.11, yg - 0.04, -1.24), (xg + 0.11, yg + 0.24, -0.08), METAL)
        c.bloco(parte, (xg - 0.08, yg + 0.18, -1.48), (xg + 0.08, yg + 0.28, -0.22), METAL_ESC)
        c.bloco(parte, (xg - 0.08, yg - 0.02, -1.48), (xg + 0.08, yg + 0.08, -0.8), METAL_ESC)
        c.bloco(parte, (xg - 0.06, yg + 0.08, -1.56), (xg + 0.06, yg + 0.22, -1.44), TIRO, neon=True)

    # cabeça: rosto humano sob a máscara espacial (máscara quebra em 25% HP!)
    P = "Head"
    c.bloco(P, (-0.6, 4.32, -0.6), (0.6, 5.56, 0.6), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#2f5778", CABELO, z_frente=-0.6)
    c.bloco(P, (-0.64, 5.54, -0.58), (0.64, 5.84, 0.66), CABELO)
    c.caixa(P, (0.0, 5.88, -0.04), (0.86, 0.18, 0.92), "#b07b4a", rot=(6, 0, 0))
    # máscara espacial metálica (estilhaça em dano=2/3 revelando o rosto!)
    c.bloco(P, (-0.68, 4.32, -0.68), (0.68, 5.54, 0.66), METAL, dano=3)
    c.caixa(P, (0.3, 5.06, -0.73), (0.36, 0.22, 0.1), "#1f1215", rot=(0, 0, 6), sim=True, var=False, dano=3)
    c.caixa(P, (0.3, 5.06, -0.76), (0.28, 0.16, 0.08), VISOR, neon=True, rot=(0, 0, 6), sim=True, dano=3)
    c.bloco(P, (-0.36, 4.38, -0.76), (0.36, 4.82, -0.64), METAL_ESC, dano=3)
    c.bloco(P, (-0.18, 4.46, -0.8), (0.18, 4.74, -0.72), METAL, dano=3)
    c.bloco(P, (0.58, 4.56, -0.36), (0.74, 5.14, 0.24), METAL_ESC, sim=True, dano=2, dano_sim=3)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
