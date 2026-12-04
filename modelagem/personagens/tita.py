"""Titã Eterno — alto detalhe + armadura quebrável em 3 estágios (escala 1,5x).

Armadura dourada de conquista com placas inclinadas, manopla dourada com dedos
articulados e as 6 gemas brilhantes na mão esquerda, espada de lâmina dupla na
direita e desgaste progressivo que estilhaça ombreiras, couraça e o elmo dourado
em 25% HP, revelando a cabeça roxa careca de guerra com queixo sulcado!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes

PELE = "#7d548a"
PELE_CLARA = "#996ca6"
PELE_ESC = "#573761"
OURO = "#d9a738"
OURO_CLARO = "#f2c657"
OURO_ESC = "#99701c"
AZUL = "#1c2640"
AZUL_CLARO = "#2e3d63"
ACO = "#7f8896"
ACO_CLARO = "#c4cedb"
OLHO = "#a6d8ff"

GEMA_PODER = "#b54dff"
GEMA_ESPACO = "#38a6ff"
GEMA_REAL = "#ff3344"
GEMA_ALMA = "#ff9429"
GEMA_TEMPO = "#38ff7a"
GEMA_MENTE = "#fff05c"


def criar():
    c = Personagem(
        id="Tita",
        nome="Titã Eterno",
        titulo="Conquistador Cósmico",
        papel="Tirano",
        descricao="Armadura dourada de conquistador, espada de lâmina dupla e manopla das seis gemas. Perde a armadura em combate até ficar no visual de batalha final.",
        escala=1.5,
        semente=129,
    )
    c.esqueleto(
        raiz=2.58, cintura=2.92, pescoco=4.42,
        ombro=(1.66, 4.06), cotovelo=(1.7, 3.16), pulso=(1.7, 2.3),
        quadril=(0.58, 2.34), joelho=(0.58, 1.38), tornozelo=(0.58, 0.45),
    )

    # ---------------- pés ----------------
    bota_chanfrada(c, "RightFoot", AZUL, OURO, "#141a2b", OURO_CLARO, x0=0.06, x1=1.1, y1=0.46,
                   dano_placa=2, dano_placa_sim=3)

    # ---------------- canelas ----------------
    P = "RightLowerLeg"
    c.bloco(P, (0.14, 0.44, -0.44), (1.02, 1.38, 0.44), AZUL, sim=True)
    c.bloco(P, (0.1, 0.46, -0.5), (1.06, 1.34, 0.5), OURO, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (0.58, 0.88, -0.54), (0.76, 0.72, 0.16), OURO_CLARO, rot=(6, 0, 0), sim=True, dano=2, dano_sim=1)
    pinstripes(c, P, 0.34, 0.82, -0.61, 3, (0.24, 0.0, 0.0), (0.06, 0.54, 0.06), AZUL_CLARO,
               rot=(6, 0, 0), dano=2, dano_sim=1)
    c.caixa(P, (0.58, 1.34, -0.6), (0.76, 0.42, 0.18), OURO_CLARO, rot=(10, 0, 0), sim=True, dano=1, dano_sim=2)

    # ---------------- coxas ----------------
    P = "RightUpperLeg"
    c.bloco(P, (0.1, 1.34, -0.5), (1.06, 2.36, 0.5), AZUL, sim=True)
    c.caixa(P, (0.58, 1.84, -0.56), (0.76, 0.66, 0.14), OURO_ESC, rot=(-4, 0, 0), sim=True, dano=2, dano_sim=1)
    c.caixa(P, (1.08, 1.88, 0.0), (0.14, 0.72, 0.6), OURO, rot=(0, 0, -4), sim=True, dano=1, dano_sim=2)

    # ---------------- quadril ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.18, 2.28, -0.6), (1.18, 2.94, 0.6), AZUL)
    c.bloco(P, (-1.22, 2.66, -0.64), (1.22, 2.94, 0.64), OURO, dano=3)
    c.bloco(P, (-0.34, 2.56, -0.7), (0.34, 2.98, -0.58), OURO_CLARO, dano=2)
    c.caixa(P, (0.0, 2.08, -0.66), (1.04, 1.06, 0.14), OURO_ESC, rot=(-6, 0, 0), dano=2)
    c.caixa(P, (0.0, 1.54, -0.7), (1.08, 0.14, 0.16), OURO_CLARO, rot=(-6, 0, 0), dano=2)
    c.bloco(P, (-0.98, 1.68, 0.54), (0.98, 2.66, 0.64), OURO_ESC, dano=1)

    # ---------------- tronco (túnica azul por baixo + grande couraça dourada quebrável!) ----------------
    P = "UpperTorso"
    c.bloco(P, (-1.22, 2.92, -0.62), (1.22, 4.46, 0.62), AZUL)                        # túnica interna de batalha
    c.caixa(P, (0.56, 3.84, -0.66), (0.92, 0.66, 0.12), AZUL_CLARO, rot=(6, -6, 0), sim=True)
    # couraça dourada de conquista (quebra em dano=2 direita e dano=3 esquerda!)
    c.caixa(P, (0.62, 3.92, -0.74), (1.08, 0.84, 0.18), OURO, rot=(8, -8, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.64, 3.94, -0.81), (0.86, 0.64, 0.1), OURO_CLARO, rot=(8, -8, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.22, 3.56, -0.82), (0.22, 4.32, -0.68), AZUL_CLARO, dano=3)
    for i, y in enumerate((3.04, 3.26)):
        c.caixa(P, (0.44, y, -0.72), (0.82, 0.14, 0.12), OURO_ESC, rot=(0, 0, 12), sim=True, dano=2 + i)
    c.bloco(P, (-1.04, 4.34, -0.52), (1.04, 4.66, 0.64), OURO_ESC, dano=2)
    c.bloco(P, (-1.08, 3.06, 0.64), (1.08, 4.38, 0.78), OURO, dano=3)

    # ---------------- braços ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.24, 3.14, -0.48), (2.16, 4.24, 0.48), PELE, sim=True)               # bíceps roxo
    c.caixa(P, (1.74, 4.24, 0.0), (1.22, 0.76, 1.24), OURO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.76, 4.56, 0.0), (1.02, 0.18, 1.02), OURO_CLARO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.72, 3.74, 0.0), (1.16, 0.24, 1.16), AZUL_CLARO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.26, 2.28, -0.44), (2.14, 3.18, 0.44), PELE)
    c.bloco(P, (1.22, 2.32, -0.5), (2.18, 3.14, 0.5), OURO, dano=2)
    c.bloco(P, (1.2, 2.34, -0.52), (2.2, 2.5, 0.52), OURO_CLARO, dano=2)

    # punho direito esculpido segurando a ESPADA DE LÂMINA DUPLA
    mao_fechada(c, "RightHand", 1.7, 2.3, PELE, PELE_CLARA, PELE_ESC, cor_guarda=OURO, sim=False,
                dano_guarda=2, escala_x=1.25)
    xs, ys = 1.7, 1.96
    c.bloco("RightHand", (xs - 0.1, ys - 0.1, -0.82), (xs + 0.1, ys + 0.1, 0.82), OURO_ESC)
    c.bloco("RightHand", (xs - 0.18, ys - 0.18, -0.92), (xs + 0.18, ys + 0.18, -0.76), OURO)
    c.bloco("RightHand", (xs - 0.18, ys - 0.18, 0.76), (xs + 0.18, ys + 0.18, 0.92), OURO)
    c.caixa("RightHand", (xs, ys - 0.02, -2.02), (0.12, 0.34, 2.25), ACO)
    c.caixa("RightHand", (xs, ys - 0.12, -2.18), (0.07, 0.24, 2.55), ACO_CLARO, rot=(4, 0, 0))
    c.caixa("RightHand", (xs, ys - 0.02, 2.02), (0.12, 0.34, 2.25), ACO)
    c.caixa("RightHand", (xs, ys - 0.12, 2.18), (0.07, 0.24, 2.55), ACO_CLARO, rot=(-4, 0, 0))

    # MANOPLA DOURADA COM DEDOS ARTICULADOS + 6 GEMAS NEON (mão esquerda, nunca quebra!)
    P = "LeftLowerArm"
    c.bloco(P, (-2.24, 2.26, -0.54), (-1.18, 3.22, 0.54), OURO_CLARO)
    c.bloco(P, (-2.28, 2.98, -0.58), (-1.16, 3.16, 0.58), OURO_ESC)
    c.bloco(P, (-2.28, 2.34, -0.58), (-1.16, 2.52, 0.58), OURO_ESC)

    P = "LeftHand"
    mao_fechada(c, P, -1.72, 2.3, OURO_CLARO, OURO, OURO_ESC, cor_junta=OURO_ESC, sim=False, escala_x=1.3)
    c.bloco(P, (-2.26, 1.94, -0.48), (-1.18, 2.24, 0.48), OURO_CLARO)
    # 6 gemas neon brilhando!
    c.bloco(P, (-2.35, 1.96, -0.42), (-2.2, 2.12, -0.26), GEMA_PODER, neon=True)
    c.bloco(P, (-2.35, 1.96, -0.2), (-2.2, 2.12, -0.04), GEMA_ESPACO, neon=True)
    c.bloco(P, (-2.35, 1.96, 0.02), (-2.2, 2.12, 0.18), GEMA_REAL, neon=True)
    c.bloco(P, (-2.35, 1.96, 0.24), (-2.2, 2.12, 0.4), GEMA_ALMA, neon=True)
    c.bloco(P, (-2.38, 2.1, -0.14), (-2.22, 2.32, 0.14), GEMA_MENTE, neon=True)
    c.bloco(P, (-1.94, 1.94, -0.62), (-1.72, 2.12, -0.48), GEMA_TEMPO, neon=True)

    # ---------------- cabeça (cabeça roxa careca com queixo sulcado + elmo dourado quebrável!) ----------------
    P = "Head"
    c.bloco(P, (-0.62, 4.4, -0.64), (0.62, 5.58, 0.62), PELE)
    c.bloco(P, (-0.54, 5.52, -0.54), (0.54, 5.66, 0.54), PELE_CLARA)                  # topo careca
    c.bloco(P, (-0.64, 4.38, -0.69), (0.64, 4.8, -0.48), PELE_CLARA)
    for x in (-0.32, -0.16, 0.0, 0.16, 0.32):
        c.bloco(P, (x - 0.03, 4.4, -0.72), (x + 0.03, 4.62, -0.65), PELE_ESC)
    c.bloco(P, (-0.34, 4.64, -0.71), (0.34, 4.72, -0.65), PELE_ESC)
    c.caixa(P, (0.28, 5.18, -0.69), (0.42, 0.14, 0.12), PELE_ESC, rot=(0, 0, 8), sim=True)
    c.bloco(P, (0.14, 4.94, -0.69), (0.44, 5.1, -0.62), "#14101c", sim=True, var=False)
    c.bloco(P, (0.18, 4.98, -0.71), (0.4, 5.06, -0.65), OLHO, neon=True, sim=True)
    # elmo dourado (estilhaça em 25% HP revelando a cabeça careca!)
    c.bloco(P, (-0.7, 5.24, -0.7), (0.7, 5.76, 0.72), OURO, dano=3)
    c.bloco(P, (-0.72, 4.42, -0.34), (0.72, 5.56, 0.74), OURO, dano=3)
    c.caixa(P, (0.63, 4.84, -0.48), (0.22, 0.84, 0.4), OURO_CLARO, rot=(0, 10, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.14, 5.14, -0.76), (0.14, 5.84, 0.68), OURO_CLARO, dano=2)
    c.bloco(P, (-0.72, 5.22, -0.73), (0.72, 5.34, 0.72), AZUL_CLARO, dano=3)

    return c
