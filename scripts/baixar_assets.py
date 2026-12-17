#!/usr/bin/env python3
"""Baixa os assets CC0 da Poly Haven usados pelo Aetheria 3D.

Uso (a partir da raiz do projeto Godot, onde fica o project.godot):

    python3 scripts/baixar_assets.py            # baixa o que faltar
    python3 scripts/baixar_assets.py --force    # baixa tudo de novo

Dependências: apenas a biblioteca padrão do Python + Pillow
(no CI iPhone o Pillow é instalado num venv antes de rodar este script).

O repositório só guarda texto: este script baixa os binários de URLs
públicas da Poly Haven (licença CC0) e gera (nível "ultra realista"):

    assets/texturas/<nome>.jpg         albedo 2k     (2048 px)
    assets/texturas/<nome>_nor.jpg     normal OpenGL (1024 px)
    assets/texturas/<nome>_rough.jpg   roughness     (1024 px)
    assets/texturas/<nome>_alt.jpg     altura/disp.  (1024 px, se existir)
    assets/texturas/<nome>_ao.jpg      oclusão amb.  (512 px, se existir)
    assets/modelos/<id>/<id>_1k.gltf   + .bin + textures/ (máx. 512 px)
    assets/modelos/<id>.glb            modelo decimado p/ celular
    assets/modelos/cavaleiro.gltf      personagem Quaternius CC0
    assets/modelos/monstro_<nome>.glb  monstros Quaternius CC0 animados
    assets/ceu/ceu_dia.hdr             HDRI 2k do céu diurno

Fontes e créditos: ver CREDITOS-ASSETS.md.
"""

from __future__ import annotations

import argparse
import io
import json
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

from PIL import Image, ImageOps

USER_AGENT = "Aetheria3D-assets/1.0 (Godot 4.4; Poly Haven CC0)"
TIMEOUT = 120
TENTATIVAS = 3

# ---------------------------------------------------------------------------
# Texturas PBR: nome no jogo -> id na Poly Haven.
# URL padrão fixa:
#   https://dl.polyhaven.org/file/ph-assets/Textures/jpg/<res>/<id>/<id>_<mapa>_<res>.jpg
# com <mapa> em diff / nor_gl / rough / disp / ao (nomes conferidos na API
# files/<id> em 2026-12-17: todos os ids abaixo têm Diffuse, nor_gl, Rough,
# Displacement e AO em 1k e 2k). Exceção: forest_leaves_02 usa "_diffuse_"
# em vez de "_diff_"; por isso o diffuse tenta os dois sufixos. Se as URLs
# fixas falharem, o script consulta https://api.polyhaven.com/files/<id>
# como fallback. O albedo vem em 2k; os demais mapas vêm em 1k (que já é o
# tamanho final deles), para não baixar ~5 MB por mapa à toa.
#
# "agua" NÃO entra aqui de propósito: a Poly Haven não tem textura de água
# (conferido no catálogo em 2026-12-17); o jogo mantém a agua.png
# procedural + shader. Se um dia entrar um agua.jpg, ele passa a ter
# prioridade sobre o .png no carregamento.
# ---------------------------------------------------------------------------
TEXTURAS = {
    "grama": "leafy_grass",
    "terra": "dirt_floor",
    "areia": "coast_sand_01",
    "neve": "snow_02",
    "pedra": "dark_rock_02",
    "lama": "brown_mud",
    "folhas_ambar": "forest_leaves_02",
    "casca": "bark_brown_01",
    "tijolo_vermelho": "medieval_red_brick",
    "pedra_gelo": "castle_brick_02_white",
    "arenito": "red_sandstone_wall",
    "paralelepipedo": "cobblestone_floor_01",
    "madeira": "medieval_wood",
    "madeira_escura": "wood_planks_grey",
    "telha_vermelha": "clay_roof_tiles",
    "telha_azul": "grey_roof_tiles",
    "telha_dourada": "clay_roof_tiles_02",
    # Novos (ultra): nomes que antes só existiam como .png procedural.
    # Como o jogo tenta .jpg antes de .png, estes passam a valer sozinhos.
    "obsidiana": "dark_rock",               # rocha quase preta (pedra=dark_rock_02)
    "cristal": "marble_01",                 # mármore claro; o tint do jogo dá a cor
    "folhagem_verde": "forest_leaves_03",   # folhas (verdejadas no pós-processo)
    "folhagem_ambar": "dry_decay_leaves",   # folhas secas âmbar
    "folhagem_neve": "winter_leaves",       # folhas de inverno (clareadas)
    "folhagem_pantano": "brown_mud_leaves_01",  # folhas na lama
}

# (sufixo de saída, mapa na API, sufixos candidatos na URL, resolução da
#  fonte, px máx de saída, qualidade JPG, opcional?)
# _alt (Displacement) e _ao (AO) são opcionais: se um id não tiver o mapa,
# o script avisa e segue sem ele, em vez de derrubar o build inteiro.
MAPAS = [
    ("", "Diffuse", ("diff", "diffuse"), "2k", 2048, 88, False),
    ("_nor", "nor_gl", ("nor_gl",), "1k", 1024, 92, False),
    ("_rough", "Rough", ("rough",), "1k", 1024, 85, False),
    ("_alt", "Displacement", ("disp",), "1k", 1024, 88, True),
    ("_ao", "AO", ("ao",), "1k", 512, 85, True),
]

# ---------------------------------------------------------------------------
# Modelos glTF 1k: id pedido -> id realmente baixado.
#
# Três modelos pedidos têm .bin gigantescos (conferido na API em 2026-12-17)
# e inviabilizam o build de iPhone / o CI, então foram trocados por
# equivalentes CC0 da própria Poly Haven, bem mais leves:
#   fir_tree_01    .bin de 478 MB -> fir_sapling    .bin de ~22 MB
#                     (pinheiro jovem; no jogo é só escalar para cima)
#   island_tree_01 .bin de  61 MB -> island_tree_02 .bin de ~41 MB
#   coast_rocks_01 .bin de  19 MB -> rock_07        .bin de ~0,5 MB
# Os demais são baixados exatamente como pedidos. Para voltar ao original,
# basta trocar o valor à direita pelo id pedido (ciente do tamanho).
# A pasta de destino usa o id realmente baixado: assets/modelos/<id>/.
# ---------------------------------------------------------------------------
MODELOS = {
    "fir_tree_01": "fir_sapling",
    "island_tree_01": "island_tree_02",
    "grass_medium_01": "grass_medium_01",
    "coast_rocks_01": "rock_07",
    "wooden_barrels_01": "wooden_barrels_01",
    "wooden_crate_01": "wooden_crate_01",
    "wooden_lantern_01": "wooden_lantern_01",
}

# HDRI CC0 2k (céu limpo diurno) -> assets/ceu/ceu_dia.hdr
HDRI_ID = "kloofendal_43d_clear_puresky"
HDRI_URL = (
    "https://dl.polyhaven.org/file/ph-assets/HDRIs/hdr/2k/"
    "kloofendal_43d_clear_puresky_2k.hdr"
)

API_FILES = "https://api.polyhaven.com/files/{id}"
TEXTURA_URL = (
    "https://dl.polyhaven.org/file/ph-assets/Textures/jpg/{res}/{id}/{id}_{mapa}_{res}.jpg"
)


# ---------------------------------------------------------------------------
# Rede / disco
# ---------------------------------------------------------------------------
def baixar_bytes(url: str) -> bytes:
    """Baixa uma URL com retries. Levanta a última exceção se tudo falhar."""
    ultimo_erro: Exception | None = None
    for tentativa in range(1, TENTATIVAS + 1):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(req, timeout=TIMEOUT) as resp:
                return resp.read()
        except urllib.error.HTTPError as e:
            ultimo_erro = e
            if e.code == 404:  # não adianta repetir: o arquivo não existe
                raise
        except (urllib.error.URLError, TimeoutError, ConnectionError) as e:
            ultimo_erro = e
        if tentativa < TENTATIVAS:
            time.sleep(2 * tentativa)
    assert ultimo_erro is not None
    raise ultimo_erro


def gravar_atomico(destino: Path, dados: bytes) -> None:
    destino.parent.mkdir(parents=True, exist_ok=True)
    tmp = destino.with_suffix(destino.suffix + ".tmp")
    tmp.write_bytes(dados)
    tmp.replace(destino)


def imagem_valida(caminho: Path, px_max: int, exato: bool = False) -> bool:
    """exato=True exige o lado maior == px_max: é o que faz um albedo antigo
    de 1024 px ser rebaixado quando o alvo vira 2048 (sem isso, o arquivo
    velho "válido" bloquearia o upgrade para sempre)."""
    try:
        with Image.open(caminho) as img:
            img.verify()
        with Image.open(caminho) as img:
            lado = max(img.size)
            tamanho_ok = lado == px_max if exato else lado <= px_max
            return tamanho_ok and caminho.stat().st_size > 0
    except Exception:
        return False


# ---------------------------------------------------------------------------
# Pós-processamento de cor do albedo (só o diffuse, nunca normal/rough/etc.)
#
# As fotos da Poly Haven são fiéis, mas nem sempre batem com o bioma:
# - neve (snow_02) tem média RGB ~ (165,165,167): cinza, não branca.
#   Dessaturamos, levantamos com gama e misturamos branco -> média ~228,
#   mantendo o relevo (que vem do normal/rough). Branco de verdade.
# - grama (leafy_grass) tem média ~ (151,131,89): palha seca amarelada.
#   Giramos o matiz amarelo/marrom p/ verde natural e contemos a
#   saturação p/ não virar verde neon -> média ~ (97,143,69).
# - folhagem_verde/pantano: folhas no chão são marrons; mesmo giro de
#   matiz (pântano mais fraco, p/ continuar lama-oliva).
# - folhagem_neve: clareia/dessatura como neve, mais leve (folha gelada).
# - cristal (marble_01 bege): dessatura/clareia p/ virar base neutra; a
#   cor violeta/ciano vem do tint do material no jogo.
# ---------------------------------------------------------------------------
def _verdejar(img: Image.Image, forca: float = 1.0, brilho: float = 0.94) -> Image.Image:
    h, s, v = img.convert("HSV").split()
    lut_h = []
    for b in range(256):
        deg = b * 360 / 255
        if deg < 15:
            novo = deg
        elif deg < 75:      # amarelo/marrom seco -> verde natural
            novo = 80 + (deg - 15) * (40 / 60)
        elif deg < 170:     # verde existente -> comprime p/ faixa natural
            novo = 120 + (deg - 75) * (25 / 95)
        else:
            novo = deg
        lut_h.append(round((deg + (novo - deg) * forca) * 255 / 360) % 256)
    # Saturação: sobe um pouco, mas com teto macio (nada de neon).
    lut_s = [min(255, round(x * 1.25)) if x < 170 else round(170 + (x - 170) * 0.5)
             for x in range(256)]
    lut_v = [min(255, round(x * brilho)) for x in range(256)]
    return Image.merge("HSV", (h.point(lut_h), s.point(lut_s), v.point(lut_v))).convert("RGB")


def _clarear(img: Image.Image, gama: float, dessat: float, branco: float) -> Image.Image:
    img = Image.blend(img, ImageOps.grayscale(img).convert("RGB"), dessat)
    lut = [min(252, round(255 * (x / 255) ** gama)) for x in range(256)]
    img = img.point(lut * 3)
    if branco > 0:
        img = Image.blend(img, Image.new("RGB", img.size, (255, 255, 255)), branco)
    return img


POS_PROCESSO = {
    "neve": lambda img: _clarear(img, gama=0.50, dessat=0.85, branco=0.35),
    "grama": lambda img: _verdejar(img, forca=1.0),
    "folhagem_verde": lambda img: _verdejar(img, forca=0.9, brilho=1.15),
    "folhagem_pantano": lambda img: _verdejar(img, forca=0.55, brilho=1.0),
    "folhagem_neve": lambda img: _clarear(img, gama=0.50, dessat=0.80, branco=0.25),
    "cristal": lambda img: _clarear(img, gama=0.70, dessat=0.75, branco=0.10),
}


def otimizar_imagem(dados: bytes, px_max: int, qualidade: int = 85,
                    nome: str = "", sufixo_saida: str = "") -> bytes:
    """Redimensiona para no máximo px_max (sem ampliar), aplica o
    pós-processamento de cor se for o albedo de um nome conhecido e
    salva como JPG."""
    with Image.open(io.BytesIO(dados)) as img:
        img = img.convert("RGB")
        if max(img.size) > px_max:
            img.thumbnail((px_max, px_max), Image.LANCZOS)
        if sufixo_saida == "" and nome in POS_PROCESSO:
            img = POS_PROCESSO[nome](img)
        saida = io.BytesIO()
        img.save(saida, "JPEG", quality=qualidade, optimize=True)
        return saida.getvalue()


def otimizar_textura_modelo(dados: bytes, sufixo: str, px_max: int = 512) -> bytes:
    """Redimensiona textura de modelo preservando o formato (alfa no PNG)."""
    with Image.open(io.BytesIO(dados)) as img:
        if max(img.size) <= px_max:
            return dados  # já está no tamanho certo: não recomprime à toa
        img.thumbnail((px_max, px_max), Image.LANCZOS)
        saida = io.BytesIO()
        if sufixo.lower() == ".png":
            img.save(saida, "PNG", optimize=True)
        else:
            img.convert("RGB").save(saida, "JPEG", quality=85, optimize=True)
        return saida.getvalue()


def api_files(asset_id: str) -> dict:
    return json.loads(baixar_bytes(API_FILES.format(id=asset_id)).decode("utf-8"))


# ---------------------------------------------------------------------------
# Texturas PBR
# ---------------------------------------------------------------------------
def baixar_mapa(nome: str, asset_id: str, sufixo_saida: str, mapa_api: str,
                sufixos_url: tuple[str, ...], resolucao: str, px_max: int,
                qualidade: int, opcional: bool,
                pasta: Path, force: bool) -> tuple[Path, str] | None:
    destino = pasta / f"{nome}{sufixo_saida}.jpg"
    if not force and destino.exists() and imagem_valida(destino, px_max, exato=True):
        return destino, "já existia"

    erros: list[str] = []
    for sufixo in sufixos_url:
        url = TEXTURA_URL.format(id=asset_id, mapa=sufixo, res=resolucao)
        try:
            dados = baixar_bytes(url)
            gravar_atomico(destino, otimizar_imagem(dados, px_max, qualidade,
                                                    nome, sufixo_saida))
            return destino, url
        except Exception as e:  # tenta o próximo sufixo / fallback da API
            erros.append(f"{url} -> {e}")

    # Fallback: descobre a URL real pela API da Poly Haven.
    try:
        info = api_files(asset_id)[mapa_api][resolucao]["jpg"]
        dados = baixar_bytes(info["url"])
        gravar_atomico(destino, otimizar_imagem(dados, px_max, qualidade,
                                                nome, sufixo_saida))
        return destino, info["url"] + " (via API)"
    except Exception as e:
        erros.append(f"API files/{asset_id} [{mapa_api}] -> {e}")
    if opcional:  # _alt/_ao ausentes não derrubam o build
        print(f"  aviso: {nome}{sufixo_saida}.jpg ({asset_id}) não existe; "
              f"seguindo sem ele", file=sys.stderr)
        return None
    raise RuntimeError(f"{nome}{sufixo_saida}.jpg ({asset_id}): " + "; ".join(erros))


def baixar_texturas(raiz: Path, force: bool) -> list[Path]:
    pasta = raiz / "assets" / "texturas"
    pasta.mkdir(parents=True, exist_ok=True)
    tarefas = [
        (nome, asset_id, *mapa)
        for nome, asset_id in TEXTURAS.items()
        for mapa in MAPAS
    ]
    gerados: list[Path] = []
    falhas: list[str] = []
    with ThreadPoolExecutor(max_workers=6) as pool:
        futuros = {
            pool.submit(baixar_mapa, nome, asset_id, sufixo, mapa_api, sufixos,
                        res, px, q, opcional, pasta, force): f"{nome}{sufixo}.jpg"
            for nome, asset_id, sufixo, mapa_api, sufixos, res, px, q, opcional in tarefas
        }
        for fut in as_completed(futuros):
            try:
                resultado = fut.result()
                if resultado is None:  # mapa opcional ausente
                    continue
                caminho, origem = resultado
                gerados.append(caminho)
                print(f"  textura {caminho.name:<28} {caminho.stat().st_size:>9} bytes  {origem}")
            except Exception as e:
                falhas.append(str(e))
                print(f"  FALHA {futuros[fut]}: {e}", file=sys.stderr)
    if falhas:
        raise RuntimeError("Texturas que falharam:\n  " + "\n  ".join(falhas))
    return sorted(gerados)


# ---------------------------------------------------------------------------
# Modelos glTF
# ---------------------------------------------------------------------------
def baixar_arquivo_modelo(url: str, destino: Path, force: bool) -> Path:
    if not force and destino.exists() and destino.stat().st_size > 0:
        if destino.suffix.lower() not in (".jpg", ".jpeg", ".png") or \
                imagem_valida(destino, 512):
            return destino
    dados = baixar_bytes(url)
    if destino.suffix.lower() in (".jpg", ".jpeg", ".png"):
        dados = otimizar_textura_modelo(dados, destino.suffix)
    gravar_atomico(destino, dados)
    return destino


def baixar_modelo(asset_id: str, raiz: Path, force: bool) -> list[Path]:
    """Baixa o .gltf 1k + .bin + textures/ listados em include na API."""
    pasta = raiz / "assets" / "modelos" / asset_id
    pasta.mkdir(parents=True, exist_ok=True)

    entrada = api_files(asset_id)["gltf"]["1k"]["gltf"]
    arquivos: dict[str, str] = {f"{asset_id}_1k.gltf": entrada["url"]}
    for relativo, info in entrada.get("include", {}).items():
        arquivos[relativo] = info["url"]

    gerados: list[Path] = []
    with ThreadPoolExecutor(max_workers=4) as pool:
        futuros = {
            pool.submit(baixar_arquivo_modelo, url, pasta / relativo, force): relativo
            for relativo, url in arquivos.items()
        }
        for fut in as_completed(futuros):
            caminho = fut.result()  # propaga a falha com o contexto do chamador
            gerados.append(caminho)

    # Confere que o .gltf referencia só arquivos que realmente baixaram.
    gltf = json.loads((pasta / f"{asset_id}_1k.gltf").read_text(encoding="utf-8"))
    for grupo in ("buffers", "images"):
        for item in gltf.get(grupo, []):
            uri = item.get("uri", "")
            if uri and not uri.startswith("data:") and not (pasta / uri).exists():
                raise RuntimeError(f"{asset_id}: {grupo} referencia {uri}, que não baixou")
    return sorted(gerados)


def baixar_modelos(raiz: Path, force: bool) -> list[Path]:
    gerados: list[Path] = []
    falhas: list[str] = []
    for pedido, asset_id in MODELOS.items():
        rotulo = asset_id if pedido == asset_id else f"{asset_id} (substitui {pedido})"
        try:
            arquivos = baixar_modelo(asset_id, raiz, force)
            total = sum(p.stat().st_size for p in arquivos)
            print(f"  modelo {rotulo:<45} {len(arquivos):>2} arquivos  {total:>10} bytes")
            gerados.extend(arquivos)
        except Exception as e:
            falhas.append(f"{rotulo}: {e}")
            print(f"  FALHA modelo {rotulo}: {e}", file=sys.stderr)
    if falhas:
        raise RuntimeError("Modelos que falharam:\n  " + "\n  ".join(falhas))
    return gerados


# ---------------------------------------------------------------------------
# HDRI do céu
# ---------------------------------------------------------------------------
def baixar_hdri(raiz: Path, force: bool) -> Path:
    destino = raiz / "assets" / "ceu" / "ceu_dia.hdr"
    if not force and destino.exists() and destino.stat().st_size > 0:
        print(f"  hdri   ceu_dia.hdr ({HDRI_ID}) já existia  {destino.stat().st_size} bytes")
        return destino
    try:
        dados = baixar_bytes(HDRI_URL)
        origem = HDRI_URL
    except Exception:
        info = api_files(HDRI_ID)["hdri"]["2k"]["hdr"]
        dados = baixar_bytes(info["url"])
        origem = info["url"] + " (via API)"
    if not dados.startswith(b"#?"):  # cabeçalho Radiance HDR
        raise RuntimeError(f"{origem} não parece um .hdr válido")
    gravar_atomico(destino, dados)
    print(f"  hdri   ceu_dia.hdr ({HDRI_ID})  {destino.stat().st_size} bytes  {origem}")
    return destino




CAVALEIRO_URL = ("https://raw.githubusercontent.com/passergames/greywrought/"
                 "HEAD/assets/external/quaternius/rig-socket-prototype/"
                 "wayfarer/Knight_Golden_Female.gltf")
# Personagem CC0 do Quaternius (Ultimate Animated Character Pack), glTF
# autocontido com rig e animacoes, espelhado num repo publico porque o
# download oficial (Google Drive) estoura cota com frequencia.

def baixar_cavaleiro(raiz: Path, force: bool) -> Path:
    destino = raiz / "assets" / "modelos" / "cavaleiro.gltf"
    if destino.exists() and not force and destino.stat().st_size > 100000:
        print(f"  modelo cavaleiro.gltf ja existia ({destino.stat().st_size} bytes)")
        return destino
    dados = baixar_bytes(CAVALEIRO_URL)
    if not dados.lstrip().startswith(b"{"):
        raise RuntimeError("cavaleiro.gltf nao parece glTF JSON valido")
    gravar_atomico(destino, dados)
    print(f"  modelo cavaleiro.gltf (Quaternius CC0) {len(dados)} bytes")
    return destino

# ---------------------------------------------------------------------------
# Monstros animados CC0 do Quaternius (Ultimate Monsters), via Poly Pizza
# (uploads do próprio autor, licença CC0 1.0 conferida na página de cada
# modelo em 2026-12-17). O download oficial do pack é um Google Drive que
# estoura cota; a Poly Pizza serve o .glb autocontido (rig + animações +
# textura embutida) numa URL pública estável. Salvo como .glb (e não
# .gltf) porque o conteúdo é binário: com extensão .gltf o Godot tentaria
# importar como JSON e falharia.
#   nome no jogo -> (URL direta do .glb, página do modelo, nome original)
MONSTROS = {
    "dragao": ("https://static.poly.pizza/90ed3740-d8c4-4910-88ce-ac2ed426022d.glb",
               "https://poly.pizza/m/LlwD0QNUPj", "Dragon Evolved"),
    "yeti": ("https://static.poly.pizza/7a576374-0dec-4bb4-aa70-24c57e5b52b5.glb",
             "https://poly.pizza/m/xtMYEVzyw0", "Yeti"),
    "demonio": ("https://static.poly.pizza/0a6480eb-dec2-4530-ae61-71893f2367a2.glb",
                "https://poly.pizza/m/IkB63XOPvr", "Demon"),
    "aranha": ("https://static.poly.pizza/4259fbdb-afb5-4d40-9108-363625dd6b6e.glb",
               "https://poly.pizza/m/yRYJiAJyiM", "Spider"),
}


def baixar_monstros(raiz: Path, force: bool) -> list[Path]:
    import struct

    gerados: list[Path] = []
    for nome, (url, _pagina, original) in MONSTROS.items():
        destino = raiz / "assets" / "modelos" / f"monstro_{nome}.glb"
        if destino.exists() and not force and destino.stat().st_size > 50000:
            print(f"  modelo monstro_{nome}.glb ja existia ({destino.stat().st_size} bytes)")
            gerados.append(destino)
            continue
        dados = baixar_bytes(url)
        if not dados.startswith(b"glTF"):
            raise RuntimeError(f"monstro_{nome}.glb ({original}) nao parece glB valido")
        # Confere que veio animado (chunk JSON do glB).
        tam_json = struct.unpack("<I", dados[12:16])[0]
        gltf = json.loads(dados[20:20 + tam_json])
        anims = [a.get("name", "?") for a in gltf.get("animations", [])]
        if not anims:
            raise RuntimeError(f"monstro_{nome}.glb ({original}) veio sem animacoes")
        gravar_atomico(destino, dados)
        print(f"  modelo monstro_{nome}.glb ({original}, Quaternius CC0) "
              f"{len(dados)} bytes, {len(anims)} animacoes: {', '.join(anims)}")
        gerados.append(destino)
    return gerados


# ---------------------------------------------------------------------------
# Decimacao p/ celular: modelos escaneados da Poly Haven tem 400k-1M de
# triangulos; geramos <id>.glb leve (trimesh + fast-simplification, que o
# workflow instala no venv). Sem as libs, mantem o .gltf original.
ALVOS_DECIMACAO = {"island_tree_02": 9000, "fir_sapling": 9000,
                   "grass_medium_01": 2600, "wooden_barrels_01": 9000,
                   "rock_07": 5000, "wooden_crate_01": 4000,
                   "wooden_lantern_01": 5000}

def decimar_modelos(raiz: Path, force: bool) -> list[Path]:
    try:
        import trimesh
    except ImportError:
        print("  aviso: trimesh nao instalado; pulando decimacao (.glb)")
        return []
    gerados = []
    for asset_id, alvo in ALVOS_DECIMACAO.items():
        gltf = raiz / "assets" / "modelos" / asset_id / f"{asset_id}_1k.gltf"
        glb = raiz / "assets" / "modelos" / f"{asset_id}.glb"
        if not gltf.exists():
            continue
        if glb.exists() and not force and glb.stat().st_size > 1024:
            print(f"  glb    {asset_id}.glb ja existia ({glb.stat().st_size} bytes)")
            gerados.append(glb); continue
        cena = trimesh.load(str(gltf), force="scene")
        antes = sum(len(g.faces) for g in cena.geometry.values())
        for nome, geo in list(cena.geometry.items()):
            if len(geo.faces) > 800:
                try:
                    simp = geo.simplify_quadric_decimation(
                        face_count=max(400, alvo), aggression=10)
                    simp.visual = geo.visual
                    cena.geometry[nome] = simp
                except Exception as e:
                    print(f"  aviso: decimacao de {asset_id}/{nome} falhou: {e}")
        depois = sum(len(g.faces) for g in cena.geometry.values())
        cena.export(str(glb))
        print(f"  glb    {asset_id}.glb {antes} -> {depois} triangulos, "
              f"{glb.stat().st_size} bytes")
        gerados.append(glb)
    return gerados

# ---------------------------------------------------------------------------
def achar_raiz(explicita: str | None) -> Path:
    if explicita:
        return Path(explicita).expanduser().resolve()
    cwd = Path.cwd()
    if (cwd / "project.godot").exists():
        return cwd
    pai_do_script = Path(__file__).resolve().parent.parent
    if (pai_do_script / "project.godot").exists():
        return pai_do_script
    return cwd


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--force", action="store_true",
                        help="baixa tudo de novo, mesmo o que já existe")
    parser.add_argument("--raiz", default=None,
                        help="raiz do projeto Godot (padrão: cwd ou pasta pai do script)")
    args = parser.parse_args()

    raiz = achar_raiz(args.raiz)
    print(f"Baixando assets CC0 da Poly Haven para {raiz / 'assets'}")

    print("Texturas PBR ultra (albedo 2k + normal/rough/altura 1k + AO 512):")
    texturas = baixar_texturas(raiz, args.force)
    print("Modelos glTF 1k:")
    modelos = baixar_modelos(raiz, args.force)
    print("Decimando modelos para celular (.glb):")
    modelos = modelos + decimar_modelos(raiz, args.force)
    modelos = modelos + [baixar_cavaleiro(raiz, args.force)]
    print("Monstros animados Quaternius CC0:")
    modelos = modelos + baixar_monstros(raiz, args.force)
    print("HDRI do céu:")
    hdri = baixar_hdri(raiz, args.force)

    for rotulo, arquivos in (("texturas", texturas), ("modelos", modelos),
                             ("céu", [hdri])):
        total = sum(p.stat().st_size for p in arquivos)
        print(f"Total {rotulo}: {len(arquivos)} arquivos, "
              f"{total} bytes ({total / 1024 / 1024:.2f} MiB)")
    total = sum(p.stat().st_size for p in texturas + modelos + [hdri])
    print(f"TOTAL: {len(texturas) + len(modelos) + 1} arquivos, "
          f"{total} bytes ({total / 1024 / 1024:.2f} MiB)")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except RuntimeError as e:
        print(f"\nERRO: {e}", file=sys.stderr)
        sys.exit(1)
