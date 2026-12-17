#!/usr/bin/env python3
"""Baixa os assets CC0 da Poly Haven usados pelo Aetheria 3D.

Uso (a partir da raiz do projeto Godot, onde fica o project.godot):

    python3 scripts/baixar_assets.py            # baixa o que faltar
    python3 scripts/baixar_assets.py --force    # baixa tudo de novo

Dependências: apenas a biblioteca padrão do Python + Pillow
(no CI iPhone o Pillow é instalado num venv antes de rodar este script).

O repositório só guarda texto: este script baixa os binários de URLs
públicas da Poly Haven (licença CC0) e gera:

    assets/texturas/<nome>.jpg         albedo  (máx. 1024 px)
    assets/texturas/<nome>_nor.jpg     normal OpenGL (máx. 512 px)
    assets/texturas/<nome>_rough.jpg   roughness     (máx. 512 px)
    assets/modelos/<id>/<id>_1k.gltf   + .bin + textures/ (máx. 512 px)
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

from PIL import Image

USER_AGENT = "Aetheria3D-assets/1.0 (Godot 4.4; Poly Haven CC0)"
TIMEOUT = 120
TENTATIVAS = 3

# ---------------------------------------------------------------------------
# Texturas PBR 1k: nome no jogo -> id na Poly Haven.
# URL padrão fixa:
#   https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/<id>/<id>_<mapa>_1k.jpg
# com <mapa> em diff / nor_gl / rough. Exceção confirmada na API em
# 2026-12-17: forest_leaves_02 usa "_diffuse_" em vez de "_diff_"; por isso
# o diffuse tenta os dois sufixos. Se as URLs fixas falharem, o script
# consulta https://api.polyhaven.com/files/<id> como fallback.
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
}

# (sufixo do arquivo de saída, mapa na API, sufixos candidatos na URL, px máx, qualidade JPG)
MAPAS = [
    ("", "Diffuse", ("diff", "diffuse"), 1024, 85),
    ("_nor", "nor_gl", ("nor_gl",), 512, 90),
    ("_rough", "Rough", ("rough",), 512, 85),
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
    "https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/{id}/{id}_{mapa}_1k.jpg"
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


def imagem_valida(caminho: Path, px_max: int) -> bool:
    try:
        with Image.open(caminho) as img:
            img.verify()
        with Image.open(caminho) as img:
            return max(img.size) <= px_max and caminho.stat().st_size > 0
    except Exception:
        return False


def otimizar_imagem(dados: bytes, px_max: int, qualidade: int = 85) -> bytes:
    """Redimensiona para no máximo px_max (sem ampliar) e salva como JPG."""
    with Image.open(io.BytesIO(dados)) as img:
        img = img.convert("RGB")
        if max(img.size) > px_max:
            img.thumbnail((px_max, px_max), Image.LANCZOS)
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
                sufixos_url: tuple[str, ...], px_max: int, qualidade: int,
                pasta: Path, force: bool) -> tuple[Path, str]:
    destino = pasta / f"{nome}{sufixo_saida}.jpg"
    if not force and destino.exists() and imagem_valida(destino, px_max):
        return destino, "já existia"

    erros: list[str] = []
    for sufixo in sufixos_url:
        url = TEXTURA_URL.format(id=asset_id, mapa=sufixo)
        try:
            dados = baixar_bytes(url)
            gravar_atomico(destino, otimizar_imagem(dados, px_max, qualidade))
            return destino, url
        except Exception as e:  # tenta o próximo sufixo / fallback da API
            erros.append(f"{url} -> {e}")

    # Fallback: descobre a URL real pela API da Poly Haven.
    try:
        info = api_files(asset_id)[mapa_api]["1k"]["jpg"]
        dados = baixar_bytes(info["url"])
        gravar_atomico(destino, otimizar_imagem(dados, px_max, qualidade))
        return destino, info["url"] + " (via API)"
    except Exception as e:
        erros.append(f"API files/{asset_id} [{mapa_api}] -> {e}")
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
                        px, q, pasta, force): f"{nome}{sufixo}.jpg"
            for nome, asset_id, sufixo, mapa_api, sufixos, px, q in tarefas
        }
        for fut in as_completed(futuros):
            try:
                caminho, origem = fut.result()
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

    print("Texturas PBR 1k:")
    texturas = baixar_texturas(raiz, args.force)
    print("Modelos glTF 1k:")
    modelos = baixar_modelos(raiz, args.force)
    print("Decimando modelos para celular (.glb):")
    modelos = modelos + decimar_modelos(raiz, args.force)
    modelos = modelos + [baixar_cavaleiro(raiz, args.force)]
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
