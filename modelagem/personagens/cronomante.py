"""Cronomante — feiticeiro de alto detalhe no estilo exato do 2º print + desgaste em 3 estágios!

Túnica azul-índigo com lapelas cruzadas inclinadas em V, medalhão de estrela
de 8 pontas com gema verde do tempo no peito, gola alta flared e capa vermelha
em camadas inclinadas que rasgam conforme perde vida, rosto detalhado com nariz,
olhos em 3 camadas, têmporas grisalhas e cavanhaque, e mãos abertas conjurando
com dedos individuais + mandalas rúnicas!
"""

from voxel import Personagem
from personagens._detalhes import (
    marcas_de_batalha,
    bota_chanfrada, mao_aberta, medalhao_estrela, pinstripes, rosto_esculpido,
)

PELE = "#e0b292"
PELE_ESC = "#c29274"
CABELO = "#1c1a22"
GRISALHO = "#b4bcc9"
AZUL = "#20336b"
AZUL_CLARO = "#304c96"
AZUL_ESC = "#131f42"
CAPA = "#9e1c24"
CAPA_CLARO = "#bd2832"
CAPA_ESC = "#691016"
OURO = "#e0b143"
OURO_ESC = "#9c7522"
COURO = "#5e3e26"
COURO_CLARO = "#7d5536"
TEMPO = "#38ff7a"
MANDALA = "#ff9924"
MANDALA_CLARA = "#ffe07d"


def criar():
    c = Personagem(
        id="Cronomante",
        nome="Cronomante",
        titulo="Feiticeiro Supremo",
        papel="Controle",
        descricao="Guarda o medalhão do tempo. Conjura portais, escudos rúnicos e distorce o campo de batalha.",
        semente=104,
    )
    c.esqueleto(
        raiz=2.55, cintura=2.85, pescoco=4.3,
        ombro=(1.42, 4.0), cotovelo=(1.44, 3.15), pulso=(1.44, 2.3),
        quadril=(0.52, 2.3), joelho=(0.52, 1.3), tornozelo=(0.52, 0.4),
    )

    bota_chanfrada(c, "RightFoot", "#291e19", COURO, "#140e0c", COURO_CLARO, x0=0.04, x1=0.98, y1=0.38)

    P = "RightLowerLeg"
    c.bloco(P, (0.08, 0.4, -0.44), (0.96, 1.32, 0.44), AZUL_ESC, sim=True)
    # amarrações inclinadas das botas (estilo do print!)
    for y in (0.48, 0.72, 0.96):
        c.caixa(P, (0.52, y, 0.0), (0.94, 0.08, 0.94), COURO, rot=(0, 0, 5), sim=True, dano=2, dano_sim=3)

    P = "RightUpperLeg"
    c.bloco(P, (0.06, 1.3, -0.46), (0.98, 2.32, 0.46), AZUL_ESC, sim=True)
    # grandes abas frontais inclinadas da túnica (igual ao print!)
    c.caixa(P, (0.52, 1.78, -0.52), (0.86, 1.02, 0.14), AZUL, rot=(-6, 0, -4), sim=True, dano=3, dano_sim=2)
    c.caixa(P, (0.52, 1.78, -0.57), (0.22, 0.94, 0.08), AZUL_CLARO, rot=(-6, 0, -4), sim=True, dano=2, dano_sim=1)

    P = "LowerTorso"
    c.bloco(P, (-1.02, 2.26, -0.52), (1.02, 2.86, 0.52), AZUL_ESC)
    c.bloco(P, (-1.08, 2.52, -0.58), (1.08, 2.86, 0.58), COURO)
    c.bloco(P, (-0.24, 2.48, -0.64), (0.24, 2.88, -0.55), OURO)
    c.bloco(P, (-0.98, 2.18, -0.62), (-0.48, 2.74, -0.52), COURO_CLARO, dano=1)

    # ---------------- tronco (túnica cruzada inclinada + estrela 8 pontas + capa rasgável) ----------------
    P = "UpperTorso"
    c.bloco(P, (-1.02, 2.85, -0.56), (1.02, 4.3, 0.56), AZUL_ESC)
    # lapelas cruzadas sobrepostas em V!
    c.caixa(P, (0.48, 3.6, -0.62), (0.96, 1.38, 0.14), AZUL, rot=(4, -6, 6), sim=True)
    c.caixa(P, (0.0, 3.74, -0.64), (0.46, 0.96, 0.12), AZUL_CLARO, dano=3)
    # cordão inclinado em V segurando o MEDALHÃO ESTRELA DE 8 PONTAS (igual ao print!)
    c.caixa(P, (0.26, 4.08, -0.68), (0.54, 0.06, 0.06), COURO, rot=(0, 0, -48), sim=True)
    medalhao_estrela(c, P, 0.0, 3.72, -0.71, 0.34, OURO, OURO_ESC, TEMPO, neon=True)
    # gola vermelha alta inclinada para trás/fora (flared collar do print!)
    c.caixa(P, (0.0, 4.7, 0.54), (2.22, 0.98, 0.22), CAPA, rot=(18, 0, 0), dano=3)
    c.caixa(P, (0.0, 5.14, 0.66), (2.28, 0.12, 0.24), OURO, rot=(18, 0, 0), dano=3)
    c.caixa(P, (0.94, 4.64, 0.0), (0.24, 0.88, 0.72), CAPA_CLARO, rot=(0, 0, -16), sim=True, dano=2, dano_sim=3)
    # capa vermelha pesada em 4 camadas inclinadas (as de baixo rasgam em dano=1 e dano=2!)
    c.bloco(P, (-1.14, 4.02, -0.66), (1.14, 4.36, 0.68), CAPA, dano=3)
    c.caixa(P, (0.0, 3.74, 0.72), (2.26, 1.2, 0.16), CAPA, rot=(8, 0, 0), dano=3)
    c.caixa(P, (0.0, 2.66, 0.86), (2.38, 1.18, 0.16), CAPA_ESC, rot=(10, 0, 0), dano=2)
    c.caixa(P, (0.0, 1.64, 1.0), (2.5, 1.16, 0.16), CAPA, rot=(12, 0, 0), dano=1)
    c.caixa(P, (0.0, 0.68, 1.16), (2.62, 1.06, 0.16), CAPA_ESC, rot=(14, 0, 0), dano=1)
    c.caixa(P, (0.0, 0.2, 1.24), (2.66, 0.12, 0.18), OURO, rot=(14, 0, 0), dano=1)

    # ---------------- braços (ombreiras de capa + amarrações + mãos abertas com dedos!) ----------------
    P = "RightUpperArm"
    c.bloco(P, (1.04, 3.15, -0.38), (1.82, 4.28, 0.38), AZUL, sim=True)
    c.caixa(P, (1.5, 4.18, 0.0), (1.02, 0.44, 1.0), CAPA_CLARO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.52, 3.96, 0.0), (1.04, 0.08, 1.02), OURO, rot=(0, 0, -10), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.04, 2.3, -0.4), (1.82, 3.15, 0.4), AZUL_ESC, sim=True)
    pinstripes(c, P, 1.44, 2.42, 0.0, 4, (0.0, 0.18, 0.0), (0.86, 0.08, 0.86), COURO,
               rot=(0, 0, 4), dano=2, dano_sim=1)

    # MÃOS ABERTAS CONJURANDO COM DEDOS SEPARADOS (exatamente como no print!) + mandalas!
    mao_aberta(c, "RightHand", 1.44, 2.3, PELE, "#f0c8ac", PELE_ESC, sim=True)
    for parte, xm in (("RightHand", 1.44), ("LeftHand", -1.44)):
        ym, zm = 1.88, -0.68
        c.caixa(parte, (xm, ym, zm), (0.72, 0.72, 0.05), MANDALA, neon=True, rot=(0, 0, 0))
        c.caixa(parte, (xm, ym, zm - 0.02), (0.72, 0.72, 0.05), MANDALA, neon=True, rot=(0, 0, 45))
        c.caixa(parte, (xm, ym, zm - 0.05), (0.34, 0.34, 0.06), MANDALA_CLARA, neon=True, rot=(0, 0, 22))

    # ---------------- cabeça (rosto super detalhado com nariz, olhos em 3 camadas, grisalho) ----------------
    P = "Head"
    c.bloco(P, (-0.64, 4.3, -0.64), (0.64, 5.58, 0.64), PELE)
    rosto_esculpido(c, PELE, PELE_ESC, "#2f5778", CABELO, cor_boca="#9e6250", z_frente=-0.64)
    # bigode e cavanhaque desenhado (idêntico ao print!)
    c.bloco(P, (-0.34, 4.64, -0.69), (0.34, 4.74, -0.62), CABELO)
    c.bloco(P, (-0.28, 4.34, -0.69), (0.28, 4.48, -0.62), CABELO)
    c.bloco(P, (0.22, 4.44, -0.69), (0.32, 4.68, -0.62), CABELO, sim=True)
    # cabelo preto com mechas grisalhas nas têmporas e topete leve
    c.bloco(P, (-0.7, 5.38, -0.68), (0.7, 5.74, 0.72), CABELO)
    c.bloco(P, (-0.72, 4.68, 0.08), (0.72, 5.56, 0.74), CABELO)
    c.bloco(P, (0.58, 4.84, -0.44), (0.74, 5.4, 0.16), GRISALHO, sim=True)
    c.caixa(P, (0.0, 5.78, -0.14), (1.06, 0.18, 1.02), CABELO, rot=(6, 0, 0))

    # rasgos no traje, arranhões e ferimentos em 75% / 50% / 25% de vida
    marcas_de_batalha(c, (PELE, PELE_ESC))
    return c
