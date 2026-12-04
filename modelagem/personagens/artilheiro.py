"""Artilheiro Blindado — armadura tática de alto detalhe + quebra em 3 estágios.

Placas anguladas chumbo e prata no mesmo padrão de engenharia do Forja Solar,
costelas chevron no abdômen, canhão giratório no ombro, metralhadoras nos
antebraços, punhos com dedos articulados e quebra progressiva em 75%/50%/25% HP
revelando o chassi de titânio e o rosto do piloto!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes

CHUMBO = "#343942"
CHUMBO_CLARO = "#4e5563"
CHUMBO_ESC = "#1f2229"
PRATA = "#98a1b0"
PRATA_CLARO = "#c2cbd9"
PRATA_ESC = "#5d6573"
PRETO = "#15161c"
VISOR = "#ff3338"
BRILHO = "#ffa6a8"
FAISCA = "#ff7824"
PELE = "#7d533b"
CABELO = "#181519"


def criar():
    c = Personagem(
        id="Artilheiro",
        nome="Artilheiro Blindado",
        titulo="Arsenal Pesado",
        papel="Dano",
        descricao="Armadura militar carregada de munição pesada e canhão automatizado no ombro. Perde placas externas sob fogo intenso.",
        semente=110,
    )
    c.esqueleto(
        raiz=2.58, cintura=2.9, pescoco=4.38,
        ombro=(1.48, 4.02), cotovelo=(1.52, 3.16), pulso=(1.52, 2.32),
        quadril=(0.54, 2.34), joelho=(0.54, 1.34), tornozelo=(0.54, 0.42),
    )

    bota_chanfrada(c, "RightFoot", CHUMBO_ESC, CHUMBO_CLARO, PRETO, PRATA, x0=0.04, x1=1.02, y1=0.4,
                   dano_placa=2, dano_placa_sim=3)

    P = "RightLowerLeg"
    c.bloco(P, (0.14, 0.4, -0.4), (0.94, 1.34, 0.4), CHUMBO_ESC, sim=True)
    c.bloco(P, (0.08, 0.44, -0.48), (1.0, 1.26, 0.46), CHUMBO, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (0.54, 0.84, -0.5), (0.72, 0.7, 0.16), PRATA_ESC, rot=(6, 0, 0), sim=True, dano=2, dano_sim=1)
    pinstripes(c, P, 0.28, 0.64, -0.57, 3, (0.1, 0.0, 0.0), (0.045, 0.34, 0.06), PRATA_CLARO,
               rot=(6, 0, 0), dano=2, dano_sim=1)
    c.caixa(P, (0.54, 1.3, -0.55), (0.74, 0.42, 0.18), PRATA, rot=(10, 0, 0), sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.12, 1.34, -0.43), (0.96, 2.34, 0.43), CHUMBO_ESC, sim=True)
    c.bloco(P, (0.06, 1.4, -0.5), (1.02, 2.28, 0.48), CHUMBO, sim=True, dano=3)
    c.caixa(P, (0.54, 1.84, -0.54), (0.72, 0.68, 0.12), PRATA_ESC, rot=(-4, 0, 0), sim=True, dano=2, dano_sim=1)
    pinstripes(c, P, 0.66, 1.84, -0.58, 3, (0.07, 0.0, 0.0), (0.04, 0.5, 0.06), PRATA_CLARO,
               rot=(-4, 0, 4), dano=2, dano_sim=1)
    c.bloco(P, (0.96, 1.54, -0.28), (1.08, 2.18, 0.28), PRATA, sim=True, dano=1, dano_sim=2)

    P = "LowerTorso"
    c.bloco(P, (-1.02, 2.28, -0.5), (1.02, 2.92, 0.5), CHUMBO_ESC)
    c.bloco(P, (-1.06, 2.4, -0.56), (1.06, 2.9, 0.56), CHUMBO, dano=3)
    c.caixa(P, (0.34, 2.62, -0.61), (0.76, 0.16, 0.12), PRATA, rot=(0, 0, 24), sim=True, dano=2, dano_sim=3)

    P = "UpperTorso"
    c.bloco(P, (-1.02, 2.9, -0.54), (1.02, 4.38, 0.54), CHUMBO_ESC)
    c.bloco(P, (0.48, 3.12, -0.6), (0.72, 3.38, -0.52), FAISCA, neon=True)
    c.bloco(P, (-1.1, 2.96, -0.6), (1.1, 4.32, 0.6), CHUMBO, dano=3)
    c.caixa(P, (0.6, 3.84, -0.64), (0.94, 0.72, 0.16), PRATA_ESC, rot=(6, -7, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.68, 4.2, -0.66), (0.68, 0.2, 0.16), PRATA, rot=(6, -6, -12), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (0.76, 4.22, -0.73), (0.2, 0.1, 0.08), VISOR, neon=True, rot=(6, -6, -12), sim=True, dano=1, dano_sim=2)
    # 3 costelas chevron abdominais
    for i, (y, d_est) in enumerate(((3.04, 3), (3.22, 2), (3.4, 3))):
        w = 0.5 + i * 0.08
        c.caixa(P, (w * 0.45, y, -0.68), (w, 0.1, 0.1), PRATA_CLARO, rot=(0, 0, 14), sim=True, dano=d_est)
    # reator vermelho central
    c.bloco(P, (-0.36, 3.68, -0.75), (0.36, 4.14, -0.62), CHUMBO_ESC)
    c.bloco(P, (-0.24, 3.76, -0.78), (0.24, 4.06, -0.68), VISOR, neon=True)
    c.bloco(P, (-0.12, 3.84, -0.81), (0.12, 3.98, -0.73), BRILHO, neon=True)
    # mochila de munição e CANHÃO GIRATÓRIO NO OMBRO DIREITO
    c.bloco(P, (-0.86, 3.04, 0.58), (0.86, 4.28, 0.96), CHUMBO_ESC)
    c.bloco(P, (-0.62, 3.24, 0.92), (0.62, 4.06, 1.06), PRATA_ESC, dano=2)
    c.bloco(P, (0.54, 4.12, 0.62), (0.86, 4.92, 0.92), PRATA_ESC)
    c.bloco(P, (0.72, 4.74, 0.42), (1.28, 5.14, 0.88), CHUMBO)
    c.bloco(P, (0.78, 4.78, -0.78), (1.28, 5.26, 0.56), CHUMBO_ESC)
    c.bloco(P, (0.86, 4.86, -1.68), (1.2, 5.18, -0.76), PRATA)
    c.bloco(P, (0.84, 4.84, -1.42), (1.22, 5.2, -1.3), CHUMBO)
    c.bloco(P, (0.92, 4.92, -1.74), (1.14, 5.12, -1.64), VISOR, neon=True)

    P = "RightUpperArm"
    c.bloco(P, (1.14, 3.16, -0.36), (1.84, 4.18, 0.36), CHUMBO_ESC, sim=True)
    c.bloco(P, (1.14, 3.22, -0.43), (1.86, 3.9, 0.43), PRATA_ESC, sim=True, dano=2, dano_sim=3)
    c.caixa(P, (1.58, 4.16, 0.0), (1.08, 0.58, 1.06), CHUMBO_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.6, 4.42, 0.0), (0.88, 0.16, 0.88), PRATA, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.16, 2.32, -0.38), (1.86, 3.16, 0.38), CHUMBO_ESC, sim=True)
    c.bloco(P, (1.1, 2.38, -0.45), (1.92, 3.06, 0.45), CHUMBO, sim=True, dano=3, dano_sim=2)
    c.bloco(P, (1.08, 2.32, -0.48), (1.94, 2.48, 0.48), PRATA, sim=True)
    c.bloco(P, (1.86, 2.4, -0.34), (2.08, 3.04, 0.16), PRATA_ESC, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.92, 2.08, -0.26), (2.04, 2.42, -0.06), PRATA_CLARO, sim=True, dano=1, dano_sim=2)

    mao_fechada(c, "RightHand", 1.52, 2.32, CHUMBO, CHUMBO_CLARO, CHUMBO_ESC, cor_junta=PRATA_CLARO,
                cor_guarda=PRATA, sim=True, dano_guarda=2, dano_guarda_sim=3)
    c.bloco("RightHand", (1.36, 1.88, -0.12), (1.66, 1.98, 0.12), VISOR, neon=True, sim=True)

    P = "Head"
    # rosto do piloto sob a máscara (aparece em 25% HP!)
    c.bloco(P, (-0.54, 4.42, -0.54), (0.54, 5.5, 0.54), PELE)
    c.bloco(P, (-0.55, 5.3, -0.55), (0.55, 5.52, 0.56), CABELO)
    c.bloco(P, (0.14, 4.94, -0.57), (0.36, 5.08, -0.5), "#f2efe8", sim=True, var=False)
    c.bloco(P, (0.15, 4.95, -0.59), (0.25, 5.07, -0.53), "#1c1512", sim=True, var=False)
    c.bloco(P, (-0.22, 4.54, -0.58), (0.22, 4.6, -0.52), "#4f3224")
    # capacete tático + placa facial prata (quebra em dano=2/3)
    c.bloco(P, (-0.58, 4.4, -0.5), (0.58, 5.54, 0.58), CHUMBO, dano=3)
    c.bloco(P, (-0.52, 5.5, -0.52), (0.52, 5.66, 0.54), CHUMBO_CLARO, dano=2)
    c.bloco(P, (-0.48, 4.48, -0.66), (0.48, 5.44, -0.54), PRATA, dano=3)
    c.caixa(P, (0.2, 5.42, -0.68), (0.46, 0.16, 0.1), CHUMBO_ESC, rot=(0, 0, 20), sim=True, dano=3)
    c.caixa(P, (0.27, 5.04, -0.69), (0.34, 0.12, 0.08), PRETO, rot=(0, 0, 8), sim=True, var=False, dano=3)
    c.caixa(P, (0.27, 5.04, -0.71), (0.28, 0.075, 0.06), VISOR, neon=True, rot=(0, 0, 8), sim=True, dano=3)
    c.bloco(P, (-0.34, 4.54, -0.7), (0.34, 4.62, -0.64), CHUMBO_ESC, dano=3)
    c.bloco(P, (0.58, 4.76, -0.22), (0.68, 5.22, 0.22), PRATA, sim=True, dano=2, dano_sim=3)

    return c
