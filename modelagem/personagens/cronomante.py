"""Mestre Agamoto, feiticeiro supremo de controle (inspirado no print).

Túnica azul-índigo com faixas cruzadas, cinto de couro com fivela dourada,
medalhão octogonal com gema verde do tempo no peito, gola alta e capa vermelha
em camadas escalonadas com barra dourada, cabelo preto com têmporas grisalhas +
cavanhaque e mandalas rúnicas laranja brilhando nas mãos.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, sobrancelhas,
)

PELE = "#e0b090"
CABELO = "#1f1c24"
GRISALHO = "#a8b0bd"
AZUL = "#20336b"
AZUL_CLARO = "#2e488f"
AZUL_ESC = "#152247"
CAPA = "#9e1c24"
CAPA_ESC = "#6e1118"
OURO = "#e0b143"
OURO_ESC = "#9c7522"
COURO = "#5e3e26"
TEMPO = "#38ff7a"
MANDALA = "#ff9924"
MANDALA_CLARA = "#ffe07d"


def criar():
    c = Personagem(
        id="Cronomante",
        nome="Cronomante",
        titulo="Feiticeiro Supremo",
        papel="Controle",
        descricao="Guarda o medalhão do tempo. Conjura portais, escudos rúnicos e distorce o campo de batalha.",
        semente=104,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=AZUL,
        cintura=AZUL_ESC,
        braco=AZUL,
        antebraco=AZUL_ESC,
        mao=PELE,
        coxa=AZUL_ESC,
        canela=AZUL_ESC,
        pe=COURO,
    )

    # ---------------- botas e túnica longa nas pernas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.38, 0.46), "#261d19", sim=True)
    c.bloco(P, (0.06, 0.28, -0.76), (0.94, 0.36, -0.4), COURO, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.04), AZUL, sim=True)
    for y in (0.48, 0.72, 0.96):
        c.bloco(P, (0.05, y, -0.47), (0.95, y + 0.07, 0.47), COURO, sim=True)     # amarrações da bota

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.05), AZUL, sim=True)
    c.bloco(P, (0.14, 1.34, -0.52), (0.86, 2.28, -0.44), AZUL_CLARO, sim=True)    # abas da túnica

    # ---------------- cinturão marrom com fivela dourada + abas ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), AZUL)
    c.bloco(P, (-1.06, 2.52, -0.57), (1.06, 2.86, 0.57), COURO)
    c.bloco(P, (-0.24, 2.48, -0.63), (0.24, 2.88, -0.55), OURO)                   # fivela
    c.bloco(P, (-0.98, 2.18, -0.6), (-0.48, 2.74, -0.52), COURO)                  # bolsa lateral
    # fenda da túnica
    c.bloco(P, (-0.24, 1.38, -0.58), (0.24, 2.52, -0.52), AZUL_ESC)

    # ---------------- tronco (túnica cruzada, medalhão do tempo, gola e capa vermelha em camadas) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), AZUL)
    c.bloco(P, (-0.98, 2.9, -0.62), (0.98, 4.28, -0.54), AZUL_CLARO)
    # faixas cruzadas sutis na túnica
    c.bloco(P, (-0.86, 2.9, -0.64), (-0.18, 4.26, -0.58), AZUL)
    c.bloco(P, (0.18, 2.9, -0.64), (0.86, 4.26, -0.58), AZUL)
    # Medalhão do Tempo no peito (dourado com gema verde neon)
    c.bloco(P, (-0.34, 3.4, -0.69), (0.34, 4.08, -0.59), OURO)
    c.bloco(P, (-0.22, 3.52, -0.72), (0.22, 3.96, -0.63), OURO_ESC)
    c.bloco(P, (-0.12, 3.62, -0.75), (0.12, 3.86, -0.67), TEMPO, neon=True)
    # gola vermelha alta atrás e nas laterais da cabeça
    c.bloco(P, (-1.08, 4.18, 0.14), (1.08, 5.18, 0.7), CAPA)
    c.bloco(P, (-1.12, 5.08, 0.1), (1.12, 5.22, 0.74), OURO)
    c.bloco(P, (0.76, 4.18, -0.32), (1.12, 5.06, 0.32), CAPA, sim=True)
    c.bloco(P, (0.78, 4.98, -0.35), (1.14, 5.12, 0.35), OURO, sim=True)
    # manto nos ombros
    c.bloco(P, (-1.14, 4.02, -0.66), (1.14, 4.36, 0.68), CAPA)
    c.bloco(P, (-1.16, 3.96, -0.68), (1.16, 4.06, 0.7), OURO)
    # capa vermelha pesada em 4 camadas escalonadas (como nos prints!)
    c.bloco(P, (-1.1, 3.15, 0.58), (1.1, 4.32, 0.72), CAPA)
    c.bloco(P, (-1.18, 2.2, 0.66), (1.18, 3.28, 0.8), CAPA_ESC)
    c.bloco(P, (-1.24, 1.3, 0.74), (1.24, 2.32, 0.88), CAPA)
    c.bloco(P, (-1.3, 0.45, 0.82), (1.3, 1.44, 0.96), CAPA_ESC)
    c.bloco(P, (-1.32, 0.38, 0.82), (1.32, 0.52, 1.0), OURO)                      # barra dourada

    # ---------------- braços (mangas azuis + amarrações + mandalas laranja) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), AZUL, sim=True)
    c.bloco(P, (0.98, 3.92, -0.48), (1.92, 4.38, 0.48), CAPA, sim=True)
    c.bloco(P, (0.98, 3.86, -0.5), (1.94, 3.94, 0.5), OURO, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.05), AZUL_ESC, sim=True)
    for y in (2.42, 2.66, 2.9):
        c.bloco(P, (1.0, y, -0.44), (1.8, y + 0.07, 0.44), COURO, sim=True)

    # mandalas rúnicas laranja flutuando diante das duas mãos
    for parte, xm in (("RightHand", 1.4), ("LeftHand", -1.4)):
        ym, zm = 1.98, -0.62
        c.bloco(parte, (xm - 0.42, ym - 0.42, zm - 0.03), (xm + 0.42, ym - 0.32, zm + 0.03), MANDALA, neon=True)
        c.bloco(parte, (xm - 0.42, ym + 0.32, zm - 0.03), (xm + 0.42, ym + 0.42, zm + 0.03), MANDALA, neon=True)
        c.bloco(parte, (xm - 0.42, ym - 0.32, zm - 0.03), (xm - 0.32, ym + 0.32, zm + 0.03), MANDALA, neon=True)
        c.bloco(parte, (xm + 0.32, ym - 0.32, zm - 0.03), (xm + 0.42, ym + 0.32, zm + 0.03), MANDALA, neon=True)
        c.bloco(parte, (xm - 0.16, ym - 0.16, zm - 0.04), (xm + 0.16, ym + 0.16, zm + 0.04), MANDALA_CLARA, neon=True)

    # ---------------- cabeça (cabelo preto com têmporas grisalhas + cavanhaque) ----------------
    P = "Head"
    olhos(c, y=5.0, x=0.26, iris="#2f4d66", larg=0.24, alt=0.16)
    sobrancelhas(c, CABELO, y=5.18, x=0.26, larg=0.3)
    # bigode e cavanhaque estiloso (como no print!)
    c.bloco(P, (-0.34, 4.64, -0.7), (0.34, 4.74, -0.62), CABELO)
    c.bloco(P, (-0.28, 4.34, -0.7), (0.28, 4.5, -0.62), CABELO)
    c.bloco(P, (0.22, 4.44, -0.7), (0.32, 4.68, -0.62), CABELO, sim=True)
    # cabelo preto com mechas grisalhas nas têmporas
    c.bloco(P, (-0.7, 5.38, -0.68), (0.7, 5.74, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.68, 0.08), (0.72, 5.56, 0.74), CABELO)
    c.bloco(P, (0.58, 4.86, -0.42), (0.74, 5.38, 0.14), GRISALHO, sim=True)       # têmporas grisalhas
    c.bloco(P, (-0.58, 5.68, -0.52), (0.58, 5.84, 0.56), CABELO)

    return c
