"""Toque Rebelde — alto detalhe + desgaste em 3 estágios.

Jaqueta bomber curta marrom inclinada sobre traje verde/amarelo, punhos com
dedos individuais, rosto esculpido, faixa verde e cabelo castanho com a icônica
mecha branca — sob dano pesado a jaqueta bomber rasga revelando o traje inteiro!
"""

from voxel import Personagem
from personagens._detalhes import bota_chanfrada, mao_fechada, rosto_esculpido, marcas_de_batalha

PELE = "#e6bda2"
PELE_ESC = "#c79e85"
CABELO = "#5c3322"
CABELO_CLARO = "#804932"
BRANCO = "#f0f2f7"
JAQUETA = "#87512e"
JAQUETA_CLARO = "#a6673d"
JAQUETA_ESC = "#573219"
VERDE = "#1f783b"
VERDE_ESC = "#135227"
AMARELO = "#e8be2c"
AMARELO_ESC = "#b89218"


def criar():
    c = Personagem(
        id="Sifao",
        nome="Toque Rebelde",
        titulo="Força Absorvida",
        papel="Dano",
        descricao="Voa em alta velocidade e golpeia com potência de colosso.",
        semente=123,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.4, 4.0), cotovelo=(1.4, 3.15), pulso=(1.4, 2.3),
        quadril=(0.5, 2.3), joelho=(0.5, 1.3), tornozelo=(0.5, 0.4),
    )

    bota_chanfrada(c, "RightFoot", AMARELO_ESC, AMARELO, "#59430a", x0=0.04, x1=0.96, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.43), (0.92, 1.32, 0.43), VERDE, sim=True)
    c.bloco(P, (0.06, 0.4, -0.46), (0.94, 0.88, 0.46), AMARELO, sim=True)
    c.bloco(P, (0.04, 0.84, -0.48), (0.96, 0.96, 0.48), AMARELO_ESC, sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.45), (0.94, 2.32, 0.45), AMARELO, sim=True)
    c.bloco(P, (0.86, 1.36, -0.26), (1.0, 2.26, 0.26), VERDE, sim=True, dano=2)

    P = "LowerTorso"
    c.bloco(P, (-1.0, 2.26, -0.5), (1.0, 2.86, 0.5), VERDE)
    c.bloco(P, (-1.06, 2.58, -0.56), (1.06, 2.86, 0.56), JAQUETA_ESC)
    c.bloco(P, (-0.22, 2.54, -0.62), (0.22, 2.88, -0.54), AMARELO)

    P = "UpperTorso"
    c.bloco(P, (-1.0, 2.85, -0.54), (1.0, 4.3, 0.54), AMARELO)
    c.bloco(P, (-0.36, 3.12, -0.62), (0.36, 3.68, -0.52), VERDE)
    # jaqueta bomber curta (rasga em estágios revelando o traje verde/amarelo!)
    c.caixa(P, (0.76, 3.6, -0.63), (0.58, 1.34, 0.14), JAQUETA_CLARO, rot=(4, -6, 6), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.98, 2.92, 0.52), (0.98, 4.24, 0.66), JAQUETA_ESC, dano=3)
    c.caixa(P, (0.0, 4.34, 0.44), (1.88, 0.34, 0.22), JAQUETA_ESC, rot=(14, 0, 0), dano=2)

    P = "RightUpperArm"
    c.bloco(P, (1.02, 3.15, -0.38), (1.78, 4.28, 0.38), VERDE, sim=True)
    c.bloco(P, (1.0, 3.2, -0.43), (1.82, 4.28, 0.43), JAQUETA, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (1.46, 4.14, 0.0), (0.94, 0.44, 0.94), JAQUETA_ESC, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.02, 2.3, -0.38), (1.78, 3.15, 0.38), VERDE, sim=True)
    c.bloco(P, (1.0, 2.48, -0.43), (1.82, 3.14, 0.43), JAQUETA, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (0.98, 2.32, -0.45), (1.82, 2.52, 0.45), VERDE, sim=True)

    mao_fechada(c, "RightHand", 1.4, 2.3, AMARELO, "#f5d04c", AMARELO_ESC, sim=True)

    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#1f8541", CABELO, cor_boca="#b3584b", z_frente=-0.64)
    c.bloco(P, (-0.72, 5.24, -0.72), (0.72, 5.4, 0.72), VERDE, dano=2)
    c.bloco(P, (-0.74, 5.38, -0.68), (0.74, 5.82, 0.76), CABELO)
    c.bloco(P, (-0.76, 4.18, 0.14), (0.76, 5.62, 0.8), CABELO)
    c.caixa(P, (0.0, 4.12, 0.76), (1.44, 0.62, 0.28), CABELO_CLARO, rot=(10, 0, 0))
    c.bloco(P, (0.54, 4.24, -0.66), (0.76, 5.46, 0.18), CABELO, sim=True)
    # mecha branca icônica
    c.caixa(P, (0.06, 5.6, -0.56), (0.46, 0.54, 0.42), BRANCO, rot=(8, 0, -6))
    c.bloco(P, (0.48, 4.42, -0.72), (0.74, 5.38, -0.42), BRANCO)

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
