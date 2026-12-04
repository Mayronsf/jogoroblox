"""Soberano de Ferro — alto detalhe + armadura quebrável em 3 estágios.

Armadura de aço polido com placas inclinadas, botas chanfradas, manto e capuz
verde-esmeralda em camadas, broches dourados com corrente, mãos blindadas com
dedos articulados e energia arcana verde. Ao perder vida (75% -> 50% -> 25%),
as ombreiras, chapas de aço, parte da capa e metade da máscara quebram expondo
a sub-armadura escura e energia arcana vazando!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, pinstripes

ACO = "#9aa4b0"
ACO_CLARO = "#c8d2dc"
ACO_ESC = "#58606b"
FERRO = "#2d313a"
VERDE = "#1c5e3a"
VERDE_CLARO = "#2c8252"
VERDE_ESC = "#113a23"
COURO = "#4f311f"
OURO = "#d9aa43"
OURO_ESC = "#8f6b22"
ARCANO = "#4dff7c"
ARCANO_CLARO = "#dcffe5"
CICATRIZ = "#5c4a46"


def criar():
    c = Personagem(
        id="Soberano",
        nome="Soberano de Ferro",
        titulo="Monarca de Ferro",
        papel="Tirano",
        descricao="Armadura de aço arcano, capa esmeralda e vontade absoluta. Conforme sofre dano, a armadura estilhaça revelando poder arcano puro.",
        escala=1.0,
        semente=101,
    )
    c.esqueleto(
        raiz=2.6, cintura=2.95, pescoco=4.42,
        ombro=(1.54, 4.08), cotovelo=(1.56, 3.18), pulso=(1.56, 2.34),
        quadril=(0.56, 2.35), joelho=(0.56, 1.38), tornozelo=(0.56, 0.45),
    )

    # ---------------- pés ----------------
    bota_chanfrada(c, "RightFoot", FERRO, ACO, "#1d2026", ACO_CLARO, x0=0.08, x1=1.04, y1=0.44,
                   dano_placa=2, dano_placa_sim=3)

    # ---------------- canelas ----------------
    P = "RightLowerLeg"
    c.bloco(P, (0.14, 0.42, -0.42), (0.98, 1.38, 0.42), FERRO, sim=True)
    c.bloco(P, (0.12, 0.44, -0.46), (1.0, 1.32, 0.46), ACO_ESC, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (0.56, 0.86, -0.5), (0.72, 0.72, 0.16), ACO, rot=(6, 0, 0), sim=True, dano=2, dano_sim=1)
    pinstripes(c, P, 0.34, 0.82, -0.57, 3, (0.22, 0.0, 0.0), (0.06, 0.56, 0.06), ACO_CLARO,
               rot=(6, 0, 0), dano=2, dano_sim=1)
    c.caixa(P, (0.56, 1.34, -0.56), (0.76, 0.42, 0.18), ACO_CLARO, rot=(10, 0, 0), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (0.56, 1.34, -0.64), (0.34, 0.22, 0.08), FERRO, rot=(10, 0, 0), sim=True, dano=1, dano_sim=2)

    # ---------------- coxas ----------------
    P = "RightUpperLeg"
    c.bloco(P, (0.12, 1.36, -0.44), (1.0, 2.36, 0.44), FERRO, sim=True)
    c.bloco(P, (0.1, 1.4, -0.48), (1.02, 2.3, 0.48), ACO_ESC, sim=True, dano=3)
    c.caixa(P, (0.56, 1.86, -0.52), (0.74, 0.68, 0.14), ACO, rot=(-4, 0, 0), sim=True, dano=2, dano_sim=1)
    c.caixa(P, (1.04, 1.88, 0.0), (0.14, 0.72, 0.58), ACO_CLARO, rot=(0, 0, -4), sim=True, dano=1, dano_sim=2)

    # ---------------- quadril (cinturão de couro + túnica verde em camadas) ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.08, 2.3, -0.52), (1.08, 2.95, 0.52), FERRO)
    c.bloco(P, (-1.12, 2.34, -0.56), (1.12, 2.95, 0.56), VERDE_ESC, dano=3)
    c.bloco(P, (-1.16, 2.66, -0.6), (1.16, 2.95, 0.6), COURO)
    c.bloco(P, (-0.3, 2.58, -0.68), (0.3, 3.0, -0.58), OURO)
    c.bloco(P, (-0.16, 2.68, -0.71), (0.16, 2.9, -0.64), VERDE_ESC)
    c.bloco(P, (0.58, 2.48, -0.67), (0.96, 2.88, -0.55), COURO, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.64, 2.74, -0.7), (0.9, 2.84, -0.62), OURO_ESC, sim=True, dano=1, dano_sim=2)
    # túnica inclinada caindo na frente (parte inferior rasga em dano=2)
    c.caixa(P, (0.0, 2.18, -0.6), (1.04, 0.84, 0.12), VERDE, rot=(-6, 0, 0), dano=3)
    c.caixa(P, (0.0, 1.56, -0.64), (1.08, 0.54, 0.12), VERDE_CLARO, rot=(-8, 0, 0), dano=2)
    c.caixa(P, (0.0, 1.32, -0.66), (1.12, 0.12, 0.14), OURO, rot=(-8, 0, 0), dano=2)
    c.bloco(P, (-0.98, 1.65, 0.52), (0.98, 2.66, 0.62), VERDE_ESC, dano=2)

    # ---------------- tronco (chassi arcano + túnica + capa escalonada + broches) ----------------
    P = "UpperTorso"
    c.bloco(P, (-1.08, 2.95, -0.54), (1.08, 4.42, 0.54), FERRO)                       # sub-armadura escura
    c.bloco(P, (-0.42, 3.44, -0.6), (0.42, 3.96, -0.5), ARCANO, neon=True)            # reator arcano interno
    c.bloco(P, (-1.18, 2.95, -0.58), (1.18, 4.42, 0.58), VERDE, dano=3)
    c.caixa(P, (0.62, 3.74, -0.64), (0.86, 0.96, 0.14), VERDE_CLARO, rot=(6, -6, 0), sim=True, dano=2, dano_sim=3)
    # broches dourados octogonais + corrente no peito
    c.caixa(P, (0.84, 4.14, -0.68), (0.42, 0.42, 0.14), OURO, rot=(0, 0, 45), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.84, 4.14, -0.71), (0.24, 0.24, 0.1), OURO_ESC, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.64, 4.06, -0.7), (0.64, 4.16, -0.62), OURO, dano=2)
    # capa verde em camadas inclinadas (as camadas de baixo rasgam em dano=1 e dano=2!)
    c.bloco(P, (-1.18, 4.2, -0.64), (1.18, 4.48, 0.7), VERDE_ESC)
    c.caixa(P, (0.0, 3.62, 0.74), (2.48, 1.56, 0.16), VERDE, rot=(8, 0, 0), dano=3)
    c.caixa(P, (0.0, 2.26, 0.88), (2.62, 1.48, 0.16), VERDE_ESC, rot=(10, 0, 0), dano=2)
    c.caixa(P, (0.0, 0.98, 1.02), (2.74, 1.38, 0.16), VERDE, rot=(12, 0, 0), dano=1)
    c.caixa(P, (0.0, 0.34, 1.1), (2.78, 0.14, 0.18), OURO, rot=(12, 0, 0), dano=1)

    # ---------------- braços (placas de aço + dedos articulados conjurando) ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.18, 3.16, -0.38), (1.94, 4.18, 0.38), FERRO, sim=True)
    c.bloco(P, (1.16, 3.2, -0.43), (1.96, 4.02, 0.43), ACO, sim=True, dano=3, dano_sim=2)
    # ombreira inclinada pesada com manto verde
    c.caixa(P, (1.64, 4.18, 0.0), (1.12, 0.62, 1.16), ACO_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.62, 4.46, 0.0), (0.94, 0.18, 0.96), VERDE, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.16, 3.3, -0.46), (1.98, 3.44, 0.46), FERRO, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.16, 2.34, -0.4), (1.96, 3.22, 0.4), FERRO, sim=True)
    c.bloco(P, (1.14, 2.38, -0.45), (1.98, 3.12, 0.45), ACO, sim=True, dano=2, dano_sim=3)
    pinstripes(c, P, 1.98, 2.74, -0.22, 3, (0.0, 0.0, 0.22), (0.08, 0.5, 0.07), ACO_CLARO,
               rot=(0, 0, 4), dano=1, dano_sim=2)
    c.bloco(P, (1.46, 2.58, -0.5), (1.66, 2.88, -0.44), ARCANO, neon=True, sim=True)

    # mãos blindadas abertas com dedos articulados conjurando magia arcana!
    mao_aberta(c, "RightHand", 1.56, 2.34, ACO, ACO_CLARO, ACO_ESC, sim=True)
    c.caixa("RightHand", (1.56, 1.52, -0.28), (0.48, 0.34, 0.44), ARCANO, neon=True, rot=(14, 18, 12))
    c.caixa("RightHand", (1.56, 1.48, -0.28), (0.24, 0.2, 0.24), ARCANO_CLARO, neon=True, rot=(0, 45, 0))
    c.caixa("LeftHand", (-1.56, 1.56, -0.24), (0.38, 0.28, 0.36), ARCANO, neon=True, rot=(-12, 22, -10))

    # ---------------- cabeça (sub-face sombria + máscara de aço quebrável + capuz) ----------------
    P = "Head"
    # núcleo interno sob a máscara (aparece em 25% HP com olhos arcanos ardentes!)
    c.bloco(P, (-0.54, 4.44, -0.54), (0.54, 5.5, 0.54), FERRO)
    c.bloco(P, (-0.46, 4.5, -0.58), (0.46, 5.2, -0.48), CICATRIZ)
    c.caixa(P, (0.25, 5.04, -0.62), (0.26, 0.1, 0.06), ARCANO, neon=True, rot=(0, 0, 8), sim=True)
    # máscara de ferro severa (metade esquerda quebra em dano=3!)
    c.bloco(P, (-0.58, 4.44, -0.62), (0.02, 5.56, 0.56), ACO, dano=3)
    c.bloco(P, (0.02, 4.44, -0.62), (0.58, 5.56, 0.56), ACO)
    c.caixa(P, (0.26, 5.22, -0.66), (0.52, 0.18, 0.12), ACO_CLARO, rot=(0, 0, 8), sim=True, dano=0, dano_sim=3)
    c.bloco(P, (0.1, 4.94, -0.66), (0.44, 5.14, -0.58), "#090c0a", var=False, sim=True, dano=0, dano_sim=3)
    c.bloco(P, (0.14, 4.98, -0.68), (0.38, 5.1, -0.62), ARCANO, neon=True, sim=True, dano=0, dano_sim=3)
    c.bloco(P, (-0.08, 4.78, -0.7), (0.08, 5.16, -0.58), ACO_CLARO)
    c.bloco(P, (-0.46, 4.48, -0.67), (0.46, 4.82, -0.58), ACO_ESC, dano=3)
    for x in (-0.3, -0.14, 0.0, 0.14, 0.3):
        c.bloco(P, (x - 0.035, 4.52, -0.7), (x + 0.035, 4.78, -0.64), FERRO, dano=3)
    # capuz verde estruturado (aba frontal rasga em dano=2)
    c.caixa(P, (0.0, 5.66, -0.04), (1.56, 0.44, 1.62), VERDE, rot=(5, 0, 0), dano=2)
    c.bloco(P, (-0.8, 4.38, -0.54), (0.8, 5.58, 0.8), VERDE, dano=3)
    c.caixa(P, (0.7, 4.98, -0.58), (0.24, 1.12, 0.36), VERDE_CLARO, rot=(0, 12, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.42, 5.4, 0.72), (0.42, 5.9, 1.02), VERDE_ESC, dano=2)

    return c
