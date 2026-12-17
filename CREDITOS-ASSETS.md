# Créditos dos assets — Aetheria 3D

Todos os assets listados abaixo são licenciados em **CC0** (domínio
público): podem ser usados, modificados e redistribuídos, inclusive
comercialmente, sem obrigação de atribuição. As texturas, os modelos de
cenário e o céu vêm da **[Poly Haven](https://polyhaven.com/)**; o
personagem e os monstros são do **Quaternius** (via Poly Pizza / espelho
público). Os créditos ficam registrados aqui por transparência.

Os arquivos binários **não** ficam no repositório (que só guarda texto).
Eles são baixados de URLs públicas pelo script
`scripts/baixar_assets.py`, rodado a partir da raiz do projeto Godot:

```bash
python3 scripts/baixar_assets.py          # baixa o que faltar
python3 scripts/baixar_assets.py --force  # baixa tudo de novo
```

Dependências: Python 3 (biblioteca padrão) + Pillow.

## Texturas PBR ultra — `assets/texturas/`

Para cada nome são gerados cinco mapas, a partir dos JPG da Poly Haven
(albedo em 2k; os demais em 1k, que já é o tamanho final deles):

| Arquivo | Mapa Poly Haven | Tamanho |
|---|---|---:|
| `<nome>.jpg` | Diffuse | 2048×2048 |
| `<nome>_nor.jpg` | nor_gl (normal OpenGL) | 1024×1024 |
| `<nome>_rough.jpg` | Rough (roughness) | 1024×1024 |
| `<nome>_alt.jpg` | Displacement (altura) | 1024×1024 |
| `<nome>_ao.jpg` | AO (oclusão ambiente) | 512×512 |

`_alt` e `_ao` são opcionais no script: se um asset não tiver o mapa, ele
avisa e segue sem (em 2026-12-17 todos os 23 ids abaixo tinham os cinco).

Pós-processamento de cor do albedo (documentado em `POS_PROCESSO` no
script): `neve` clareada/dessaturada até branco de verdade (média
165→222), `grama` com matiz girado de palha seca p/ verde natural
(média (151,131,89)→(97,144,69), sem neon), `folhagem_verde` e
`folhagem_pantano` esverdejadas, `folhagem_neve` clareada (folha gelada)
e `cristal` neutralizado p/ receber o tint do material.

`agua` não tem textura da Poly Haven (não existe textura de água no
catálogo, conferido em 2026-12-17): continua a `agua.png` procedural +
shader do jogo.

| Nome no jogo | Asset Poly Haven | Autor(es) | Página |
|---|---|---|---|
| `grama` | `leafy_grass` | Charlotte Baglioni | https://polyhaven.com/a/leafy_grass |
| `terra` | `dirt_floor` | eye-candy.xyz | https://polyhaven.com/a/dirt_floor |
| `areia` | `coast_sand_01` | Rob Tuytel | https://polyhaven.com/a/coast_sand_01 |
| `neve` | `snow_02` | Rob Tuytel | https://polyhaven.com/a/snow_02 |
| `pedra` | `dark_rock_02` | Amal Kumar | https://polyhaven.com/a/dark_rock_02 |
| `lama` | `brown_mud` | Rob Tuytel | https://polyhaven.com/a/brown_mud |
| `folhas_ambar` | `forest_leaves_02` | Rob Tuytel | https://polyhaven.com/a/forest_leaves_02 |
| `casca` | `bark_brown_01` | Rob Tuytel | https://polyhaven.com/a/bark_brown_01 |
| `tijolo_vermelho` | `medieval_red_brick` | Rob Tuytel | https://polyhaven.com/a/medieval_red_brick |
| `pedra_gelo` | `castle_brick_02_white` | Rob Tuytel | https://polyhaven.com/a/castle_brick_02_white |
| `arenito` | `red_sandstone_wall` | Amal Kumar | https://polyhaven.com/a/red_sandstone_wall |
| `paralelepipedo` | `cobblestone_floor_01` | Rob Tuytel | https://polyhaven.com/a/cobblestone_floor_01 |
| `madeira` | `medieval_wood` | Rob Tuytel | https://polyhaven.com/a/medieval_wood |
| `madeira_escura` | `wood_planks_grey` | Rob Tuytel | https://polyhaven.com/a/wood_planks_grey |
| `telha_vermelha` | `clay_roof_tiles` | Amal Kumar | https://polyhaven.com/a/clay_roof_tiles |
| `telha_azul` | `grey_roof_tiles` | Rob Tuytel | https://polyhaven.com/a/grey_roof_tiles |
| `telha_dourada` | `clay_roof_tiles_02` | Amal Kumar | https://polyhaven.com/a/clay_roof_tiles_02 |
| `obsidiana` | `dark_rock` | Amal Kumar | https://polyhaven.com/a/dark_rock |
| `cristal` | `marble_01` | Rob Tuytel | https://polyhaven.com/a/marble_01 |
| `folhagem_verde` | `forest_leaves_03` | Rob Tuytel, Dimitrios Savva | https://polyhaven.com/a/forest_leaves_03 |
| `folhagem_ambar` | `dry_decay_leaves` | Amal Kumar | https://polyhaven.com/a/dry_decay_leaves |
| `folhagem_neve` | `winter_leaves` | Dimitrios Savva | https://polyhaven.com/a/winter_leaves |
| `folhagem_pantano` | `brown_mud_leaves_01` | Rob Tuytel | https://polyhaven.com/a/brown_mud_leaves_01 |

Observação: `forest_leaves_02` é a única cujo diffuse se chama
`forest_leaves_02_diffuse_1k.jpg` (as demais usam o sufixo `_diff_`); o script
trata os dois casos e ainda tem fallback pela API
`https://api.polyhaven.com/files/<id>`.

## Modelos glTF 1k — `assets/modelos/<id>/`

Cada modelo é baixado como `<id>_1k.gltf` + `<id>.bin` + `textures/*.jpg`,
com as texturas redimensionadas para no máximo 512×512.

| Pasta gerada | Asset Poly Haven | Autor(es) | Página |
|---|---|---|---|
| `fir_sapling/` | `fir_sapling` | Rob Tuytel, Rico Cilliers | https://polyhaven.com/a/fir_sapling |
| `island_tree_02/` | `island_tree_02` | Rob Tuytel, Rico Cilliers | https://polyhaven.com/a/island_tree_02 |
| `grass_medium_01/` | `grass_medium_01` | Rob Tuytel, Rico Cilliers | https://polyhaven.com/a/grass_medium_01 |
| `rock_07/` | `rock_07` | Jenelle van Heerden | https://polyhaven.com/a/rock_07 |
| `wooden_barrels_01/` | `wooden_barrels_01` | James Ray Cock | https://polyhaven.com/a/wooden_barrels_01 |
| `wooden_crate_01/` | `wooden_crate_01` | James Ray Cock | https://polyhaven.com/a/wooden_crate_01 |
| `wooden_lantern_01/` | `wooden_lantern_01` | James Ray Cock | https://polyhaven.com/a/wooden_lantern_01 |

### Substituições (tamanho inviável no iPhone/CI)

Três modelos originalmente cogitados têm arquivos `.bin` gigantescos
(conferido na API da Poly Haven em 2026-12-17) e foram trocados por
equivalentes CC0 da própria Poly Haven:

| Modelo cogitado | `.bin` original | Substituto usado | `.bin` do substituto |
|---|---:|---|---:|
| `fir_tree_01` | 478.462.204 bytes (~456 MiB) | `fir_sapling` | 21.677.180 bytes (~21 MiB) |
| `island_tree_01` | 60.709.812 bytes (~58 MiB) | `island_tree_02` | 40.686.576 bytes (~39 MiB) |
| `coast_rocks_01` | 19.320.352 bytes (~18 MiB) | `rock_07` | 468.936 bytes (~0,4 MiB) |

Mesmo os substitutos das árvores continuam pesados para celular
(`island_tree_02` ≈ 41 MB e `fir_sapling` ≈ 22 MB já com texturas em 512 px);
se o tamanho do app virar problema, o próximo passo é decimar a geometria
ou trocar as árvores por modelos low-poly. A troca fica registrada no
dicionário `MODELOS` de `scripts/baixar_assets.py`, onde dá para voltar aos
originais mudando uma linha.

## Céu HDRI — `assets/ceu/ceu_dia.hdr`

| Arquivo | Asset Poly Haven | Autor | Página |
|---|---|---|---|
| `ceu_dia.hdr` (2k, 2048×1024) | `kloofendal_43d_clear_puresky` | Greg Zaal | https://polyhaven.com/a/kloofendal_43d_clear_puresky |

## Tamanhos gerados (execução local em 2026-12-17)

| Grupo | Arquivos | Tamanho |
|---|---:|---:|
| Texturas PBR ultra (23 nomes × 5 mapas) | 115 | 43.951.161 bytes (41,92 MiB) |
| Modelos (fontes glTF + `.glb` decimados + cavaleiro + monstros) | 65 | 75.699.324 bytes (72,19 MiB) |
| HDRI do céu | 1 | 4.624.289 bytes (4,41 MiB) |
| **Total** | **181** | **124.274.774 bytes (118,52 MiB)** |

(O total de modelos inclui as pastas-fonte glTF das árvores, ~63 MB, que
só servem p/ gerar os `.glb` decimados; o que o jogo carrega é bem menos.)

## Personagem
- **Knight_Golden_Female** — Quaternius, Ultimate Animated Character Pack,
  licença **CC0 1.0**. Página oficial:
  https://quaternius.com/packs/ultimatedanimatedcharacter.html
  Download espelhado em repositório público (o Drive oficial estoura cota):
  https://github.com/passergames/greywrought (assets/external/quaternius/)

## Monstros animados — `assets/modelos/monstro_<nome>.glb`

Quaternius, **Ultimate Monsters**, licença **CC0 1.0**
(https://quaternius.com/packs/ultimatemonsters.html). Baixados dos uploads
do próprio autor na Poly Pizza, que serve o `.glb` autocontido (rig +
animações + textura embutida) em URL pública estável — o download oficial
do pack é um Google Drive que estoura cota. Licença CC0 1.0 e
"Animated: true" conferidos na página de cada modelo em 2026-12-17.
Salvos como `.glb` (binário), não `.gltf`, p/ o Godot importar certo.

| Arquivo | Modelo original | Tamanho | Animações | Página |
|---|---|---:|---|---|
| `monstro_dragao.glb` | Dragon Evolved | 436.000 bytes | Death, Fast_Flying, Flying_Idle, Headbutt, HitReact, No, Punch, Yes | https://poly.pizza/m/LlwD0QNUPj |
| `monstro_yeti.glb` | Yeti | 215.504 bytes | Attack, Death, HitRecieve, Idle, Jump, Run, Walk | https://poly.pizza/m/xtMYEVzyw0 |
| `monstro_demonio.glb` | Demon | 221.092 bytes | Attack, Death, HitRecieve, Idle, Jump, Run, Walk | https://poly.pizza/m/IkB63XOPvr |
| `monstro_aranha.glb` | Spider | 449.008 bytes | Spider_Attack, Spider_Death, Spider_Idle, Spider_Jump, Spider_Walk | https://poly.pizza/m/yRYJiAJyiM |

Os nomes completos das animações dentro dos arquivos têm prefixo de
armadura (ex.: `CharacterArmature|Flying_Idle`,
`EnemyArmature|EnemyArmature|EnemyArmature|Attack`,
`SpiderArmature|Spider_Walk`) — o script imprime a lista ao baixar.
