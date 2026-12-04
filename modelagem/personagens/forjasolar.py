"""Marca de Ferro, herói de dano voador (inspirado no print).

Armadura tecnológica vermelho-carmesim e dourado com placas articuladas, núcleo
luminoso azul-ciano no peito, visor dourado com olhos ciano brilhantes, propulsores
nas costas e repulsores brilhantes nas palmas.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao,
)

VERMELHO = "#a61e22"
VERMELHO_CLARO = "#c92c30"
VERMELHO_ESC = "#6e1316"
OURO = "#d9a944"
OURO_ESC = "#a37b29"
PRATA = "#8c939e"
ESCURO = "#2a2429"
REATOR = "#7df7ff"
BRILHO = "#e6fdff"


def criar():
    c = Personagem(
        id="ForjaSolar",
        nome="Forja Solar",
        titulo="Armadura Tecnológica",
        papel="Dano",
        descricao="Armadura nanotecnológica articulada. Voa em alta velocidade e dispara rajadas de energia pelas palmas.",
        semente=102,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=VERMELHO,
        tronco=VERMELHO,
        cintura=VERMELHO_ESC,
        braco=VERMELHO,
        antebraco=VERMELHO,
        mao=VERMELHO,
        coxa=VERMELHO,
        canela=VERMELHO,
        pe=VERMELHO_ESC,
    )

    # ---------------- pés e pernas blindadas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.78), (0.96, 0.42, 0.48), VERMELHO, sim=True)
    c.bloco(P, (0.12, 0.24, -0.82), (0.88, 0.4, -0.45), OURO, sim=True)
    c.bloco(P, (0.04, 0.0, -0.8), (0.96, 0.08, 0.5), ESCURO, sim=True)
    c.bloco(P, (0.28, 0.02, -0.3), (0.72, 0.08, 0.15), REATOR, neon=True, sim=True)  # propulsor da sola

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.04), VERMELHO, sim=True)
    c.bloco(P, (0.16, 0.5, -0.52), (0.84, 1.18, -0.42), VERMELHO_CLARO, sim=True)
    c.bloco(P, (0.36, 0.56, -0.55), (0.64, 1.12, -0.48), OURO, sim=True)
    c.bloco(P, (0.18, 1.12, -0.56), (0.82, 1.44, -0.38), OURO, sim=True)          # joelheira dourada
    c.bloco(P, (0.38, 1.2, -0.59), (0.62, 1.36, -0.52), PRATA, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.04), VERMELHO, sim=True)
    c.bloco(P, (0.14, 1.48, -0.54), (0.86, 2.2, -0.44), OURO, sim=True)           # placa frontal dourada
    c.bloco(P, (0.28, 1.56, -0.57), (0.72, 2.12, -0.5), VERMELHO_CLARO, sim=True)
    c.bloco(P, (0.92, 1.56, -0.26), (1.03, 2.16, 0.26), PRATA, sim=True)          # lateral mecânica

    # ---------------- cintura segmentada ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), VERMELHO)
    c.bloco(P, (-0.72, 2.48, -0.59), (0.72, 2.86, -0.48), OURO)
    c.bloco(P, (-0.42, 2.34, -0.61), (0.42, 2.52, -0.52), PRATA)
    c.bloco(P, (-0.22, 2.6, -0.62), (0.22, 2.82, -0.54), VERMELHO_CLARO)
    c.bloco(P, (0.72, 2.52, -0.58), (1.06, 2.8, 0.58), PRATA, sim=True)

    # ---------------- tronco (peitoral com reator ciano + aletas nas costas) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.05), VERMELHO)
    # placas peitorais douradas e carmesim
    c.bloco(P, (-0.98, 3.45, -0.66), (0.98, 4.28, -0.54), VERMELHO_CLARO)
    c.bloco(P, (0.44, 3.6, -0.69), (0.96, 4.24, -0.6), OURO, sim=True)            # detalhes laterais
    # abdômen articulado (prata + dourado)
    for y in (2.94, 3.18):
        c.bloco(P, (-0.54, y, -0.65), (0.54, y + 0.16, -0.56), PRATA)
        c.bloco(P, (0.58, y, -0.64), (0.94, y + 0.16, -0.56), OURO, sim=True)
    # moldura e reator central brilhante
    c.bloco(P, (-0.34, 3.54, -0.7), (0.34, 4.12, -0.6), PRATA)
    c.bloco(P, (-0.24, 3.64, -0.73), (0.24, 4.02, -0.64), REATOR, neon=True)
    c.bloco(P, (-0.12, 3.74, -0.75), (0.12, 3.92, -0.68), BRILHO, neon=True)
    # costas: coluna de placas + aletas de voo + dois propulsores
    c.bloco(P, (-0.82, 3.05, 0.56), (0.82, 4.24, 0.68), VERMELHO_ESC)
    c.bloco(P, (-0.22, 3.08, 0.66), (0.22, 4.2, 0.76), PRATA)
    for sx in (-1, 1):
        c.bloco(P, (sx * 0.34, 3.48, 0.66), (sx * 0.9, 4.18, 0.78), OURO)         # flaps
        c.bloco(P, (sx * 0.44, 3.58, 0.76), (sx * 0.78, 3.92, 0.84), REATOR, neon=True)

    # ---------------- braços (ombreiras angulares + repulsores nas mãos) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), OURO, sim=True)
    c.bloco(P, (0.98, 3.84, -0.5), (1.94, 4.44, 0.5), VERMELHO_CLARO, sim=True)   # ombreira
    c.bloco(P, (1.02, 4.38, -0.44), (1.88, 4.49, 0.44), OURO, sim=True)
    c.bloco(P, (1.88, 3.94, -0.24), (1.98, 4.24, 0.24), PRATA, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), VERMELHO, sim=True)
    c.bloco(P, (0.97, 2.4, -0.45), (1.83, 2.54, 0.45), OURO, sim=True)
    c.bloco(P, (0.97, 2.86, -0.45), (1.83, 3.02, 0.45), PRATA, sim=True)
    c.bloco(P, (1.76, 2.54, -0.14), (1.88, 2.84, 0.14), REATOR, neon=True, sim=True)  # luz lateral

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.04), VERMELHO_CLARO, sim=True)
    c.bloco(P, (1.16, 1.8, -0.22), (1.64, 1.88, 0.22), REATOR, neon=True, sim=True)   # repulsor da palma
    c.bloco(P, (1.16, 2.02, -0.46), (1.64, 2.24, -0.38), OURO, sim=True)              # costas da mão

    # ---------------- cabeça (capacete vermelho com placa facial dourada) ----------------
    P = "Head"
    bloco(c, P, inflar(CABECA, 0.04), VERMELHO)
    # placa facial dourada icônica
    c.bloco(P, (-0.54, 4.42, -0.73), (0.54, 5.48, -0.62), OURO)
    c.bloco(P, (-0.2, 5.34, -0.75), (0.2, 5.52, -0.66), VERMELHO_CLARO)           # recorte da testa
    # fendas dos olhos brilhando em ciano
    c.bloco(P, (0.12, 4.96, -0.76), (0.44, 5.1, -0.68), ESCURO, sim=True, var=False)
    c.bloco(P, (0.15, 4.99, -0.78), (0.41, 5.07, -0.71), REATOR, neon=True, sim=True)
    # linha da boca/queixo
    c.bloco(P, (-0.34, 4.54, -0.76), (0.34, 4.62, -0.68), OURO_ESC)
    c.bloco(P, (-0.42, 4.34, -0.72), (0.42, 4.52, -0.62), VERMELHO_CLARO)         # queixo vermelho
    # laterais e topo do capacete
    c.bloco(P, (0.66, 4.72, -0.28), (0.74, 5.18, 0.28), OURO, sim=True)           # fones laterais
    c.bloco(P, (-0.24, 5.62, -0.58), (0.24, 5.74, 0.58), VERMELHO_CLARO)          # crista superior

    return c
