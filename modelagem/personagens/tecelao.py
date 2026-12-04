"""Tecelão Noturno — acrobata de traje vermelho e azul com teia em relevo.

Máscara vermelha com fios de teia saindo do centro do rosto, olhos grandes
brancos com moldura preta grossa e canto externo levantado, emblema aracnídeo
no peito e nas costas, lançadores prateados nos pulsos. Ao perder vida o traje
rasga (pele aparece), surgem arranhões e, em 25%, a máscara rasga no queixo.
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_aberta, marcas_de_batalha

PELE = "#e0b090"
VERMELHO = "#c41f2a"
VERMELHO_CLARO = "#de3540"
VERMELHO_ESC = "#8a141c"
AZUL = "#1f4396"
AZUL_CLARO = "#2c57b8"
AZUL_ESC = "#142c66"
TEIA = "#1a1418"
LENTE = "#f2f6ff"
PRATA = "#a8b2c2"
PRATA_ESC = "#6c7585"
BOCA = "#a36855"


def linha_h(c, parte, x0, x1, y, z, frente=True, **kw):
    """Fio de teia horizontal na frente (z<0) ou nas costas (z>0)."""
    dz = -0.03 if frente else 0.03
    c.bloco(parte, (x0, y - 0.03, z + dz - 0.015), (x1, y + 0.03, z + dz + 0.015), TEIA, var=False, **kw)


def linha_v(c, parte, x, y0, y1, z, frente=True, **kw):
    dz = -0.03 if frente else 0.03
    c.bloco(parte, (x - 0.03, y0, z + dz - 0.015), (x + 0.03, y1, z + dz + 0.015), TEIA, var=False, **kw)


def criar():
    c = Personagem(
        id="Tecelao",
        nome="Tecelão Noturno",
        titulo="Acrobata Urbano",
        papel="Controle",
        descricao="Salta entre torres e imobiliza inimigos no ar com teias. Em combate pesado, o traje rasga e a máscara vai se desfazendo.",
        semente=103,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    # ---------- pés: botas vermelhas com teia ----------
    bota_chanfrada(c, "RightFoot", VERMELHO, VERMELHO_CLARO, VERMELHO_ESC, x0=0.05, x1=0.95, y1=0.4)
    c.bloco("RightFoot", (0.47, 0.1, -0.76), (0.53, 0.3, -0.72), TEIA, sim=True, var=False)

    # ---------- canelas: bota vermelha até abaixo do joelho, azul em cima ----------
    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.42), (0.92, 1.3, 0.42), AZUL, sim=True)
    c.bloco(P, (0.06, 0.4, -0.45), (0.94, 1.02, 0.45), VERMELHO, sim=True)
    c.caixa(P, (0.5, 1.02, -0.47), (0.9, 0.1, 0.06), VERMELHO_ESC, rot=(0, 0, 0), sim=True, var=False)
    for y in (0.62, 0.84):
        linha_h(c, P, 0.1, 0.9, y, -0.45, sim=True)
    linha_v(c, P, 0.5, 0.42, 1.0, -0.45, sim=True)
    c.caixa(P, (0.5, 1.16, -0.44), (0.62, 0.16, 0.06), AZUL_CLARO, rot=(6, 0, 0), sim=True)

    # ---------- coxas azuis com músculo em relevo ----------
    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.3, 0.45), AZUL, sim=True)
    c.caixa(P, (0.56, 1.86, -0.47), (0.64, 0.6, 0.06), AZUL_CLARO, rot=(0, 0, -6), sim=True)
    c.caixa(P, (0.5, 1.42, -0.47), (0.7, 0.12, 0.06), AZUL_ESC, sim=True)

    # ---------- cintura: azul com cinto vermelho em V ----------
    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.25, -0.5), (1.0, 2.85, 0.5), AZUL)
    c.bloco(P, (-1.02, 2.66, -0.52), (1.02, 2.85, 0.52), VERMELHO)
    c.caixa(P, (0.3, 2.56, -0.54), (0.66, 0.16, 0.06), VERMELHO, rot=(0, 0, 18), sim=True)
    linha_h(c, P, -1.0, 1.0, 2.76, -0.52)
    linha_h(c, P, -1.0, 1.0, 2.76, 0.52, frente=False)

    # ---------- tronco: centro vermelho com teia, laterais azuis ----------
    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.55), (1.0, 4.3, 0.55), AZUL)
    c.bloco(P, (-0.66, 2.85, -0.58), (0.66, 4.3, 0.58), VERMELHO)        # faixa central frente/costas
    c.bloco(P, (-1.02, 3.92, -0.58), (1.02, 4.32, 0.58), VERMELHO)       # ombros vermelhos
    # músculos peitorais em relevo
    c.caixa(P, (0.33, 3.82, -0.6), (0.6, 0.48, 0.06), VERMELHO_CLARO, rot=(0, 0, -4), sim=True)
    # teia: fio central + fileiras em V (frente e costas)
    for frente, z in ((True, -0.58), (False, 0.58)):
        linha_v(c, P, 0.0, 2.88, 4.3, z, frente=frente)
        for y, inclina in ((4.12, 8), (3.78, 12), (3.42, 14), (3.08, 14)):
            zz = z + (-0.045 if frente else 0.045)
            c.caixa(P, (0.33, y, zz), (0.62, 0.06, 0.04), TEIA, rot=(0, 0, -inclina if frente else inclina),
                    sim=True, var=False)
        for x in (0.34, 0.62):
            linha_v(c, P, x, 2.88, 4.3, z, frente=frente, sim=True)
    # emblema aracnídeo (frente)
    z = -0.65
    c.bloco(P, (-0.1, 3.5, z - 0.02), (0.1, 3.86, z + 0.06), TEIA, var=False)
    c.bloco(P, (-0.07, 3.86, z - 0.02), (0.07, 3.98, z + 0.06), TEIA, var=False)
    for y, comp, ang in ((3.86, 0.42, 28), (3.76, 0.4, 8), (3.64, 0.4, -10), (3.54, 0.42, -30)):
        c.caixa(P, (0.26, y, z + 0.02), (comp, 0.06, 0.06), TEIA, rot=(0, 0, ang), sim=True, var=False)
    # emblema grande vermelho nas costas
    z = 0.65
    c.bloco(P, (-0.14, 3.3, z - 0.06), (0.14, 3.86, z + 0.02), VERMELHO_ESC)
    for y, ang in ((3.84, -30), (3.66, -10), (3.5, 12), (3.36, 30)):
        c.caixa(P, (0.38, y, z - 0.02), (0.56, 0.08, 0.06), VERMELHO_ESC, rot=(0, 0, ang), sim=True)

    # ---------- braços: ombro vermelho com teia, azul por fora ----------
    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.3, 0.38), AZUL, sim=True)
    c.bloco(P, (1.0, 3.72, -0.4), (1.8, 4.32, 0.4), VERMELHO, sim=True)
    c.bloco(P, (1.0, 3.15, -0.41), (1.32, 3.74, 0.0), VERMELHO, sim=True)   # faixa vermelha interna
    linha_h(c, P, 1.02, 1.78, 4.02, -0.4, sim=True)
    linha_v(c, P, 1.4, 3.74, 4.3, -0.4, sim=True)
    c.bloco(P, (1.8, 3.99, -0.4), (1.83, 4.05, 0.4), TEIA, sim=True, var=False)
    c.caixa(P, (1.58, 3.46, -0.42), (0.36, 0.4, 0.06), AZUL_CLARO, sim=True)

    # ---------- antebraços: luva vermelha + lançador de teia ----------
    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.37), (1.76, 3.15, 0.37), VERMELHO, sim=True)
    c.bloco(P, (1.02, 2.98, -0.39), (1.78, 3.15, 0.39), AZUL, sim=True)
    for y in (2.84, 2.66):
        linha_h(c, P, 1.06, 1.74, y, -0.37, sim=True)
    linha_v(c, P, 1.4, 2.56, 2.98, -0.37, sim=True)
    # lançador: pulseira prateada com bocal
    c.bloco(P, (1.0, 2.32, -0.42), (1.8, 2.5, 0.42), PRATA_ESC, sim=True)
    c.bloco(P, (1.3, 2.34, -0.47), (1.5, 2.48, -0.4), PRATA, sim=True)
    c.bloco(P, (1.36, 2.38, -0.5), (1.44, 2.44, -0.45), TEIA, sim=True, var=False)

    mao_aberta(c, "RightHand", 1.4, 2.3, VERMELHO, VERMELHO_CLARO, VERMELHO_ESC, sim=True)

    # ---------- cabeça ----------
    P = "Head"
    # rosto por baixo (aparece quando o queixo da máscara rasga em 25%)
    c.bloco(P, (-0.6, 4.32, -0.6), (0.6, 5.56, 0.6), PELE)
    c.bloco(P, (-0.18, 4.56, -0.63), (0.18, 4.62, -0.58), BOCA)
    c.bloco(P, (0.06, 4.74, -0.63), (0.14, 4.86, -0.58), "#c79a7a")
    # máscara: parte de cima fixa, queixo direito rasga em 25%
    c.bloco(P, (-0.65, 4.86, -0.65), (0.65, 5.6, 0.65), VERMELHO)
    c.bloco(P, (-0.65, 4.3, -0.65), (0.0, 4.86, 0.65), VERMELHO)
    c.bloco(P, (0.0, 4.3, -0.65), (0.65, 4.86, 0.65), VERMELHO, dano=3)
    c.caixa(P, (0.0, 4.6, -0.67), (0.1, 0.18, 0.06), VERMELHO_CLARO, dano=3)     # nariz
    # teia da máscara: fios que saem do centro do rosto
    zf = -0.68
    linha_v(c, P, 0.0, 4.88, 5.6, -0.65)
    c.bloco(P, (-0.03, 4.3, zf - 0.015), (0.03, 4.86, zf + 0.015), TEIA, var=False, dano=3)
    for ang, comp, y in ((32, 0.5, 5.24), (58, 0.52, 5.44)):
        c.caixa(P, (0.2, y, zf), (comp, 0.05, 0.03), TEIA, rot=(0, 0, ang), sim=True, var=False)
    c.caixa(P, (0.3, 4.62, zf), (0.56, 0.05, 0.03), TEIA, rot=(0, 0, -34), var=False, dano=3)
    c.caixa(P, (-0.3, 4.62, zf), (0.56, 0.05, 0.03), TEIA, rot=(0, 0, 34), var=False)
    for y in (5.38, 4.62):
        c.bloco(P, (0.64, y - 0.03, -0.6), (0.68, y + 0.03, 0.6), TEIA, var=False, sim=True,
                dano=3 if y < 4.86 else 0, dano_sim=0)
    linha_h(c, P, -0.6, 0.6, 5.3, 0.65, frente=False)
    linha_v(c, P, 0.0, 4.32, 5.58, 0.65, frente=False)
    c.bloco(P, (-0.58, 5.6, -0.03), (0.58, 5.64, 0.03), TEIA, var=False)
    # olhos: moldura preta grossa angulada + lente branca, canto externo levantado
    c.caixa(P, (0.3, 5.0, -0.69), (0.5, 0.36, 0.06), TEIA, rot=(0, 0, 16), sim=True, var=False)
    c.caixa(P, (0.48, 5.14, -0.69), (0.2, 0.2, 0.06), TEIA, rot=(0, 0, 40), sim=True, var=False)
    c.caixa(P, (0.31, 5.0, -0.72), (0.38, 0.24, 0.04), LENTE, rot=(0, 0, 16), sim=True, var=False)
    c.caixa(P, (0.46, 5.1, -0.72), (0.12, 0.12, 0.04), LENTE, rot=(0, 0, 40), sim=True, var=False)

    # ---------- desgaste: rasgos, arranhões e ferimentos ----------
    marcas_de_batalha(c, PELE)
    return c
