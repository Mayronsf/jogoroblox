"""Peças esculpidas reutilizáveis no estilo de alto detalhe (placas inclinadas,
mãos com dedos individuais, botas chanfradas, medalhões octogonais e rostos em relevo).

Todas as funções aceitam `dano` / `dano_sim` quando aplicável para integrar
diretamente com o sistema de armadura/traje quebrável em 3 estágios.
"""

import math


def pinstripes(c, parte, x0, y0, z0, n, passo, tam, cor, rot=(0.0, 0.0, 0.0),
               sim=True, dano=0, dano_sim=None):
    """n filetes metálicos ou costuras paralelas inclinadas."""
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


def mao_fechada(c, parte, x_centro, y_pulso, cor, cor_clara, cor_esc,
                cor_junta=None, cor_guarda=None, sim=True, dano_guarda=2, dano_guarda_sim=3,
                escala_x=1.0):
    """Punho fechado esculpido com 4 dedos individuais curvados, polegar e guarda dorsal."""
    sx = escala_x
    dx = 0.34 * sx
    # palma base
    c.bloco(parte, (x_centro - dx, y_pulso - 0.34, -0.34), (x_centro + dx, y_pulso, 0.34), cor, sim=sim)
    # guarda dorsal (pode quebrar em dano médio/crítico se cor_guarda for passada)
    if cor_guarda:
        c.caixa(parte, (x_centro + dx + 0.04, y_pulso - 0.18, 0.0), (0.14, 0.3, 0.56), cor_clara,
                rot=(0, 0, 6), sim=sim, dano=dano_guarda, dano_sim=dano_guarda_sim)
        c.bloco(parte, (x_centro + dx + 0.06, y_pulso - 0.22, -0.22),
                (x_centro + dx + 0.14, y_pulso - 0.08, 0.22), cor_guarda,
                sim=sim, dano=dano_guarda, dano_sim=dano_guarda_sim)
    # 4 dedos individuais curvados
    for zf in (-0.24, -0.08, 0.08, 0.24):
        c.caixa(parte, (x_centro + dx - 0.08, y_pulso - 0.48, zf), (0.15 * sx, 0.26, 0.12),
                cor_clara, rot=(0, 0, -14), sim=sim)
        c.caixa(parte, (x_centro + dx - 0.26, y_pulso - 0.6, zf), (0.26 * sx, 0.14, 0.11),
                cor_esc, rot=(0, 0, 12), sim=sim)
        if cor_junta:
            c.caixa(parte, (x_centro + dx, y_pulso - 0.4, zf), (0.06, 0.08, 0.09),
                    cor_junta, sim=sim, var=False)
    # polegar dobrado na frente
    c.caixa(parte, (x_centro - 0.08, y_pulso - 0.34, -0.34), (0.18 * sx, 0.24, 0.15),
            cor_clara, rot=(16, 0, 14), sim=sim)
    c.caixa(parte, (x_centro + 0.08, y_pulso - 0.44, -0.38), (0.24 * sx, 0.14, 0.13),
            cor_guarda or cor_esc, rot=(8, -10, 6), sim=sim)


def mao_aberta(c, parte, x_centro, y_pulso, cor, cor_clara, cor_esc, sim=True):
    """Mão aberta / conjurando com dedos separados e polegar estendido (estilo feiticeiro do print)."""
    # palma achatada e esculpida
    c.bloco(parte, (x_centro - 0.22, y_pulso - 0.34, -0.3), (x_centro + 0.22, y_pulso, 0.3), cor, sim=sim)
    c.caixa(parte, (x_centro + 0.18, y_pulso - 0.16, 0.0), (0.1, 0.28, 0.52), cor_clara, sim=sim)
    # 4 dedos separados em leque leve (estilo conjuração)
    angulos = ((-18, -14), (-6, -6), (6, 2), (18, 12))
    zs = (-0.23, -0.08, 0.08, 0.23)
    comps = (0.34, 0.4, 0.38, 0.3)
    for zf, (rx, rz), comp in zip(zs, angulos, comps):
        c.caixa(parte, (x_centro + 0.04, y_pulso - 0.34 - comp * 0.45, zf),
                (0.11, comp, 0.1), cor_clara, rot=(rx, 0, rz), sim=sim)
        c.caixa(parte, (x_centro - 0.04, y_pulso - 0.34 - comp * 0.92, zf * 1.08),
                (0.09, 0.16, 0.09), cor_esc, rot=(rx * 0.6, 0, rz + 18), sim=sim)
    # polegar aberto apontando para frente/baixo
    c.caixa(parte, (x_centro - 0.1, y_pulso - 0.32, -0.36), (0.12, 0.28, 0.12),
            cor_clara, rot=(34, 0, 22), sim=sim)


def bota_chanfrada(c, parte, cor, cor_clara, cor_sola, cor_detalhe=None,
                   x0=0.04, x1=0.98, y1=0.4, sim=True, dano_placa=0, dano_placa_sim=None):
    """Bota com sola escura, peito do pé inclinado e biqueira em relevo."""
    xm = (x0 + x1) / 2
    larg = x1 - x0
    c.bloco(parte, (x0, 0.08, -0.72), (x1, y1, 0.48), cor, sim=sim)
    c.bloco(parte, (x0 - 0.02, 0.0, -0.82), (x1 + 0.02, 0.09, 0.5), cor_sola, sim=sim)
    c.caixa(parte, (xm, y1 - 0.12, -0.64), (larg * 0.86, 0.18, 0.48), cor_clara,
            rot=(20, 0, 0), sim=sim, dano=dano_placa, dano_sim=dano_placa_sim)
    if cor_detalhe:
        c.caixa(parte, (xm, 0.16, -0.8), (larg * 0.76, 0.11, 0.16), cor_detalhe,
                rot=(12, 0, 0), sim=sim, dano=dano_placa, dano_sim=dano_placa_sim)


def rosto_esculpido(c, cor_pele, cor_pele_esc, cor_iris, cor_sobrancelha,
                    cor_boca="#9c624e", z_frente=-0.65, y_olho=4.98, x_olho=0.26,
                    neon_olho=False):
    """Rosto no estilo detalhado do print: ponte nasal, olhos em 3 camadas, sobrancelhas anguladas."""
    P = "Head"
    # ponte nasal em relevo sutil
    c.bloco(P, (-0.06, y_olho - 0.2, z_frente - 0.04), (0.06, y_olho + 0.02, z_frente + 0.04), cor_pele_esc)
    # olhos detalhados
    if neon_olho:
        c.caixa(P, (x_olho, y_olho, z_frente - 0.03), (0.26, 0.12, 0.06), "#14141c",
                rot=(0, 0, 6), sim=True, var=False)
        c.caixa(P, (x_olho, y_olho, z_frente - 0.05), (0.22, 0.08, 0.05), cor_iris,
                neon=True, rot=(0, 0, 6), sim=True)
    else:
        c.bloco(P, (x_olho - 0.13, y_olho - 0.07, z_frente - 0.03),
                (x_olho + 0.13, y_olho + 0.07, z_frente + 0.04), "#f2efe8", sim=True, var=False)
        c.bloco(P, (x_olho - 0.1, y_olho - 0.06, z_frente - 0.045),
                (x_olho + 0.03, y_olho + 0.06, z_frente + 0.04), cor_iris, sim=True, var=False)
        c.bloco(P, (x_olho - 0.07, y_olho - 0.035, z_frente - 0.055),
                (x_olho - 0.01, y_olho + 0.035, z_frente + 0.04), "#121216", sim=True, var=False)
        # pálpebra superior sutil
        c.bloco(P, (x_olho - 0.14, y_olho + 0.06, z_frente - 0.04),
                (x_olho + 0.14, y_olho + 0.09, z_frente + 0.04), cor_pele_esc, sim=True)
    # sobrancelhas anguladas expressivas
    c.caixa(P, (x_olho, y_olho + 0.17, z_frente - 0.04), (0.3, 0.07, 0.06), cor_sobrancelha,
            rot=(0, 0, 6), sim=True)
    # boca
    c.bloco(P, (-0.17, y_olho - 0.42, z_frente - 0.03), (0.17, y_olho - 0.36, z_frente + 0.04), cor_boca)


def medalhao_estrela(c, parte, x, y, z, raio, cor_ouro, cor_ouro_esc, cor_gema,
                     neon=True, dano=0):
    """Medalhão de estrela de 8 pontas (dois quadrados girados 0° e 45°, estilo Agamoto!)."""
    d = raio * 1.45
    c.caixa(parte, (x, y, z), (d, d, 0.12), cor_ouro, rot=(0, 0, 0), dano=dano)
    c.caixa(parte, (x, y, z - 0.01), (d, d, 0.12), cor_ouro, rot=(0, 0, 45), dano=dano)
    c.caixa(parte, (x, y, z - 0.04), (d * 0.65, d * 0.65, 0.1), cor_ouro_esc, rot=(0, 0, 0), dano=dano)
    c.caixa(parte, (x, y, z - 0.07), (d * 0.42, d * 0.42, 0.08), cor_gema, neon=neon, dano=dano)


# ====================== rasgos, arranhões e ferimentos ======================
#
# marcas_de_batalha(c, pele) procura sozinha a superfície visível de cada parte
# (como um raio batendo nas caixas) e cola ali rasgos/arranhões que SURGEM em
# 75% / 50% / 25% de vida (aparece = 1, 2, 3). Só cola em cima de caixas base
# (dano = 0): assim a marca nunca fica boiando quando uma placa cai depois, nem
# escondida embaixo de uma placa que ainda está no lugar.

SANGUE = "#8f2219"
SANGUE_ESC = "#5a1410"
FERIDA = "#a8372b"

_SALIENCIA = 0.045   # quanto a marca sai para fora da superfície (evita z-fighting)


def _rgb(cor):
    cor = cor.lstrip("#")
    return tuple(int(cor[i:i + 2], 16) for i in (0, 2, 4))


def _hex(rgb):
    return "#" + "".join(f"{max(0, min(255, int(round(v)))):02x}" for v in rgb)


def escurecer(cor, f=0.5):
    """Cor mais escura, arredondada em passos de 8 (para não lotar a paleta)."""
    return _hex(tuple((v * f) // 8 * 8 for v in _rgb(cor)))


def _parecida(a, b, limite=46):
    """b pode ser uma cor ou uma lista de tons de pele."""
    if not isinstance(b, str):
        return any(_parecida(a, t, limite) for t in b)
    return sum((x - y) ** 2 for x, y in zip(_rgb(a), _rgb(b))) ** 0.5 < limite


def _bate(c, parte, x, y, estagio, face):
    """Caixa mais externa da parte no ponto (x, y) da face '-z' (frente) ou '+z'
    (costas), entre as visíveis no estágio. Devolve (profundidade, caixa) ou None."""
    melhor = None
    for cx in c.caixas:
        if cx.parte != parte or cx.aparece != 0:
            continue
        if 0 < cx.dano <= estagio:
            continue  # já caiu nesse estágio
        lo, hi = cx.limites()
        if not (lo.x <= x <= hi.x and lo.y <= y <= hi.y):
            continue
        z = lo.z if face == "-z" else hi.z
        if melhor is None or (z < melhor[0] if face == "-z" else z > melhor[0]):
            melhor = (z, cx)
    return melhor


def _superficie(c, parte, cx_, cy_, larg, alt, ang, estagio, face):
    """Profundidade e cor da superfície sob um retângulo girado. None se não serve."""
    a = math.radians(ang)
    ca, sa = math.cos(a), math.sin(a)
    pontos = [(0.0, 0.0)] + [(sx * larg / 2, sy * alt / 2) for sx in (-1, 1) for sy in (-1, 1)]
    zs, cor = [], None
    for u, v in pontos:
        x = cx_ + u * ca - v * sa
        y = cy_ + u * sa + v * ca
        r = _bate(c, parte, x, y, estagio, face)
        if r is None:
            return None
        z, caixa = r
        if caixa.neon or caixa.dano != 0:
            return None  # brilho ou placa que ainda vai cair: não cola aí
        zs.append(z)
        if cor is None:
            cor = caixa.cor
    if max(zs) - min(zs) > 0.14:
        return None  # superfície irregular demais
    return (min(zs) if face == "-z" else max(zs)), cor


def _placa(c, parte, x, y, z_sup, larg, alt, ang, cor, saliencia, estagio, face):
    sinal = -1 if face == "-z" else 1
    prof = saliencia + 0.04
    zc = z_sup + sinal * (saliencia - prof / 2)
    c.caixa(parte, (x, y, zc), (larg, alt, prof), cor, rot=(0, 0, ang), var=False, aparece=estagio)


def rasgo(c, parte, x, y, estagio, pele, larg=0.42, alt=0.3, ang=14, face="-z"):
    """Rasgo no traje: borda escura do tecido + pele aparecendo, bordas serrilhadas.
    Em pele exposta vira um ferimento (corte com sangue)."""
    r = _superficie(c, parte, x, y, larg, alt, ang, estagio, face)
    if r is None:
        return False
    z, cor = r
    if _parecida(cor, pele):
        borda, dentro = SANGUE_ESC, FERIDA
    else:
        borda, dentro = escurecer(cor, 0.45), (pele if isinstance(pele, str) else pele[0])
    _placa(c, parte, x, y, z, larg, alt, ang, borda, _SALIENCIA, estagio, face)
    # abertura serrilhada: dois pedaços de pele desencontrados (sem pontos escuros no meio)
    a = math.radians(ang)
    for du, dv, fl, fa in ((-larg * 0.14, alt * 0.12, 0.55, 0.6), (larg * 0.16, -alt * 0.1, 0.5, 0.55)):
        px = x + du * math.cos(a) - dv * math.sin(a)
        py = y + du * math.sin(a) + dv * math.cos(a)
        _placa(c, parte, px, py, z, larg * fl, alt * fa, ang - 8, dentro, _SALIENCIA + 0.025, estagio, face)
    # pontas de tecido rasgado saindo pelas bordas
    for du, dv in ((larg / 2, alt * 0.15), (-larg / 2, -alt * 0.2)):
        px = x + du * math.cos(a) - dv * math.sin(a)
        py = y + du * math.sin(a) + dv * math.cos(a)
        _placa(c, parte, px, py, z, 0.12, 0.08, ang + 30, borda, _SALIENCIA, estagio, face)
    return True


def arranhao(c, parte, x, y, estagio, pele, n=3, compr=0.5, ang=-38, face="-z"):
    """n riscos paralelos em diagonal (garras/estilhaços). Escuro no tecido,
    vermelho na pele."""
    esp = 0.13
    larg_total = esp * (n - 1) + 0.06
    r = _superficie(c, parte, x, y, compr, larg_total, ang, estagio, face)
    if r is None:
        return False
    z, cor = r
    risco = SANGUE if _parecida(cor, pele) else escurecer(cor, 0.4)
    a = math.radians(ang)
    for i in range(n):
        dv = (i - (n - 1) / 2) * esp
        du = (i - (n - 1) / 2) * 0.05  # leve escalonado, como marcas de garra
        px = x + du * math.cos(a) - dv * math.sin(a)
        py = y + du * math.sin(a) + dv * math.cos(a)
        _placa(c, parte, px, py, z, compr - abs(i - (n - 1) / 2) * 0.08, 0.06, ang, risco,
               _SALIENCIA, estagio, face)
    return True


# (estágio, tipo, parte, posições em fração da parte [(fx, fy), ...], kwargs, face)
_PLANO = [
    (1, "rasgo", "RightUpperArm", [(0.5, 0.42), (0.5, 0.6), (0.5, 0.25)], dict(larg=0.4, alt=0.28, ang=12), "-z"),
    (1, "arranhao", "LeftUpperLeg", [(0.5, 0.5), (0.5, 0.35), (0.5, 0.7)], dict(n=2, compr=0.46), "-z"),
    (1, "arranhao", "UpperTorso", [(0.62, 0.55), (0.4, 0.5)], dict(n=2, compr=0.5, ang=30), "+z"),
    (2, "arranhao", "UpperTorso", [(0.32, 0.5), (0.3, 0.35), (0.7, 0.4), (0.5, 0.3)], dict(n=3, compr=0.7), "-z"),
    (2, "rasgo", "LeftLowerArm", [(0.5, 0.55), (0.5, 0.7), (0.5, 0.4)], dict(larg=0.38, alt=0.26, ang=-10), "-z"),
    (2, "arranhao", "Head", [(0.74, 0.22), (0.26, 0.22), (0.7, 0.86)], dict(n=2, compr=0.3, ang=-30), "-z"),
    (2, "rasgo", "UpperTorso", [(0.35, 0.6), (0.6, 0.4)], dict(larg=0.5, alt=0.34, ang=-12), "+z"),
    (2, "rasgo", "RightUpperLeg", [(0.5, 0.4), (0.5, 0.25), (0.5, 0.6)], dict(larg=0.4, alt=0.26, ang=-8), "-z"),
    (3, "rasgo", "UpperTorso", [(0.66, 0.3), (0.7, 0.45), (0.34, 0.25), (0.5, 0.2)], dict(larg=0.62, alt=0.44, ang=16), "-z"),
    (3, "rasgo", "RightLowerLeg", [(0.5, 0.55), (0.5, 0.4), (0.5, 0.7)], dict(larg=0.42, alt=0.3, ang=10), "-z"),
    (3, "arranhao", "Head", [(0.32, 0.86), (0.68, 0.86), (0.3, 0.2)], dict(n=2, compr=0.32, ang=24), "-z"),
    (3, "rasgo", "LeftUpperArm", [(0.5, 0.6), (0.5, 0.4), (0.5, 0.75)], dict(larg=0.38, alt=0.28, ang=-14), "-z"),
    (3, "arranhao", "LowerTorso", [(0.35, 0.5), (0.65, 0.5)], dict(n=2, compr=0.44, ang=20), "-z"),
    (3, "arranhao", "UpperTorso", [(0.4, 0.4), (0.6, 0.6)], dict(n=3, compr=0.7, ang=-40), "+z"),
]

# mais ferimentos para quem luta de peito aberto (pele exposta)
_PLANO_EXTRA = [
    (1, "rasgo", "LeftUpperArm", [(0.5, 0.35), (0.5, 0.55)], dict(larg=0.36, alt=0.14, ang=-24), "-z"),
    (2, "rasgo", "UpperTorso", [(0.72, 0.62), (0.28, 0.66)], dict(larg=0.48, alt=0.14, ang=-30), "-z"),
    (2, "arranhao", "RightLowerArm", [(0.5, 0.5), (0.5, 0.35)], dict(n=3, compr=0.5, ang=-50), "-z"),
    (3, "rasgo", "Head", [(0.3, 0.2), (0.7, 0.86)], dict(larg=0.3, alt=0.1, ang=-20), "-z"),
    (3, "arranhao", "LeftLowerLeg", [(0.5, 0.55), (0.5, 0.4)], dict(n=3, compr=0.5, ang=-35), "-z"),
    (3, "rasgo", "RightUpperArm", [(0.5, 0.3), (0.5, 0.55)], dict(larg=0.42, alt=0.14, ang=28), "+z"),
]


def marcas_de_batalha(c, pele, extra=False, pular=()):
    """Cola rasgos (traje), arranhões e ferimentos (pele) em 3 estágios.
    pele: cor da pele por baixo do traje (ou lista de tons; o primeiro aparece nos rasgos). extra=True: mais ferimentos.
    pular: partes onde não colar nada (ex.: ("Head",) para quem usa capacete)."""
    plano = _PLANO + (_PLANO_EXTRA if extra else [])
    feitas = 0
    for estagio, tipo, parte, posicoes, kw, face in plano:
        if parte in pular:
            continue
        lim = c.limites_parte(parte, neon=False, dano=0, aparece=0)
        if lim is None:
            continue
        lo, hi = lim
        func = rasgo if tipo == "rasgo" else arranhao
        for fx, fy in posicoes:
            x = lo.x + (hi.x - lo.x) * fx
            y = lo.y + (hi.y - lo.y) * fy
            if func(c, parte, x, y, estagio, pele, face=face, **kw):
                feitas += 1
                break
    return feitas
