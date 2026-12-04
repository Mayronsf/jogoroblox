"""Colosso de Aço — armadura gigante de alto detalhe + quebra em 3 estágios (1,35x).

Placas blindadas anguladas vermelho-rubi e ouro, filetes de titânio, punhos
colossais com dedos articulados e desgaste progressivo em 75%/50%/25% HP que
arranca ombreiras, placas peitorais e o domo externo revelando o chassi pesado!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, pinstripes

RUBI = "#961e22"
RUBI_CLARO = "#bf2c31"
RUBI_ESC = "#5e1114"
OURO = "#d9a73e"
OURO_CLARO = "#f0c259"
TITANIO = "#58606e"
TITANIO_CLARO = "#8c95a6"
TITANIO_ESC = "#262933"
REATOR = "#87f7ff"
BRILHO = "#ebfeff"
FAISCA = "#ff7824"


def criar():
    c = Personagem(
        id="Colosso",
        nome="Colosso de Aço",
        titulo="Armadura Pesada",
        papel="Tanque",
        descricao="Armadura pesada gigante projetada para enfrentar titãs. Solta placas blindadas sob fogo pesado sem parar de avançar.",
        escala=1.35,
        semente=109,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.9, pescoco=4.38,
        ombro=(1.68, 4.02), cotovelo=(1.72, 3.12), pulso=(1.72, 2.26),
        quadril=(0.6, 2.32), joelho=(0.6, 1.35), tornozelo=(0.6, 0.45),
    )

    bota_chanfrada(c, "RightFoot", TITANIO_ESC, RUBI_CLARO, "#1a1c24", OURO, x0=0.06, x1=1.14, y1=0.48,
                   dano_placa=2, dano_placa_sim=3)

    P = "RightLowerLeg"
    c.bloco(P, (0.14, 0.44, -0.48), (1.06, 1.38, 0.48), TITANIO_ESC, sim=True)
    c.bloco(P, (0.1, 0.46, -0.54), (1.1, 1.34, 0.54), RUBI, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (0.6, 0.88, -0.59), (0.84, 0.72, 0.16), RUBI_CLARO, rot=(6, 0, 0), sim=True, dano=2, dano_sim=1)
    pinstripes(c, P, 0.34, 0.68, -0.66, 3, (0.12, 0.0, 0.0), (0.05, 0.38, 0.06), TITANIO_CLARO,
               rot=(6, 0, 0), dano=2, dano_sim=1)
    c.caixa(P, (0.6, 1.34, -0.64), (0.78, 0.44, 0.2), OURO, rot=(10, 0, 0), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.44, 1.24, -0.74), (0.76, 1.44, -0.64), REATOR, neon=True, sim=True, dano=1, dano_sim=2)

    P = "RightUpperLeg"
    c.bloco(P, (0.12, 1.34, -0.48), (1.08, 2.34, 0.48), TITANIO_ESC, sim=True)
    c.bloco(P, (0.08, 1.38, -0.54), (1.12, 2.3, 0.54), RUBI_ESC, sim=True, dano=3)
    c.caixa(P, (0.6, 1.84, -0.59), (0.86, 0.68, 0.14), OURO, rot=(-4, 0, 0), sim=True, dano=2, dano_sim=1)
    c.bloco(P, (1.04, 1.52, -0.34), (1.18, 2.24, 0.34), TITANIO, sim=True, dano=1, dano_sim=2)

    P = "LowerTorso"
    c.bloco(P, (-1.18, 2.28, -0.6), (1.18, 2.92, 0.6), TITANIO_ESC)
    c.bloco(P, (-1.22, 2.34, -0.64), (1.22, 2.92, 0.64), RUBI_ESC, dano=3)
    c.caixa(P, (0.44, 2.66, -0.71), (0.86, 0.24, 0.14), OURO, rot=(0, 0, 18), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.36, 2.34, -0.75), (0.36, 2.62, -0.62), TITANIO, dano=2)

    P = "UpperTorso"
    c.bloco(P, (-1.24, 2.9, -0.66), (1.24, 4.48, 0.66), TITANIO_ESC)
    c.bloco(P, (0.58, 3.24, -0.72), (0.94, 3.52, -0.62), FAISCA, neon=True)
    c.bloco(P, (-1.32, 2.96, -0.72), (1.32, 4.46, 0.72), RUBI, dano=3)
    c.caixa(P, (0.68, 3.9, -0.82), (1.08, 0.94, 0.2), RUBI_CLARO, rot=(8, -8, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.86, 3.94, -0.9), (0.58, 0.74, 0.12), OURO, rot=(8, -8, 0), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (-1.14, 4.32, -0.54), (1.14, 4.92, 0.76), RUBI_ESC, dano=3)
    c.bloco(P, (-1.18, 4.82, -0.5), (1.18, 4.98, 0.78), OURO, dano=2)
    # grande reator central (permanece sempre, bem destacado à frente do peitoral)
    c.bloco(P, (-0.44, 3.5, -1.0), (0.44, 4.22, -0.84), TITANIO)
    c.bloco(P, (-0.32, 3.62, -1.04), (0.32, 4.1, -0.91), REATOR, neon=True)
    c.bloco(P, (-0.18, 3.74, -1.07), (0.18, 3.98, -0.96), BRILHO, neon=True)
    c.bloco(P, (0.76, 3.92, -0.96), (0.98, 4.14, -0.84), REATOR, neon=True, sim=True, dano=1, dano_sim=2)
    # propulsores nas costas
    c.bloco(P, (-1.08, 3.04, 0.72), (1.08, 4.54, 1.12), TITANIO)
    for sx, d_f in ((-1, 2), (1, 1)):
        c.caixa(P, (sx * 0.65, 3.78, 1.14), (0.6, 1.08, 0.18), RUBI_CLARO, rot=(-8, sx * 8, 0), dano=d_f)
        c.bloco(P, (sx * 0.48, 3.38, 1.2), (sx * 0.82, 3.74, 1.32), REATOR, neon=True, dano=d_f)

    P = "RightUpperArm"
    c.bloco(P, (1.3, 3.12, -0.46), (2.12, 4.24, 0.46), TITANIO_ESC, sim=True)
    c.bloco(P, (1.28, 3.16, -0.5), (2.14, 4.1, 0.5), OURO, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (1.76, 4.28, 0.0), (1.24, 0.86, 1.36), RUBI_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.78, 4.72, 0.0), (1.08, 0.18, 1.18), OURO_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.56, 4.06, -0.74), (1.96, 4.36, -0.64), REATOR, neon=True, sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.28, 2.26, -0.5), (2.18, 3.22, 0.5), TITANIO_ESC, sim=True)
    c.bloco(P, (1.24, 2.3, -0.56), (2.22, 3.18, 0.56), RUBI, sim=True, dano=3, dano_sim=2)
    c.bloco(P, (1.2, 2.34, -0.6), (2.26, 2.54, 0.6), OURO, sim=True, dano=2, dano_sim=1)
    pinstripes(c, P, 2.24, 2.76, -0.24, 3, (0.0, 0.0, 0.24), (0.1, 0.52, 0.08), TITANIO_CLARO,
               dano=1, dano_sim=2)

    mao_fechada(c, "RightHand", 1.74, 2.28, RUBI, RUBI_CLARO, RUBI_ESC, cor_junta=TITANIO_CLARO,
                cor_guarda=OURO, sim=True, dano_guarda=2, dano_guarda_sim=3, escala_x=1.45)
    c.bloco("RightHand", (1.46, 1.66, -0.22), (2.0, 1.76, 0.22), REATOR, neon=True, sim=True)

    P = "Head"
    # sub-capacete interno de titânio (exposto em 25% HP!)
    c.bloco(P, (-0.54, 4.38, -0.54), (0.54, 5.2, 0.52), TITANIO_ESC)
    c.bloco(P, (0.1, 4.86, -0.6), (0.36, 4.96, -0.5), REATOR, neon=True, sim=True)
    # domo blindado externo (quebra em dano=2/3)
    c.bloco(P, (-0.58, 4.38, -0.58), (0.58, 5.26, 0.56), RUBI, dano=3)
    c.bloco(P, (-0.48, 5.22, -0.48), (0.48, 5.42, 0.46), RUBI_CLARO, dano=2)
    c.bloco(P, (-0.48, 4.48, -0.65), (0.48, 5.18, -0.54), OURO, dano=3)
    c.bloco(P, (0.1, 4.86, -0.69), (0.38, 4.98, -0.62), REATOR, neon=True, sim=True, dano=3)
    c.bloco(P, (-0.28, 4.58, -0.68), (0.28, 4.66, -0.62), TITANIO_ESC, dano=3)

    return c
