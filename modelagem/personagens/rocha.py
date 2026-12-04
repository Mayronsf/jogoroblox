"""Montanha Viva, tanque rochoso do Quarteto (escala 1,35x).

Gigante parrudo feito de placas de rocha laranja-terracota rachadas, sobrancelha
de pedra saliente sobre olhos azuis expressivos, punhos colossais de pedra e
calça azul-celeste com cinturão branco do Quarteto.
"""

from voxel import Personagem

PEDRA = "#cf6d2b"
PEDRA_CLARA = "#e88a43"
PEDRA_ESC = "#994b1a"
FENDA = "#5c2a0c"
AZUL = "#1e74c4"
AZUL_ESC = "#134d85"
BRANCO = "#eef2f7"
OLHO = "#66c7ff"


def criar():
    c = Personagem(
        id="Rocha",
        nome="Montanha Viva",
        titulo="Punho de Pedra",
        papel="Tanque",
        descricao="Pele de rocha maciça capaz de parar um trem. Vai sempre direto para o meio da briga sem recuar.",
        escala=1.35,
        semente=128,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.92, pescoco=4.42,
        ombro=(1.68, 4.04), cotovelo=(1.74, 3.12), pulso=(1.74, 2.24),
        quadril=(0.6, 2.34), joelho=(0.6, 1.36), tornozelo=(0.6, 0.44),
    )

    # ---------------- pés de rocha descalços ----------------
    P = "RightFoot"
    c.bloco(P, (0.06, 0.0, -0.82), (1.14, 0.48, 0.54), PEDRA, sim=True)
    for dx in (0.16, 0.46, 0.76, 0.98):
        c.bloco(P, (dx - 0.09, 0.0, -0.92), (dx + 0.09, 0.28, -0.78), PEDRA_CLARA, sim=True)
    c.bloco(P, (0.06, 0.0, -0.84), (1.14, 0.08, 0.54), FENDA, sim=True)

    # ---------------- canelas de pedra (ou barra da calça azul + canelas de rocha) ----------------
    P = "RightLowerLeg"
    c.bloco(P, (0.1, 0.44, -0.52), (1.1, 1.38, 0.52), PEDRA, sim=True)
    c.bloco(P, (0.18, 0.56, -0.58), (0.98, 1.18, -0.44), PEDRA_CLARA, sim=True)   # placa rochosa
    c.bloco(P, (0.2, 1.14, -0.62), (1.0, 1.48, -0.4), PEDRA_ESC, sim=True)        # joelho de pedra

    # ---------------- coxas (calção azul-celeste do Quarteto) ----------------
    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.44, -0.56), (1.14, 2.36, 0.56), AZUL, sim=True)
    c.bloco(P, (0.05, 1.42, -0.58), (1.15, 1.54, 0.58), AZUL_ESC, sim=True)

    # ---------------- cinturão branco do Quarteto ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.2, 2.28, -0.62), (1.2, 2.94, 0.62), AZUL)
    c.bloco(P, (-1.24, 2.66, -0.66), (1.24, 2.94, 0.66), BRANCO)
    c.bloco(P, (-0.32, 2.58, -0.72), (0.32, 2.98, -0.6), AZUL_ESC)
    c.bloco(P, (-0.18, 2.68, -0.75), (0.18, 2.88, -0.66), BRANCO)

    # ---------------- tronco maciço em blocos de rocha rachada ----------------
    P = "UpperTorso"
    c.bloco(P, (-1.28, 2.92, -0.68), (1.28, 4.46, 0.68), FENDA)                   # base escura das fendas
    # grandes placas rochosas formando o peitoral e costas com frestas entre elas!
    c.bloco(P, (0.06, 3.68, -0.8), (1.24, 4.42, -0.52), PEDRA, sim=True)          # peitoral
    c.bloco(P, (0.14, 3.76, -0.84), (1.14, 4.32, -0.72), PEDRA_CLARA, sim=True)
    c.bloco(P, (0.06, 2.98, -0.76), (0.64, 3.6, -0.54), PEDRA_CLARA, sim=True)    # abdômen rochoso
    c.bloco(P, (0.7, 3.0, -0.74), (1.24, 3.6, -0.54), PEDRA_ESC, sim=True)
    c.bloco(P, (-1.22, 4.42, -0.34), (1.22, 4.74, 0.66), PEDRA_ESC)               # trapézio de rocha
    # placas traseiras
    c.bloco(P, (0.06, 3.64, 0.56), (1.22, 4.4, 0.8), PEDRA_CLARA, sim=True)
    c.bloco(P, (0.08, 2.98, 0.56), (1.18, 3.56, 0.76), PEDRA, sim=True)

    # ---------------- braços e punhos gigantes de pedra ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.24, 3.12, -0.52), (2.22, 4.32, 0.52), PEDRA, sim=True)
    c.bloco(P, (1.18, 3.84, -0.62), (2.36, 4.62, 0.62), PEDRA_CLARA, sim=True)    # ombreira natural de rocha
    c.bloco(P, (1.28, 3.24, -0.58), (2.18, 3.78, 0.58), PEDRA_ESC, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.24, 2.24, -0.56), (2.26, 3.2, 0.56), PEDRA, sim=True)
    c.bloco(P, (1.32, 2.38, -0.62), (2.18, 3.06, -0.48), PEDRA_CLARA, sim=True)

    P = "RightHand"
    c.bloco(P, (1.2, 1.62, -0.58), (2.32, 2.28, 0.58), PEDRA_ESC, sim=True)       # punho de pedra
    c.bloco(P, (1.24, 1.86, -0.66), (2.28, 2.16, -0.14), PEDRA_CLARA, sim=True)

    # ---------------- cabeça (rosto de rocha com sobrancelha enorme de pedra e olhos azuis) ----------------
    P = "Head"
    c.bloco(P, (-0.64, 4.4, -0.66), (0.64, 5.54, 0.64), PEDRA)
    c.bloco(P, (-0.54, 5.44, -0.54), (0.54, 5.66, 0.54), PEDRA_CLARA)             # topo rochoso
    # sobrancelha pesada de pedra projetada para frente!
    c.bloco(P, (-0.68, 5.14, -0.82), (0.68, 5.38, -0.56), PEDRA_CLARA)
    # olhos azuis expressivos sob a sobrancelha
    c.bloco(P, (0.14, 4.94, -0.71), (0.44, 5.12, -0.64), FENDA, sim=True, var=False)
    c.bloco(P, (0.18, 4.98, -0.73), (0.4, 5.08, -0.67), OLHO, neon=True, sim=True)
    # maxilar largo e boca de rocha
    c.bloco(P, (-0.66, 4.4, -0.72), (0.66, 4.78, -0.52), PEDRA_ESC)
    c.bloco(P, (-0.36, 4.52, -0.75), (0.36, 4.64, -0.68), FENDA)

    return c
