"""Colosso de Aço, tanque de armadura pesada gigante (escala 1,35x).

Armadura pesada colossal vermelho-rubi e dourado reforçado, ombros massivos,
peitoral grosso com reator luminoso central e refletores auxiliares, capacete
abobadado embutido no tronco e punhos gigantes para esmagar o chão.
"""

from voxel import Personagem

VERMELHO = "#9c1e22"
VERMELHO_CLARO = "#c22b30"
VERMELHO_ESC = "#631215"
OURO = "#d6a43e"
OURO_ESC = "#997122"
ACO = "#5b626e"
ESCURO = "#262229"
REATOR = "#87f7ff"
BRILHO = "#ebfeff"


def criar():
    c = Personagem(
        id="Colosso",
        nome="Colosso de Aço",
        titulo="Armadura Pesada",
        papel="Tanque",
        descricao="Projetada para enfrentar gigantes no corpo a corpo. Aguenta impactos diretos e abre crateras no solo.",
        escala=1.35,
        semente=109,
    )
    # proporções mais largas e maciças de tanque
    c.esqueleto(
        raiz=2.55, cintura=2.9, pescoco=4.38,
        ombro=(1.68, 4.02), cotovelo=(1.72, 3.12), pulso=(1.72, 2.26),
        quadril=(0.6, 2.32), joelho=(0.6, 1.35), tornozelo=(0.6, 0.45),
    )

    # ---------------- pés gigantes ----------------
    P = "RightFoot"
    c.bloco(P, (0.06, 0.0, -0.84), (1.14, 0.48, 0.56), VERMELHO, sim=True)
    c.bloco(P, (0.12, 0.24, -0.9), (1.08, 0.44, -0.42), OURO, sim=True)
    c.bloco(P, (0.04, 0.0, -0.88), (1.16, 0.12, 0.58), ESCURO, sim=True)

    # ---------------- canelas grossas ----------------
    P = "RightLowerLeg"
    c.bloco(P, (0.1, 0.44, -0.54), (1.1, 1.38, 0.54), VERMELHO, sim=True)
    c.bloco(P, (0.16, 0.52, -0.62), (1.04, 1.24, -0.44), VERMELHO_CLARO, sim=True)
    c.bloco(P, (0.22, 1.12, -0.68), (0.98, 1.56, -0.42), OURO, sim=True)          # joelheira pesada
    c.bloco(P, (0.44, 1.24, -0.72), (0.76, 1.44, -0.64), REATOR, neon=True, sim=True)  # luz no joelho

    # ---------------- coxas ----------------
    P = "RightUpperLeg"
    c.bloco(P, (0.08, 1.34, -0.54), (1.12, 2.34, 0.54), VERMELHO_ESC, sim=True)
    c.bloco(P, (0.14, 1.48, -0.6), (1.06, 2.18, -0.44), OURO, sim=True)
    c.bloco(P, (1.04, 1.52, -0.34), (1.18, 2.24, 0.34), ACO, sim=True)

    # ---------------- cintura blindada ----------------
    P = "LowerTorso"
    c.bloco(P, (-1.22, 2.28, -0.64), (1.22, 2.92, 0.64), VERMELHO_ESC)
    c.bloco(P, (-0.86, 2.48, -0.72), (0.86, 2.9, -0.56), OURO)
    c.bloco(P, (-0.36, 2.34, -0.75), (0.36, 2.62, -0.62), ACO)

    # ---------------- tronco maciço (ombreiras colossais + grande reator) ----------------
    P = "UpperTorso"
    c.bloco(P, (-1.32, 2.9, -0.72), (1.32, 4.48, 0.72), VERMELHO)
    c.bloco(P, (-1.18, 3.35, -0.86), (1.18, 4.38, -0.66), VERMELHO_CLARO)         # peitoral projetado
    c.bloco(P, (0.58, 3.55, -0.9), (1.16, 4.34, -0.74), OURO, sim=True)
    # colar blindado erguido ao redor do capacete (assinatura de armadura pesada!)
    c.bloco(P, (-1.14, 4.32, -0.54), (1.14, 4.92, 0.76), VERMELHO_ESC)
    c.bloco(P, (-1.18, 4.82, -0.5), (1.18, 4.98, 0.78), OURO)
    # grande reator central + dois faróis menores
    c.bloco(P, (-0.42, 3.52, -0.92), (0.42, 4.2, -0.8), ACO)
    c.bloco(P, (-0.3, 3.64, -0.96), (0.3, 4.08, -0.85), REATOR, neon=True)
    c.bloco(P, (-0.16, 3.76, -0.99), (0.16, 3.96, -0.9), BRILHO, neon=True)
    c.bloco(P, (0.76, 3.92, -0.93), (0.98, 4.14, -0.84), REATOR, neon=True, sim=True)
    # propulsores gigantes nas costas
    c.bloco(P, (-1.08, 3.04, 0.72), (1.08, 4.54, 1.12), ACO)
    for sx in (-1, 1):
        c.bloco(P, (sx * 0.36, 3.24, 1.06), (sx * 0.94, 4.32, 1.24), VERMELHO_CLARO)
        c.bloco(P, (sx * 0.48, 3.38, 1.2), (sx * 0.82, 3.74, 1.3), REATOR, neon=True)

    # ---------------- braços e punhos colossais ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.28, 3.12, -0.5), (2.14, 4.24, 0.5), OURO, sim=True)
    c.bloco(P, (1.16, 3.84, -0.68), (2.36, 4.72, 0.68), VERMELHO_CLARO, sim=True)  # ombreira gigante
    c.bloco(P, (1.22, 4.66, -0.6), (2.3, 4.8, 0.6), OURO, sim=True)
    c.bloco(P, (1.56, 4.06, -0.72), (1.96, 4.36, -0.64), REATOR, neon=True, sim=True)

    P = "RightLowerArm"
    c.bloco(P, (1.24, 2.26, -0.56), (2.22, 3.22, 0.56), VERMELHO, sim=True)       # antebraço hidráulico
    c.bloco(P, (1.2, 2.34, -0.6), (2.26, 2.54, 0.6), OURO, sim=True)
    c.bloco(P, (2.16, 2.52, -0.22), (2.32, 3.04, 0.22), ACO, sim=True)

    P = "RightHand"
    c.bloco(P, (1.22, 1.66, -0.58), (2.24, 2.3, 0.58), VERMELHO_CLARO, sim=True)  # punho gigante
    c.bloco(P, (1.2, 1.88, -0.64), (2.26, 2.14, -0.1), OURO, sim=True)
    c.bloco(P, (1.46, 1.6, -0.22), (2.0, 1.7, 0.22), REATOR, neon=True, sim=True)

    # ---------------- cabeça (capacete abobadado pesado embutido no colar) ----------------
    P = "Head"
    c.bloco(P, (-0.58, 4.38, -0.58), (0.58, 5.26, 0.56), VERMELHO)
    c.bloco(P, (-0.48, 5.22, -0.48), (0.48, 5.42, 0.46), VERMELHO_CLARO)          # domo
    c.bloco(P, (-0.48, 4.48, -0.65), (0.48, 5.18, -0.54), OURO)                   # placa facial
    c.bloco(P, (0.1, 4.86, -0.69), (0.38, 4.98, -0.62), REATOR, neon=True, sim=True)
    c.bloco(P, (-0.28, 4.58, -0.68), (0.28, 4.66, -0.62), ESCURO)

    return c
