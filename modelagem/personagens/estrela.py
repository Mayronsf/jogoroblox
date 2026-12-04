"""Sentinela da Estrela, herói tático de vanguarda.

Traje tático azul-marinho com listras vermelhas e brancas no abdômen, estrela
prateada no peito, capacete azul com pequenas asas laterais e queixo exposto,
botas e luvas vermelhas/couro e escudo redondo tricolor no antebraço esquerdo.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao, olhos, boca,
)

PELE = "#e0b090"
AZUL = "#1c3f7a"
AZUL_CLARO = "#2b59a6"
AZUL_ESC = "#122952"
VERMELHO = "#b82328"
VERMELHO_ESC = "#85171b"
BRANCO = "#eceef2"
COURO = "#5c3b24"
COURO_ESC = "#3d2515"
PRATA = "#cfd6e0"


def criar():
    c = Personagem(
        id="Estrela",
        nome="Sentinela da Estrela",
        titulo="Primeiro Escudo",
        papel="Tanque",
        descricao="Líder incansável na linha de frente. Bloqueia qualquer rajada com o escudo de liga indestrutível e o arremessa em ricochete.",
        semente=113,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=PELE,
        tronco=AZUL,
        cintura=AZUL_ESC,
        braco=AZUL,
        antebraco=AZUL,
        mao=VERMELHO_ESC,
        coxa=AZUL_ESC,
        canela=AZUL_ESC,
        pe=VERMELHO_ESC,
    )

    # ---------------- botas vermelhas/couro ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.4, 0.48), VERMELHO_ESC, sim=True)
    c.bloco(P, (0.04, 0.0, -0.78), (0.96, 0.08, 0.5), COURO_ESC, sim=True)

    P = "RightLowerLeg"
    c.bloco(P, (0.05, 0.4, -0.46), (0.95, 1.08, 0.46), VERMELHO_ESC, sim=True)
    c.bloco(P, (0.04, 0.96, -0.48), (0.96, 1.12, 0.48), VERMELHO, sim=True)       # dobra da bota
    c.bloco(P, (0.18, 1.12, -0.51), (0.82, 1.36, -0.38), AZUL_CLARO, sim=True)    # joelheira

    P = "RightUpperLeg"
    bloco(c, P, inflar(COXA, 0.03), AZUL, sim=True)
    c.bloco(P, (0.88, 1.48, -0.2), (1.0, 2.24, 0.2), VERMELHO, sim=True)          # faixa tática

    # ---------------- cinturão tático de couro ----------------
    P = "LowerTorso"
    bloco(c, P, inflar(CINTURA, 0.03), AZUL)
    c.bloco(P, (-1.06, 2.54, -0.57), (1.06, 2.86, 0.57), COURO)
    c.bloco(P, (-0.22, 2.5, -0.63), (0.22, 2.88, -0.55), PRATA)                   # fivela
    for x in (-0.72, -0.42, 0.42, 0.72):
        c.bloco(P, (x - 0.12, 2.42, -0.63), (x + 0.12, 2.78, -0.54), COURO_ESC)

    # ---------------- tronco (peitoral azul com estrela + listras no abdômen) ----------------
    P = "UpperTorso"
    bloco(c, P, inflar(TRONCO, 0.04), AZUL)
    # listras verticais vermelhas e brancas no abdômen
    c.bloco(P, (-0.98, 2.86, -0.63), (0.98, 3.48, -0.54), BRANCO)
    for x in (-0.72, 0.0, 0.72):
        c.bloco(P, (x - 0.16, 2.86, -0.65), (x + 0.16, 3.48, -0.56), VERMELHO)
    # peitoral azul escuro + estrela prateada no centro
    c.bloco(P, (-1.0, 3.48, -0.64), (1.0, 4.28, -0.54), AZUL_CLARO)
    c.bloco(P, (-0.12, 3.6, -0.69), (0.12, 4.16, -0.6), PRATA)                    # estrela vertical
    c.bloco(P, (-0.28, 3.78, -0.69), (0.28, 3.98, -0.6), PRATA)                   # estrela horizontal
    c.bloco(P, (-0.2, 3.68, -0.68), (0.2, 4.08, -0.6), PRATA)
    # alças de couro dos ombros até o cinto
    c.bloco(P, (0.52, 3.48, -0.67), (0.72, 4.32, 0.64), COURO, sim=True)
    # suporte magnético do escudo nas costas
    c.bloco(P, (-0.28, 3.46, 0.56), (0.28, 4.02, 0.66), COURO_ESC)

    # ---------------- braços ----------------
    P = "RightUpperArm"
    bloco(c, P, inflar(BRACO, 0.04), AZUL_CLARO, sim=True)
    c.bloco(P, (0.98, 3.86, -0.46), (1.88, 4.36, 0.46), AZUL, sim=True)
    c.bloco(P, (1.0, 3.36, -0.44), (1.84, 3.52, 0.44), BRANCO, sim=True)          # faixa branca no braço

    P = "RightLowerArm"
    c.bloco(P, (1.0, 2.84, -0.41), (1.8, 3.16, 0.41), BRANCO, sim=True)
    c.bloco(P, (0.98, 2.28, -0.45), (1.84, 2.86, 0.45), VERMELHO_ESC, sim=True)   # luva alta
    c.bloco(P, (0.97, 2.78, -0.47), (1.85, 2.9, 0.47), VERMELHO, sim=True)

    P = "RightHand"
    bloco(c, P, inflar(MAO, 0.03), VERMELHO_ESC, sim=True)

    # ---------------- escudo redondo voxel (antebraço esquerdo, lado de fora) ----------------
    P = "LeftLowerArm"
    x0, x1 = -2.06, -1.9
    cy, cz = 2.66, 0.0
    c.bloco(P, (x1, cy - 0.14, -0.22), (-1.78, cy + 0.14, 0.22), COURO_ESC)       # alça
    # anel externo vermelho (octógono voxel formado por 2 retângulos cruzados)
    c.bloco(P, (x0, cy - 0.96, cz - 0.58), (x1, cy + 0.96, cz + 0.58), VERMELHO)
    c.bloco(P, (x0, cy - 0.58, cz - 0.96), (x1, cy + 0.58, cz + 0.96), VERMELHO)
    c.bloco(P, (x0, cy - 0.78, cz - 0.78), (x1, cy + 0.78, cz + 0.78), VERMELHO)
    # anel branco
    c.bloco(P, (x0 - 0.03, cy - 0.74, cz - 0.44), (x0 + 0.02, cy + 0.74, cz + 0.44), BRANCO)
    c.bloco(P, (x0 - 0.03, cy - 0.44, cz - 0.74), (x0 + 0.02, cy + 0.44, cz + 0.74), BRANCO)
    c.bloco(P, (x0 - 0.03, cy - 0.6, cz - 0.6), (x0 + 0.02, cy + 0.6, cz + 0.6), BRANCO)
    # segundo anel vermelho
    c.bloco(P, (x0 - 0.06, cy - 0.54, cz - 0.34), (x0 - 0.01, cy + 0.54, cz + 0.34), VERMELHO)
    c.bloco(P, (x0 - 0.06, cy - 0.34, cz - 0.54), (x0 - 0.01, cy + 0.34, cz + 0.54), VERMELHO)
    c.bloco(P, (x0 - 0.06, cy - 0.44, cz - 0.44), (x0 - 0.01, cy + 0.44, cz + 0.44), VERMELHO)
    # centro azul com estrela prateada
    c.bloco(P, (x0 - 0.09, cy - 0.34, cz - 0.34), (x0 - 0.04, cy + 0.34, cz + 0.34), AZUL_CLARO)
    c.bloco(P, (x0 - 0.13, cy - 0.22, cz - 0.08), (x0 - 0.07, cy + 0.22, cz + 0.08), PRATA)
    c.bloco(P, (x0 - 0.13, cy - 0.08, cz - 0.22), (x0 - 0.07, cy + 0.08, cz + 0.22), PRATA)

    # ---------------- cabeça (capacete azul com asas laterais + queixo exposto) ----------------
    P = "Head"
    olhos(c, y=4.98, x=0.26, iris="#1e4a8a", larg=0.22, alt=0.14)
    boca(c, "#9e624b", y=4.54, larg=0.3, alt=0.06)
    # capacete cobrindo topo, laterais, testa e nuca (deixando olhos e queixo livres)
    c.bloco(P, (-0.7, 5.14, -0.71), (0.7, 5.72, 0.72), AZUL)                      # testa e topo
    c.bloco(P, (-0.72, 4.44, -0.35), (0.72, 5.56, 0.74), AZUL)                    # laterais e nuca
    c.bloco(P, (0.54, 4.44, -0.69), (0.72, 5.16, -0.3), AZUL_CLARO, sim=True)     # tira da bochecha
    c.bloco(P, (-0.68, 4.3, -0.68), (0.68, 4.4, -0.35), COURO)                    # alça do queixo
    # emblema prateado pequeno na testa
    c.bloco(P, (-0.1, 5.3, -0.75), (0.1, 5.56, -0.68), PRATA)
    # pequenas asas brancas laterais no capacete
    c.bloco(P, (0.7, 5.12, -0.18), (0.82, 5.38, 0.34), BRANCO, sim=True)
    c.bloco(P, (0.72, 5.32, 0.14), (0.84, 5.52, 0.56), BRANCO, sim=True)

    return c
