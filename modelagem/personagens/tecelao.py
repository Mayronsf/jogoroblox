"""Aranha Ágil, herói acrobático de controle (inspirado no print).

Traje colado vermelho-carmesim e azul-marinho com linhas negras, grandes lentes
brancas brilhantes contornadas de preto na máscara, lançadores metálicos nos
pulsos e pernas leves de escalador.
"""

from voxel import Personagem
from personagens._base import (
    ESQUELETO, CABECA, TRONCO, CINTURA, BRACO, ANTEBRACO, MAO, COXA, CANELA, PE,
    bloco, inflar, corpo_padrao,
)

VERMELHO = "#c4232b"
VERMELHO_ESC = "#8f181f"
AZUL = "#1c3366"
AZUL_ESC = "#132347"
PRETO = "#17171f"
OURO = "#d9a944"
PRATA = "#9aa3b0"
LENTE = "#eef8ff"


def criar():
    c = Personagem(
        id="Tecelao",
        nome="Tecelão Noturno",
        titulo="Acrobata Urbano",
        papel="Controle",
        descricao="Salta entre torres e imobiliza inimigos em pleno ar. Difícil de acertar e impossível de prender.",
        semente=103,
    )
    c.esqueleto(**ESQUELETO)

    corpo_padrao(
        c,
        pele=VERMELHO,
        tronco=VERMELHO,
        cintura=AZUL,
        braco=VERMELHO,
        antebraco=AZUL,
        mao=VERMELHO,
        coxa=AZUL,
        canela=VERMELHO,
        pe=VERMELHO,
    )

    # ---------------- botas vermelhas com sola escura ----------------
    P = "RightFoot"
    c.bloco(P, (0.04, 0.0, -0.74), (0.96, 0.36, 0.46), VERMELHO, sim=True)
    c.bloco(P, (0.04, 0.0, -0.76), (0.96, 0.08, 0.48), PRETO, sim=True)

    P = "RightLowerLeg"
    c.bloco(P, (0.06, 0.4, -0.45), (0.94, 1.12, 0.45), VERMELHO, sim=True)        # bota alta vermelha
    c.bloco(P, (0.05, 1.06, -0.46), (0.95, 1.15, 0.46), PRETO, sim=True)          # friso
    c.bloco(P, (0.06, 1.15, -0.45), (0.94, 1.32, 0.45), AZUL, sim=True)

    P = "RightUpperLeg"
    c.bloco(P, (0.04, 1.32, -0.47), (0.96, 2.3, 0.47), AZUL, sim=True)
    c.bloco(P, (0.88, 1.36, -0.18), (0.99, 2.26, 0.18), VERMELHO, sim=True)       # faixa lateral

    # ---------------- cintura (cinto vermelho em V) ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.03, 2.58, -0.54), (1.03, 2.86, 0.54), VERMELHO)
    c.bloco(P, (-0.52, 2.34, -0.55), (0.52, 2.6, -0.48), VERMELHO)
    c.bloco(P, (-1.04, 2.54, -0.55), (1.04, 2.6, 0.55), PRETO)

    # ---------------- tronco (peitoral vermelho + laterais azuis + emblema aracnídeo) ----------------
    P = "UpperTorso"
    c.bloco(P, (-1.03, 2.85, -0.58), (1.03, 4.3, 0.58), AZUL)
    # painel vermelho central frente e costas
    c.bloco(P, (-0.72, 2.86, -0.61), (0.72, 4.32, -0.52), VERMELHO)
    c.bloco(P, (-0.72, 2.86, 0.52), (0.72, 4.32, 0.61), VERMELHO)
    c.bloco(P, (-1.04, 3.88, -0.61), (1.04, 4.32, 0.61), VERMELHO)                # faixa dos ombros
    # filetes pretos e dourados formando o emblema no peito
    c.bloco(P, (-0.14, 3.45, -0.64), (0.14, 3.92, -0.58), PRETO)                  # corpo do emblema
    c.bloco(P, (-0.1, 3.52, -0.66), (0.1, 3.84, -0.61), OURO)
    for y, dx in ((3.84, 0.52), (3.68, 0.58), (3.5, 0.46)):
        c.bloco(P, (0.14, y - 0.04, -0.64), (dx, y + 0.04, -0.59), PRETO, sim=True)
    # emblema grande nas costas
    c.bloco(P, (-0.22, 3.35, 0.59), (0.22, 3.96, 0.65), PRETO)
    for y, dx in ((3.88, 0.58), (3.66, 0.64), (3.42, 0.52)):
        c.bloco(P, (0.22, y - 0.05, 0.59), (dx, y + 0.05, 0.65), PRETO, sim=True)
    # borda preta separando vermelho e azul
    c.bloco(P, (0.7, 2.86, -0.62), (0.77, 3.9, -0.55), PRETO, sim=True)

    # ---------------- braços (faixas vermelhas + lançadores de teia nos pulsos) ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.0, 3.16, -0.41), (1.8, 4.3, 0.41), AZUL, sim=True)
    c.bloco(P, (1.0, 3.8, -0.43), (1.82, 4.32, 0.43), VERMELHO, sim=True)
    c.bloco(P, (1.68, 3.16, -0.22), (1.83, 4.32, 0.22), VERMELHO, sim=True)       # faixa externa
    c.bloco(P, (1.0, 3.74, -0.44), (1.84, 3.82, 0.44), PRETO, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.4), (1.78, 3.16, 0.4), AZUL, sim=True)
    c.bloco(P, (1.68, 2.3, -0.2), (1.81, 3.16, 0.2), VERMELHO, sim=True)
    # lançadores de teia metálicos nos pulsos
    c.bloco(P, (1.0, 2.34, -0.45), (1.82, 2.56, 0.45), PRETO, sim=True)
    c.bloco(P, (1.28, 2.36, -0.5), (1.52, 2.54, -0.42), PRATA, sim=True)

    P = "RightHand"
    c.bloco(P, (1.01, 1.85, -0.4), (1.79, 2.3, 0.4), VERMELHO, sim=True)
    c.bloco(P, (1.01, 2.22, -0.42), (1.79, 2.3, 0.42), PRETO, sim=True)

    # ---------------- cabeça (máscara com grandes lentes brancas contornadas de preto) ----------------
    P = "Head"
    bloco(c, P, inflar(CABECA, 0.03), VERMELHO)
    # linhas discretas de teia na máscara
    c.bloco(P, (-0.03, 4.32, -0.7), (0.03, 5.62, 0.69), VERMELHO_ESC)
    c.bloco(P, (-0.7, 5.36, -0.7), (0.7, 5.42, 0.7), VERMELHO_ESC)
    # lentes grandes e expressivas (moldura preta + interior branco-brilhante)
    c.bloco(P, (0.1, 4.86, -0.72), (0.58, 5.28, -0.64), PRETO, sim=True, var=False)
    c.bloco(P, (0.18, 4.92, -0.74), (0.52, 5.2, -0.68), LENTE, neon=True, sim=True)
    # chanfro diagonal superior da moldura para dar olhar ágil
    c.bloco(P, (0.08, 5.14, -0.75), (0.3, 5.28, -0.68), PRETO, sim=True, var=False)

    return c
