"""Biblioteca de modelagem voxel dos personagens.

Cada personagem é descrito como uma lista de caixas, cada uma presa a uma das
15 partes do rig R15 do Roblox. A biblioteca:

  * junta as caixas de cada parte numa malha só (uma MeshPart por parte);
  * pinta tudo com uma paleta compartilhada (uma textura para o elenco todo);
  * separa as caixas "neon" em malhas próprias (viram Material Neon no Roblox);
  * exporta um .fbx por personagem e as medidas para o montador em Luau;
  * renderiza prévias, incluindo uma pose de teste para conferir as juntas.

Convenção de coordenadas (a mesma do Roblox, em studs):
  +Y para cima, o personagem olha para -Z, +X é a mão DIREITA do personagem,
  pés no chão em Y = 0.
"""

from __future__ import annotations

import math
import os
import random

import bmesh
import bpy
from mathutils import Matrix, Vector

PARTES = [
    "Head", "UpperTorso", "LowerTorso",
    "LeftUpperArm", "LeftLowerArm", "LeftHand",
    "RightUpperArm", "RightLowerArm", "RightHand",
    "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
    "RightUpperLeg", "RightLowerLeg", "RightFoot",
]

# (nome do Motor6D, Part0, Part1) na hierarquia padrão do R15
JUNTAS = [
    ("Root", "HumanoidRootPart", "LowerTorso"),
    ("Waist", "LowerTorso", "UpperTorso"),
    ("Neck", "UpperTorso", "Head"),
    ("LeftShoulder", "UpperTorso", "LeftUpperArm"),
    ("LeftElbow", "LeftUpperArm", "LeftLowerArm"),
    ("LeftWrist", "LeftLowerArm", "LeftHand"),
    ("RightShoulder", "UpperTorso", "RightUpperArm"),
    ("RightElbow", "RightUpperArm", "RightLowerArm"),
    ("RightWrist", "RightLowerArm", "RightHand"),
    ("LeftHip", "LowerTorso", "LeftUpperLeg"),
    ("LeftKnee", "LeftUpperLeg", "LeftLowerLeg"),
    ("LeftAnkle", "LeftLowerLeg", "LeftFoot"),
    ("RightHip", "LowerTorso", "RightUpperLeg"),
    ("RightKnee", "RightUpperLeg", "RightLowerLeg"),
    ("RightAnkle", "RightLowerLeg", "RightFoot"),
]
JUNTA_DA_PARTE = {p1: (nome, p0) for nome, p0, p1 in JUNTAS}

# Paleta: grade de 32 x 32 quadrados de 16 px numa textura de 512 px.
PALETA_PX = 512
PALETA_CEL = 16
PALETA_COLUNAS = PALETA_PX // PALETA_CEL

# Variação de brilho por caixa (dá o aspecto "pixelado" do estilo voxel)
PASSO_VARIACAO = 0.07


def hex_rgb(cor: str) -> tuple[int, int, int]:
    cor = cor.lstrip("#")
    return int(cor[0:2], 16), int(cor[2:4], 16), int(cor[4:6], 16)


def rgb_hex(rgb) -> str:
    return "#%02x%02x%02x" % tuple(max(0, min(255, int(round(c)))) for c in rgb)


def variar(cor: str, nivel: int) -> str:
    if nivel == 0:
        return cor.lower()
    f = 1.0 + nivel * PASSO_VARIACAO
    return rgb_hex(tuple(c * f for c in hex_rgb(cor)))


def srgb_linear(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def espelhar_nome(parte: str) -> str:
    if parte.startswith("Right"):
        return "Left" + parte[5:]
    if parte.startswith("Left"):
        return "Right" + parte[4:]
    return parte


class Caixa:
    __slots__ = ("parte", "centro", "tamanho", "cor", "neon", "rot", "dano", "aparece")

    def __init__(self, parte, centro, tamanho, cor, neon, rot=(0.0, 0.0, 0.0), dano=0, aparece=0):
        self.parte = parte
        self.centro = Vector(centro)
        self.tamanho = Vector(tamanho)
        self.cor = cor
        self.neon = neon
        self.rot = tuple(rot)
        self.dano = int(dano)
        self.aparece = int(aparece)

    def cantos_mundo(self):
        meio = self.tamanho / 2
        if self.rot == (0.0, 0.0, 0.0):
            return [
                Vector((
                    self.centro.x + (meio.x if ix else -meio.x),
                    self.centro.y + (meio.y if iy else -meio.y),
                    self.centro.z + (meio.z if iz else -meio.z),
                ))
                for (ix, iy, iz) in _CANTOS
            ]
        m = _rot_r(*self.rot)
        return [
            self.centro + (m @ Vector((
                meio.x if ix else -meio.x,
                meio.y if iy else -meio.y,
                meio.z if iz else -meio.z,
            )))
            for (ix, iy, iz) in _CANTOS
        ]

    def limites(self):
        if self.rot == (0.0, 0.0, 0.0):
            meio = self.tamanho / 2
            return self.centro - meio, self.centro + meio
        pts = self.cantos_mundo()
        lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
        hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
        return lo, hi


class Personagem:
    """Descrição de um personagem. As medidas são em studs, em escala 1."""

    def __init__(self, id, nome, titulo, papel, descricao, escala=1.0, semente=1):
        self.id = id
        self.nome = nome
        self.titulo = titulo
        self.papel = papel
        self.descricao = descricao
        self.escala = escala
        self.caixas: list[Caixa] = []
        self.juntas: dict[str, Vector] = {}
        self._rng = random.Random(semente)

    # ---------- esqueleto ----------

    def esqueleto(self, raiz, cintura, pescoco, ombro, cotovelo, pulso, quadril, joelho, tornozelo):
        """Posições das juntas. raiz/cintura/pescoco: (y) ou (y, z).
        As demais são do lado DIREITO (x > 0): (x, y) ou (x, y, z); o esquerdo é espelhado."""

        def centro(v):
            v = (v,) if isinstance(v, (int, float)) else tuple(v)
            return Vector((0.0, v[0], v[1] if len(v) > 1 else 0.0))

        def lado(v):
            return Vector((v[0], v[1], v[2] if len(v) > 2 else 0.0))

        self.juntas["Root"] = centro(raiz)
        self.juntas["Waist"] = centro(cintura)
        self.juntas["Neck"] = centro(pescoco)
        for nome, v in (("Shoulder", ombro), ("Elbow", cotovelo), ("Wrist", pulso),
                        ("Hip", quadril), ("Knee", joelho), ("Ankle", tornozelo)):
            d = lado(v)
            self.juntas["Right" + nome] = d
            self.juntas["Left" + nome] = Vector((-d.x, d.y, d.z))

    def junta(self, nome) -> Vector:
        return self.juntas[nome].copy()

    # ---------- caixas ----------

    def caixa(self, parte, centro, tamanho, cor, neon=False, sim=False, var=True,
              rot=(0.0, 0.0, 0.0), dano=0, dano_sim=None, aparece=0, aparece_sim=None):
        """Uma caixa pelo centro e tamanho. rot=(rx, ry, rz) em graus no espaço do Roblox.
        dano: 0 = base (nunca quebra), 1/2/3 = quebra em 75%/50%/25% HP.
        aparece: 0 = visível sempre, 1/2/3 = arranhão/rasgo que SURGE em 75%/50%/25% HP.
        sim=True cria também a cópia espelhada em X (invertendo ry e rz)."""
        if parte not in PARTES:
            raise ValueError(f"{self.id}: parte desconhecida {parte!r}")
        nivel = 0 if (neon or not var) else self._rng.choice((-1, 0, 0, 1))
        cor_final = cor.lower() if neon else variar(cor, nivel)
        rx, ry, rz = rot
        self.caixas.append(Caixa(parte, centro, tamanho, cor_final, neon, (rx, ry, rz), dano, aparece))
        if sim:
            cx, cy, cz = centro
            if abs(cx) < 1e-6 and abs(ry) < 1e-6 and abs(rz) < 1e-6 and espelhar_nome(parte) == parte:
                return  # a cópia cairia exatamente em cima
            d_espelho = dano if dano_sim is None else dano_sim
            a_espelho = aparece if aparece_sim is None else aparece_sim
            self.caixas.append(
                Caixa(espelhar_nome(parte), (-cx, cy, cz), tamanho, cor_final, neon,
                      (rx, -ry, -rz), d_espelho, a_espelho)
            )

    def bloco(self, parte, a, b, cor, **kw):
        """Uma caixa pelos cantos opostos a e b."""
        a, b = Vector(a), Vector(b)
        lo = Vector((min(a.x, b.x), min(a.y, b.y), min(a.z, b.z)))
        hi = Vector((max(a.x, b.x), max(a.y, b.y), max(a.z, b.z)))
        self.caixa(parte, (lo + hi) / 2, hi - lo, cor, **kw)

    # ---------- utilidades ----------

    def cores(self) -> set[str]:
        return {c.cor for c in self.caixas if not c.neon}

    def limites_parte(self, parte, neon=None, dano=None, aparece=None):
        lo = Vector((1e9, 1e9, 1e9))
        hi = Vector((-1e9, -1e9, -1e9))
        achou = False
        for c in self.caixas:
            if c.parte != parte:
                continue
            if neon is not None and c.neon != neon:
                continue
            if dano is not None and c.dano != dano:
                continue
            if aparece is not None and c.aparece != aparece:
                continue
            a, b = c.limites()
            lo = Vector(map(min, lo, a))
            hi = Vector(map(max, hi, b))
            achou = True
        return (lo, hi) if achou else None

    def validar(self):
        erros = []
        for p in PARTES:
            if self.limites_parte(p, neon=False, dano=0, aparece=0) is None:
                erros.append(f"parte {p} sem nenhuma caixa base (não-neon, dano=0, aparece=0)")
        for nome, _, _ in JUNTAS:
            if nome not in self.juntas:
                erros.append(f"junta {nome} sem posição")
        if erros:
            raise ValueError(f"{self.id}: " + "; ".join(erros))
        avisos = []
        # a junta deve ficar perto (ou dentro) da parte que ela move
        for nome, p0, p1 in JUNTAS:
            lo, hi = self.limites_parte(p1)
            j = self.juntas[nome]
            folga = 0.6
            if not all(lo[i] - folga <= j[i] <= hi[i] + folga for i in range(3)):
                avisos.append(f"junta {nome} longe de {p1}")
        raiz = self.juntas["Root"]
        if raiz.y - 1.0 < 0.3:
            avisos.append("raiz baixa demais para o HumanoidRootPart (2 studs de altura)")
        return avisos


# ====================== Blender ======================

def r2b(v) -> Vector:
    """Roblox (x, y, z) -> Blender. O personagem olha para -Y no Blender."""
    return Vector((-v[0], v[2], v[1]))


R2B = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))  # det = +1 (rotação própria)
R2B4 = R2B.to_4x4()


def limpar_cena():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def construir_paleta(cores: list[str], caminho: str):
    cores = sorted(set(cores))
    if len(cores) > PALETA_COLUNAS * PALETA_COLUNAS:
        raise ValueError(f"paleta cheia: {len(cores)} cores")
    indice = {c: i for i, c in enumerate(cores)}
    import numpy as np

    px = np.zeros((PALETA_PX, PALETA_PX, 4), dtype=np.float32)
    px[..., 3] = 1.0
    px[..., 0:3] = 1.0, 0.0, 1.0  # magenta = área sem cor (não deve aparecer)
    for c, i in indice.items():
        col, lin = i % PALETA_COLUNAS, i // PALETA_COLUNAS
        r, g, b = (v / 255.0 for v in hex_rgb(c))
        y0, x0 = lin * PALETA_CEL, col * PALETA_CEL
        px[y0:y0 + PALETA_CEL, x0:x0 + PALETA_CEL, 0:3] = r, g, b
    img = bpy.data.images.new("Paleta", PALETA_PX, PALETA_PX, alpha=False)
    img.pixels.foreach_set(px.ravel())
    img.filepath_raw = caminho
    img.file_format = "PNG"
    img.save()
    return indice


def uv_da_cor(indice: dict, cor: str):
    i = indice[cor]
    col, lin = i % PALETA_COLUNAS, i // PALETA_COLUNAS
    m = PALETA_CEL * 0.25
    u0 = (col * PALETA_CEL + m) / PALETA_PX
    u1 = (col * PALETA_CEL + PALETA_CEL - m) / PALETA_PX
    v0 = (lin * PALETA_CEL + m) / PALETA_PX
    v1 = (lin * PALETA_CEL + PALETA_CEL - m) / PALETA_PX
    return ((u0, v0), (u1, v0), (u1, v1), (u0, v1))


def material_paleta(caminho_png):
    mat = bpy.data.materials.get("Paleta")
    if mat:
        return mat
    mat = bpy.data.materials.new("Paleta")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.85
    tex = nt.nodes.new("ShaderNodeTexImage")
    img = bpy.data.images.load(caminho_png, check_existing=True)
    img.name = "Paleta.png"
    tex.image = img
    tex.interpolation = "Closest"
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


def material_neon(cor: str):
    nome = "Neon_" + cor.lstrip("#")
    mat = bpy.data.materials.get(nome)
    if mat:
        return mat
    mat = bpy.data.materials.new(nome)
    lin = tuple(srgb_linear(v / 255.0) for v in hex_rgb(cor))
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (*lin, 1.0)
    bsdf.inputs["Emission Color"].default_value = (*lin, 1.0)
    bsdf.inputs["Emission Strength"].default_value = 2.0
    mat.diffuse_color = (*lin, 1.0)
    return mat


# faces de uma caixa (índices dos 8 cantos), com normal para fora
_CANTOS = [(x, y, z) for x in (0, 1) for y in (0, 1) for z in (0, 1)]
_FACES = [
    (0, 1, 3, 2),  # -X
    (4, 6, 7, 5),  # +X
    (0, 4, 5, 1),  # -Y
    (2, 3, 7, 6),  # +Y
    (0, 2, 6, 4),  # -Z
    (1, 5, 7, 3),  # +Z
]


def malha_de_caixas(nome, caixas, centro_r: Vector, indice_paleta=None):
    """Cria um objeto com todas as caixas. A origem do objeto fica em centro_r."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    for cx in caixas:
        verts = [bm.verts.new(r2b(p - centro_r)) for p in cx.cantos_mundo()]
        coords = uv_da_cor(indice_paleta, cx.cor) if indice_paleta else ((0, 0), (1, 0), (1, 1), (0, 1))
        for f in _FACES:
            face = bm.faces.new([verts[i] for i in f])
            for loop, co in zip(face.loops, coords):
                loop[uv].uv = co
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(nome)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = False
    ob = bpy.data.objects.new(nome, me)
    ob.location = r2b(centro_r)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def construir(p: Personagem, indice_paleta, caminho_paleta):
    """Cria os objetos no Blender e devolve (objetos, dados para o Luau)."""
    s = p.escala
    for cx in p.caixas:
        cx.centro = cx.centro * s
        cx.tamanho = cx.tamanho * s
    for k in p.juntas:
        p.juntas[k] = p.juntas[k] * s

    mat_pal = material_paleta(caminho_paleta)
    objetos = {}
    dados = {"partes": {}, "neon": {}, "armadura": {}, "marcas": {}}

    for parte in PARTES:
        caixas = [c for c in p.caixas if c.parte == parte and not c.neon and c.dano == 0 and c.aparece == 0]
        lo, hi = p.limites_parte(parte, neon=False, dano=0, aparece=0)
        centro = (lo + hi) / 2
        ob = malha_de_caixas(parte, caixas, centro, indice_paleta)
        ob.data.materials.append(mat_pal)
        objetos[parte] = ob
        dados["partes"][parte] = {"centro": centro, "tamanho": hi - lo, "tris": len(caixas) * 12}

        # placas destacáveis de armadura (dano = 1, 2, 3)
        for nivel in (1, 2, 3):
            lista_arm = [c for c in p.caixas if c.parte == parte and not c.neon and c.dano == nivel and c.aparece == 0]
            if not lista_arm:
                continue
            nome_arm = f"Armadura_{parte}_N{nivel}"
            alo = Vector((min(c.limites()[0].x for c in lista_arm), min(c.limites()[0].y for c in lista_arm),
                          min(c.limites()[0].z for c in lista_arm)))
            ahi = Vector((max(c.limites()[1].x for c in lista_arm), max(c.limites()[1].y for c in lista_arm),
                          max(c.limites()[1].z for c in lista_arm)))
            acentro = (alo + ahi) / 2
            aob = malha_de_caixas(nome_arm, lista_arm, acentro, indice_paleta)
            aob.data.materials.append(mat_pal)
            objetos[nome_arm] = aob
            dados["armadura"][nome_arm] = {
                "parte": parte, "nivel": nivel, "centro": acentro, "tamanho": ahi - alo,
            }

        # marcas de rasgos e arranhões que SURGEM ao perder vida (aparece = 1, 2, 3)
        for nivel in (1, 2, 3):
            lista_m = [c for c in p.caixas if c.parte == parte and not c.neon and c.aparece == nivel]
            if not lista_m:
                continue
            nome_m = f"Dano_{parte}_N{nivel}"
            mlo = Vector((min(c.limites()[0].x for c in lista_m), min(c.limites()[0].y for c in lista_m),
                          min(c.limites()[0].z for c in lista_m)))
            mhi = Vector((max(c.limites()[1].x for c in lista_m), max(c.limites()[1].y for c in lista_m),
                          max(c.limites()[1].z for c in lista_m)))
            mcentro = (mlo + mhi) / 2
            mob = malha_de_caixas(nome_m, lista_m, mcentro, indice_paleta)
            mob.data.materials.append(mat_pal)
            objetos[nome_m] = mob
            dados["marcas"][nome_m] = {
                "parte": parte, "nivel": nivel, "centro": mcentro, "tamanho": mhi - mlo,
            }

        # neon: uma malha por (parte, dano, cor)
        por_cor = {}
        for c in p.caixas:
            if c.parte == parte and c.neon:
                por_cor.setdefault((c.dano, c.cor), []).append(c)
        for k, ((nivel_n, cor), lista) in enumerate(sorted(por_cor.items()), start=1):
            nome = f"Neon_{parte}_{k}"
            nlo = Vector((min(c.limites()[0].x for c in lista), min(c.limites()[0].y for c in lista),
                          min(c.limites()[0].z for c in lista)))
            nhi = Vector((max(c.limites()[1].x for c in lista), max(c.limites()[1].y for c in lista),
                          max(c.limites()[1].z for c in lista)))
            ncentro = (nlo + nhi) / 2
            nob = malha_de_caixas(nome, lista, ncentro)
            nob.data.materials.append(material_neon(cor))
            objetos[nome] = nob
            dados["neon"][nome] = {
                "parte": parte, "nivel": nivel_n, "centro": ncentro, "tamanho": nhi - nlo, "cor": cor,
            }

    raiz = p.juntas["Root"]
    tam_raiz = Vector((2, 2, 1)) * s
    dados["raiz"] = raiz
    dados["tamanhoRaiz"] = tam_raiz
    dados["alturaQuadril"] = raiz.y - tam_raiz.y / 2
    dados["juntas"] = dict(p.juntas)
    altura = max(c.limites()[1].y for c in p.caixas)
    dados["altura"] = altura
    dados["tris"] = len(p.caixas) * 12
    return objetos, dados


# ---------- pose (para conferir as juntas na prévia) ----------

def _rot_r(rx, ry, rz) -> Matrix:
    return (Matrix.Rotation(math.radians(ry), 4, "Y") @ Matrix.Rotation(math.radians(rx), 4, "X")
            @ Matrix.Rotation(math.radians(rz), 4, "Z"))


def aplicar_pose(p: Personagem, objetos, dados, pose: dict):
    """pose: {nome_da_junta: (rx, ry, rz) em graus, no espaço do Roblox}."""
    mundo = {"HumanoidRootPart": Matrix.Identity(4)}
    for nome, p0, p1 in JUNTAS:  # JUNTAS já está em ordem pai -> filho
        j = p.juntas[nome]
        local = Matrix.Translation(j) @ _rot_r(*pose.get(nome, (0, 0, 0))) @ Matrix.Translation(-j)
        mundo[p1] = mundo[p0] @ local
    for nome, ob in objetos.items():
        if nome in PARTES:
            parte = nome
            centro = dados["partes"][nome]["centro"]
        elif nome in dados["armadura"]:
            parte = dados["armadura"][nome]["parte"]
            centro = dados["armadura"][nome]["centro"]
        elif nome in dados["marcas"]:
            parte = dados["marcas"][nome]["parte"]
            centro = dados["marcas"][nome]["centro"]
        else:
            parte = dados["neon"][nome]["parte"]
            centro = dados["neon"][nome]["centro"]
        m_r = mundo[parte] @ Matrix.Translation(centro)
        ob.matrix_world = R2B4 @ m_r @ R2B4.inverted()


def aplicar_estagio_dano(objetos, dados, estagio: int):
    """Atualiza visibilidade na prévia: oculta placas quebradas (dano <= estagio)
    e revela rasgos/arranhões (aparece <= estagio)."""
    for nome, ob in objetos.items():
        oculto = False
        if nome in dados["armadura"]:
            oculto = 0 < dados["armadura"][nome]["nivel"] <= estagio
        elif nome in dados["marcas"]:
            oculto = dados["marcas"][nome]["nivel"] > estagio
        elif nome in dados["neon"]:
            oculto = 0 < dados["neon"][nome]["nivel"] <= estagio
        ob.hide_render = oculto
        ob.hide_viewport = oculto


POSE_ACAO = {
    "RightShoulder": (100, 0, -10), "RightElbow": (35, 0, 0),
    "LeftShoulder": (-35, 0, 15), "LeftElbow": (50, 0, 0),
    "LeftHip": (40, 0, 0), "LeftKnee": (-45, 0, 0), "LeftAnkle": (10, 0, 0),
    "RightHip": (-25, 0, 0), "RightKnee": (-20, 0, 0),
    "Waist": (0, 12, 0), "Neck": (0, -10, 0),
}


# ---------- prévias ----------

def preparar_render(largura, altura):
    cena = bpy.context.scene
    cena.render.engine = "BLENDER_WORKBENCH"
    cena.render.resolution_x = largura
    cena.render.resolution_y = altura
    cena.render.resolution_percentage = 100
    cena.render.film_transparent = False
    sh = cena.display.shading
    sh.light = "STUDIO"
    sh.color_type = "TEXTURE"
    sh.show_cavity = True
    sh.cavity_type = "BOTH"
    sh.show_object_outline = True
    sh.object_outline_color = (0.02, 0.01, 0.0)
    sh.show_shadows = True
    sh.shadow_intensity = 0.35
    cena.display.shadow_focus = 0.2
    if cena.world is None:
        cena.world = bpy.data.worlds.new("Fundo")
    cena.world.color = (0.09, 0.045, 0.03)
    cena.view_settings.view_transform = "Standard"
    cena.view_settings.exposure = 0.55


def renderizar_vista(p: Personagem, dados, caminho, azimute, elevacao=12.0):
    cena = bpy.context.scene
    altura = dados["altura"]
    centro_r = Vector((0, altura * 0.5, 0))
    alvo = r2b(centro_r)
    cam_dado = bpy.data.cameras.get("Cam") or bpy.data.cameras.new("Cam")
    cam_dado.type = "ORTHO"
    cam_dado.ortho_scale = altura * 1.32
    cam = bpy.data.objects.get("Cam") or bpy.data.objects.new("Cam", cam_dado)
    if cam.name not in cena.collection.objects:
        cena.collection.objects.link(cam)
    a, e = math.radians(azimute), math.radians(elevacao)
    dist = altura * 4
    # azimute 0 = de frente (o personagem olha para -Y no Blender)
    pos = alvo + Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e))) * dist
    cam.location = pos
    cam.rotation_euler = (alvo - pos).to_track_quat("-Z", "Y").to_euler()
    cam_dado.clip_end = dist * 3
    cena.camera = cam
    cena.render.filepath = caminho
    bpy.ops.render.render(write_still=True)


def juntar_imagens(caminhos, destino):
    import numpy as np

    imgs = [bpy.data.images.load(c) for c in caminhos]
    arrs = []
    for im in imgs:
        a = np.empty(im.size[0] * im.size[1] * 4, dtype=np.float32)
        im.pixels.foreach_get(a)
        arrs.append(a.reshape(im.size[1], im.size[0], 4))
    tudo = np.concatenate(arrs, axis=1)
    out = bpy.data.images.new("prev", tudo.shape[1], tudo.shape[0], alpha=False)
    out.pixels.foreach_set(tudo.ravel())
    out.filepath_raw = destino
    out.file_format = "PNG"
    out.save()
    for im in imgs:
        bpy.data.images.remove(im)
    for c in caminhos:
        os.remove(c)


def exportar_fbx(objetos, caminho):
    bpy.ops.object.select_all(action="DESELECT")
    for ob in objetos.values():
        ob.select_set(True)
    bpy.context.view_layer.objects.active = next(iter(objetos.values()))
    bpy.ops.export_scene.fbx(
        filepath=caminho,
        use_selection=True,
        object_types={"MESH"},
        global_scale=0.01,
        apply_unit_scale=True,
        apply_scale_options="FBX_SCALE_UNITS",
        bake_space_transform=True,
        axis_forward="Z",
        axis_up="Y",
        mesh_smooth_type="FACE",
        use_mesh_modifiers=False,
        add_leaf_bones=False,
        bake_anim=False,
        path_mode="COPY",
        embed_textures=True,
    )


# ---------- dados para o Luau ----------

def _v3(v):
    return "Vector3.new(%s, %s, %s)" % tuple(_n(x) for x in v)


def _n(x):
    s = "%.3f" % x
    s = s.rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def _str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def luau_personagem(p: Personagem, d) -> str:
    L = []
    L.append(f"\t{p.id} = {{")
    L.append(f"\t\tnome = {_str(p.nome)},")
    L.append(f"\t\ttitulo = {_str(p.titulo)},")
    L.append(f"\t\tpapel = {_str(p.papel)},")
    L.append(f"\t\tdescricao = {_str(p.descricao)},")
    L.append(f"\t\tescala = {_n(p.escala)},")
    L.append(f"\t\taltura = {_n(d['altura'])},")
    L.append(f"\t\traiz = {_v3(d['raiz'])},")
    L.append(f"\t\ttamanhoRaiz = {_v3(d['tamanhoRaiz'])},")
    L.append(f"\t\talturaQuadril = {_n(d['alturaQuadril'])},")
    L.append("\t\tpartes = {")
    for parte in PARTES:
        q = d["partes"][parte]
        L.append(f"\t\t\t{parte} = {{ centro = {_v3(q['centro'])}, tamanho = {_v3(q['tamanho'])} }},")
    L.append("\t\t},")
    L.append("\t\tneon = {")
    for nome, q in d["neon"].items():
        r, g, b = hex_rgb(q["cor"])
        L.append(f"\t\t\t{nome} = {{ parte = {_str(q['parte'])}, nivel = {q['nivel']}, centro = {_v3(q['centro'])}, "
                 f"tamanho = {_v3(q['tamanho'])}, cor = Color3.fromRGB({r}, {g}, {b}) }},")
    L.append("\t\t},")
    L.append("\t\tarmadura = {")
    for nome, q in d["armadura"].items():
        L.append(f"\t\t\t{nome} = {{ parte = {_str(q['parte'])}, nivel = {q['nivel']}, centro = {_v3(q['centro'])}, "
                 f"tamanho = {_v3(q['tamanho'])} }},")
    L.append("\t\t},")
    L.append("\t\tmarcas = {")
    for nome, q in d["marcas"].items():
        L.append(f"\t\t\t{nome} = {{ parte = {_str(q['parte'])}, nivel = {q['nivel']}, centro = {_v3(q['centro'])}, "
                 f"tamanho = {_v3(q['tamanho'])} }},")
    L.append("\t\t},")
    L.append("\t\tjuntas = {")
    for nome, _, _ in JUNTAS:
        L.append(f"\t\t\t{nome} = {_v3(d['juntas'][nome])},")
    L.append("\t\t},")
    L.append("\t},")
    return "\n".join(L)


CABECALHO_LUAU = """--!strict
-- GERADO AUTOMATICAMENTE por modelagem/gerar.py. Não edite à mão: mude o personagem em
-- modelagem/personagens/ e rode o gerador de novo.
--
-- Medidas de cada personagem em studs, já na escala final, no espaço do Roblox
-- (+Y para cima, olhando para -Z, pés em Y = 0). "centro" é o centro da caixa que envolve
-- a malha de cada parte; o Montador usa isso para posicionar as MeshParts importadas do .fbx.

export type Parte = { centro: Vector3, tamanho: Vector3 }
export type Neon = { parte: string, nivel: number, centro: Vector3, tamanho: Vector3, cor: Color3 }
export type Armadura = { parte: string, nivel: number, centro: Vector3, tamanho: Vector3 }
export type Marca = { parte: string, nivel: number, centro: Vector3, tamanho: Vector3 }
export type Personagem = {
\tnome: string,
\ttitulo: string,
\tpapel: string,
\tdescricao: string,
\tescala: number,
\taltura: number,
\traiz: Vector3,
\ttamanhoRaiz: Vector3,
\talturaQuadril: number,
\tpartes: { [string]: Parte },
\tneon: { [string]: Neon },
\tarmadura: { [string]: Armadura },
\tmarcas: { [string]: Marca },
\tjuntas: { [string]: Vector3 },
}

local dados: { [string]: Personagem } = {
"""
