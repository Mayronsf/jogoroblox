"""Face Branca, metamorfo imprevisível (controle/mobilidade).

Jaqueta bomber marrom aberta sobre traje tático azul e amarelo, botas e luvas
amarelas, rosto inteiramente branco-pálido liso sem cabelo com olhos vazios
cinza-claros e brilho mutante azul-claro nas mãos em transformação.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao,
)

BRANCO = "#eef0f5"
BRANCO_SOMBRA = "#c8ced9"
JAQUETA = "#754c2e"
JAQUETA_ESC = "#52331d"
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
        descricao="Assume a forma e os movimentos de qualquer aliado ou inimigo num piscar de olhos.",
        semente=124,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=BRANCO,
        tronco=AZUL,
        cintura=AZUL,
        braco=JAQUETA,
        antebraco=JAQUETA,
        mao=AMARELO,
        coxa=AZUL,
        canela=AMARELO,
        pe=AMARELO_ESC,
    )

    # ---------------- botas amarelas ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.38, 0.46), AMARELO_ESC, sim=True)

    P = "RightLowerLeg"
    bloco(c, P, inflar(CANELA, 0.03), AMARELO, sim=True)
    c.bloco(P, (0.04, 1.06, -0.46), (0.96, 1.18, 0.46), AMARELO_ESC, sim=True)

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), AZUL, sim=True)

    # ---------------- cinturão ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.04), AMARELO)
    c.bloco(P, (-0.22, 2.52, -0.62), (0.22, 2.86, -0.54), AZUL)

    # ---------------- tronco (traje azul/amarelo com X sob jaqueta bomber marrom) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), JAQUETA)
    c.bloco(P, (-0.48, 2.88, -0.63), (0.48, 4.26, -0.54), AZUL)
    c.bloco(P, (-0.46, 3.68, -0.65), (0.46, 4.02, -0.58), AMARELO)
    c.bloco(P, (0.48, 2.92, -0.66), (1.04, 4.28, -0.54), JAQUETA, sim=True)
    c.bloco(P, (-0.92, 4.18, -0.64), (0.92, 4.44, 0.66), JAQUETA_ESC)
    c.bloco(P, (-0.98, 2.92, 0.56), (0.98, 4.22, 0.66), JAQUETA_ESC)

    # ---------------- braços (jaqueta + brilho de metamorfose nas mãos) ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), JAQUETA, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.04), JAQUETA, sim=True)
    c.bloco(P, (0.98, 2.32, -0.45), (1.82, 2.5, 0.45), AZUL_CLARO, sim=True)

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.03), AMARELO, sim=True)
    c.bloco(P, (1.16, 1.78, -0.44), (1.64, 2.02, 0.02), MORFO, neon=True, sim=True)

    # ---------------- cabeça (rosto branco-pálido liso e careca com olhos vazios cinza/ciano) ----------------
    P = "Head"
    # olhos vazios característicos sem pupila
    c.bloco(P, (0.14, 4.94, -0.7), (0.44, 5.1, -0.64), BRANCO_SOMBRA, sim=True, var=False)
    c.bloco(P, (0.18, 4.97, -0.72), (0.4, 5.07, -0.67), MORFO, neon=True, sim=True)
    # boca discreta e linha de queixo pálido
    c.bloco(P, (-0.22, 4.54, -0.69), (0.22, 4.6, -0.64), BRANCO_SOMBRA)

    return c
