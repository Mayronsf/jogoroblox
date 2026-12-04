"""Toque Rebelde, combatente voadora (dano/tanque leve).

Jaqueta bomber curta de couro marrom sobre traje verde e amarelo-ouro, botas e
luvas amarelas, faixa verde na testa e cabelo castanho volumoso com a icônica
mecha branca na frente.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, sobrancelhas, boca,
)

PELE = "#e6bda2"
CABELO = "#5c3322"
CABELO_CLARO = "#7a4730"
BRANCO = "#f0f2f7"
JAQUETA = "#87512e"
JAQUETA_ESC = "#5e361c"
VERDE = "#1f783b"
VERDE_ESC = "#135227"
AMARELO = "#e8be2c"
AMARELO_ESC = "#b89218"


def criar():
    c = Personagem(
        id="Sifao",
        nome="Toque Rebelde",
        titulo="Força Absorvida",
        papel="Dano",
        descricao="Voa em alta velocidade, absorve a força do adversário no contato e golpeia com potência de colosso.",
        semente=123,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=AMARELO,
        cintura=VERDE,
        braco=JAQUETA,
        antebraco=JAQUETA,
        mao=AMARELO,
        coxa=AMARELO,
        canela=VERDE,
        pe=AMARELO_ESC,
    )

    # ---------------- botas amarelas/verdes ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.38, 0.46), AMARELO_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), VERDE, sim=True)
    c.bloco(P, (0.04, 0.42, -0.46), (0.96, 0.88, 0.46), AMARELO, sim=True)        # bota amarela
    c.bloco(P, (0.04, 0.84, -0.48), (0.96, 0.96, 0.48), AMARELO_ESC, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), AMARELO, sim=True)
    c.bloco(P, (0.86, 1.36, -0.26), (1.0, 2.26, 0.26), VERDE, sim=True)           # faixa lateral verde

    # ---------------- cintura ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), VERDE)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), JAQUETA_ESC)
    c.bloco(P, (-0.22, 2.54, -0.62), (0.22, 2.88, -0.54), AMARELO)

    # ---------------- tronco (traje verde/amarelo sob jaqueta bomber curta marrom) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), JAQUETA)
    # centro do traje amarelo e verde aparecendo sob a jaqueta aberta
    c.bloco(P, (-0.48, 2.88, -0.63), (0.48, 4.26, -0.54), AMARELO)
    c.bloco(P, (-0.36, 3.12, -0.65), (0.36, 3.68, -0.58), VERDE)
    # lapelas da jaqueta marrom
    c.bloco(P, (0.48, 2.94, -0.66), (1.04, 4.28, -0.54), JAQUETA, sim=True)
    c.bloco(P, (-0.94, 4.18, -0.64), (0.94, 4.44, 0.66), JAQUETA_ESC)             # gola bomber
    c.bloco(P, (-0.98, 2.92, 0.56), (0.98, 4.22, 0.66), JAQUETA_ESC)              # costas da jaqueta

    # ---------------- braços (mangas bomber + luvas amarelas) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), JAQUETA, sim=True)
    c.bloco(P, (0.98, 3.88, -0.46), (1.88, 4.36, 0.46), JAQUETA_ESC, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), JAQUETA, sim=True)
    c.bloco(P, (0.98, 2.32, -0.45), (1.82, 2.52, 0.45), VERDE, sim=True)

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.03), AMARELO, sim=True)

    # ---------------- cabeça (faixa verde + cabelo volumoso com a MECHA BRANCA icônica!) ----------------
    P = "Head"
    olhos(c, y=4.94, x=0.26, iris="#1f8541", larg=0.24, alt=0.16)
    sobrancelhas(c, CABELO, y=5.14, x=0.26, larg=0.28)
    boca(c, "#b3584b", y=4.54, larg=0.26, alt=0.06)
    # faixa verde na testa
    c.bloco(P, (-0.72, 5.24, -0.72), (0.72, 5.4, 0.72), VERDE)
    # cabelo castanho volumoso
    c.bloco(P, (-0.74, 5.38, -0.68), (0.74, 5.82, 0.76), CABELO)
    c.bloco(P, (-0.76, 4.18, 0.14), (0.76, 5.62, 0.8), CABELO)
    c.bloco(P, (-0.72, 3.88, 0.56), (0.72, 4.44, 0.86), CABELO_CLARO)
    c.bloco(P, (0.54, 4.24, -0.66), (0.76, 5.46, 0.18), CABELO, sim=True)
    # MECHA BRANCA ICÔNICA caindo na frente direita da testa e lateral!
    c.bloco(P, (-0.18, 5.32, -0.76), (0.28, 5.86, -0.34), BRANCO)
    c.bloco(P, (0.48, 4.42, -0.72), (0.74, 5.38, -0.42), BRANCO)

    return c
