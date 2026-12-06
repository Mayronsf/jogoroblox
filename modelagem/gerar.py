"""Gera os personagens: .fbx, paleta, prévias e src/server/Personagens/Dados.luau.

Uso (na pasta do projeto):
  blender -b -P modelagem/gerar.py                 tudo (fbx + dados + prévias)
  blender -b -P modelagem/gerar.py -- --so tirano  só a prévia de um personagem (rápido,
                                                   não mexe nos .fbx nem no Dados.luau)
  blender -b -P modelagem/gerar.py -- --sem-previas
"""

import importlib
import os
import sys
import time

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)

import voxel  # noqa: E402

# Ordem do elenco (também é a ordem no Dados.luau)
ELENCO = [
    # Vilões + Vanguarda
    "soberano",
    "tita",
    "forjasolar",
    "tecelao",
    "cronomante",
    "corsario",
    "arauto",
    "automato",
    "damadocao",
    "colosso",
    "artilheiro",
    "rapina",
    "furia",
    "estrela",
    "asaestelar",
    # Os Despertos
    "garra",
    "raiorubi",
    "tempesta",
    "magnetico",
    "saltador",
    "mentor",
    "baralho",
    "fenix",
    "sifao",
    "camaleao",
    # Círculo dos Quatro
    "elastico",
    "invisivel",
    "tochahumano",
    "tocha",
    "rocha",
]

SAIDA = os.path.join(AQUI, "saida")
PASTA_FBX = os.path.join(SAIDA, "fbx")
PASTA_PREVIAS = os.path.join(SAIDA, "previas")
PALETA = os.path.join(SAIDA, "paleta.png")
DADOS_LUAU = os.path.join(RAIZ, "src", "server", "Personagens", "Dados.luau")


def argumentos():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    so = None
    if "--so" in a:
        so = a[a.index("--so") + 1]
    return so, "--sem-previas" in a


def carregar(nome):
    mod = importlib.import_module("personagens." + nome)
    p = mod.criar()
    avisos = p.validar()
    for av in avisos:
        print(f"[aviso] {p.id}: {av}")
    return p


def previas(p, objetos, dados, destino):
    voxel.preparar_render(640, 860)
    tmp = []
    if dados["armadura"] or dados["marcas"]:
        # personagens com desgaste/rasgos mostram: 100% | 75% | 50% | 25% (crítico)
        for i, estagio in enumerate((0, 1, 2, 3)):
            voxel.aplicar_estagio_dano(objetos, dados, estagio)
            c = destino + f".tmp{i}.png"
            voxel.renderizar_vista(p, dados, c, -32)
            tmp.append(c)
        voxel.aplicar_estagio_dano(objetos, dados, 0)
    else:
        for i, az in enumerate((-35, 150)):
            c = destino + f".tmp{i}.png"
            voxel.renderizar_vista(p, dados, c, az)
            tmp.append(c)
        voxel.aplicar_pose(p, objetos, dados, voxel.POSE_ACAO)
        c = destino + ".tmp2.png"
        voxel.renderizar_vista(p, dados, c, -35)
        tmp.append(c)
        voxel.aplicar_pose(p, objetos, dados, {})
    voxel.juntar_imagens(tmp, destino)


def foto_elenco(pers, indice, caminho_paleta, destino):
    """Renderiza o elenco inteiro em duas fileiras organizadas (14 atrás + 14 na frente)."""
    import bpy
    from mathutils import Vector

    voxel.limpar_cena()
    metade = (len(pers) + 1) // 2
    filas = [
        (pers[:metade], 9.2, 6.0),   # fila de cima (elevada para aparecer de corpo inteiro)
        (pers[metade:], 0.0, 0.0),   # fila de baixo
    ]

    max_largura = 0.0
    deslocamentos = []
    for fila, y_base, z_base in filas:
        larguras = []
        for p in fila:
            if p.id == "AsaEstelar":
                larguras.append(7.4)
            elif p.escala > 1.2:
                larguras.append(6.6)
            elif p.id == "Fenix":
                larguras.append(5.8)
            else:
                larguras.append(4.6)
        total = sum(larguras)
        max_largura = max(max_largura, total)
        x_cur = -total / 2.0
        for p, w in zip(fila, larguras):
            deslocamentos.append((p, Vector((x_cur + w / 2.0, y_base, z_base))))
            x_cur += w

    for p, off in deslocamentos:
        objs, dados_e = voxel.construir(p, indice, caminho_paleta)
        voxel.aplicar_estagio_dano(objs, dados_e, 0)  # elenco em 100% de vida
        desl_b = voxel.r2b(off)
        for ob in objs.values():
            ob.location += desl_b

    voxel.preparar_render(2800, 1260)
    cena = bpy.context.scene
    cam_dado = bpy.data.cameras.new("CamElenco")
    cam_dado.type = "ORTHO"
    cam_dado.ortho_scale = max_largura + 6.0
    cam = bpy.data.objects.new("CamElenco", cam_dado)
    cena.collection.objects.link(cam)
    alvo = voxel.r2b(Vector((0.0, 8.2, 3.0)))
    pos = alvo + Vector((0.0, -75.0, 4.0))
    cam.location = pos
    cam.rotation_euler = (alvo - pos).to_track_quat("-Z", "Y").to_euler()
    cam_dado.clip_end = 250.0
    cena.camera = cam
    cena.render.filepath = destino
    bpy.ops.render.render(write_still=True)


def main():
    so, sem_previas = argumentos()
    os.makedirs(PASTA_FBX, exist_ok=True)
    os.makedirs(PASTA_PREVIAS, exist_ok=True)
    t0 = time.time()

    lista = [so] if so else ELENCO
    pers = [carregar(n) for n in lista]

    cores = set()
    for p in pers:
        cores |= p.cores()
    caminho_paleta = PALETA if not so else os.path.join(PASTA_PREVIAS, f"_paleta_{so}.png")
    voxel.limpar_cena()
    indice = voxel.construir_paleta(sorted(cores), caminho_paleta)
    print(f"paleta: {len(indice)} cores")

    blocos = []
    for nome, p in zip(lista, pers):
        voxel.limpar_cena()
        objetos, dados = voxel.construir(p, indice, caminho_paleta)
        print(f"{p.id}: {len(p.caixas)} caixas, {dados['tris']} triângulos, "
              f"altura {dados['altura']:.2f} studs, {len(dados['neon'])} peças neon")
        if not so:
            voxel.exportar_fbx(objetos, os.path.join(PASTA_FBX, f"{p.id}.fbx"))
            blocos.append(voxel.luau_personagem(p, dados))
        if not sem_previas:
            previas(p, objetos, dados, os.path.join(PASTA_PREVIAS, f"{nome}.png"))

    if not so:
        with open(DADOS_LUAU, "w", encoding="utf-8", newline="\n") as f:
            f.write(voxel.CABECALHO_LUAU)
            f.write("\n".join(blocos))
            f.write("\n}\n\nreturn dados\n")
        print("escrito", DADOS_LUAU)
        if not sem_previas:
            # recarrega em escala 1 para a foto do elenco (construir escala os dados in-place)
            foto_elenco([carregar(n) for n in lista], indice, caminho_paleta,
                        os.path.join(PASTA_PREVIAS, "elenco.png"))
    else:
        os.remove(caminho_paleta)
    print(f"pronto em {time.time() - t0:.1f}s")


main()
