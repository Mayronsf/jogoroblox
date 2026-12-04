"""Medidas e peças comuns aos heróis (escala 1, ~5,6 studs de altura).

Tudo em studs no espaço do Roblox: +Y para cima, o personagem olha para -Z
(a FRENTE do corpo é o lado de Z negativo), +X é o lado DIREITO do personagem.
Use sim=True para criar a peça do lado direito e a cópia espelhada no esquerdo.

Regra contra "z-fighting" (faces piscando): uma peça por cima de outra precisa
sair pelo menos 0,03 stud para fora da face de baixo, ou ficar inteira por dentro.
Faixas que dão a volta numa parte devem ser 0,03 maiores em todos os lados.
"""

# Juntas do herói padrão
ESQUELETO = dict(
    raiz=2.55,
    cintura=2.85,
    pescoco=4.3,
    ombro=(1.4, 4.0),
    cotovelo=(1.4, 3.15),
    pulso=(1.4, 2.3),
    quadril=(0.5, 2.3),
    joelho=(0.5, 1.3),
    tornozelo=(0.5, 0.4),
)

# Caixas do corpo padrão: (x0, x1, y0, y1, z0, z1) do lado direito / centro
CABECA = (-0.65, 0.65, 4.3, 5.6, -0.65, 0.65)
TRONCO = (-1.0, 1.0, 2.85, 4.3, -0.55, 0.55)
CINTURA = (-1.0, 1.0, 2.25, 2.85, -0.5, 0.5)
BRACO = (1.02, 1.78, 3.15, 4.3, -0.38, 0.38)
ANTEBRACO = (1.04, 1.76, 2.3, 3.15, -0.37, 0.37)
MAO = (1.03, 1.77, 1.85, 2.3, -0.38, 0.38)
COXA = (0.05, 0.95, 1.3, 2.3, -0.45, 0.45)
CANELA = (0.08, 0.92, 0.4, 1.3, -0.42, 0.42)
PE = (0.05, 0.95, 0.0, 0.4, -0.7, 0.45)

# frente do rosto
FRENTE_CABECA = CABECA[4]


def bloco(c, parte, caixa, cor, **kw):
    x0, x1, y0, y1, z0, z1 = caixa
    c.bloco(parte, (x0, y0, z0), (x1, y1, z1), cor, **kw)


def inflar(caixa, d):
    """A mesma caixa, d studs maior em todos os lados."""
    x0, x1, y0, y1, z0, z1 = caixa
    return (x0 - d, x1 + d, y0 - d, y1 + d, z0 - d, z1 + d)


def corpo_padrao(c, pele, tronco, cintura, braco, antebraco, mao, coxa, canela, pe):
    """O boneco básico. Cada cor pode ser None para pular aquela peça
    (quando o personagem vai cobrir com outra coisa)."""
    pecas = [
        ("Head", CABECA, pele, False),
        ("UpperTorso", TRONCO, tronco, False),
        ("LowerTorso", CINTURA, cintura, False),
        ("RightUpperArm", BRACO, braco, True),
        ("RightLowerArm", ANTEBRACO, antebraco, True),
        ("RightHand", MAO, mao, True),
        ("RightUpperLeg", COXA, coxa, True),
        ("RightLowerLeg", CANELA, canela, True),
        ("RightFoot", PE, pe, True),
    ]
    for parte, caixa, cor, sim in pecas:
        if cor:
            bloco(c, parte, caixa, cor, sim=sim)


def olhos(c, y=5.0, x=0.27, branco="#f2efe8", iris="#2b1d14", larg=0.24, alt=0.16, z=FRENTE_CABECA,
          neon=False):
    """Par de olhos no rosto. neon=True faz olhos brilhantes de uma cor só (cor = iris)."""
    if neon:
        c.bloco("Head", (x - larg / 2, y - alt / 2, z - 0.04), (x + larg / 2, y + alt / 2, z + 0.05),
                iris, neon=True, sim=True)
        return
    c.bloco("Head", (x - larg / 2, y - alt / 2, z - 0.03), (x + larg / 2, y + alt / 2, z + 0.05),
            branco, sim=True, var=False)
    # íris do lado de dentro de cada olho
    c.bloco("Head", (x - larg / 2 + 0.01, y - alt / 2 + 0.01, z - 0.05), (x - larg / 2 + 0.12, y + alt / 2 - 0.01,
            z + 0.05), iris, sim=True, var=False)


def sobrancelhas(c, cor, y=5.17, x=0.27, larg=0.3, z=FRENTE_CABECA):
    c.bloco("Head", (x - larg / 2, y - 0.04, z - 0.04), (x + larg / 2, y + 0.04, z + 0.05), cor, sim=True)


def boca(c, cor, y=4.62, larg=0.36, alt=0.07, z=FRENTE_CABECA):
    c.bloco("Head", (-larg / 2, y - alt / 2, z - 0.03), (larg / 2, y + alt / 2, z + 0.05), cor)
