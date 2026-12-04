"""Senhor do Espaço, atirador ágil (inspirado no card desbloqueável do print).

Jaqueta longa de couro bordô/vinho sobre camisa escura, capacete espacial metálico
com viseira vermelha brilhante e fendas respiratórias, cabelo aparecendo no topo,
mochila leve com propulsores e duas pistolas elementais duplas.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao,
)

VINHO = "#7a232b"
VINHO_CLARO = "#9e313a"
VINHO_ESC = "#52161c"
CALCA = "#2c313d"
COURO = "#472f22"
METAL = "#7b838f"
METAL_ESC = "#484e57"
CABELO = "#8f6138"
VISOR = "#ff3838"
TIRO = "#ff8533"


def criar():
    c = Personagem(
        id="Corsario",
        nome="Corsário Estelar",
        titulo="Fora-da-Lei Estelar",
        papel="Dano",
        descricao="Atravessa galáxias com botas a jato e duas pistolas elementais. Sempre tem um plano improvisado.",
        semente=105,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=METAL_ESC,
        tronco=VINHO,
        cintura=CALCA,
        braco=VINHO,
        antebraco=VINHO_ESC,
        mao=COURO,
        coxa=CALCA,
        canela=CALCA,
        pe=COURO,
    )

    # ---------------- botas a jato ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.4, 0.48), COURO, sim=True)
    c.bloco(P, (0.12, 0.24, -0.78), (0.88, 0.36, -0.48), METAL, sim=True)
    c.bloco(P, (0.28, 0.06, 0.44), (0.72, 0.24, 0.56), TIRO, neon=True, sim=True)  # jatos nos calcanhares

    P = "RightLowerLeg"
    c.bloco(P, (0.06, 0.4, -0.45), (0.94, 0.96, 0.45), COURO, sim=True)
    c.bloco(P, (0.16, 1.04, -0.5), (0.84, 1.3, -0.38), METAL_ESC, sim=True)

    P = "RightUpperLeg"
    # abas longas do sobretudo vinho acompanhando as coxas
    c.bloco(P, (0.86, 1.38, -0.48), (1.02, 2.28, 0.48), VINHO, sim=True)
    c.bloco(P, (0.16, 1.48, 0.42), (0.96, 2.28, 0.54), VINHO_ESC, sim=True)

    # ---------------- cinturão ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.05, 2.54, -0.55), (1.05, 2.84, 0.55), COURO)
    c.bloco(P, (-0.22, 2.5, -0.61), (0.22, 2.86, -0.54), METAL)

    # ---------------- tronco (jaqueta espacial vinho aberta + camisa cinza) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), VINHO)
    c.bloco(P, (-0.38, 2.86, -0.62), (0.38, 4.26, -0.54), "#3c424f")              # camisa
    c.bloco(P, (0.38, 2.88, -0.64), (1.02, 4.28, -0.54), VINHO_CLARO, sim=True)   # lapelas
    # detalhes metálicos no peito da jaqueta
    for y in (3.35, 3.72, 4.06):
        c.bloco(P, (0.44, y, -0.67), (0.84, y + 0.1, -0.6), METAL_ESC, sim=True)
    c.bloco(P, (-0.86, 4.16, -0.64), (0.86, 4.4, 0.64), VINHO_ESC)                # gola
    # costas do casaco + módulo propulsor compacto
    c.bloco(P, (-0.88, 2.9, 0.56), (0.88, 4.22, 0.66), VINHO_ESC)
    c.bloco(P, (-0.42, 3.35, 0.66), (0.42, 4.02, 0.88), METAL_ESC)
    c.bloco(P, (-0.28, 3.16, 0.7), (0.28, 3.36, 0.84), TIRO, neon=True)

    # ---------------- braços ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), VINHO, sim=True)
    c.bloco(P, (1.0, 4.04, -0.45), (1.84, 4.34, 0.45), VINHO_CLARO, sim=True)     # costura do ombro
    c.bloco(P, (1.0, 3.52, -0.44), (1.84, 3.64, 0.44), METAL_ESC, sim=True)

    P = "RightLowerArm"
    bloco(c, P, inflar(ANTEBRACO, 0.03), VINHO_ESC, sim=True)
    c.bloco(P, (1.0, 2.34, -0.42), (1.8, 2.48, 0.42), COURO, sim=True)

    # ---------------- pistolas elementais duplas (uma em cada mão) ----------------
    for parte, xg in (("RightHand", 1.4), ("LeftHand", -1.4)):
        yg = 2.02
        c.bloco(parte, (xg - 0.07, yg - 0.2, -0.34), (xg + 0.07, yg + 0.06, -0.14), COURO)
        c.bloco(parte, (xg - 0.11, yg - 0.04, -1.24), (xg + 0.11, yg + 0.24, -0.08), METAL)
        c.bloco(parte, (xg - 0.08, yg + 0.18, -1.48), (xg + 0.08, yg + 0.28, -0.22), METAL_ESC)  # cano duplo sup
        c.bloco(parte, (xg - 0.08, yg - 0.02, -1.48), (xg + 0.08, yg + 0.08, -0.8), METAL_ESC)   # cano duplo inf
        c.bloco(parte, (xg - 0.06, yg + 0.08, -1.56), (xg + 0.06, yg + 0.22, -1.44), TIRO, neon=True)

    # ---------------- cabeça (máscara espacial metálica com olhos vermelhos + cabelo no topo) ----------------
    P = "Head"
    bloco(c, P, inflar(CABECA, 0.03), METAL)
    # lentes vermelhas brilhantes
    c.bloco(P, (0.12, 4.94, -0.73), (0.48, 5.18, -0.64), "#1f1215", sim=True, var=False)
    c.bloco(P, (0.16, 4.98, -0.75), (0.44, 5.14, -0.68), VISOR, neon=True, sim=True)
    # respirador frontal metálico
    c.bloco(P, (-0.36, 4.38, -0.76), (0.36, 4.82, -0.64), METAL_ESC)
    c.bloco(P, (-0.18, 4.46, -0.8), (0.18, 4.74, -0.72), METAL)
    c.bloco(P, (0.58, 4.56, -0.36), (0.74, 5.14, 0.24), METAL_ESC, sim=True)      # filtros laterais
    # cabelo castanho-dourado aparecendo aberto no topo da máscara!
    c.bloco(P, (-0.64, 5.56, -0.58), (0.64, 5.84, 0.66), CABELO)
    c.bloco(P, (-0.42, 5.78, -0.48), (0.42, 5.96, 0.44), "#ad7847")

    return c
