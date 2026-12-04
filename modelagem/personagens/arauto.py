"""Arauto do Trovão, guerreiro tempestuoso de dano.

Armadura nórdica cinza-aço com 6 discos metálicos prateados no peito, capa
vermelha comprida, cabelo e barba loiros, olhos com brilho azul-elétrico e um
machado-martelo tempestuoso carregado de raios na mão direita.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, sobrancelhas,
)

PELE = "#e0b090"
LOIRO = "#d4a657"
LOIRO_ESC = "#a37b36"
ACO = "#494f5c"
ACO_CLARO = "#798396"
ACO_ESC = "#2b2f38"
PRATA = "#bcc5d4"
CAPA = "#a61c24"
CAPA_ESC = "#731117"
MADEIRA = "#634128"
RAIO = "#6eeeff"
BRILHO = "#e6fcff"


def criar():
    c = Personagem(
        id="Arauto",
        nome="Arauto do Trovão",
        titulo="Guerreiro da Tempestade",
        papel="Dano",
        descricao="Empunha uma arma forjada no coração de uma estrela. Invoca trovões e parte o chão ao cair do céu.",
        semente=106,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=ACO,
        cintura=ACO_ESC,
        braco=ACO_ESC,
        antebraco=ACO,
        mao=PELE,
        coxa=ACO_ESC,
        canela=ACO_ESC,
        pe=ACO_ESC,
    )

    # ---------------- botas nórdicas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.4, 0.48), ACO_ESC, sim=True)
    c.bloco(P, (0.08, 0.24, -0.78), (0.92, 0.38, -0.45), PRATA, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.04), ACO, sim=True)
    c.bloco(P, (0.16, 0.5, -0.52), (0.84, 1.16, -0.42), ACO_CLARO, sim=True)
    c.bloco(P, (0.2, 1.12, -0.55), (0.8, 1.4, -0.38), PRATA, sim=True)            # joelheira

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), ACO_ESC, sim=True)
    c.bloco(P, (0.88, 1.48, -0.3), (1.02, 2.22, 0.3), ACO_CLARO, sim=True)

    # ---------------- cinturão metálico ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), ACO)
    c.bloco(P, (-1.06, 2.58, -0.57), (1.06, 2.86, 0.57), ACO_ESC)
    c.bloco(P, (-0.28, 2.52, -0.63), (0.28, 2.9, -0.55), PRATA)                   # fivela
    c.bloco(P, (-0.12, 2.62, -0.66), (0.12, 2.8, -0.6), RAIO, neon=True)

    # ---------------- tronco (armadura com 6 discos metálicos + capa vermelha longa) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), ACO)
    c.bloco(P, (-0.96, 2.94, -0.62), (0.96, 4.24, -0.54), ACO_ESC)
    # 6 discos prateados característicos em duas fileiras verticais
    for y in (3.18, 3.6, 4.02):
        c.bloco(P, (0.34, y - 0.14, -0.67), (0.74, y + 0.14, -0.58), PRATA, sim=True)
        c.bloco(P, (0.44, y - 0.06, -0.7), (0.64, y + 0.06, -0.63), ACO_CLARO, sim=True)
    # veios elétricos sutis entre os discos
    c.bloco(P, (-0.06, 3.18, -0.66), (0.06, 4.04, -0.6), RAIO, neon=True)
    # broches nos ombros e capa vermelha longa
    c.bloco(P, (0.64, 4.0, -0.68), (0.98, 4.3, -0.56), PRATA, sim=True)
    c.bloco(P, (-1.12, 3.0, 0.58), (1.12, 4.34, 0.72), CAPA)
    c.bloco(P, (-1.2, 1.8, 0.66), (1.2, 3.12, 0.8), CAPA_ESC)
    c.bloco(P, (-1.26, 0.62, 0.74), (1.26, 1.94, 0.88), CAPA)

    # ---------------- braços (cota metálica escamada + braçais) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), ACO_CLARO, sim=True)
    c.bloco(P, (0.98, 3.86, -0.48), (1.92, 4.38, 0.48), ACO, sim=True)
    c.bloco(P, (1.02, 4.34, -0.42), (1.88, 4.44, 0.42), PRATA, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), ACO_ESC, sim=True)
    c.bloco(P, (1.0, 2.36, -0.44), (1.82, 2.52, 0.44), PRATA, sim=True)
    c.bloco(P, (1.0, 2.86, -0.44), (1.82, 2.98, 0.44), PRATA, sim=True)

    # ---------------- machado-martelo tempestuoso (mão direita) ----------------
    P = "RightHand"
    xh, yh = 1.4, 2.02
    # cabo rúnico de madeira projetado à frente (-Z)
    c.bloco(P, (xh - 0.08, yh - 0.08, -2.08), (xh + 0.08, yh + 0.08, 0.78), MADEIRA)
    c.bloco(P, (xh - 0.1, yh - 0.1, 0.74), (xh + 0.1, yh + 0.1, 0.92), ACO_CLARO)
    # cabeça dupla: lâmina de machado para baixo (-Y) e martelo pesado para cima (+Y)
    zc = -2.02
    c.bloco(P, (xh - 0.24, yh - 0.26, zc - 0.34), (xh + 0.24, yh + 0.26, zc + 0.34), ACO)      # núcleo
    # lado martelo (+Y)
    c.bloco(P, (xh - 0.34, yh + 0.26, zc - 0.36), (xh + 0.34, yh + 0.68, zc + 0.36), PRATA)
    # lado lâmina de machado (-Y) com fio elétrico brilhante
    c.bloco(P, (xh - 0.12, yh - 0.72, zc - 0.44), (xh + 0.12, yh - 0.22, zc + 0.44), PRATA)
    c.bloco(P, (xh - 0.06, yh - 0.86, zc - 0.52), (xh + 0.06, yh - 0.68, zc + 0.52), RAIO, neon=True)
    # arcos de raio abraçando a cabeça da arma
    c.bloco(P, (xh - 0.28, yh - 0.12, zc - 0.38), (xh + 0.28, yh + 0.12, zc + 0.38), RAIO, neon=True)
    c.bloco(P, (xh - 0.38, yh + 0.38, zc - 0.12), (xh + 0.38, yh + 0.56, zc + 0.12), BRILHO, neon=True)

    # ---------------- cabeça (loiro, barba cheia e olhos brilhando com trovão) ----------------
    P = "Head"
    olhos(c, y=5.0, x=0.26, iris=RAIO, larg=0.24, alt=0.14, neon=True)
    sobrancelhas(c, LOIRO_ESC, y=5.18, x=0.26, larg=0.3)
    # barba loira curta e bem desenhada
    c.bloco(P, (-0.54, 4.3, -0.71), (0.54, 4.74, -0.56), LOIRO)
    c.bloco(P, (-0.36, 4.22, -0.72), (0.36, 4.44, -0.58), LOIRO_ESC)
    c.bloco(P, (-0.22, 4.54, -0.73), (0.22, 4.62, -0.68), PELE)                   # boca aparecendo na barba
    # cabelo loiro curto/médio despenteado
    c.bloco(P, (-0.7, 5.38, -0.68), (0.7, 5.76, 0.72), LOIRO)
    c.bloco(P, (-0.72, 4.7, 0.12), (0.72, 5.58, 0.74), LOIRO_ESC)
    c.bloco(P, (0.58, 4.76, -0.42), (0.72, 5.4, 0.18), LOIRO, sim=True)
    c.bloco(P, (-0.48, 5.72, -0.56), (0.48, 5.9, 0.42), LOIRO)

    return c
