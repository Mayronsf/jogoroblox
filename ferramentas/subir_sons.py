"""Sobe os sons de audio/sfx/ para o Roblox e grava os IDs em src/shared/Combate/SonsIds.luau.

Uso (na raiz do projeto):
    set ROBLOX_API_KEY=...        (chave Open Cloud com permissão "Assets: read + write")
    set ROBLOX_USER_ID=...        (seu id de usuário; ou ROBLOX_GROUP_ID para subir no grupo)
    python ferramentas/subir_sons.py

Só sobe o que ainda está com id 0. A chave fica só na variável de ambiente, nunca no código.
"""
import json, os, re, sys, time, uuid, urllib.error, urllib.request

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PASTA = os.path.join(RAIZ, "audio", "sfx")
IDS = os.path.join(RAIZ, "src", "shared", "Combate", "SonsIds.luau")
API = "https://apis.roblox.com/assets/v1"

chave = os.environ.get("ROBLOX_API_KEY")
if not chave:
    sys.exit("Falta ROBLOX_API_KEY (crie em create.roblox.com > Open Cloud > API Keys).")
if os.environ.get("ROBLOX_GROUP_ID"):
    criador = {"groupId": os.environ["ROBLOX_GROUP_ID"]}
elif os.environ.get("ROBLOX_USER_ID"):
    criador = {"userId": os.environ["ROBLOX_USER_ID"]}
else:
    sys.exit("Falta ROBLOX_USER_ID ou ROBLOX_GROUP_ID.")


def pedido(url, dados=None, tipo=None):
    req = urllib.request.Request(url, data=dados, method="POST" if dados else "GET")
    req.add_header("x-api-key", chave)
    if tipo:
        req.add_header("Content-Type", tipo)
    try:
        with urllib.request.urlopen(req) as r:
            return json.loads(r.read())
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"HTTP {e.code}: {e.read().decode(errors='replace').replace(chr(10)," ")[:400]}") from None


def subir(nome, caminho):
    fronteira = uuid.uuid4().hex
    meta = json.dumps({
        "assetType": "Audio",
        "displayName": f"jogoroblox_{nome}",
        "description": "Efeito sonoro do jogo",
        "creationContext": {"creator": criador},
    })
    corpo = (
        f"--{fronteira}\r\nContent-Disposition: form-data; name=\"request\"\r\n\r\n{meta}\r\n"
        f"--{fronteira}\r\nContent-Disposition: form-data; name=\"fileContent\"; filename=\"{nome}.ogg\"\r\n"
        "Content-Type: audio/ogg\r\n\r\n"
    ).encode() + open(caminho, "rb").read() + f"\r\n--{fronteira}--\r\n".encode()
    op = pedido(f"{API}/assets", corpo, f"multipart/form-data; boundary={fronteira}")
    for _ in range(30):
        if op.get("done"):
            return int(op["response"]["assetId"])
        time.sleep(2)
        op = pedido(f"{API}/operations/{op['operationId'] if 'operationId' in op else op['path'].split('/')[-1]}")
    raise RuntimeError(f"{nome}: o Roblox não terminou a tempo (verifique depois em Creations)")


texto = open(IDS, encoding="utf-8").read()
for arq in sorted(os.listdir(PASTA)):
    if not arq.endswith(".ogg"):
        continue
    nome = arq[:-4]
    if not re.search(rf"\t{nome} = 0,", texto):
        continue
    try:
        novo = subir(nome, os.path.join(PASTA, arq))
    except Exception as e:  # segue com os outros
        print(f"ERRO {nome}: {e}")
        continue
    texto = texto.replace(f"\t{nome} = 0,", f"\t{nome} = {novo},")
    open(IDS, "w", encoding="utf-8").write(texto)
    print(f"ok {nome} -> {novo}")
print("Pronto. Os sons novos passam por moderação do Roblox (alguns minutos) antes de tocar.")
