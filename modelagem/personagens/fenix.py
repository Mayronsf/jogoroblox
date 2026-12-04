"""Chama Psíquica — alto detalhe + desgaste em 3 estágios.

Traje verde/ouro com emblema da ave em relevo, asas flamejantes inclinadas,
mãos abertas com dedos conjurando fogo solar e desgaste que rasga a túnica
externa liberando o núcleo solar psíquico!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, rosto_esculpido, marcas_de_batalha

PELE = "#e8bfa6"
PELE_ESC = "#cc9f87"
RUIVO = "#b83b1c"
RUIVO_CLARO = "#e0552e"
VERDE = "#1d6e43"
VERDE_CLARO = "#2e9c61"
VERDE_ESC = "#12472b"
OURO = "#e8bd38"
OURO_ESC = "#b88e1d"
FOGO = "#ff7824"
SOL = "#ffe266"


def criar():
    c = Personagem(
        id="Fenix",
        nome="Chama Psíquica",
        titulo="Avatar do Fogo",
        papel="Controle",
        descricao="Telecinese absoluta alimentada por uma chama cósmica.",
        semente=122,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", OURO_ESC, OURO, "#6b500c", x0=0.04, x1=0.96, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), OURO, sim=True)
    c.bloco(P, (0.05, 1.1, -0.46), (0.95, 1.22, 0.46), OURO_ESC, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), VERDE, sim=True)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), VERDE_ESC)
    c.caixa(P, (0.34, 2.68, -0.56), (0.76, 0.2, 0.1), OURO, rot=(0, 0, 14), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (-1.02, 2.02, -0.14), (0.24, 1.14, 0.42), OURO, rot=(0, 0, 10), dano=1)
    c.caixa(P, (-1.12, 1.44, -0.12), (0.24, 0.16, 0.44), SOL, neon=True, rot=(0, 0, 10), dano=1)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), VERDE_ESC)
    c.bloco(P, (-0.36, 3.4, -0.6), (0.36, 4.02, -0.5), SOL, neon=True)                # núcleo solar interno
    c.bloco(P, (-1.04, 2.9, -0.58), (1.04, 4.28, 0.58), VERDE, dano=3)
    c.caixa(P, (0.0, 3.64, -0.65), (0.3, 1.02, 0.1), OURO, dano=3)
    c.caixa(P, (0.44, 3.84, -0.66), (0.86, 0.28, 0.1), OURO, rot=(0, 0, 18), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.0, 3.82, -0.69), (0.22, 0.22, 0.08), SOL, neon=True, rot=(0, 0, 45))
    # asas de fogo inclinadas atrás dos ombros
    for sx in (-1, 1):
        c.caixa(P, (sx * 0.98, 3.94, 0.78), (0.94, 0.48, 0.14), FOGO, neon=True, rot=(0, sx * -10, sx * 16))
        c.caixa(P, (sx * 1.72, 4.36, 0.84), (1.02, 0.54, 0.12), FOGO, neon=True, rot=(0, sx * -14, sx * 22))
        c.caixa(P, (sx * 2.34, 4.84, 0.9), (0.86, 0.54, 0.1), SOL, neon=True, rot=(0, sx * -16, sx * 28))
        c.caixa(P, (sx * 1.36, 3.48, 0.84), (0.84, 0.4, 0.1), SOL, neon=True, rot=(0, sx * -12, sx * 12))

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), VERDE_CLARO, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), OURO, sim=True)

    mao_aberta(c, "RightHand", 1.4, 2.3, OURO, "#f7d45c", OURO_ESC, sim=True)
    for parte, xf in (("RightHand", 1.4), ("LeftHand", -1.4)):
        c.caixa(parte, (xf, 1.66, -0.26), (0.44, 0.38, 0.42), FOGO, neon=True, rot=(18, 24, 16))
        c.caixa(parte, (xf, 1.6, -0.26), (0.22, 0.22, 0.22), SOL, neon=True, rot=(0, 45, 0))

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, SOL, RUIVO, cor_boca="#b35846", z_frente=-0.64, neon_olho=True)
    c.bloco(P, (-0.72, 5.38, -0.66), (0.72, 5.76, 0.74), RUIVO)
    c.bloco(P, (-0.74, 4.12, 0.14), (0.74, 5.6, 0.78), RUIVO)
    c.caixa(P, (0.0, 4.04, 0.76), (1.36, 0.68, 0.28), RUIVO_CLARO, rot=(12, 0, 0))
    c.bloco(P, (0.54, 4.18, -0.68), (0.74, 5.44, 0.18), RUIVO_CLARO, sim=True)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
