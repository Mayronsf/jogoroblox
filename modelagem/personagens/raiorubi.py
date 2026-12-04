"""Raio Rubi — estrategista óptico de alto detalhe + desgaste em 3 estágios.

Placas azuis anguladas, faixa diagonal amarela em relevo, punhos com dedos
individuais, visor dourado com fenda rubi neon e desgaste progressivo nas
proteções táticas!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, rosto_esculpido, marcas_de_batalha

PELE = "#e0b090"
PELE_ESC = "#c29272"
CABELO = "#4f3422"
CABELO_CLARO = "#6e4931"
AZUL = "#1c438c"
AZUL_CLARO = "#2d63c4"
AZUL_ESC = "#112854"
AMARELO = "#e8be2c"
AMARELO_ESC = "#b89218"
OURO = "#d9a938"
RUBI = "#ff2638"
BRILHO = "#ffa6ad"


def criar():
    c = Personagem(
        id="RaioRubi",
        nome="Raio Rubi",
        titulo="Estrategista Óptico",
        papel="Dano",
        descricao="Libera feixes concussivos de pura energia rubi pelo visor tático.",
        semente=115,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", AMARELO_ESC, AMARELO, AZUL_ESC, x0=0.04, x1=0.96, y1=0.4)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), AZUL_ESC, sim=True)
    c.bloco(P, (0.06, 0.4, -0.46), (0.94, 1.2, 0.46), AMARELO, sim=True, dano=3, dano_sim=2)
    c.bloco(P, (0.04, 1.08, -0.48), (0.96, 1.24, 0.48), AMARELO_ESC, sim=True, dano=2, dano_sim=1)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), AZUL, sim=True)
    c.bloco(P, (0.04, 1.88, -0.49), (0.96, 2.04, 0.49), AMARELO, sim=True, dano=1, dano_sim=2)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), AZUL_ESC)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), AMARELO_ESC)
    c.bloco(P, (-0.24, 2.52, -0.63), (0.24, 2.9, -0.55), "#1b1d26")
    c.bloco(P, (-0.14, 2.6, -0.66), (0.14, 2.82, -0.6), RUBI, neon=True)
    c.bloco(P, (0.58, 2.44, -0.62), (0.94, 2.82, -0.54), AMARELO, sim=True, dano=1, dano_sim=2)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), AZUL_ESC)
    c.caixa(P, (0.5, 3.82, -0.62), (0.9, 0.74, 0.12), AZUL_CLARO, rot=(5, -6, 0), sim=True, dano=3)
    c.caixa(P, (0.0, 3.6, -0.66), (1.84, 0.22, 0.1), AMARELO, rot=(0, 0, 38), dano=2)
    c.caixa(P, (0.0, 3.6, 0.62), (1.8, 0.2, 0.08), AMARELO_ESC, rot=(0, 0, 38), dano=2)
    c.caixa(P, (-0.54, 3.92, -0.69), (0.34, 0.34, 0.1), AMARELO, rot=(0, 0, 45), dano=1)
    c.bloco(P, (-0.64, 3.82, -0.73), (-0.44, 4.02, -0.64), RUBI, neon=True, dano=1)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), AZUL, sim=True)
    c.caixa(P, (1.44, 4.12, 0.0), (0.92, 0.44, 0.92), AZUL_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), AZUL_ESC, sim=True)
    c.bloco(P, (1.0, 2.32, -0.43), (1.8, 3.06, 0.43), AMARELO, sim=True, dano=3, dano_sim=2)
    c.bloco(P, (0.98, 2.82, -0.46), (1.82, 2.98, 0.46), AMARELO_ESC, sim=True, dano=2, dano_sim=1)

    mao_fechada(c, "RightHand", 1.4, 2.3, AMARELO, "#f5d04c", AMARELO_ESC, sim=True)

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, RUBI, CABELO, z_frente=-0.64, neon_olho=True)
    c.bloco(P, (-0.71, 4.44, -0.35), (0.71, 5.44, 0.73), AZUL, dano=3)
    c.bloco(P, (0.54, 4.44, -0.69), (0.71, 5.26, -0.3), AZUL_CLARO, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.7, 5.18, -0.71), (0.7, 5.46, -0.42), AZUL, dano=3)
    c.bloco(P, (-0.64, 5.44, -0.62), (0.64, 5.82, 0.68), CABELO)
    c.caixa(P, (0.0, 5.88, -0.06), (0.96, 0.18, 0.96), CABELO_CLARO, rot=(8, 0, 0))
    # visor rubi (moldura externa racha em dano=2, fenda rubi permanece ativa!)
    c.bloco(P, (-0.74, 4.86, -0.82), (0.74, 5.24, -0.6), OURO, dano=3)
    c.bloco(P, (-0.66, 4.94, -0.86), (0.66, 5.16, -0.76), RUBI, neon=True)
    c.bloco(P, (-0.54, 5.01, -0.89), (0.54, 5.09, -0.82), BRILHO, neon=True)
    c.bloco(P, (0.66, 4.9, -0.68), (0.78, 5.2, 0.08), OURO, sim=True, dano=2, dano_sim=3)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
