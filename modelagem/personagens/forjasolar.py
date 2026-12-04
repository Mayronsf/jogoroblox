"""Forja Solar — protótipo de alto detalhe com armadura quebrável em 3 estágios.

Estágios de desgaste (conforme o jogador perde vida no Roblox):
  - dano=0: chassi interno de titânio, articulações, reator central e rosto do piloto por baixo do visor.
  - dano=1 (75% HP): caem ombreira direita, placas da coxa esquerda, guarda do antebraço direito e flap direito.
  - dano=2 (50% HP): caem ombreira esquerda, peitoral direito, joelheiras, placa da canela direita e filetes.
  - dano=3 (25% HP): caem peitoral esquerdo, chevron abdominal, placas restantes e a MÁSCARA DOURADA do rosto,
                     revelando o rosto do piloto e o chassi interno danificado por baixo!
"""

from voxel import Personagem

RUBI = "#962026"
RUBI_CLARO = "#b82d34"
RUBI_ESC = "#691418"
RUBI_FUNDO = "#3b0c10"
OURO = "#cfa14c"
OURO_CLARO = "#e8be6b"
OURO_ESC = "#8f6926"
TITANIO = "#5d6370"
TITANIO_CLARO = "#8c95a6"
TITANIO_ESC = "#2b2f38"
PRETO = "#17171e"
CIANO = "#7cf4ff"
BRANCO_NEON = "#eefeff"
FAISCA = "#ff7a29"     # fios/circuito exposto no chassi quando a armadura quebra
PELE = "#d9a585"       # rosto do piloto sob a máscara
CABELO = "#241d1a"


def _pinstripes(c, parte, x0, y0, z0, n, passo, tam, cor, rot=(0.0, 0.0, 0.0),
                sim=True, dano=0, dano_sim=None):
    for i in range(n):
        c.caixa(
            parte,
            (x0 + i * passo[0], y0 + i * passo[1], z0 + i * passo[2]),
            tam,
            cor,
            rot=rot,
            sim=sim,
            var=False,
            dano=dano,
            dano_sim=dano_sim,
        )


def criar():
    c = Personagem(
        id="ForjaSolar",
        nome="Forja Solar",
        titulo="Armadura Nanotecnológica",
        papel="Dano",
        descricao="Armadura nanotecnológica articulada. Perde placas conforme sofre dano e se reconstrói ao recuperar vida.",
        semente=201,
    )
    c.esqueleto(
        raiz=2.58,
        cintura=2.9,
        pescoco=4.38,
        ombro=(1.48, 4.02),
        cotovelo=(1.52, 3.16),
        pulso=(1.52, 2.32),
        quadril=(0.54, 2.34),
        joelho=(0.54, 1.34),
        tornozelo=(0.54, 0.42),
    )

    # ============================================================
    # PÉS (chassi base + biqueira destacável em dano=3)
    # ============================================================
    P = "RightFoot"
    c.bloco(P, (0.06, 0.08, -0.72), (1.0, 0.38, 0.48), TITANIO_ESC, sim=True)         # base mecânica
    c.bloco(P, (0.02, 0.0, -0.84), (1.04, 0.1, 0.52), TITANIO_ESC, sim=True)
    c.bloco(P, (0.28, 0.01, -0.35), (0.78, 0.07, 0.18), CIANO, neon=True, sim=True)
    c.bloco(P, (0.04, 0.1, -0.74), (1.02, 0.4, 0.5), RUBI_ESC, sim=True, dano=3)
    c.caixa(P, (0.53, 0.28, -0.66), (0.86, 0.18, 0.52), RUBI_CLARO, rot=(22, 0, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.53, 0.17, -0.82), (0.76, 0.12, 0.18), OURO, rot=(12, 0, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (0.02, 0.12, -0.45), (0.12, 0.36, 0.38), TITANIO, sim=True)
    c.bloco(P, (0.94, 0.12, -0.45), (1.06, 0.36, 0.38), TITANIO, sim=True)
    c.bloco(P, (0.2, 0.12, 0.44), (0.86, 0.34, 0.54), TITANIO_ESC, sim=True)

    # ============================================================
    # CANELAS E JOELHEIRAS (chassi interno + placas em dano=1/2/3)
    # ============================================================
    P = "RightLowerLeg"
    # chassi interno de titânio (fica à mostra quando as placas caem!)
    c.bloco(P, (0.14, 0.4, -0.4), (0.94, 1.34, 0.4), TITANIO_ESC, sim=True)
    c.bloco(P, (0.4, 0.52, -0.44), (0.68, 1.22, 0.44), TITANIO, sim=True)             # pistão interno
    c.bloco(P, (0.06, 0.38, -0.5), (1.02, 0.5, 0.48), TITANIO_ESC, sim=True)
    # casca vermelha (estágio 3 na direita, estágio 2 na esquerda)
    c.bloco(P, (0.08, 0.44, -0.48), (1.0, 1.24, 0.46), RUBI, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (0.54, 0.82, -0.49), (0.72, 0.72, 0.16), RUBI_CLARO, rot=(6, 0, 0), sim=True, dano=2, dano_sim=1)
    _pinstripes(c, P, 0.24, 0.62, -0.57, 3, (0.09, 0.0, 0.0), (0.045, 0.34, 0.06), TITANIO_CLARO,
                rot=(8, 0, -6), dano=2, dano_sim=1)
    _pinstripes(c, P, 0.66, 0.64, -0.57, 2, (0.1, 0.0, 0.0), (0.055, 0.3, 0.06), OURO,
                rot=(8, 0, 6), dano=2, dano_sim=1)
    c.caixa(P, (0.54, 0.88, 0.47), (0.76, 0.68, 0.14), RUBI_ESC, rot=(-8, 0, 0), sim=True, dano=3)
    c.bloco(P, (0.4, 0.62, 0.51), (0.68, 1.08, 0.56), TITANIO, sim=True, dano=3)
    # joelheiras destacáveis (quebram em dano=2 na direita e dano=1 na esquerda)
    c.caixa(P, (0.54, 1.3, -0.54), (0.74, 0.44, 0.2), RUBI_CLARO, rot=(10, 0, 0), sim=True, dano=2, dano_sim=1)
    c.caixa(P, (0.54, 1.36, -0.61), (0.52, 0.24, 0.1), OURO, rot=(10, 0, 0), sim=True, dano=2, dano_sim=1)
    c.caixa(P, (0.54, 1.18, -0.58), (0.46, 0.12, 0.08), TITANIO_CLARO, rot=(6, 0, 0), sim=True, dano=2, dano_sim=1)
    c.bloco(P, (0.98, 0.54, -0.24), (1.08, 1.2, 0.24), RUBI_CLARO, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.04, 0.84, -0.08), (1.11, 1.0, 0.08), CIANO, neon=True, sim=True, dano=1, dano_sim=2)

    # ============================================================
    # COXAS (chassi + placas douradas/vermelhas destacáveis)
    # ============================================================
    P = "RightUpperLeg"
    c.bloco(P, (0.12, 1.34, -0.43), (0.96, 2.34, 0.43), TITANIO_ESC, sim=True)        # chassi interno
    c.bloco(P, (0.36, 1.48, -0.47), (0.72, 2.2, 0.47), TITANIO, sim=True)
    c.bloco(P, (0.06, 1.4, -0.5), (1.02, 2.28, 0.48), RUBI, sim=True, dano=3, dano_sim=3)
    c.caixa(P, (0.54, 1.84, -0.53), (0.72, 0.72, 0.12), OURO, rot=(-4, 0, 0), sim=True, dano=2, dano_sim=1)
    c.caixa(P, (0.44, 1.82, -0.57), (0.38, 0.64, 0.1), RUBI_CLARO, rot=(-4, 0, -5), sim=True, dano=2, dano_sim=1)
    _pinstripes(c, P, 0.68, 1.84, -0.58, 3, (0.07, 0.0, 0.0), (0.04, 0.54, 0.06), TITANIO_CLARO,
                rot=(-4, 0, 4), dano=2, dano_sim=1)
    c.caixa(P, (1.03, 1.86, 0.0), (0.14, 0.78, 0.62), RUBI_CLARO, rot=(0, 0, -4), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.06, 1.56, -0.18), (1.13, 2.12, 0.18), OURO_ESC, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.1, 1.94, -0.07), (1.15, 2.08, 0.07), CIANO, neon=True, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.16, 1.5, 0.46), (0.92, 2.22, 0.54), TITANIO_ESC, sim=True)

    # ============================================================
    # CINTURA / PELVE
    # ============================================================
    P = "LowerTorso"
    c.bloco(P, (-1.02, 2.28, -0.5), (1.02, 2.92, 0.5), TITANIO_ESC)
    c.bloco(P, (-1.06, 2.4, -0.56), (1.06, 2.9, 0.56), RUBI, dano=3)
    c.caixa(P, (0.34, 2.62, -0.61), (0.76, 0.15, 0.12), OURO, rot=(0, 0, 26), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.0, 2.44, -0.62), (0.42, 0.24, 0.12), RUBI_CLARO, dano=2)
    c.caixa(P, (1.08, 2.64, 0.0), (0.12, 0.44, 0.72), TITANIO, rot=(0, 0, -6), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.1, 2.52, -0.22), (1.16, 2.76, 0.22), OURO, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (-0.82, 2.42, 0.54), (0.82, 2.86, 0.62), TITANIO_ESC)

    # ============================================================
    # TRONCO (esqueleto interno + placas que quebram de fora pra dentro!)
    # ============================================================
    P = "UpperTorso"
    # esqueleto interno de titânio com circuitos expostos (aparece quando o peito quebra!)
    c.bloco(P, (-1.02, 2.9, -0.54), (1.02, 4.38, 0.54), TITANIO_ESC)
    c.bloco(P, (-0.86, 3.04, -0.58), (0.86, 4.22, 0.56), TITANIO)                     # estrutura interna
    c.bloco(P, (0.48, 3.12, -0.61), (0.72, 3.38, -0.54), FAISCA, neon=True)           # circuito danificado
    c.bloco(P, (-0.74, 3.74, -0.61), (-0.48, 3.94, -0.54), FAISCA, neon=True)         # faísca interna
    c.bloco(P, (-0.72, 4.26, -0.52), (0.72, 4.46, 0.58), TITANIO_ESC)

    # casca base rubi (parte direita cai em dano=3, esquerda fica intacta/parcial)
    c.bloco(P, (-1.1, 2.96, -0.6), (0.0, 4.32, 0.6), RUBI, dano=3)
    c.bloco(P, (0.0, 2.96, -0.6), (1.1, 4.32, 0.6), RUBI, dano=2)
    c.bloco(P, (-0.64, 4.36, 0.34), (0.64, 4.54, 0.62), RUBI_CLARO, dano=2)

    # peitorais inclinados (direito quebra em dano=2, esquerdo em dano=3)
    c.caixa(P, (0.6, 3.84, -0.62), (0.94, 0.72, 0.16), RUBI_CLARO, rot=(6, -7, 0), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.64, 3.52, -0.63), (0.82, 0.14, 0.14), RUBI_ESC, rot=(0, -6, 10), sim=True, dano=2, dano_sim=3)
    # clavículas douradas com micro-luzes (quebram em dano=1 direita / dano=2 esquerda)
    c.caixa(P, (0.68, 4.2, -0.65), (0.68, 0.2, 0.16), OURO_CLARO, rot=(6, -6, -12), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (0.76, 4.22, -0.72), (0.2, 0.1, 0.08), CIANO, neon=True, rot=(6, -6, -12), sim=True, dano=1, dano_sim=2)

    # REATOR CENTRAL (fica sempre no corpo — coração da armadura!)
    c.bloco(P, (-0.4, 3.74, -0.75), (0.4, 4.18, -0.62), TITANIO)
    c.caixa(P, (0.0, 3.66, -0.71), (0.5, 0.34, 0.12), TITANIO)
    c.caixa(P, (0.27, 3.71, -0.72), (0.3, 0.16, 0.12), TITANIO_CLARO, rot=(0, 0, 38), sim=True)
    c.bloco(P, (-0.32, 3.84, -0.79), (0.32, 4.12, -0.68), CIANO, neon=True)
    c.bloco(P, (-0.23, 3.68, -0.79), (0.23, 3.88, -0.68), CIANO, neon=True)
    c.bloco(P, (-0.12, 3.59, -0.79), (0.12, 3.72, -0.68), CIANO, neon=True)
    c.bloco(P, (-0.21, 3.82, -0.82), (0.21, 4.05, -0.73), BRANCO_NEON, neon=True)
    c.bloco(P, (-0.12, 3.7, -0.82), (0.12, 3.84, -0.73), BRANCO_NEON, neon=True)

    # 3 costelas chevron abdominais (caem progressivamente em dano=2 e dano=3!)
    for i, (y, d_est) in enumerate(((3.04, 3), (3.22, 2), (3.4, 3))):
        w = 0.5 + i * 0.08
        c.caixa(P, (w * 0.45, y, -0.68), (w, 0.1, 0.1), TITANIO_CLARO, rot=(0, 0, 14), sim=True, dano=d_est)
    c.caixa(P, (0.76, 3.36, -0.67), (0.58, 0.22, 0.14), OURO, rot=(0, -10, -24), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (0.8, 3.42, -0.73), (0.22, 0.1, 0.08), CIANO, neon=True, rot=(0, -10, -24), sim=True, dano=1, dano_sim=2)
    c.bloco(P, (0.78, 2.94, -0.66), (0.98, 3.28, -0.58), OURO_CLARO, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (0.98, 2.96, -0.5), (1.14, 3.72, 0.46), TITANIO_ESC, sim=True)
    _pinstripes(c, P, 1.12, 3.12, -0.32, 3, (0.0, 0.0, 0.22), (0.06, 0.56, 0.08), TITANIO_CLARO, dano=1, dano_sim=2)

    # costas: coluna sempre firme + flaps quebram em dano=1 e dano=2
    c.bloco(P, (-0.96, 3.04, 0.56), (0.96, 4.28, 0.68), RUBI_ESC, dano=3)
    for y in (3.12, 3.36, 3.6, 3.84, 4.08):
        c.caixa(P, (0.0, y, 0.72), (0.34, 0.16, 0.16), TITANIO_CLARO, rot=(10, 0, 0))
    c.caixa(P, (0.64, 3.86, 0.74), (0.64, 0.76, 0.16), RUBI_CLARO, rot=(-10, 12, -6), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (0.66, 3.88, 0.8), (0.48, 0.56, 0.08), OURO, rot=(-10, 12, -6), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (0.64, 3.74, 0.84), (0.28, 0.28, 0.08), CIANO, neon=True, rot=(-10, 12, -6), sim=True, dano=1, dano_sim=2)

    # ============================================================
    # BRAÇOS (ombreira direita cai em 75% HP, esquerda em 50% HP!)
    # ============================================================
    P = "RightUpperArm"
    c.bloco(P, (1.14, 3.16, -0.36), (1.84, 4.18, 0.36), TITANIO_ESC, sim=True)        # chassi do braço
    c.bloco(P, (1.36, 3.24, -0.4), (1.64, 4.06, 0.4), TITANIO, sim=True)
    c.bloco(P, (1.14, 3.22, -0.43), (1.86, 3.88, 0.43), OURO, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (1.28, 3.26, -0.46), (1.72, 3.84, 0.46), RUBI, sim=True, dano=2, dano_sim=3)
    # ombreiras robustas (caem primeiro!)
    c.caixa(P, (1.58, 4.14, 0.0), (1.06, 0.56, 1.04), RUBI_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.6, 4.38, 0.0), (0.86, 0.18, 0.86), RUBI, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (2.06, 4.02, 0.0), (0.14, 0.44, 0.74), OURO_CLARO, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)
    c.caixa(P, (1.56, 3.92, -0.52), (0.42, 0.14, 0.1), CIANO, neon=True, rot=(0, 0, -8), sim=True, dano=1, dano_sim=2)

    P = "RightLowerArm"
    c.bloco(P, (1.16, 2.32, -0.38), (1.86, 3.16, 0.38), TITANIO_ESC, sim=True)
    c.bloco(P, (1.1, 2.38, -0.45), (1.92, 3.06, 0.45), RUBI, sim=True, dano=3, dano_sim=2)
    c.caixa(P, (1.93, 2.72, 0.0), (0.16, 0.66, 0.68), RUBI_CLARO, rot=(0, 0, 5), sim=True, dano=1, dano_sim=2)
    _pinstripes(c, P, 1.98, 2.58, -0.22, 3, (0.0, 0.0, 0.22), (0.08, 0.42, 0.07), OURO,
                rot=(0, 0, 5), dano=1, dano_sim=2)
    c.bloco(P, (1.98, 2.86, -0.1), (2.06, 3.0, 0.1), CIANO, neon=True, sim=True, dano=1, dano_sim=2)
    c.bloco(P, (1.08, 2.32, -0.48), (1.94, 2.46, 0.48), TITANIO_CLARO, sim=True)
    c.bloco(P, (1.1, 3.0, -0.46), (1.92, 3.14, 0.46), TITANIO, sim=True)

    # ============================================================
    # MÃOS ARTICULADAS COM DEDOS INDIVIDUAIS
    # ============================================================
    P = "RightHand"
    c.bloco(P, (1.16, 1.98, -0.34), (1.88, 2.32, 0.34), RUBI, sim=True)
    c.caixa(P, (1.9, 2.14, 0.0), (0.14, 0.32, 0.56), RUBI_CLARO, rot=(0, 0, 6), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (1.92, 2.1, -0.22), (2.0, 2.24, 0.22), OURO, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (1.12, 1.94, -0.14), (1.22, 2.18, 0.14), CIANO, neon=True, sim=True)
    c.bloco(P, (1.36, 1.88, -0.12), (1.66, 1.98, 0.12), BRANCO_NEON, neon=True, sim=True)
    for zf in (-0.24, -0.08, 0.08, 0.24):
        c.caixa(P, (1.76, 1.84, zf), (0.16, 0.28, 0.12), RUBI_CLARO, rot=(0, 0, -14), sim=True)
        c.caixa(P, (1.56, 1.72, zf), (0.28, 0.14, 0.11), RUBI_ESC, rot=(0, 0, 12), sim=True)
        c.caixa(P, (1.84, 1.92, zf), (0.06, 0.08, 0.09), TITANIO_CLARO, sim=True)
    c.caixa(P, (1.42, 1.98, -0.34), (0.2, 0.24, 0.16), RUBI_CLARO, rot=(16, 0, 14), sim=True)
    c.caixa(P, (1.58, 1.88, -0.38), (0.26, 0.14, 0.14), OURO, rot=(8, -10, 6), sim=True)

    # ============================================================
    # CABEÇA (rosto do piloto por baixo + capacete e máscara que QUEBRAM em 25% HP!)
    # ============================================================
    P = "Head"
    # --- ROSTO DO PILOTO + SUB-CAPACETE (sempre presentes, aparecem quando a máscara cai!) ---
    c.bloco(P, (-0.54, 4.42, -0.54), (0.54, 5.5, 0.54), PELE)                         # cabeça humana interna
    c.bloco(P, (-0.55, 5.28, -0.55), (0.55, 5.52, 0.56), CABELO)                      # cabelo
    c.bloco(P, (-0.56, 4.5, 0.06), (0.56, 5.42, 0.58), TITANIO_ESC)                   # parte de trás do sub-elmo
    # olhos, sobrancelhas e cavanhaque do piloto (aparecem no estágio crítico!)
    c.bloco(P, (0.14, 4.94, -0.57), (0.36, 5.08, -0.5), "#f2efe8", sim=True, var=False)
    c.bloco(P, (0.15, 4.95, -0.59), (0.25, 5.07, -0.53), "#2c221b", sim=True, var=False)
    c.bloco(P, (0.12, 5.12, -0.58), (0.38, 5.19, -0.51), CABELO, sim=True)
    c.bloco(P, (-0.28, 4.5, -0.58), (0.28, 4.66, -0.51), CABELO)                      # cavanhaque
    c.bloco(P, (-0.18, 4.56, -0.59), (0.18, 4.61, -0.54), "#a36752")                  # boca

    # --- CASCA DO CAPACETE (metade cai em dano=2, máscara dourada cai em dano=3!) ---
    c.bloco(P, (-0.58, 4.4, -0.5), (0.58, 5.54, 0.58), RUBI, dano=3)                  # casco principal
    c.bloco(P, (-0.52, 5.5, -0.52), (0.52, 5.66, 0.54), RUBI_CLARO, dano=2)           # topo/crista
    c.caixa(P, (0.0, 5.62, 0.02), (0.34, 0.14, 1.06), RUBI_CLARO, dano=2)
    c.caixa(P, (0.56, 5.44, 0.02), (0.12, 0.24, 1.06), RUBI_ESC, rot=(0, 0, -18), sim=True, dano=2)
    # MÁSCARA FACIAL DOURADA (cai inteira em 25% HP revelando o rosto!)
    c.bloco(P, (-0.48, 4.48, -0.66), (0.48, 5.44, -0.54), OURO, dano=3)
    c.bloco(P, (-0.4, 4.62, -0.69), (0.4, 4.94, -0.6), OURO_CLARO, dano=3)
    c.caixa(P, (0.2, 5.42, -0.68), (0.46, 0.16, 0.1), RUBI_CLARO, rot=(0, 0, 20), sim=True, dano=3)
    c.bloco(P, (-0.16, 5.26, -0.69), (0.16, 5.46, -0.6), RUBI_CLARO, dano=3)
    c.caixa(P, (0.27, 5.04, -0.69), (0.34, 0.12, 0.08), PRETO, rot=(0, 0, 8), sim=True, var=False, dano=3)
    c.caixa(P, (0.27, 5.04, -0.71), (0.28, 0.075, 0.06), BRANCO_NEON, neon=True, rot=(0, 0, 8), sim=True, dano=3)
    c.bloco(P, (-0.34, 4.42, -0.7), (0.34, 4.64, -0.58), OURO, dano=3)
    c.bloco(P, (-0.28, 4.54, -0.72), (0.28, 4.6, -0.65), TITANIO_ESC, dano=3)
    c.caixa(P, (0.44, 4.58, -0.66), (0.18, 0.3, 0.12), TITANIO_ESC, rot=(0, 12, -16), sim=True, dano=2, dano_sim=3)
    c.caixa(P, (0.56, 4.78, -0.54), (0.16, 0.54, 0.24), RUBI_ESC, rot=(0, 14, 0), sim=True, dano=2, dano_sim=3)
    c.bloco(P, (0.58, 4.76, -0.22), (0.68, 5.22, 0.22), TITANIO, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (0.64, 4.86, -0.14), (0.72, 5.12, 0.14), OURO, sim=True, dano=2, dano_sim=3)
    c.bloco(P, (-0.48, 4.56, 0.56), (0.48, 5.42, 0.65), RUBI_ESC, dano=3)
    c.bloco(P, (-0.26, 4.68, 0.62), (0.26, 5.3, 0.68), TITANIO, dano=3)

    return c
