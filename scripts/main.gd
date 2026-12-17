extends Node3D
# Aetheria 3D — versão instalável (Windows / Android / iOS)
# Mundo 20550x20550, 3 continentes/reinos, 8 territórios, chunks com LOD.

const MAP_SIZE := 20550.0
const CHUNK := 128.0
const SAVE_PATH := "user://aetheria_save.cfg"

const CONTINENTES := [
	{"nome":"Reino de Aethelgard","centro":Vector2(-4200,900),"raio":3700.0,"capital":Vector2(-4200,900),"rainha":"Rainha Seraphina","parede":"tijolo_vermelho","telhado":"telha_vermelha","cor":Color(0.85,0.55,0.25)},
	{"nome":"Reino de Lunareth","centro":Vector2(200,-5200),"raio":3500.0,"capital":Vector2(200,-5200),"rainha":"Rei Thalor","parede":"pedra_gelo","telhado":"telha_azul","cor":Color(0.45,0.7,1.0)},
	{"nome":"Reino de Solkar","centro":Vector2(5200,2700),"raio":3300.0,"capital":Vector2(5200,2700),"rainha":"Rainha Zahra","parede":"arenito","telhado":"telha_dourada","cor":Color(1.0,0.75,0.3)},
]
const TERRITORIOS := [
	{"nome":"Reino de Aethelgard","centro":Vector2(-4200,900),"cont":0,"nivel":"1-15","chao":"grama","folha":"folhagem_verde","clima":"limpo","cor":Color(0.45,0.75,0.4)},
	{"nome":"Floresta Âmbar","centro":Vector2(-6400,2800),"cont":0,"nivel":"15-25","chao":"folhas_ambar","folha":"folhagem_ambar","clima":"folhas","cor":Color(0.95,0.65,0.25)},
	{"nome":"Pântano das Brumas","centro":Vector2(-2400,3200),"cont":0,"nivel":"20-35","chao":"lama","folha":"folhagem_pantano","clima":"tempestade","cor":Color(0.35,0.55,0.4)},
	{"nome":"Vale dos Cristais","centro":Vector2(-1500,-4300),"cont":1,"nivel":"30-45","chao":"cristal","folha":"folhagem_neve","clima":"limpo","cor":Color(0.65,0.5,1.0)},
	{"nome":"Tundra de Gelo Azul","centro":Vector2(600,-6500),"cont":1,"nivel":"70-85","chao":"neve","folha":"folhagem_neve","clima":"neve","cor":Color(0.8,0.9,1.0)},
	{"nome":"Arquipélago Flutuante de Zephyrn","centro":Vector2(2700,-4600),"cont":1,"nivel":"85-100","chao":"grama","folha":"folhagem_verde","clima":"vento","cor":Color(0.5,0.95,0.85)},
	{"nome":"Deserto de Vidro","centro":Vector2(4500,1300),"cont":2,"nivel":"45-60","chao":"areia","folha":"folhagem_ambar","clima":"poeira","cor":Color(0.95,0.8,0.45)},
	{"nome":"Terras de Obsidiana","centro":Vector2(6200,4400),"cont":2,"nivel":"60-75","chao":"obsidiana","folha":"folhagem_pantano","clima":"cinzas","cor":Color(0.45,0.3,0.55)},
]
const CIDADES := [
	{"nome":"Capital de Aethelgard","pos":Vector2(-4200,900),"cont":0,"capital":true},
	{"nome":"Vila Âmbar","pos":Vector2(-6100,2500),"cont":0,"capital":false},
	{"nome":"Porto das Brumas","pos":Vector2(-2500,3000),"cont":0,"capital":false},
	{"nome":"Capital de Lunareth","pos":Vector2(200,-5200),"cont":1,"capital":true},
	{"nome":"Vila dos Cristais","pos":Vector2(-1400,-4400),"cont":1,"capital":false},
	{"nome":"Posto da Tundra","pos":Vector2(700,-6300),"cont":1,"capital":false},
	{"nome":"Zephyrn, Cidade do Céu","pos":Vector2(2700,-4600),"cont":1,"capital":false},
	{"nome":"Capital de Solkar","pos":Vector2(5200,2700),"cont":2,"capital":true},
	{"nome":"Oásis de Vidro","pos":Vector2(4600,1500),"cont":2,"capital":false},
	{"nome":"Forja de Obsidiana","pos":Vector2(6000,4200),"cont":2,"capital":false},
]
const PORTOS := [
	{"nome":"Porto de Aethelgard","pos":Vector2(-4200,-600),"cont":0},
	{"nome":"Porto de Lunareth","pos":Vector2(200,-3600),"cont":1},
	{"nome":"Porto de Solkar","pos":Vector2(3900,2700),"cont":2},
]
const CLASSES := {
	"Guerreiro":{"cor":Color(1,0.55,0.2),"cor2":Color(1,0.85,0.3),"arma":"Espada","hp":150.0,"vel":10.5,
		"skills":[{"n":"Corte Ígneo","tipo":"cone","dano":26.0,"cd":3.0,"alc":7.0},{"n":"Onda de Choque","tipo":"area","dano":34.0,"cd":7.0,"alc":16.0},{"n":"Investida","tipo":"linha","dano":30.0,"cd":6.0,"alc":18.0},{"n":"Fúria do Reino","tipo":"area","dano":55.0,"cd":14.0,"alc":12.0}]},
	"Arqueiro":{"cor":Color(0.35,0.95,0.45),"cor2":Color(0.8,1,0.5),"arma":"Arco","hp":115.0,"vel":12.0,
		"skills":[{"n":"Flecha do Vento","tipo":"linha","dano":28.0,"cd":2.5,"alc":34.0},{"n":"Chuva de Folhas","tipo":"area","dano":36.0,"cd":8.0,"alc":26.0},{"n":"Tiro Perfurante","tipo":"linha","dano":44.0,"cd":7.0,"alc":40.0},{"n":"Tempestade Verde","tipo":"cone","dano":58.0,"cd":14.0,"alc":20.0}]},
	"Duelista":{"cor":Color(0.72,0.4,1),"cor2":Color(0.9,0.85,1),"arma":"Lâminas","hp":125.0,"vel":13.0,
		"skills":[{"n":"Corte Fantasma","tipo":"linha","dano":30.0,"cd":3.0,"alc":20.0},{"n":"Dança das Lâminas","tipo":"area","dano":38.0,"cd":8.0,"alc":10.0},{"n":"Estocada Celeste","tipo":"linha","dano":46.0,"cd":6.0,"alc":26.0},{"n":"Eclipse Violeta","tipo":"cone","dano":62.0,"cd":14.0,"alc":16.0}]},
	"Taoista":{"cor":Color(0.35,0.65,1),"cor2":Color(0.65,0.9,1),"arma":"Cajado","hp":110.0,"vel":11.0,
		"skills":[{"n":"Talismã Flamejante","tipo":"linha","dano":30.0,"cd":3.0,"alc":30.0},{"n":"Círculo de Runas","tipo":"area","dano":40.0,"cd":8.0,"alc":24.0},{"n":"Espírito Guardião","tipo":"area","dano":34.0,"cd":10.0,"alc":14.0},{"n":"Juízo Celestial","tipo":"area","dano":66.0,"cd":15.0,"alc":28.0}]},
}
const RARIDADES := [
	{"n":"Comum","cor":Color(0.85,0.85,0.85),"mult":1.0},{"n":"Raro","cor":Color(0.35,0.65,1),"mult":1.35},
	{"n":"Épico","cor":Color(0.75,0.4,1),"mult":1.8},{"n":"Lendário","cor":Color(1,0.75,0.2),"mult":2.5},
]
const PODERES_ARMA := ["Explosão elemental ao acertar","Rastro que queima inimigos","Chance de raio em cadeia","Rouba vida a cada golpe","Congela e reduz velocidade","Combo carrega o dobro de EX","Projéteis ricocheteiam","Escudo ao usar EX"]

var tex := {}
var tex_nor := {}
var tex_rough := {}
var tex_alt := {}
var tex_ao := {}
var modelos := {}
var mat_cache := {}
var textura_suave: Texture2D
var rng := RandomNumberGenerator.new()
var player: CharacterBody3D
var corpo: Node3D
var braco_dir: Node3D
var braco_esq: Node3D
var perna_dir: Node3D
var perna_esq: Node3D
var antebraco_dir: Node3D
var antebraco_esq: Node3D
var canela_dir: Node3D
var canela_esq: Node3D
var cabeca_node: Node3D
var capa_node: Node3D
var anim_fase := 0.0
var cam_shake := 0.0
var cam_pos_suave := Vector3.ZERO
var aurora: Node3D
var estrelas: MultiMeshInstance3D
var nuvens_mats := []
var fog_base := 0.00042
var grama_mesh: ArrayMesh
var grama_mats := {}
var arma_mesh: MeshInstance3D
var anim_jogador: AnimationPlayer
var anim_atual := ""
var camera_rig: Node3D
var camera: Camera3D
var sol: DirectionalLight3D
var ambiente: WorldEnvironment
var oceano: MeshInstance3D
var nuvens: Node3D
var marcos: Node3D
var dragao: Node3D
var luas: Node3D
var chuva: GPUParticles3D
var chunks := {}
var construcoes := {}
var npcs := []
var inimigos := []
var drops := []
var projeteis := []
var efeitos := []
var chunk_atual := Vector2i(99999,99999)
var tempo := 0.0
var dia := 0.36
var jogando := false
var classe_atual := "Duelista"
var nivel := 2
var xp := 40.0
var ouro := 250
var hp := 125.0
var hp_max := 125.0
var energia := 100.0
var ex_carga := 35.0
var vel_y := 0.0
var cam_yaw := 0.6
var cam_pitch := -0.38
var cam_dist := 11.5
var alvo_atual: Node3D = null
var combo := 0
var combo_tempo := 0.0
var combo_variedade := {}
var melhor_combo := 0
var cooldowns := [0.0,0.0,0.0,0.0]
var qualidade := 1
var fps_limite := 144
var visitados := {"Capital de Aethelgard":true}
var inventario := []
var arma_equipada := {}
var missao := {"texto":"Derrote 5 monstros perto da capital","alvo":5,"feito":0,"recompensa":120}
var qualidade_nomes := ["Baixo","Médio","Alto","Ultra"]
var fps_opcoes := [30,60,90,120,144,240,0]
var mirando := -1
var mira_dir := Vector3.FORWARD
var mira_pos := Vector3.ZERO
var indicador: MeshInstance3D
var joy_vec := Vector2.ZERO
var editando_hud := false
var hud_elementos := {}
var hud_layout := {}
var arrastando_hud := ""
var arrasto_offset := Vector2.ZERO
var ui := {}
var screenshot_modo := ""
# combate de postura/deflexão (inspirado em Sekiro, nomes e arte próprios)
var postura := 0.0
var postura_max := 100.0
var defendendo := false
var defesa_tempo := 99.0
var atordoado := 0.0
var dash_tempo := 0.0
var pulo_tempo := 0.0
var furtivo := false
var ferramenta_cd := 0.0
var gancho_cd := 0.0
var gancho_alvo := Vector3.ZERO
var gancho_ativo := 0.0
var ataque_buffer := 0.0
var cadeia_ataque := 0
var som_deflexao: AudioStreamPlayer
var gfx := {"preset":1,"personalizado":false,"resolucao":2,"escala_render":100.0,"modo_tela":0,
	"texturas":1,"sombras":1,"sombra_dist":420.0,"vegetacao":1,"arvores":1,"agua":1,"nuvens":1,
	"particulas":1,"iluminacao":1,"visao":1,"antialias":1,"anisotropico":1,"bloom":true,"dof":false,
	"motion_blur":false,"reflexos":1,"personagens":1,"contador_fps":true,"vsync":true,"brilho":1.0}
var resolucoes := [Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]
var agua_vel := 1.0
var selftest := false

func _ready() -> void:
	rng.seed = 20261217
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--screenshot="): screenshot_modo = a.trim_prefix("--screenshot=")
		if a == "--selftest": selftest = true
	_registrar_inputs()
	_carregar_texturas()
	_criar_ambiente()
	_criar_jogador()
	_criar_ui()
	_carregar_jogo()
	_aplicar_classe(classe_atual, false)
	dia = 0.465
	_teleportar(Vector3(-4200, 0, 972), true)
	cam_yaw = 0.42; cam_pitch = -0.24; cam_dist = 11.5
	_atualizar_chunks(true)
	_mostrar_inicio()
	if selftest:
		await get_tree().create_timer(0.5).timeout
		_rodar_selftest()
	if screenshot_modo != "":
		_preparar_screenshot()

func _registrar_inputs() -> void:
	var mapa := {
		"mover_frente":[KEY_W,KEY_UP],"mover_tras":[KEY_S,KEY_DOWN],"mover_esq":[KEY_A,KEY_LEFT],"mover_dir":[KEY_D,KEY_RIGHT],
		"correr":[KEY_SHIFT],"dash":[KEY_SPACE],"interagir":[KEY_F],"alvo":[KEY_TAB],"mapa":[KEY_M],
		"bolsa":[KEY_B,KEY_I],"personagem":[KEY_C],"habilidades":[KEY_K],"chat":[KEY_ENTER,KEY_KP_ENTER],"menu":[KEY_ESCAPE],
		"skill1":[KEY_1,KEY_Q],"skill2":[KEY_2,KEY_E],"skill3":[KEY_3,KEY_R],"skill4":[KEY_4],"ex":[KEY_X,KEY_V],
		"defender":[KEY_L,KEY_CTRL],"pular":[KEY_J],"gancho":[KEY_G],"ferramenta":[KEY_T],"furtivo":[KEY_Z],
	}
	for nome in mapa:
		if not InputMap.has_action(nome): InputMap.add_action(nome)
		for k in mapa[nome]:
			var ev := InputEventKey.new(); ev.physical_keycode = k
			InputMap.action_add_event(nome, ev)

func _carregar_texturas() -> void:
	# PBR real CC0 (Poly Haven, baixado por scripts/baixar_assets.py):
	# <nome>.jpg albedo + <nome>_nor.jpg normal + <nome>_rough.jpg roughness.
	# Fallback: PNG procedural antigo, para o jogo nunca quebrar sem assets.
	var nomes := ["grama","terra","areia","neve","pedra","lama","obsidiana","cristal","folhas_ambar","folhagem_verde","folhagem_ambar","folhagem_neve","folhagem_pantano","casca","tijolo_vermelho","pedra_gelo","arenito","paralelepipedo","madeira","madeira_escura","telha_vermelha","telha_azul","telha_dourada","agua"]
	for n in nomes:
		for ext in [".jpg", ".png"]:
			var p: String = "res://assets/texturas/" + n + ext
			if ResourceLoader.exists(p):
				tex[n] = load(p); break
		var pn: String = "res://assets/texturas/" + n + "_nor.jpg"
		if ResourceLoader.exists(pn): tex_nor[n] = load(pn)
		var pr: String = "res://assets/texturas/" + n + "_rough.jpg"
		if ResourceLoader.exists(pr): tex_rough[n] = load(pr)
		var pa: String = "res://assets/texturas/" + n + "_alt.jpg"
		if ResourceLoader.exists(pa): tex_alt[n] = load(pa)
		var po: String = "res://assets/texturas/" + n + "_ao.jpg"
		if ResourceLoader.exists(po): tex_ao[n] = load(po)
	# modelos 3D CC0 (glTF) — arvores, grama, rochas e props medievais
	var pcav := "res://assets/modelos/cavaleiro.gltf"
	if ResourceLoader.exists(pcav): modelos["cavaleiro"] = load(pcav)
	for id in ["fir_sapling","island_tree_02","grass_medium_01","rock_07","wooden_barrels_01","wooden_crate_01","wooden_lantern_01"]:
		# .glb decimado p/ celular (gerado por baixar_assets.py); fallback .gltf
		var pm: String = "res://assets/modelos/" + id + ".glb"
		if not ResourceLoader.exists(pm):
			pm = "res://assets/modelos/" + id + "/" + id + "_1k.gltf"
		if ResourceLoader.exists(pm): modelos[id] = load(pm)
	for idm in ["monstro_dragao","monstro_yeti","monstro_demonio","monstro_aranha"]:
		var pmo: String = "res://assets/modelos/" + idm + ".gltf"
		if not ResourceLoader.exists(pmo): pmo = "res://assets/modelos/" + idm + ".glb"
		if ResourceLoader.exists(pmo): modelos[idm] = load(pmo)
	# textura radial suave p/ particulas (sem quadrados duros)
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var d := Vector2(x-63.5, y-63.5).length() / 63.5
			var a := clampf(1.0-d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1,1,1, a*a*(3.0-2.0*a)))
	textura_suave = ImageTexture.create_from_image(img)

func _instanciar_modelo(id: String, pai: Node, pos: Vector3, escala: float, rot_y := 0.0) -> Node3D:
	if not modelos.has(id): return null
	var inst: Node3D = (modelos[id] as PackedScene).instantiate()
	inst.position = pos
	inst.scale = Vector3.ONE * escala
	inst.rotation.y = rot_y
	pai.add_child(inst)
	return inst

func material(nome_tex: String, cor := Color.WHITE, rug := 0.92, emissao := 0.0) -> StandardMaterial3D:
	var chave := nome_tex + "|" + str(cor) + "|" + str(emissao)
	if mat_cache.has(chave): return mat_cache[chave]
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	if tex.has(nome_tex):
		m.albedo_texture = tex[nome_tex]
		# triplanar mundial: textura em escala real (metros), sem esticar em
		# caixas/cilindros grandes como casas, muralhas e troncos
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3(0.55,0.55,0.55)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if tex_nor.has(nome_tex):
			m.normal_enabled = true
			m.normal_texture = tex_nor[nome_tex]
			m.normal_scale = 1.15
		if tex_rough.has(nome_tex):
			m.roughness_texture = tex_rough[nome_tex]
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		if tex_alt.has(nome_tex):
			m.heightmap_enabled = true
			m.heightmap_texture = tex_alt[nome_tex]
			m.heightmap_scale = 0.045
			m.heightmap_deep_parallax = true
			m.heightmap_min_layers = 4
			m.heightmap_max_layers = 16
		if tex_ao.has(nome_tex):
			m.ao_enabled = true
			m.ao_texture = tex_ao[nome_tex]
			m.ao_light_affect = 0.65
	m.roughness = rug
	m.metallic = 0.0
	m.metallic_specular = 0.42
	if emissao > 0.0:
		m.emission_enabled = true
		m.emission = cor
		m.emission_energy_multiplier = emissao
	mat_cache[chave] = m
	return m

func material_cor(cor: Color, emissao := 0.0, alpha := 1.0) -> StandardMaterial3D:
	var c := cor; c.a = alpha
	var chave := "cor|" + str(c) + "|" + str(emissao)
	if mat_cache.has(chave): return mat_cache[chave]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.75
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if emissao > 0.0:
		m.emission_enabled = true; m.emission = cor; m.emission_energy_multiplier = emissao
	mat_cache[chave] = m
	return m

# ---------- geografia ----------
func continente_em(p: Vector2) -> int:
	var melhor := 0; var bd := 1e18
	for i in CONTINENTES.size():
		var d: float = p.distance_to(CONTINENTES[i].centro) - CONTINENTES[i].raio
		if d < bd: bd = d; melhor = i
	return melhor

func territorio_em(p: Vector2) -> Dictionary:
	var cont := continente_em(p)
	var melhor: Dictionary = TERRITORIOS[0]; var bd := 1e18
	for t in TERRITORIOS:
		if t.cont != cont: continue
		var d: float = p.distance_to(t.centro)
		if d < bd: bd = d; melhor = t
	return melhor

func mascara_terra(p: Vector2) -> float:
	var m := 0.0
	for c in CONTINENTES:
		var d: float = p.distance_to(c.centro) / c.raio
		m = maxf(m, smoothstep(1.12, 0.72, d))
	return m

func ruido(x: float, z: float) -> float:
	return sin(x*0.011+sin(z*0.007)*2.0)*0.55 + cos(z*0.013+sin(x*0.005)*2.0)*0.45 + sin((x+z)*0.045)*0.18

func altura_em(x: float, z: float) -> float:
	var p := Vector2(x,z)
	var masc := mascara_terra(p)
	if masc <= 0.01: return -9.0
	var t := territorio_em(p)
	var base := 4.0 + ruido(x,z)*5.0
	# micro-relevo: colinas suaves e ondulacao fina perto do jogador
	base += sin(x*0.021+1.7)*cos(z*0.017-0.6)*1.6
	base += sin(x*0.11)*cos(z*0.093)*0.32
	match t.nome:
		"Tundra de Gelo Azul": base += 15.0 + pow(maxf(0.0, ruido(x*0.45,z*0.45)),1.5)*34.0
		"Vale dos Cristais": base += 10.0 + maxf(0.0, sin(x*0.008)*cos(z*0.009))*7.0
		"Deserto de Vidro": base += 4.0 + pow(absf(sin(x*0.011+z*0.005+sin(z*0.004)*2.2)),2.4)*15.0 + pow(absf(sin(z*0.017-x*0.004)),2.0)*5.0
		"Terras de Obsidiana": base += 12.0 + maxf(0.0, ruido(x*0.4,z*0.4))*18.0
		"Pântano das Brumas": base = 2.2 + ruido(x,z)*1.2
		"Floresta Âmbar": base += 6.0 + maxf(0.0,ruido(x*0.6,z*0.6))*7.0
		"Arquipélago Flutuante de Zephyrn": base += 8.0
	var h := lerpf(-9.0, base, masc)
	# achata perto de cidades/portos
	for c in CIDADES + PORTOS:
		var d: float = p.distance_to(c.pos)
		if d < 170.0:
			var alvo := 7.0
			if c.nome.begins_with("Zephyrn"): alvo = 95.0
			h = lerpf(alvo, h, smoothstep(45.0, 170.0, d))
	if p.distance_to(Vector2(2700,-4600)) < 420.0:
		h = maxf(h, lerpf(95.0, h, smoothstep(180.0,420.0,p.distance_to(Vector2(2700,-4600)))))
	return h

func superficie(p: Vector2) -> String:
	var t := territorio_em(p)
	if altura_em(p.x,p.y) < 0.4: return "agua"
	match t.nome:
		"Tundra de Gelo Azul": return "gelo"
		"Pântano das Brumas": return "lama"
		"Deserto de Vidro": return "areia"
		"Terras de Obsidiana": return "obsidiana"
		_: return "grama"

# ---------- ambiente ----------
func _criar_ambiente() -> void:
	ambiente = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var hdri_path := "res://assets/ceu/ceu_dia.hdr"
	if ResourceLoader.exists(hdri_path):
		# ceu fotografico real (HDRI CC0) p/ luz ambiente e reflexos realistas
		var pano := PanoramaSkyMaterial.new()
		pano.panorama = load(hdri_path)
		pano.energy_multiplier = 0.98
		sky.sky_material = pano
		sky.process_mode = Sky.PROCESS_MODE_AUTOMATIC
		sky.radiance_size = Sky.RADIANCE_SIZE_256
	else:
		var sm := ProceduralSkyMaterial.new()
		sm.sky_top_color = Color(0.10,0.34,0.72); sm.sky_horizon_color = Color(0.82,0.88,0.94)
		sm.sky_curve = 0.09; sm.sky_energy_multiplier = 1.0
		sm.ground_bottom_color = Color(0.10,0.16,0.20); sm.ground_horizon_color = Color(0.72,0.78,0.84)
		sm.ground_curve = 0.06; sm.ground_energy_multiplier = 0.9
		sm.sun_angle_max = 24.0; sm.sun_curve = 0.045
		sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.55
	env.ambient_light_energy = 0.52
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.02
	env.tonemap_white = 1.15
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.10
	env.adjustment_saturation = 1.10
	env.glow_enabled = true
	env.glow_intensity = 0.65
	env.glow_strength = 1.15
	env.glow_bloom = 0.06
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = Color(0.78,0.84,0.90)
	env.fog_light_energy = 0.9
	env.fog_sun_scatter = 0.42
	env.fog_density = fog_base
	env.fog_sky_affect = 0.32
	# oclusao ambiente e nevoa volumetrica (renderer Mobile/Forward+);
	# no Compatibility estas opcoes sao ignoradas sem quebrar
	var forward_plus := str(ProjectSettings.get_setting("rendering/renderer/rendering_method")) == "forward_plus"
	env.ssao_enabled = forward_plus
	env.ssao_radius = 2.2
	env.ssao_intensity = 1.15
	env.ssao_power = 1.35
	env.ssil_enabled = forward_plus
	env.ssil_radius = 6.0
	env.ssil_intensity = 0.55
	env.volumetric_fog_enabled = forward_plus
	env.volumetric_fog_density = 0.006
	env.volumetric_fog_albedo = Color(0.82,0.88,0.94)
	env.volumetric_fog_emission_energy = 0.0
	env.volumetric_fog_length = 420.0
	ambiente.environment = env
	add_child(ambiente)
	sol = DirectionalLight3D.new()
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 420.0
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sol.directional_shadow_split_1 = 0.08
	sol.directional_shadow_split_2 = 0.22
	sol.directional_shadow_split_3 = 0.5
	sol.shadow_bias = 0.04
	sol.shadow_normal_bias = 0.7
	sol.shadow_blur = 2.2
	sol.light_energy = 1.58
	sol.light_color = Color(1,0.94,0.84)
	sol.rotation_degrees = Vector3(-52,-35,0)
	add_child(sol)
	# preenchimento quente vindo do chao (rebote) — sem sombra, barato
	var rebote := DirectionalLight3D.new()
	rebote.light_color = Color(1,0.85,0.68); rebote.light_energy = 0.13
	rebote.shadow_enabled = false
	rebote.rotation_degrees = Vector3(-34,142,0)
	add_child(rebote)
	# oceano com shader: ondas, fresnel, brilho do sol e espuma por ruido
	oceano = MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(MAP_SIZE*1.5, MAP_SIZE*1.5)
	pm.subdivide_width = 4; pm.subdivide_depth = 4
	oceano.mesh = pm
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nrender_mode specular_schlick_ggx;\nuniform vec4 cor_profunda : source_color = vec4(0.015,0.16,0.30,0.92);\nuniform vec4 cor_rasa : source_color = vec4(0.05,0.42,0.55,0.88);\nuniform vec4 cor_ceu : source_color = vec4(0.55,0.75,0.92,1.0);\nuniform float velocidade = 1.0;\nuniform float detalhe = 1.0;\nfloat hash(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }\nfloat ruido(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hash(i),hash(i+vec2(1,0)),f.x), mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x), f.y); }\nvoid fragment(){ vec2 wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz; float t = TIME*velocidade; float n1 = ruido(wp*0.055 + vec2(t*0.35, t*0.22)); float n2 = ruido(wp*0.16 - vec2(t*0.5, t*0.31)); float n3 = ruido(wp*0.55 + vec2(-t*0.8, t*0.6)); vec3 nrm = normalize(vec3((n1-0.5)*0.55 + (n3-0.5)*0.30*detalhe, 1.0, (n2-0.5)*0.55 + (n3-0.5)*0.24*detalhe)); NORMAL = nrm; float fres = pow(1.0 - clamp(dot(normalize(VIEW), nrm), 0.0, 1.0), 3.0); vec3 col = mix(cor_profunda.rgb, cor_rasa.rgb, n1*0.65 + n2*0.35); col = mix(col, cor_ceu.rgb, fres*0.55); float espuma = smoothstep(0.78, 0.96, n3*0.6 + n2*0.55) * 0.35; col += vec3(espuma); ALBEDO = col; ALPHA = mix(cor_profunda.a, cor_rasa.a, n1); ROUGHNESS = 0.14; METALLIC = 0.05; SPECULAR = 0.85; }"
	var osm := ShaderMaterial.new(); osm.shader = sh
	oceano.material_override = osm
	oceano.position.y = 0.0
	oceano.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(oceano)
	# nuvens: grupos de esferas achatadas em 2 camadas, topo claro e base sombreada
	nuvens = Node3D.new(); add_child(nuvens)
	nuvens_mats.clear()
	for cfg_n in [[Color(1,0.99,0.97,0.62),0],[Color(0.88,0.91,0.97,0.54),1],[Color(0.60,0.66,0.80,0.44),2]]:
		# shader de nuvem macia: borda dissolvida por fresnel + ruido animado
		var nsh := Shader.new()
		nsh.code = "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled;\nuniform vec4 cor : source_color = vec4(1.0);\nfloat hash(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }\nfloat ruido(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y); }\nvoid fragment(){ float fres = abs(dot(normalize(NORMAL), normalize(VIEW))); float n = ruido(UV*7.0 + TIME*0.012) * 0.55 + ruido(UV*17.0 - TIME*0.008) * 0.45; float a = cor.a * smoothstep(0.0, 0.75, fres) * smoothstep(0.18, 0.85, n + fres*0.35); ALBEDO = cor.rgb; ALPHA = a; }"
		var cm := ShaderMaterial.new()
		cm.shader = nsh
		cm.set_shader_parameter("cor", cfg_n[0])
		cm.set_meta("base", cfg_n[0])
		nuvens_mats.append(cm)
	var r := RandomNumberGenerator.new(); r.seed = 777
	for i in 64:
		var grupo := Node3D.new()
		var camada_alta := i % 3 == 0
		grupo.position = Vector3(r.randf_range(-2600,2600), r.randf_range(300,430) if camada_alta else r.randf_range(185,285), r.randf_range(-2600,2600))
		var escala_g := r.randf_range(0.8,1.9) * (1.5 if camada_alta else 1.0)
		var bolhas := r.randi_range(4,7)
		for b in bolhas:
			var n := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = r.randf_range(20,52)*escala_g; s.height = s.radius*1.15
			s.radial_segments = 16; s.rings = 10
			n.mesh = s
			n.material_override = nuvens_mats[2] if b == 0 else (nuvens_mats[1] if b % 3 == 2 else nuvens_mats[0])
			n.position = Vector3((float(b)-float(bolhas)/2.0)*r.randf_range(22,40)*escala_g + r.randf_range(-10,10),
				(-7.0 if b == 0 else r.randf_range(-3,9))*escala_g, r.randf_range(-22,22)*escala_g)
			n.scale = Vector3(1.35,0.42,1.0)
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			grupo.add_child(n)
		grupo.set_meta("vel", r.randf_range(1.4,3.8))
		grupo.set_meta("idx", i)
		nuvens.add_child(grupo)
	_criar_aurora_e_estrelas()
	_criar_marcos_epicos()
	# chuva/neve/cinzas/folhas
	chuva = GPUParticles3D.new()
	chuva.amount = 900; chuva.lifetime = 1.5; chuva.local_coords = false
	chuva.visibility_aabb = AABB(Vector3(-90,-60,-90), Vector3(180,130,180))
	var ppm := ParticleProcessMaterial.new()
	ppm.direction = Vector3(0.12,-1,0); ppm.spread = 5.0; ppm.initial_velocity_min = 34; ppm.initial_velocity_max = 48
	ppm.gravity = Vector3.ZERO; ppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ppm.emission_box_extents = Vector3(75,4,75)
	ppm.angular_velocity_min = -160; ppm.angular_velocity_max = 160
	chuva.process_material = ppm
	var quad := QuadMesh.new(); quad.size = Vector2(0.06,0.75)
	var quad_mat_chuva := material_cor(Color(0.75,0.88,1),0,0.55).duplicate() as StandardMaterial3D
	quad_mat_chuva.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = quad_mat_chuva
	chuva.draw_pass_1 = quad
	chuva.emitting = false
	add_child(chuva)
	# indicador de mira
	indicador = MeshInstance3D.new()
	var cm2 := CylinderMesh.new(); cm2.top_radius = 1; cm2.bottom_radius = 1; cm2.height = 0.12; cm2.radial_segments = 40
	indicador.mesh = cm2; indicador.visible = false
	add_child(indicador)


func _cachoeira(pai: Node3D, pos: Vector3, alt: float, larg: float) -> void:
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled;\nuniform vec4 cor : source_color = vec4(0.55,0.85,1.0,0.55);\nfloat hash(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }\nfloat ruido(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y); }\nvoid fragment(){ float fluxo = ruido(vec2(UV.x*9.0, UV.y*3.0 + TIME*0.55)); float fluxo2 = ruido(vec2(UV.x*23.0+7.0, UV.y*6.0 + TIME*0.9)); float a = cor.a * smoothstep(0.0,0.25,UV.x) * smoothstep(1.0,0.75,UV.x) * (0.45+fluxo*0.4+fluxo2*0.35) * smoothstep(1.0,0.82,UV.y); ALBEDO = cor.rgb + fluxo2*0.35; ALPHA = a; }"
	var m := ShaderMaterial.new(); m.shader = sh
	for rot in [0.0, PI/2]:
		var q := MeshInstance3D.new(); var qm := QuadMesh.new()
		qm.size = Vector2(larg, alt); q.mesh = qm; q.material_override = m
		q.position = pos; q.rotation.y = rot
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(q)

func _ilha_flutuante(pai: Node3D, pos: Vector3, esc: float, com_castelo: bool) -> void:
	var ilha := Node3D.new(); ilha.position = pos; ilha.scale = Vector3.ONE*esc
	pai.add_child(ilha)
	cone(ilha, Vector3(0,-16,0), 30, 34, material("pedra", Color(0.85,0.82,0.78)), 18).rotation.x = PI
	cilindro(ilha, Vector3(0,1,0), 30, 3.5, material("grama", Color(0.8,1.05,0.75)))
	var r := RandomNumberGenerator.new(); r.seed = int(pos.x)
	for i in 9:
		var ang := r.randf()*TAU; var d := r.randf_range(10,25)
		_criar_arvore(ilha, Vector3(cos(ang)*d,2.6,sin(ang)*d), TERRITORIOS[0], r)
	if com_castelo:
		var cont: Dictionary = CONTINENTES[0]
		caixa(ilha, Vector3(0,12,-4), Vector3(26,20,20), material(cont.parede, Color(1.08,1.05,1.0)))
		for sx in [-1,1]:
			cilindro_taper(ilha, Vector3(sx*15,18,-4), 4.6, 5.6, 36, material(cont.parede), 16)
			cone(ilha, Vector3(sx*15,42,-4), 7.2, 13, material(cont.telhado, Color(1.1,1.05,1.0)), 16)
			caixa(ilha, Vector3(sx*15,24,1.4), Vector3(2.0,3.6,0.4), material_cor(Color(1,0.82,0.45),2.2))
		cone(ilha, Vector3(0,31,-4), 15, 17, material(cont.telhado, Color(1.1,1.05,1.0)), 4).rotation.y = PI/4
		for i in 5:
			caixa(ilha, Vector3(-9+i*4.5,13,6.2), Vector3(2.4,4.2,0.4), material_cor(Color(1,0.82,0.45),2.1))
	_cachoeira(ilha, Vector3(-24,-38,10), 78, 7)
	_cachoeira(ilha, Vector3(20,-34,-14), 70, 5.5)
	_cachoeira(ilha, Vector3(6,-40,24), 82, 6)

func _criar_marcos_epicos() -> void:
	marcos = Node3D.new(); add_child(marcos)
	# ilhas flutuantes com cachoeiras (Zephyrn + visiveis de longe)
	_ilha_flutuante(marcos, Vector3(2700,235,-4600), 2.6, true)
	_ilha_flutuante(marcos, Vector3(1850,300,-3850), 1.7, false)
	_ilha_flutuante(marcos, Vector3(3550,275,-5300), 1.9, false)
	_ilha_flutuante(marcos, Vector3(-5200,330,300), 1.55, true)
	# torre de cristal gigante com feixe de luz p/ o ceu (marco de Lunareth)
	var torre := Node3D.new(); torre.position = Vector3(-900,0,-3600); marcos.add_child(torre)
	cilindro_taper(torre, Vector3(0,95,0), 13, 30, 190, material("cristal", Color(0.72,0.85,1.15), 0.25, 0.55), 10)
	cone(torre, Vector3(0,225,0), 15, 75, material("cristal", Color(0.85,0.92,1.2), 0.2, 0.9), 10)
	esfera(torre, Vector3(0,268,0), 7.5, material_cor(Color(0.75,0.92,1),3.2))
	var feixe := cilindro(torre, Vector3(0,520,0), 3.2, 520, material_cor(Color(0.82,0.9,1),1.1,0.20))
	feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var feixe2 := cilindro(torre, Vector3(0,520,0), 7.5, 520, material_cor(Color(0.75,0.85,1),0.8,0.08))
	feixe2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var luz_t := OmniLight3D.new(); luz_t.light_color = Color(0.65,0.85,1)
	luz_t.light_energy = 2.2; luz_t.omni_range = 260; luz_t.position = Vector3(0,255,0)
	torre.add_child(luz_t)
	for i in 6:
		var ang := TAU*float(i)/6.0
		var cr := cone(torre, Vector3(cos(ang)*46,26,sin(ang)*46), 8, 52, material("cristal",Color(0.8,0.88,1.1),0.25,0.7), 7)
		cr.rotation.z = cos(ang)*0.28; cr.rotation.x = -sin(ang)*0.28
	# ruinas antigas com colunas perto da capital e no vale
	for cfg_ruina in [[Vector3(-4680,0,1500),1.0],[Vector3(-3750,0,1750),0.8],[Vector3(900,0,-2400),1.15]]:
		var ruina := Node3D.new(); ruina.position = cfg_ruina[0]
		ruina.position.y = altura_em(cfg_ruina[0].x, cfg_ruina[0].z)
		ruina.scale = Vector3.ONE * float(cfg_ruina[1]); marcos.add_child(ruina)
		var pedra_r := material("pedra", Color(1.05,1.0,0.92))
		caixa(ruina, Vector3(0,1.2,0), Vector3(46,2.4,30), pedra_r)
		for i in 6:
			var alt_c := 17.0 if i not in [2,5] else 8.5
			cilindro(ruina, Vector3(-19+i*7.6,2.4+alt_c/2,-11), 1.65, alt_c, pedra_r)
			cilindro(ruina, Vector3(-19+i*7.6,2.4+alt_c/2,11), 1.65, alt_c*0.82, pedra_r)
			caixa(ruina, Vector3(-19+i*7.6,2.4+alt_c+0.8,-11), Vector3(4.2,1.6,4.2), pedra_r)
		caixa(ruina, Vector3(-8,21.6,-11), Vector3(30,2.2,4.6), pedra_r)
		for i in 7:
			var ped := esfera(ruina, Vector3(-20+i*6.5,1.0,16+((i*37)%9)), 1.6, pedra_r, Vector3(1.2,0.65,1))
			ped.rotation.y = i*0.7
	# rios de energia azul brilhante cortando o vale da capital
	for cfg_rio in [[Vector3(-4920,0,420),0.5],[Vector3(-3550,0,1380),-0.7]]:
		var rio := Node3D.new(); rio.position = cfg_rio[0]; rio.rotation.y = float(cfg_rio[1])
		marcos.add_child(rio)
		for i in 26:
			var x := -260.0 + i*20.0
			var z := sin(i*0.55)*26.0
			var wx: float = cfg_rio[0].x + x*cos(float(cfg_rio[1])) - z*sin(float(cfg_rio[1]))
			var wz: float = cfg_rio[0].z + x*sin(float(cfg_rio[1])) + z*cos(float(cfg_rio[1]))
			var seg := caixa(rio, Vector3(x, altura_em(wx,wz)-cfg_rio[0].y+0.55, z), Vector3(23,0.35,3.6), material("agua", Color(0.45,0.72,0.92), 0.12, 0.25))
			seg.rotation.y = -cos(i*0.55)*0.5
			seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ilha_flutuante(marcos, Vector3(-3650,360,1750), 1.25, false)
	_ilha_flutuante(marcos, Vector3(1050,390,-5450), 1.45, true)
	_ilha_flutuante(marcos, Vector3(5850,350,1850), 1.3, false)
	# cristais flutuantes ao redor da capital e de Zephyrn
	var r_marcos := RandomNumberGenerator.new(); r_marcos.seed = 31415
	for centro_cristal in [Vector3(-4200,0,900), Vector3(2700,95,-4600), Vector3(200,0,-5200)]:
		for i in 7:
			var ang_cc := TAU*float(i)/7.0 + r_marcos.randf_range(-0.2,0.2)
			var cristal_m := Node3D.new()
			cristal_m.position = centro_cristal + Vector3(cos(ang_cc)*r_marcos.randf_range(190,330), r_marcos.randf_range(85,175), sin(ang_cc)*r_marcos.randf_range(190,330))
			marcos.add_child(cristal_m)
			cone(cristal_m, Vector3.ZERO, 4.2, 19, material("cristal",Color(0.78,0.88,1.12),0.2,1.35), 7)
			cone(cristal_m, Vector3(0,-11,0), 3.0, 11, material("cristal",Color(0.68,0.80,1.05),0.2,1.1), 7).rotation.x = PI
			cristal_m.set_meta("tipo_vida", "cristal")
			cristal_m.set_meta("centro_vida", cristal_m.position)
			cristal_m.set_meta("raio_vida", 0.0)
			cristal_m.set_meta("vel_vida", 0.4)
			cristal_m.set_meta("fase_vida", r_marcos.randf()*TAU)
			cristal_m.set_meta("cristal_flutuante", true)
			vida_movel.append(cristal_m)
	# duas luas no ceu
	luas = Node3D.new(); add_child(luas)
	var lua1 := esfera(luas, Vector3(-1500,1250,-2600), 105, material_cor(Color(0.92,0.95,1),0.85))
	lua1.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var lua2 := esfera(luas, Vector3(-1180,1420,-2700), 58, material_cor(Color(0.85,0.9,1),0.7))
	lua2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# dragao voando em circulo sobre o vale
	dragao = Node3D.new(); marcos.add_child(dragao)
	var cor_drag := material_cor(Color(0.32,0.20,0.16))
	var corpo_d := esfera(dragao, Vector3.ZERO, 2.6, cor_drag, Vector3(0.85,0.8,2.6))
	corpo_d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pescoco := cilindro_taper(dragao, Vector3(0,1.6,7.5), 0.85, 1.35, 6.5, cor_drag, 10)
	pescoco.rotation.x = 0.95
	caixa(dragao, Vector3(0,3.4,10.6), Vector3(1.9,1.5,3.6), cor_drag)
	for sx in [-1,1]:
		esfera(dragao, Vector3(sx*0.72,3.85,11.9), 0.30, material_cor(Color(1,0.45,0.2),3.0))
		var chifre_d := cone(dragao, Vector3(sx*0.8,4.6,9.6), 0.34, 2.6, material_cor(Color(0.92,0.87,0.74)), 8)
		chifre_d.rotation.x = -0.8; chifre_d.rotation.z = sx*0.35
		var asa_d := caixa(dragao, Vector3(sx*9.5,2.2,-0.5), Vector3(17,0.22,6.5), material_cor(Color(0.42,0.24,0.18),0.25,0.94))
		asa_d.rotation.z = sx*0.30; asa_d.rotation.y = -sx*0.22
		asa_d.set_meta("asa_dragao", sx)
		asa_d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cauda_d := cilindro_taper(dragao, Vector3(0,0.4,-9.5), 0.25, 1.15, 9.5, cor_drag, 10)
	cauda_d.rotation.x = PI/2 - 0.18
	cone(dragao, Vector3(0,1.5,-14.6), 1.15, 3.2, cor_drag, 6).rotation.x = PI/2
	for i in 7:
		cone(dragao, Vector3(0,2.3,-5.5+i*1.7), 0.42, 1.7, material_cor(Color(0.9,0.84,0.7)), 6)
	dragao.scale = Vector3.ONE * 2.1

func _criar_aurora_e_estrelas() -> void:
	# aurora boreal: cortinas aditivas onduladas (shader com TIME), visivel no norte ao entardecer/noite
	aurora = Node3D.new(); add_child(aurora)
	var cores_aurora := [Color(0.25,1,0.55), Color(0.2,0.85,0.95), Color(0.62,0.4,1)]
	for i in 3:
		var sh := Shader.new()
		sh.code = "shader_type spatial;\nrender_mode unshaded, blend_add, depth_draw_never, cull_disabled;\nuniform vec4 cor : source_color = vec4(0.25,1.0,0.55,1.0);\nuniform float forca = 0.0;\nuniform float fase = 0.0;\nvoid vertex(){ VERTEX.z += sin(UV.x*9.0 + TIME*0.35 + fase)*46.0; VERTEX.y += sin(UV.x*5.0 - TIME*0.22 + fase)*20.0; }\nvoid fragment(){ float raios = 0.55 + 0.45*sin(UV.x*160.0 + sin(UV.x*23.0+TIME*0.4+fase)*3.0); float vert = pow(1.0-UV.y, 1.6) * smoothstep(0.0,0.16,1.0-UV.y); float borda = smoothstep(0.0,0.14,UV.x)*smoothstep(1.0,0.86,UV.x); float a = vert*borda*raios*forca; ALBEDO = cor.rgb; ALPHA = a; EMISSION = cor.rgb*a*1.6; }"
		var m := ShaderMaterial.new(); m.shader = sh
		m.set_shader_parameter("cor", cores_aurora[i])
		m.set_shader_parameter("fase", float(i)*2.1)
		m.set_shader_parameter("forca", 0.0)
		var mi := MeshInstance3D.new()
		var pm := PlaneMesh.new(); pm.size = Vector2(3400, 420 + i*130)
		pm.subdivide_width = 64; pm.subdivide_depth = 1
		pm.orientation = PlaneMesh.FACE_Z
		mi.mesh = pm; mi.material_override = m
		mi.position = Vector3(0, 330 + i*95, -i*260)
		mi.rotation.x = -0.22 - i*0.08
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		aurora.add_child(mi)
	aurora.visible = false
	# estrelas: multimesh de esferinhas emissivas que acompanha o jogador
	estrelas = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var esfera_star := SphereMesh.new(); esfera_star.radius = 1.6; esfera_star.height = 3.2
	esfera_star.radial_segments = 6; esfera_star.rings = 4
	esfera_star.material = material_cor(Color(1,0.98,0.92), 2.4)
	mm.mesh = esfera_star
	var r := RandomNumberGenerator.new(); r.seed = 4242
	mm.instance_count = 420
	for i in 420:
		var ang := r.randf()*TAU
		var elev := r.randf_range(0.12,1.35)
		var pos := Vector3(cos(ang)*cos(elev), sin(elev), sin(ang)*cos(elev)) * 1750.0
		var esc := r.randf_range(0.5,1.7)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE*esc), pos))
	estrelas.multimesh = mm
	estrelas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	estrelas.visible = false
	add_child(estrelas)

func caixa(pai: Node, pos: Vector3, tam: Vector3, mat: Material, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new(); b.size = tam; mi.mesh = b; mi.material_override = mat
	mi.position = pos; mi.rotation.y = rot_y; pai.add_child(mi)
	return mi

func esfera(pai: Node, pos: Vector3, raio: float, mat: Material, escala := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new(); s.radius = raio; s.height = raio*2; s.radial_segments = [10,14,20,28][int(gfx.personagens)]; s.rings = [7,10,14,18][int(gfx.personagens)]
	mi.mesh = s; mi.material_override = mat; mi.position = pos; mi.scale = escala; pai.add_child(mi)
	return mi

func cilindro(pai: Node, pos: Vector3, raio: float, altura: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new(); c.top_radius = raio; c.bottom_radius = raio; c.height = altura; c.radial_segments = 16
	mi.mesh = c; mi.material_override = mat; mi.position = pos; pai.add_child(mi)
	return mi

func cilindro_taper(pai: Node, pos: Vector3, r_topo: float, r_base: float, altura: float, mat: Material, seg := 14) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new(); c.top_radius = r_topo; c.bottom_radius = r_base; c.height = altura; c.radial_segments = seg
	mi.mesh = c; mi.material_override = mat; mi.position = pos; pai.add_child(mi)
	return mi

func cone(pai: Node, pos: Vector3, raio: float, altura: float, mat: Material, seg := 14) -> MeshInstance3D:
	return cilindro_taper(pai, pos, 0.03, raio, altura, mat, seg)

func toro(pai: Node, pos: Vector3, r_interno: float, r_externo: float, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = r_interno; tm.outer_radius = r_externo
	tm.rings = 28; tm.ring_segments = 10
	mi.mesh = tm; mi.material_override = mat; mi.position = pos; pai.add_child(mi)
	return mi

func colisao_caixa(pai: Node, pos: Vector3, tam: Vector3) -> void:
	var sb := StaticBody3D.new(); sb.position = pos
	var cs := CollisionShape3D.new(); var sh := BoxShape3D.new(); sh.size = tam; cs.shape = sh
	sb.add_child(cs); pai.add_child(sb)

# ---------- jogador ----------
func _criar_jogador() -> void:
	player = CharacterBody3D.new()
	player.floor_snap_length = 1.2
	var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.55; cap.height = 2.1
	cs.shape = cap; cs.position.y = 1.05; player.add_child(cs)
	corpo = Node3D.new(); corpo.scale = Vector3.ONE*1.34; player.add_child(corpo)
	camera_rig = Node3D.new(); add_child(camera_rig)
	camera = Camera3D.new(); camera.fov = 56; camera.far = 2600; camera.near = 0.12
	camera_rig.add_child(camera)
	add_child(player)
	_montar_corpo()

func _montar_humanoide(pai: Node3D, cor: Color, cor2: Color, arma_tipo: String, detalhe: bool) -> Dictionary:
	# humanoide articulado: quadril, torso, cabeca com cabelo/rosto, bracos e
	# pernas em 2 segmentos com pivos nas juntas, capa e arma detalhada
	var refs := {}
	var pele := material_cor(Color(0.86,0.64,0.48))
	pele.roughness = 0.62
	var roupa := material_cor(cor.darkened(0.42).lerp(Color(0.23,0.20,0.20),0.28))
	roupa.roughness = 0.94
	var roupa_clara := material_cor(cor.darkened(0.16).lerp(Color(0.42,0.38,0.36),0.22))
	roupa_clara.roughness = 0.88
	var metal := material_cor(Color(0.52,0.55,0.62))
	metal.metallic = 0.86; metal.roughness = 0.34; metal.metallic_specular = 0.9
	var couro := material_cor(Color(0.34,0.22,0.13))
	var escuro := material_cor(Color(0.20,0.19,0.27))
	# pernas (pivo no quadril y=1.02, joelho no meio)
	for lado in [-1,1]:
		var perna := Node3D.new(); perna.position = Vector3(lado*0.21,1.02,0); pai.add_child(perna)
		caixa(perna, Vector3(0,-0.26,0), Vector3(0.30,0.56,0.34), escuro)
		esfera(perna, Vector3(0,-0.52,0.03), 0.17, metal, Vector3(1,0.8,1))
		var canela := Node3D.new(); canela.position = Vector3(0,-0.52,0); perna.add_child(canela)
		caixa(canela, Vector3(0,-0.24,0), Vector3(0.26,0.50,0.30), roupa)
		caixa(canela, Vector3(0,-0.47,0.09), Vector3(0.30,0.16,0.52), couro) # bota
		caixa(canela, Vector3(0,-0.40,0.30), Vector3(0.30,0.10,0.10), metal)
		refs["perna_dir" if lado > 0 else "perna_esq"] = perna
		refs["canela_dir" if lado > 0 else "canela_esq"] = canela
	# quadril + cinto + fivela + saia de armadura
	caixa(pai, Vector3(0,1.10,0), Vector3(0.66,0.30,0.44), escuro)
	caixa(pai, Vector3(0,1.24,0), Vector3(0.72,0.16,0.50), couro)
	caixa(pai, Vector3(0,1.24,0.27), Vector3(0.20,0.14,0.05), material_cor(Color(1,0.8,0.35),0.8))
	for lado in [-1,1]:
		var saia := caixa(pai, Vector3(lado*0.34,0.92,0), Vector3(0.30,0.42,0.46), roupa)
		saia.rotation.z = lado*0.14
	# torso: abdomen + peitoral afilado + detalhe central brilhante da classe
	caixa(pai, Vector3(0,1.44,0), Vector3(0.60,0.34,0.40), roupa)
	caixa(pai, Vector3(0,1.78,0), Vector3(0.80,0.52,0.48), roupa_clara)
	caixa(pai, Vector3(0,1.82,0.25), Vector3(0.64,0.44,0.09), metal)
	caixa(pai, Vector3(0,1.66,0.28), Vector3(0.50,0.10,0.06), metal)
	esfera(pai, Vector3(0,1.90,0.31), 0.11, material_cor(cor2,2.2))
	caixa(pai, Vector3(0,2.02,0), Vector3(0.56,0.14,0.40), couro) # gola
	# capa em 2 segmentos (balanca ao andar)
	var capa := Node3D.new(); capa.position = Vector3(0,2.02,-0.26); pai.add_child(capa)
	var capa_mat := material_cor(cor.darkened(0.48))
	caixa(capa, Vector3(0,-0.42,-0.05), Vector3(0.78,0.88,0.07), capa_mat)
	var capa_baixo := Node3D.new(); capa_baixo.position = Vector3(0,-0.86,-0.05); capa.add_child(capa_baixo)
	caixa(capa_baixo, Vector3(0,-0.38,-0.03), Vector3(0.86,0.80,0.06), capa_mat)
	caixa(capa, Vector3(0,-0.06,0.02), Vector3(0.82,0.12,0.10), material_cor(cor2.darkened(0.15),0.5))
	refs["capa"] = capa; refs["capa_baixo"] = capa_baixo
	# bracos (pivo no ombro y=1.96, cotovelo no meio) + ombreiras
	for lado in [-1,1]:
		var braco := Node3D.new(); braco.position = Vector3(lado*0.50,1.96,0); pai.add_child(braco)
		esfera(braco, Vector3(lado*0.06,0.05,0), 0.27, metal, Vector3(1.05,0.78,1.05))
		esfera(braco, Vector3(lado*0.06,0.16,0), 0.17, material_cor(cor2,0.9), Vector3(1,0.6,1))
		caixa(braco, Vector3(0,-0.27,0), Vector3(0.27,0.52,0.30), roupa)
		var ante := Node3D.new(); ante.position = Vector3(0,-0.54,0); braco.add_child(ante)
		caixa(ante, Vector3(0,-0.23,0), Vector3(0.24,0.48,0.27), metal)
		esfera(ante, Vector3(0,-0.52,0), 0.15, pele)
		braco.rotation.z = lado*0.10
		refs["braco_dir" if lado > 0 else "braco_esq"] = braco
		refs["ante_dir" if lado > 0 else "ante_esq"] = ante
	# cabeca: rosto, cabelo em camadas, olhos, nariz, faixa da classe
	var cabeca := Node3D.new(); cabeca.position = Vector3(0,2.14,0); pai.add_child(cabeca)
	cilindro_taper(cabeca, Vector3(0,0.02,0), 0.13, 0.15, 0.22, pele, 10)
	esfera(cabeca, Vector3(0,0.34,0), 0.335, pele, Vector3(0.92,1.04,0.96))
	esfera(cabeca, Vector3(0,0.26,0.24), 0.20, pele, Vector3(0.95,0.8,0.75)) # queixo/bochechas
	var cabelo := material_cor(cor.darkened(0.55).lerp(Color(0.16,0.12,0.14),0.55))
	esfera(cabeca, Vector3(0,0.50,-0.05), 0.36, cabelo, Vector3(0.98,0.82,1.0))
	caixa(cabeca, Vector3(0,0.16,-0.27), Vector3(0.56,0.62,0.16), cabelo) # cabelo atras
	for lado in [-1,1]:
		caixa(cabeca, Vector3(lado*0.31,0.28,-0.02), Vector3(0.13,0.5,0.34), cabelo)
		esfera(cabeca, Vector3(lado*0.12,0.36,0.30), 0.045, material_cor(Color(0.10,0.08,0.14),0.4))
		caixa(cabeca, Vector3(lado*0.12,0.45,0.31), Vector3(0.13,0.035,0.03), cabelo)
	esfera(cabeca, Vector3(0,0.27,0.34), 0.05, pele)
	caixa(cabeca, Vector3(0,0.15,0.30), Vector3(0.14,0.03,0.03), material_cor(Color(0.62,0.36,0.32)))
	var faixa := toro(cabeca, Vector3(0,0.52,0), 0.30, 0.375, material_cor(cor,0.7))
	faixa.rotation.x = -0.16
	esfera(cabeca, Vector3(0,0.56,0.34), 0.07, material_cor(cor2,2.0))
	refs["cabeca"] = cabeca
	# arma detalhada por classe na mao direita (e segunda lamina p/ Duelista)
	var mao_dir: Node3D = refs["ante_dir"]
	refs["arma"] = _montar_arma(mao_dir, arma_tipo, cor, cor2)
	if arma_tipo == "Lâminas":
		_montar_arma(refs["ante_esq"], arma_tipo, cor, cor2)
	elif arma_tipo == "Espada":
		# escudo no braco esquerdo
		var esc := cilindro_taper(refs["ante_esq"], Vector3(-0.24,-0.30,0.05), 0.52, 0.52, 0.10, metal, 20)
		esc.rotation.z = PI/2
		esfera(refs["ante_esq"], Vector3(-0.32,-0.30,0.05), 0.18, material_cor(cor,1.2), Vector3(0.6,1,1))
	return refs

func _montar_arma(mao: Node3D, tipo: String, cor: Color, cor2: Color) -> MeshInstance3D:
	var grupo := Node3D.new(); grupo.position = Vector3(0,-0.55,0.05); mao.add_child(grupo)
	var metal := material_cor(Color(0.78,0.81,0.87)); metal.metallic = 0.92; metal.roughness = 0.20; metal.metallic_specular = 1.0
	var brilho := material_cor(cor2, 2.0)
	var couro := material_cor(Color(0.30,0.20,0.12))
	var principal: MeshInstance3D
	match tipo:
		"Arco":
			var arco := toro(grupo, Vector3(0,0.15,0.28), 0.78, 0.88, material_cor(Color(0.45,0.30,0.16)))
			arco.rotation.z = PI/2
			caixa(grupo, Vector3(0,0.15,-0.55), Vector3(0.025,1.72,0.025), material_cor(Color(0.92,0.92,0.88)))
			var flecha := cilindro_taper(grupo, Vector3(0,0.15,0.30), 0.02, 0.02, 1.5, couro, 6)
			flecha.rotation.x = PI/2
			cone(grupo, Vector3(0,0.15,1.08), 0.07, 0.22, brilho, 8).rotation.x = PI/2
			principal = arco
		"Cajado":
			var haste := cilindro_taper(grupo, Vector3(0,0.55,0.1), 0.045, 0.06, 2.3, couro, 10)
			haste.rotation.x = 0.18
			esfera(grupo, Vector3(0,1.82,0.31), 0.24, brilho)
			var anel := toro(grupo, Vector3(0,1.82,0.31), 0.30, 0.36, metal)
			anel.rotation.x = 0.5
			for i in 3:
				var papel := caixa(grupo, Vector3(-0.16+i*0.16,1.28,0.24), Vector3(0.13,0.42,0.02),
					material_cor(Color(0.98,0.94,0.82),0.5))
				papel.rotation.z = -0.18+i*0.18
			principal = haste
		_: # Espada / Laminas: lamina afilada com fio brilhante, guarda e pomo
			var lam := 1.55 if tipo == "Espada" else 1.25
			cilindro_taper(grupo, Vector3(0,0.02,0), 0.055, 0.065, 0.42, couro, 8)
			esfera(grupo, Vector3(0,-0.26,0), 0.10, brilho)
			caixa(grupo, Vector3(0,0.26,0), Vector3(0.52,0.09,0.14), metal)
			esfera(grupo, Vector3(-0.28,0.26,0), 0.07, brilho)
			esfera(grupo, Vector3(0.28,0.26,0), 0.07, brilho)
			var lamina := caixa(grupo, Vector3(0,0.30+lam/2,0), Vector3(0.13,lam,0.045), metal)
			caixa(grupo, Vector3(0,0.30+lam/2,0.035), Vector3(0.045,lam*0.94,0.02), brilho)
			var ponta := cone(grupo, Vector3(0,0.30+lam+0.14,0), 0.085, 0.30, metal, 4)
			ponta.scale.z = 0.4; ponta.rotation.y = PI/4
			grupo.rotation.x = 0.55
			principal = lamina
	return principal

func _tingir_modelo(inst: Node, cor: Color) -> void:
	for filho in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := filho as MeshInstance3D
		if mi.mesh == null: continue
		for si in mi.mesh.get_surface_count():
			var mat = mi.get_surface_override_material(si)
			if mat == null: mat = mi.mesh.surface_get_material(si)
			if mat is StandardMaterial3D:
				var dup := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				var nome_mat := dup.resource_name.to_lower()
				if nome_mat.contains("red") or nome_mat.contains("detail"):
					dup.albedo_color = cor.darkened(0.35)
				elif nome_mat.contains("armor") and not nome_mat.contains("dark"):
					dup.albedo_color = dup.albedo_color.lerp(cor, 0.10)
				dup.metallic = maxf(dup.metallic, 0.35) if nome_mat.contains("armor") else dup.metallic
				dup.roughness = clampf(dup.roughness, 0.32, 0.92)
				mi.set_surface_override_material(si, dup)

func _montar_corpo() -> void:
	for f in corpo.get_children(): f.queue_free()
	var dados: Dictionary = CLASSES[classe_atual]
	var cor: Color = dados.cor; var cor2: Color = dados.cor2
	anim_jogador = null; anim_atual = ""
	if modelos.has("cavaleiro"):
		# personagem real CC0 (Quaternius, rigado e animado)
		var inst: Node3D = (modelos["cavaleiro"] as PackedScene).instantiate()
		inst.scale = Vector3.ONE * 0.98
		inst.rotation.y = PI
		corpo.add_child(inst)
		_tingir_modelo(inst, cor)
		var aps := inst.find_children("*", "AnimationPlayer", true, false)
		if not aps.is_empty():
			anim_jogador = aps[0] as AnimationPlayer
			for nome_anim in anim_jogador.get_animation_list():
				var anim := anim_jogador.get_animation(nome_anim)
				if nome_anim in ["Idle","Walk","Run"]: anim.loop_mode = Animation.LOOP_LINEAR
			anim_jogador.play("Idle"); anim_atual = "Idle"
		# capa da classe + arma magica brilhante + escudo (clima da referencia)
		var capa := caixa(corpo, Vector3(0,1.85,-0.52), Vector3(1.25,2.5,0.10), material_cor(cor.darkened(0.25),0.35))
		capa.rotation.x = 0.16
		caixa(corpo, Vector3(0,3.02,-0.30), Vector3(1.05,0.34,0.5), material_cor(cor,0.7))
		var lamina := caixa(corpo, Vector3(0.95,1.55,0.55), Vector3(0.07,2.3,0.20), material_cor(Color(0.62,0.66,0.72),0.12))
		lamina.rotation.z = 0.5; lamina.rotation.x = -0.35
		caixa(corpo, Vector3(0.55,0.62,0.28), Vector3(0.62,0.14,0.16), material_cor(Color(1,0.82,0.42),1.4)).rotation.z = 0.5
		var escudo := cilindro(corpo, Vector3(-0.88,1.95,0.30), 0.62, 0.14, material("madeira_escura", Color(0.9,0.85,0.8)))
		escudo.rotation.x = PI/2; escudo.rotation.y = 0.35
		esfera(corpo, Vector3(-0.88,1.95,0.42), 0.22, material_cor(Color(0.75,0.72,0.66),0.25), Vector3(1,1,0.4))
		var luz_classe := OmniLight3D.new(); luz_classe.light_color = Color(1,0.82,0.55)
		luz_classe.light_energy = 0.35; luz_classe.omni_range = 7.5
		luz_classe.position = Vector3(0,2.2,0.6); corpo.add_child(luz_classe)
		# referencias dummy p/ sistemas antigos nao quebrarem
		braco_dir = Node3D.new(); corpo.add_child(braco_dir)
		braco_esq = Node3D.new(); corpo.add_child(braco_esq)
		antebraco_dir = Node3D.new(); corpo.add_child(antebraco_dir)
		antebraco_esq = Node3D.new(); corpo.add_child(antebraco_esq)
		perna_dir = null; perna_esq = null; canela_dir = null; canela_esq = null
		cabeca_node = null; capa_node = null; arma_mesh = null
	else:
		var refs := _montar_humanoide(corpo, cor, cor2, dados.arma, true)
		braco_dir = refs["braco_dir"]; braco_esq = refs["braco_esq"]
		antebraco_dir = refs["ante_dir"]; antebraco_esq = refs["ante_esq"]
		perna_dir = refs["perna_dir"]; perna_esq = refs["perna_esq"]
		canela_dir = refs["canela_dir"]; canela_esq = refs["canela_esq"]
		cabeca_node = refs["cabeca"]; capa_node = refs["capa"]
		arma_mesh = refs["arma"]
	var luz := OmniLight3D.new(); luz.light_color = cor; luz.light_energy = 0.45; luz.omni_range = 7
	luz.position = Vector3(0,2.3,0.4); corpo.add_child(luz)
	var nome := Label3D.new(); nome.text = "Paulo  Nv " + str(nivel); nome.font_size = 44
	nome.position = Vector3(0,3.25,0); nome.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nome.modulate = Color.WHITE; nome.outline_size = 9
	corpo.add_child(nome)

func _aplicar_classe(c: String, curar := true) -> void:
	classe_atual = c
	hp_max = CLASSES[c].hp + (nivel-1)*12.0
	if curar: hp = hp_max
	_montar_corpo()
	_atualizar_hud()

func _teleportar(pos: Vector3, forcar_chunk := false) -> void:
	pos.y = altura_em(pos.x,pos.z) + 1.2
	player.global_position = pos
	player.velocity = Vector3.ZERO
	cam_pos_suave = Vector3.ZERO
	chunk_atual = Vector2i(99999,99999)
	if forcar_chunk: _atualizar_chunks(true)
	var t := territorio_em(Vector2(pos.x,pos.z))
	_banner(t.nome + "  •  Nível " + t.nivel)

# ---------- mundo em chunks ----------
func _atualizar_chunks(forcar := false) -> void:
	if player == null: return
	var centro := Vector2i(floori(player.global_position.x/CHUNK), floori(player.global_position.z/CHUNK))
	if centro == chunk_atual and not forcar: return
	chunk_atual = centro
	var raio: int = [1,2,3,4][int(gfx.visao)]
	var desejados := {}
	for dx in range(-raio,raio+1):
		for dz in range(-raio,raio+1):
			var k := centro + Vector2i(dx,dz); desejados[k] = true
			if not chunks.has(k): chunks[k] = _criar_chunk(k)
	for k in chunks.keys():
		if not desejados.has(k):
			chunks[k].queue_free(); chunks.erase(k)
	_atualizar_construcoes()

func _cor_vertice_terreno(x: float, z: float, h: float, t: Dictionary) -> Color:
	# variacao rica por vertice: manchas grandes, detalhe fino, encosta rochosa,
	# praia dourada, fundo raso e caminhos de terra saindo das cidades
	var mancha := 0.5 + 0.5*sin(x*0.016+sin(z*0.011)*2.4)*cos(z*0.014+sin(x*0.009)*2.0)
	var fino := 0.5 + 0.5*sin(x*0.23)*sin(z*0.19+1.3)
	var v := 0.86 + mancha*0.24 + fino*0.07
	var cor := Color(v, v, v)
	match t.chao:
		"grama":
			cor = Color(v*0.92, v*1.04, v*0.86).lerp(Color(v*1.08, v*1.02, v*0.62), mancha*0.45)
		"folhas_ambar":
			cor = Color(v*1.06, v*0.94, v*0.78).lerp(Color(v*0.9, v*0.72, v*0.55), fino*0.4)
		"areia":
			cor = Color(v*1.05, v*1.0, v*0.90).lerp(Color(v*0.98, v*0.88, v*0.70), mancha*0.55)
		"neve":
			cor = Color(v*0.96, v*0.99, v*1.05).lerp(Color(v*0.82, v*0.90, v*1.08), mancha*0.5)
		"lama":
			cor = Color(v*0.95, v*1.0, v*0.85).lerp(Color(v*0.7, v*0.78, v*0.6), fino*0.5)
		"obsidiana":
			cor = Color(v*0.95, v*0.88, v*1.05).lerp(Color(v*1.25, v*0.75, v*0.6), pow(mancha,3.0)*0.5)
		"cristal":
			cor = Color(v*0.98, v*0.94, v*1.08).lerp(Color(v*1.1, v*0.9, v*1.15), fino*0.45)
	# encosta: rocha acinzentada conforme a inclinacao
	var inclin := clampf((absf(altura_em(x+5,z)-altura_em(x-5,z)) + absf(altura_em(x,z+5)-altura_em(x,z-5))) / 14.0, 0.0, 1.0)
	if inclin > 0.35 and t.chao != "areia":
		cor = cor.lerp(Color(0.62,0.60,0.60), (inclin-0.35)*0.9)
	# praia e fundo raso: areia dourada molhada perto da agua
	if h < 2.0:
		var praia := clampf((2.0-h)/3.5, 0.0, 1.0)
		cor = cor.lerp(Color(1.12,0.94,0.64), praia*0.85)
	if h < -1.5:
		cor = cor.lerp(Color(0.45,0.62,0.60), clampf((-1.5-h)/7.0,0.0,0.8))
	if h > 36.0:
		cor = cor.lerp(Color(1.04,1.05,1.10), clampf((h-36.0)/26.0,0.0,0.85))
	# caminhos de terra: raios saindo do centro das cidades + anel da praca
	var mascara_caminho := 0.0
	var pp := Vector2(x,z)
	for c in CIDADES:
		var d: float = pp.distance_to(c.pos)
		if d < 185.0 and h > 1.5:
			var ang := atan2(pp.y-c.pos.y, pp.x-c.pos.x)
			var raio_path := pow(absf(sin(ang*4.0)), 14.0)
			var mascara := raio_path * smoothstep(185.0, 70.0, d) * smoothstep(34.0, 52.0, d)
			var anel := smoothstep(9.0, 2.0, absf(d-52.0)) * 0.7
			mascara_caminho = maxf(mascara_caminho, clampf(mascara+anel,0.0,1.0))
			cor = cor.lerp(Color(1.05,0.82,0.58), clampf(mascara+anel,0.0,0.85))
	cor.a = mascara_caminho
	return cor


var terreno_mats := {}
func _material_terreno(t: Dictionary) -> ShaderMaterial:
	# Terreno PBR com mistura (splat) em shader: textura do territorio +
	# rocha nas encostas + areia na praia + terra nos caminhos, com normal
	# maps, roughness e detalhe em duas escalas p/ nao repetir.
	if terreno_mats.has(t.nome): return terreno_mats[t.nome]
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D tex_base : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_base_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_rocha : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_rocha_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_areia : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_terra : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_alt : filter_linear_mipmap, repeat_enable;
uniform float brilho = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform float escala = 0.12;
varying vec3 wp;
varying vec3 wn;
varying vec4 vcor;
float hash(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float ruido(vec2 p){ vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hash(i),hash(i+vec2(1,0)),f.x), mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x), f.y); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; wn = normalize((MODEL_MATRIX * vec4(NORMAL,0.0)).xyz); vcor = COLOR; }
void fragment(){
	vec2 uv = wp.xz * escala;
	vec3 vista = normalize(VIEW);
	float alt_m = texture(tex_alt, uv).r;
	uv += vista.xz * (alt_m - 0.5) * 0.035;
	vec2 uv2 = wp.xz * escala * 0.173 + 37.7;
	float macro = ruido(wp.xz*0.008) * 0.6 + ruido(wp.xz*0.035) * 0.4;
	vec3 base = texture(tex_base, uv).rgb * mix(0.88, 1.10, macro);
	float detalhe = dot(texture(tex_base, uv2).rgb, vec3(0.333));
	base *= mix(0.86, 1.16, detalhe);
	vec3 fino = texture(tex_base, wp.xz * escala * 6.5).rgb;
	base = mix(base, base * (0.72 + fino * 0.75), 0.55);
	vec3 rocha = texture(tex_rocha, uv*1.35).rgb;
	vec3 areia = texture(tex_areia, uv*1.2).rgb;
	vec3 terra = texture(tex_terra, uv*1.15).rgb;
	float inclin = clamp(1.0 - wn.y, 0.0, 1.0);
	float m_rocha = smoothstep(0.10, 0.34, inclin + (macro-0.5)*0.10);
	float m_areia = smoothstep(2.4, 0.4, wp.y) * (1.0 - m_rocha);
	float m_terra = clamp(vcor.a, 0.0, 1.0) * (1.0 - m_rocha);
	vec3 col = base;
	col = mix(col, areia, m_areia*0.92);
	col = mix(col, terra, m_terra*0.88);
	col = mix(col, rocha, m_rocha);
	col *= tint.rgb * mix(vec3(1.0), vcor.rgb, 0.30);
	vec3 n_base = texture(tex_base_nor, uv).rgb * 2.0 - 1.0;
	vec3 n_rocha = texture(tex_rocha_nor, uv*1.35).rgb * 2.0 - 1.0;
	vec3 n_tan = normalize(mix(n_base, n_rocha, m_rocha));
	NORMAL_MAP = n_tan * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.25;
	float cintila = step(0.997, hash(floor(wp.xz*14.0))) * brilho;
	col += vec3(cintila * 0.9);
	ALBEDO = col;
	ROUGHNESS = mix(0.96, 0.82, m_rocha);
	SPECULAR = 0.32;
}
"""
	var m := ShaderMaterial.new(); m.shader = sh
	var nome_base: String = t.chao
	m.set_shader_parameter("tex_base", tex.get(nome_base, tex.get("grama")))
	m.set_shader_parameter("tex_base_nor", tex_nor.get(nome_base, tex_nor.get("grama")))
	m.set_shader_parameter("tex_rocha", tex.get("pedra", tex.get("grama")))
	m.set_shader_parameter("tex_rocha_nor", tex_nor.get("pedra", tex_nor.get("grama")))
	m.set_shader_parameter("tex_areia", tex.get("areia", tex.get("grama")))
	m.set_shader_parameter("tex_terra", tex.get("terra", tex.get("grama")))
	var tint := Color(1.02,1.0,0.98)
	match nome_base:
		"neve": tint = Color(1.28,1.38,1.58)
		"areia": tint = Color(1.05,0.99,0.88)
		"obsidiana": tint = Color(1.22,1.04,1.34)
		"grama": tint = Color(0.56,0.94,0.46)
		"cristal": tint = Color(1.12,1.02,1.36)
		"folhas_ambar": tint = Color(1.18,0.82,0.52)
		"lama": tint = Color(0.72,0.92,0.62)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("tex_alt", tex_alt.get(nome_base, tex_alt.get("grama", tex.get("grama"))))
	m.set_shader_parameter("brilho", 1.0 if nome_base in ["neve","areia","cristal"] else 0.0)
	terreno_mats[t.nome] = m
	return m

func _criar_chunk(k: Vector2i) -> Node3D:
	var raiz := Node3D.new()
	var origem := Vector2(k.x*CHUNK, k.y*CHUNK)
	var centro_p := origem + Vector2(CHUNK/2,CHUNK/2)
	var t := territorio_em(centro_p)
	var n := 25
	var verts := PackedVector3Array(); var normais := PackedVector3Array()
	var uvs := PackedVector2Array(); var cores := PackedColorArray(); var idx := PackedInt32Array()
	var alturas := PackedFloat32Array()
	for iz in n:
		for ix in n:
			var x := origem.x + CHUNK*float(ix)/float(n-1)
			var z := origem.y + CHUNK*float(iz)/float(n-1)
			var h := altura_em(x,z); alturas.append(h)
			verts.append(Vector3(x-origem.x-CHUNK/2, h, z-origem.y-CHUNK/2))
			var hx := altura_em(x+4,z)-altura_em(x-4,z)
			var hz := altura_em(x,z+4)-altura_em(x,z-4)
			normais.append(Vector3(-hx/8.0,1,-hz/8.0).normalized())
			# UV em escala mundial + leve rotacao por chunk p/ quebrar repeticao
			var rot := float(abs(k.x*3+k.y*7) % 4) * PI/2.0
			var uv := Vector2(x,z).rotated(rot) / 16.0
			uvs.append(uv)
			cores.append(_cor_vertice_terreno(x,z,h,t))
	for iz in n-1:
		for ix in n-1:
			var a := iz*n+ix; var b := a+1; var c := a+n; var d := c+1
			idx.append_array([a,b,c,b,d,c])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts; arr[Mesh.ARRAY_NORMAL] = normais
	arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_COLOR] = cores; arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new(); mi.mesh = mesh
	mi.material_override = _material_terreno(t)
	raiz.add_child(mi)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new(); var hs := HeightMapShape3D.new()
	hs.map_width = n; hs.map_depth = n; hs.map_data = alturas
	cs.shape = hs; cs.scale = Vector3(CHUNK/float(n-1),1,CHUNK/float(n-1))
	sb.add_child(cs); raiz.add_child(sb)
	raiz.position = Vector3(centro_p.x,0,centro_p.y)
	add_child(raiz)
	_povoar_chunk(raiz, k, origem, t)
	return raiz

func _mesh_tufo_grama() -> ArrayMesh:
	if grama_mesh: return grama_mesh
	var verts := PackedVector3Array(); var normais := PackedVector3Array(); var uvs := PackedVector2Array()
	for b in 9:
		var ang := float(b)/9.0*TAU + sin(float(b)*12.9898)*0.6
		var dir := Vector3(cos(ang),0,sin(ang))
		var lado := Vector3(-sin(ang),0,cos(ang))
		var base_c := dir*0.16
		var alt: float = 0.85 + 0.45*fposmod(sin(float(b)*78.233)*43758.5453, 1.0)
		var larg := 0.085
		var ponta := base_c + dir*0.34 + Vector3(0,alt,0)
		verts.append_array([base_c-lado*larg, base_c+lado*larg, ponta])
		for i in 3: normais.append(Vector3.UP)
		uvs.append_array([Vector2(0,0), Vector2(1,0), Vector2(0.5,1)])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts; arr[Mesh.ARRAY_NORMAL] = normais; arr[Mesh.ARRAY_TEX_UV] = uvs
	grama_mesh = ArrayMesh.new()
	grama_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return grama_mesh

func _material_grama(t: Dictionary) -> ShaderMaterial:
	if grama_mats.has(t.nome): return grama_mats[t.nome]
	var base := Color(0.10,0.32,0.10); var ponta := Color(0.42,0.72,0.26)
	match t.nome:
		"Floresta Âmbar": base = Color(0.42,0.24,0.06); ponta = Color(0.98,0.66,0.22)
		"Pântano das Brumas": base = Color(0.10,0.22,0.13); ponta = Color(0.38,0.58,0.34)
		"Tundra de Gelo Azul": base = Color(0.55,0.68,0.82); ponta = Color(0.92,0.97,1.0)
		"Vale dos Cristais": base = Color(0.30,0.26,0.52); ponta = Color(0.68,0.60,0.98)
		"Deserto de Vidro": base = Color(0.52,0.38,0.16); ponta = Color(0.92,0.76,0.42)
		"Terras de Obsidiana": base = Color(0.16,0.10,0.22); ponta = Color(0.48,0.30,0.62)
		"Arquipélago Flutuante de Zephyrn": base = Color(0.08,0.34,0.26); ponta = Color(0.36,0.90,0.70)
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nrender_mode cull_disabled, diffuse_burley, specular_disabled;\nuniform vec4 cor_base : source_color;\nuniform vec4 cor_ponta : source_color;\nuniform float vento = 1.0;\nvarying float alt;\nvoid vertex(){ alt = UV.y; vec4 w = MODEL_MATRIX * vec4(VERTEX,1.0); float bal = sin(TIME*1.9 + w.x*0.32 + w.z*0.26) * 0.16 * vento; VERTEX.x += bal*alt*alt; VERTEX.z += cos(TIME*1.35 + w.x*0.21) * 0.09 * vento * alt*alt; }\nvoid fragment(){ ALBEDO = mix(cor_base.rgb, cor_ponta.rgb, alt); ROUGHNESS = 0.92; BACKLIGHT = cor_ponta.rgb * 0.55; }"
	var m := ShaderMaterial.new(); m.shader = sh
	m.set_shader_parameter("cor_base", base)
	m.set_shader_parameter("cor_ponta", ponta)
	grama_mats[t.nome] = m
	return m

func _dist_cidade_mais_perto(p: Vector2) -> float:
	var d := 1e9
	for c in CIDADES: d = minf(d, p.distance_to(c.pos))
	return d

func _povoar_chunk(raiz: Node3D, k: Vector2i, origem: Vector2, t: Dictionary) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(abs(k.x*73856093) ^ abs(k.y*19349663) ^ 20261217)
	var centro_p := origem + Vector2(CHUNK/2,CHUNK/2)
	var perto_cidade := _dist_cidade_mais_perto(centro_p) < 300.0
	# arvores: nunca dentro da cidade/praca (evita copa colada na camera = disco verde)
	var qtd_arvores: int = [3,9,16,24][int(gfx.arvores)]
	if t.nome in ["Deserto de Vidro","Terras de Obsidiana"]: qtd_arvores = maxi(1, qtd_arvores/2)
	for i in qtd_arvores:
		var x := origem.x + r.randf()*CHUNK; var z := origem.y + r.randf()*CHUNK
		var h := altura_em(x,z)
		if h < 1.2: continue
		if _dist_cidade_mais_perto(Vector2(x,z)) < 132.0: continue
		_criar_arvore(raiz, Vector3(x-(origem.x+CHUNK/2),h-0.15,z-(origem.y+CHUNK/2)), t, r)
	# grama alta em tufos (MultiMesh, 1 draw call por chunk) balancando no shader
	var qtd_grama: int = [160,650,1400,2400][int(gfx.vegetacao)]
	if t.nome in ["Deserto de Vidro","Tundra de Gelo Azul","Terras de Obsidiana"]: qtd_grama = int(qtd_grama*0.38)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mesh_tufo_grama()
	var transforms := []
	for i in qtd_grama:
		var x := origem.x + r.randf()*CHUNK; var z := origem.y + r.randf()*CHUNK
		var h := altura_em(x,z)
		if h < 1.1: continue
		var dc := _dist_cidade_mais_perto(Vector2(x,z))
		if dc < 54.0: continue
		var esc := r.randf_range(0.75,1.65) * (0.55 if dc < 120.0 else 1.0)
		var basis := Basis(Vector3.UP, r.randf()*TAU).scaled(Vector3(esc, esc*r.randf_range(0.85,1.5), esc))
		transforms.append(Transform3D(basis, Vector3(x-(origem.x+CHUNK/2), h-0.04, z-(origem.y+CHUNK/2))))
	mm.instance_count = transforms.size()
	for i in transforms.size(): mm.set_instance_transform(i, transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = _material_grama(t)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	raiz.add_child(mmi)
	# flores coloridas (multimesh com cor por instancia)
	var qtd_flores: int = [0,44,110,190][int(gfx.vegetacao)]
	if t.nome in ["Deserto de Vidro","Terras de Obsidiana","Tundra de Gelo Azul"]: qtd_flores /= 3
	if qtd_flores > 0:
		var paleta := [Color(1,0.45,0.6), Color(1,0.85,0.35), Color(0.75,0.55,1), Color(1,1,1), Color(1,0.55,0.3)]
		if t.nome == "Floresta Âmbar": paleta = [Color(1,0.6,0.2), Color(1,0.85,0.3), Color(0.95,0.4,0.25)]
		var fmm := MultiMesh.new()
		fmm.transform_format = MultiMesh.TRANSFORM_3D
		fmm.use_colors = true
		var fmesh := SphereMesh.new(); fmesh.radius = 0.13; fmesh.height = 0.2
		fmesh.radial_segments = 8; fmesh.rings = 5
		fmesh.material = material_cor(Color.WHITE, 0.35)
		fmm.mesh = fmesh
		var ftrans := []; var fcores := []
		for i in qtd_flores:
			var x := origem.x + r.randf()*CHUNK; var z := origem.y + r.randf()*CHUNK
			var h := altura_em(x,z)
			if h < 1.2 or _dist_cidade_mais_perto(Vector2(x,z)) < 56.0: continue
			var esc := r.randf_range(0.8,1.7)
			ftrans.append(Transform3D(Basis().scaled(Vector3.ONE*esc),
				Vector3(x-(origem.x+CHUNK/2), h+r.randf_range(0.4,0.75), z-(origem.y+CHUNK/2))))
			fcores.append(paleta[r.randi()%paleta.size()])
		fmm.instance_count = ftrans.size()
		for i in ftrans.size():
			fmm.set_instance_transform(i, ftrans[i])
			fmm.set_instance_color(i, fcores[i])
		var fmmi := MultiMeshInstance3D.new()
		fmmi.multimesh = fmm
		fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		raiz.add_child(fmmi)
	# arbustos, pedras, cristais, cactos, lava, espuma da costa
	for i in [3,8,15,22][int(gfx.vegetacao)]:
		var x := origem.x + r.randf()*CHUNK; var z := origem.y + r.randf()*CHUNK
		var h := altura_em(x,z)
		if h < 0.4: continue
		var local := Vector3(x-(origem.x+CHUNK/2),h,z-(origem.y+CHUNK/2))
		var dc := _dist_cidade_mais_perto(Vector2(x,z))
		if t.nome == "Vale dos Cristais" or t.nome == "Arquipélago Flutuante de Zephyrn":
			for j in 3:
				var cr := cilindro_taper(raiz, local+Vector3(r.randf_range(-0.8,0.8),1.6,r.randf_range(-0.8,0.8)),
					0.05, 0.5, r.randf_range(2.4,4.6), material("cristal",Color(0.85,0.75,1),0.2,0.9), 6)
				cr.rotation.z = r.randf_range(-0.4,0.4); cr.rotation.x = r.randf_range(-0.25,0.25)
		elif t.nome == "Deserto de Vidro":
			_criar_cacto(raiz, local, r)
		elif t.nome == "Terras de Obsidiana" and r.randf() < 0.45:
			esfera(raiz, local+Vector3(0,0.22,0), 1.15, material("obsidiana",Color(1,0.5,0.22),0.35,1.6), Vector3(1.7,0.32,1.7))
			esfera(raiz, local+Vector3(0,0.3,0), 0.7, material_cor(Color(1,0.62,0.2),2.2), Vector3(1.5,0.3,1.5))
		elif dc > 60.0 and r.randf() < 0.55:
			# arbusto em camadas com variacao de cor
			var folha_mat := material(t.folha, Color(0.85,0.95,0.85).lerp(Color(1.1,1.05,0.8), r.randf()))
			esfera(raiz, local+Vector3(0,0.75,0), r.randf_range(0.9,1.5), folha_mat, Vector3(1.2,0.78,1.2))
			esfera(raiz, local+Vector3(0.7,0.55,0.3), r.randf_range(0.55,0.9), folha_mat, Vector3(1.1,0.75,1.1))
			esfera(raiz, local+Vector3(-0.65,0.6,-0.25), r.randf_range(0.5,0.85), folha_mat, Vector3(1.1,0.75,1.1))
		elif modelos.has("rock_07") and r.randf() < 0.5:
			_instanciar_modelo("rock_07", raiz, local+Vector3(0,-0.15,0), r.randf_range(8.0,14.0), r.randf()*TAU)
		else:
			var pedra_mat := material("pedra", Color(0.85,0.86,0.9).lerp(Color(1.1,1.02,0.92), r.randf()))
			var rocha := esfera(raiz, local+Vector3(0,0.45,0), r.randf_range(0.8,2.1), pedra_mat, Vector3(1.15,0.72,1))
			rocha.rotation.y = r.randf()*TAU
			esfera(raiz, local+Vector3(1.1,0.3,0.5), r.randf_range(0.4,0.8), pedra_mat, Vector3(1,0.7,1))
	# espuma branca onde a terra encontra o mar
	for i in 14:
		var x := origem.x + r.randf()*CHUNK; var z := origem.y + r.randf()*CHUNK
		var h := altura_em(x,z)
		if h > -0.7 and h < 0.9:
			var esp := esfera(raiz, Vector3(x-(origem.x+CHUNK/2),0.14,z-(origem.y+CHUNK/2)),
				r.randf_range(1.4,3.2), material_cor(Color(1,1,1),0,0.5), Vector3(1.5,0.10,1.0))
			esp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			esp.rotation.y = r.randf()*TAU
	# barris/caixas fisicos perto de cidades (fora da praca)
	if perto_cidade:
		for i in 3:
			var bx := origem.x + r.randf()*CHUNK; var bz := origem.y + r.randf()*CHUNK
			if _dist_cidade_mais_perto(Vector2(bx,bz)) < 58.0: continue
			_criar_barril(raiz, Vector3(bx-(origem.x+CHUNK/2), altura_em(bx,bz)+1.2, bz-(origem.y+CHUNK/2)))
	_detalhes_chunk(raiz, k, origem, t)

# ---------- detalhes do mundo (densidade por qualidade) ----------
var vida_movel := []
var detalhe_fator := 1.0

func _dens() -> float:
	return [0.35, 0.75, 1.2, 1.8][clampi(int(gfx.vegetacao), 0, 3)]

func _qtd(base: int) -> int:
	return maxi(0, int(round(float(base) * _dens() * detalhe_fator)))

func _sem_sombra_pequenos(raiz: Node) -> void:
	for filho in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := filho as MeshInstance3D
		if mi.mesh and mi.get_aabb().size.length() < 2.6:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _particulas_detalhe(pai: Node, pos: Vector3, cor: Color, qtd: int, vel: float, grav: float, tam: float, vida := 2.6, caixa_ext := Vector3(2.5,0.6,2.5)) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = maxi(2, int(qtd * [0.3,0.7,1.15,1.7][clampi(int(gfx.particulas),0,3)]))
	p.lifetime = vida
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-26,-16,-26), Vector3(52,42,52))
	var ppm := ParticleProcessMaterial.new()
	ppm.direction = Vector3(0.25, 1 if grav > 0 else -1, 0.1)
	ppm.spread = 38.0
	ppm.initial_velocity_min = vel * 0.55
	ppm.initial_velocity_max = vel
	ppm.gravity = Vector3(0, grav, 0)
	ppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ppm.emission_box_extents = caixa_ext
	ppm.angular_velocity_min = -120.0
	ppm.angular_velocity_max = 120.0
	ppm.scale_min = 0.7
	ppm.scale_max = 1.35
	p.process_material = ppm
	var quad := QuadMesh.new()
	quad.size = Vector2(tam, tam)
	var qm := material_cor(cor, 1.1, 0.82).duplicate() as StandardMaterial3D
	qm.albedo_texture = textura_suave
	qm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = qm
	p.draw_pass_1 = quad
	p.position = pos
	pai.add_child(p)
	return p

func _placa_direcao(pai: Node, pos: Vector3, texto: String, rot_y: float, cor := Color(0.96,0.90,0.76)) -> Node3D:
	var placa := Node3D.new()
	placa.position = pos
	placa.rotation.y = rot_y
	pai.add_child(placa)
	cilindro(placa, Vector3(0,1.7,0), 0.14, 3.4, material("madeira_escura"))
	caixa(placa, Vector3(0.85,2.95,0), Vector3(3.1,0.78,0.14), material("madeira"))
	caixa(placa, Vector3(0.85,2.95,0.09), Vector3(2.9,0.58,0.05), material_cor(cor))
	var rot := Label3D.new()
	rot.text = texto
	rot.font_size = 44
	rot.pixel_size = 0.0085
	rot.position = Vector3(0.85,2.95,0.16)
	rot.modulate = Color(0.24,0.16,0.09)
	placa.add_child(rot)
	esfera(placa, Vector3(0,3.55,0), 0.22, material_cor(Color(1,0.8,0.42),1.2))
	return placa

func _saco(pai: Node, pos: Vector3, cor: Color, esc := 1.0) -> void:
	var s := esfera(pai, pos + Vector3(0,0.52*esc,0), 0.62*esc, material_cor(cor), Vector3(1.05,0.92,0.95))
	s.rotation.y = pos.x * 0.37
	cilindro_taper(pai, pos + Vector3(0,1.12*esc,0), 0.16*esc, 0.30*esc, 0.42*esc, material_cor(cor.darkened(0.18)), 9)

func _barril_decor(pai: Node, pos: Vector3, esc := 1.0) -> void:
	if modelos.has("wooden_barrels_01"):
		_instanciar_modelo("wooden_barrels_01", pai, pos, 0.52*esc, pos.x*0.61)
		return
	cilindro_taper(pai, pos+Vector3(0,0.72*esc,0), 0.52*esc, 0.60*esc, 1.45*esc, material("madeira"), 14)
	for yy in [0.35, 1.08]:
		var aro := toro(pai, pos+Vector3(0,yy*esc,0), 0.52*esc, 0.63*esc, material("madeira_escura"))
		aro.scale.y = 0.32

func _caixa_decor(pai: Node, pos: Vector3, esc := 1.0, rot_y := 0.0) -> void:
	if modelos.has("wooden_crate_01"):
		_instanciar_modelo("wooden_crate_01", pai, pos, 1.55*esc, rot_y)
		return
	var c := caixa(pai, pos+Vector3(0,0.72*esc,0), Vector3(1.45,1.45,1.45)*esc, material("madeira"))
	c.rotation.y = rot_y
	caixa(c, Vector3(0,0,0.74), Vector3(1.5,0.22,0.06), material("madeira_escura"))
	caixa(c, Vector3(0,0,0.74), Vector3(0.22,1.5,0.06), material("madeira_escura"))

func _lampiao(pai: Node, pos: Vector3, com_luz := false, cor := Color(1,0.76,0.42)) -> void:
	if modelos.has("wooden_lantern_01") and not com_luz:
		_instanciar_modelo("wooden_lantern_01", pai, pos, 1.15, pos.z*0.43)
		return
	cilindro_taper(pai, pos+Vector3(0,0.35,0), 0.42, 0.58, 0.7, material("pedra"), 10)
	cilindro(pai, pos+Vector3(0,2.3,0), 0.11, 4.6, material("madeira_escura"))
	caixa(pai, pos+Vector3(0,4.75,0), Vector3(0.78,1.0,0.78), material_cor(cor,2.5))
	cone(pai, pos+Vector3(0,5.55,0), 0.78, 0.75, material("madeira_escura"), 4).rotation.y = PI/4
	if com_luz:
		var luz := OmniLight3D.new()
		luz.light_color = cor
		luz.light_energy = 0.95
		luz.omni_range = 17.0
		luz.position = pos + Vector3(0,4.8,0)
		pai.add_child(luz)

func _fogueira(pai: Node, pos: Vector3, r: RandomNumberGenerator, com_luz := true) -> void:
	for i in 8:
		var ang := TAU*float(i)/8.0
		esfera(pai, pos+Vector3(cos(ang)*1.05,0.28,sin(ang)*1.05), r.randf_range(0.34,0.52), material("pedra",Color(0.72,0.72,0.76)), Vector3(1.15,0.72,1))
	for i in 5:
		var tronco := cilindro(pai, pos+Vector3(r.randf_range(-0.3,0.3),0.34,r.randf_range(-0.3,0.3)), 0.17, 1.9, material("casca"))
		tronco.rotation.z = PI/2
		tronco.rotation.y = r.randf()*TAU
	esfera(pai, pos+Vector3(0,0.42,0), 0.62, material_cor(Color(1,0.48,0.16),2.8), Vector3(1.15,0.62,1.15))
	cone(pai, pos+Vector3(0,1.05,0), 0.55, 1.55, material_cor(Color(1,0.68,0.24),2.6), 10)
	_particulas_detalhe(pai, pos+Vector3(0,1.2,0), Color(1,0.62,0.24), 26, 2.4, 1.7, 0.34, 1.5, Vector3(0.55,0.25,0.55))
	if com_luz:
		var luz := OmniLight3D.new()
		luz.light_color = Color(1,0.62,0.30)
		luz.light_energy = 1.25
		luz.omni_range = 20.0
		luz.position = pos + Vector3(0,1.8,0)
		pai.add_child(luz)

func _criar_animal(pai: Node, pos: Vector3, tipo: String, cor: Color, r: RandomNumberGenerator) -> Node3D:
	var a := Node3D.new()
	a.position = pos
	a.rotation.y = r.randf()*TAU
	pai.add_child(a)
	var escuro := cor.darkened(0.38)
	var claro := cor.lightened(0.32)
	if tipo == "cavalo":
		esfera(a, Vector3(0,2.05,0), 1.15, material_cor(cor), Vector3(0.82,0.78,1.65))
		var pescoco := cilindro_taper(a, Vector3(0,2.95,1.75), 0.34, 0.52, 1.9, material_cor(cor), 12)
		pescoco.rotation.x = 0.72
		var cabeca := Node3D.new(); cabeca.position = Vector3(0,3.75,2.45); a.add_child(cabeca)
		caixa(cabeca, Vector3(0,-0.12,0.55), Vector3(0.62,0.72,1.55), material_cor(cor))
		for sx in [-1,1]:
			cone(cabeca, Vector3(sx*0.24,0.48,-0.15), 0.16, 0.55, material_cor(escuro), 8)
			esfera(cabeca, Vector3(sx*0.34,0.12,0.45), 0.10, material_cor(Color(0.08,0.06,0.05),0.7))
		caixa(a, Vector3(0,3.05,1.15), Vector3(0.28,1.65,1.15), material_cor(escuro)).rotation.x = 0.55
		for sx in [-1,1]:
			for sz in [-1,1]:
				cilindro_taper(a, Vector3(sx*0.52,0.95,sz*1.15), 0.17, 0.23, 1.95, material_cor(cor), 10)
				caixa(a, Vector3(sx*0.52,0.12,sz*1.15+0.12), Vector3(0.42,0.24,0.58), material_cor(Color(0.16,0.13,0.11)))
		var rabo := cilindro_taper(a, Vector3(0,2.15,-2.05), 0.10, 0.34, 1.9, material_cor(escuro), 9)
		rabo.rotation.x = -0.42
		caixa(a, Vector3(0,2.92,-0.15), Vector3(1.35,0.34,1.55), material("madeira_escura"))
		caixa(a, Vector3(0,2.68,-0.15), Vector3(1.55,0.55,1.85), material_cor(Color(0.55,0.16,0.18)))
		a.set_meta("cabeca_animal", cabeca)
	elif tipo == "galinha":
		esfera(a, Vector3(0,0.62,0), 0.52, material_cor(cor), Vector3(0.9,0.82,1.18))
		var cabeca_g := Node3D.new(); cabeca_g.position = Vector3(0,1.08,0.58); a.add_child(cabeca_g)
		esfera(cabeca_g, Vector3.ZERO, 0.34, material_cor(claro))
		cone(cabeca_g, Vector3(0,-0.05,0.48), 0.17, 0.48, material_cor(Color(1,0.62,0.18)), 8).rotation.x = PI/2
		esfera(cabeca_g, Vector3(0,0.38,0), 0.20, material_cor(Color(0.88,0.16,0.16),0.5), Vector3(0.55,1.0,1.15))
		for sx in [-1,1]:
			esfera(cabeca_g, Vector3(sx*0.27,0.10,0.22), 0.07, material_cor(Color(0.05,0.04,0.04),0.8))
			cilindro(a, Vector3(sx*0.20,0.22,0), 0.045, 0.48, material_cor(Color(1,0.66,0.22)))
			esfera(a, Vector3(sx*0.48,0.72,-0.08), 0.42, material_cor(escuro), Vector3(0.35,0.72,1.05))
		cone(a, Vector3(0,0.98,-0.72), 0.38, 0.95, material_cor(escuro), 8).rotation.x = -0.85
		a.set_meta("cabeca_animal", cabeca_g)
	elif tipo == "cachorro":
		esfera(a, Vector3(0,0.92,0), 0.72, material_cor(cor), Vector3(0.78,0.72,1.45))
		var cabeca_c := Node3D.new(); cabeca_c.position = Vector3(0,1.42,1.12); a.add_child(cabeca_c)
		esfera(cabeca_c, Vector3.ZERO, 0.48, material_cor(cor))
		caixa(cabeca_c, Vector3(0,-0.16,0.52), Vector3(0.52,0.42,0.78), material_cor(claro))
		esfera(cabeca_c, Vector3(0,-0.08,0.95), 0.14, material_cor(Color(0.08,0.06,0.06),0.7))
		for sx in [-1,1]:
			esfera(cabeca_c, Vector3(sx*0.25,0.16,0.34), 0.09, material_cor(Color(0.05,0.04,0.04),0.8))
			esfera(cabeca_c, Vector3(sx*0.42,0.28,-0.08), 0.34, material_cor(escuro), Vector3(0.42,1.05,0.72))
			for sz in [-1,1]:
				cilindro_taper(a, Vector3(sx*0.36,0.45,sz*0.72), 0.13, 0.17, 0.95, material_cor(cor), 9)
		var rabo_c := cilindro_taper(a, Vector3(0,1.25,-1.22), 0.07, 0.16, 1.05, material_cor(escuro), 8)
		rabo_c.rotation.x = -0.95
		a.set_meta("rabo_animal", rabo_c)
		a.set_meta("cabeca_animal", cabeca_c)
	elif tipo == "passaro":
		esfera(a, Vector3.ZERO, 0.42, material_cor(cor), Vector3(0.78,0.72,1.45))
		esfera(a, Vector3(0,0.28,0.68), 0.30, material_cor(claro))
		cone(a, Vector3(0,0.22,1.08), 0.14, 0.48, material_cor(Color(1,0.68,0.2)), 8).rotation.x = PI/2
		var asas := []
		for sx in [-1,1]:
			var asa := Node3D.new(); asa.position = Vector3(sx*0.25,0.18,0); a.add_child(asa)
			caixa(asa, Vector3(sx*1.05,0,-0.12), Vector3(2.15,0.09,0.78), material_cor(escuro))
			asas.append(asa)
		caixa(a, Vector3(0,0.05,-0.92), Vector3(0.72,0.08,0.72), material_cor(escuro))
		a.set_meta("asas_animal", asas)
	elif tipo == "borboleta":
		cilindro(a, Vector3.ZERO, 0.09, 0.85, material_cor(Color(0.16,0.12,0.18))).rotation.x = PI/2
		var asas_b := []
		for sx in [-1,1]:
			var asa_b := Node3D.new(); asa_b.position = Vector3(sx*0.08,0.08,0); a.add_child(asa_b)
			esfera(asa_b, Vector3(sx*0.52,0,0.18), 0.52, material_cor(cor,0.9,0.88), Vector3(1.15,0.10,0.82))
			esfera(asa_b, Vector3(sx*0.44,0,-0.38), 0.42, material_cor(claro,0.9,0.88), Vector3(1.0,0.10,0.72))
			asas_b.append(asa_b)
		a.set_meta("asas_animal", asas_b)
	elif tipo == "peixe":
		esfera(a, Vector3.ZERO, 0.42, material_cor(cor,0.65), Vector3(0.55,0.72,1.65))
		cone(a, Vector3(0,0,-0.95), 0.48, 0.85, material_cor(claro,0.8), 8).rotation.x = -PI/2
		cone(a, Vector3(0,0.48,-0.1), 0.34, 0.62, material_cor(claro,0.8), 8)
		for sx in [-1,1]:
			esfera(a, Vector3(sx*0.24,0.14,0.48), 0.08, material_cor(Color(0.04,0.05,0.07),1.0))
	a.set_meta("tipo_vida", tipo)
	a.set_meta("centro_vida", pos)
	a.set_meta("raio_vida", r.randf_range(3.0, 9.0) if tipo in ["galinha","cachorro","borboleta"] else r.randf_range(10.0, 26.0))
	a.set_meta("vel_vida", r.randf_range(0.22, 0.55))
	a.set_meta("fase_vida", r.randf()*TAU)
	vida_movel.append(a)
	return a

func _atualizar_vida_movel(delta: float) -> void:
	for a in vida_movel.duplicate():
		if not is_instance_valid(a):
			vida_movel.erase(a)
			continue
		if player and a.global_position.distance_to(player.global_position) > 340.0:
			continue
		var tipo: String = str(a.get_meta("tipo_vida", ""))
		var centro: Vector3 = a.get_meta("centro_vida", a.position)
		var raio: float = float(a.get_meta("raio_vida", 6.0))
		var vel: float = float(a.get_meta("vel_vida", 0.35))
		var fase: float = float(a.get_meta("fase_vida", 0.0))
		var ang := tempo * vel + fase
		if tipo in ["galinha", "cachorro", "borboleta"]:
			var px := centro.x + cos(ang) * raio * (0.65 + 0.35*sin(tempo*0.37+fase))
			var pz := centro.z + sin(ang*1.23) * raio * 0.72
			var py := centro.y + (1.15 + sin(tempo*2.7+fase)*0.55 if tipo == "borboleta" else absf(sin(tempo*7.0+fase))*0.10)
			var anterior: Vector3 = a.position
			a.position = Vector3(px, py, pz)
			var dir: Vector3 = a.position - anterior
			if dir.length() > 0.001:
				a.rotation.y = lerp_angle(a.rotation.y, atan2(dir.x, dir.z), clampf(delta*7.0,0,1))
		elif tipo == "passaro":
			a.position = centro + Vector3(cos(ang)*raio, sin(tempo*0.9+fase)*2.2, sin(ang)*raio)
			a.rotation.y = -ang
			a.rotation.z = 0.22
		elif tipo == "peixe":
			var ciclo := fposmod(tempo*0.42 + fase, 1.0)
			a.position = centro + Vector3(cos(fase)*ciclo*5.0, sin(ciclo*PI)*2.15 - 0.45, sin(fase)*ciclo*5.0)
			a.rotation.x = cos(ciclo*PI) * -0.85
			a.rotation.y = atan2(cos(fase), sin(fase))
		elif tipo == "cavalo":
			a.position.y = centro.y + sin(tempo*1.4+fase)*0.035
		if a.has_meta("cabeca_animal"):
			var cab: Node3D = a.get_meta("cabeca_animal")
			if is_instance_valid(cab):
				cab.rotation.x = sin(tempo*(3.4 if tipo == "galinha" else 1.5)+fase) * (0.48 if tipo == "galinha" else 0.16)
				cab.rotation.y = sin(tempo*0.7+fase)*0.24
		if a.has_meta("rabo_animal"):
			var rabo: Node3D = a.get_meta("rabo_animal")
			if is_instance_valid(rabo):
				rabo.rotation.z = sin(tempo*8.0+fase)*0.55
		if a.has_meta("asas_animal"):
			var asas: Array = a.get_meta("asas_animal")
			for i in asas.size():
				var asa: Node3D = asas[i]
				if is_instance_valid(asa):
					var sinal := -1.0 if i == 0 else 1.0
					asa.rotation.z = sinal * (0.18 + sin(tempo*(13.0 if tipo == "borboleta" else 7.5)+fase)*0.72)
		if a.has_meta("cristal_flutuante"):
			a.position.y = centro.y + sin(tempo*0.9+fase)*1.6
			a.rotation.y += delta * 0.35

func _detalhes_cidade(raiz: Node3D, c: Dictionary, cont: Dictionary, r: RandomNumberGenerator) -> void:
	detalhe_fator = 1.0
	var pedra := material("pedra", Color(1.06,1.04,0.98))
	var madeira := material("madeira")
	var escura := material("madeira_escura")
	# poco central lateral com balde, corda e agua
	var poco := Node3D.new(); poco.position = Vector3(21,0,34); raiz.add_child(poco)
	cilindro_taper(poco, Vector3(0,0.95,0), 2.25, 2.55, 1.9, pedra, 16)
	cilindro(poco, Vector3(0,1.78,0), 1.95, 0.16, material("agua",Color(0.42,0.72,0.95),0.12,0.35))
	for sx in [-1,1]:
		cilindro(poco, Vector3(sx*2.25,2.7,0), 0.18, 5.4, escura)
	var eixo := cilindro(poco, Vector3(0,5.25,0), 0.20, 4.9, madeira)
	eixo.rotation.z = PI/2
	var tel_poco := MeshInstance3D.new(); var prism_p := PrismMesh.new()
	prism_p.size = Vector3(6.4,2.0,4.6); tel_poco.mesh = prism_p
	tel_poco.material_override = material(cont.telhado, Color(1.08,1.05,1.0))
	tel_poco.position.y = 6.55; tel_poco.rotation.y = PI/2; poco.add_child(tel_poco)
	cilindro(poco, Vector3(0,3.65,0), 0.045, 3.1, escura)
	cilindro_taper(poco, Vector3(0,1.95,0), 0.58, 0.46, 0.9, madeira, 12)
	# estatua do fundador com espada e pedestal
	var estatua := Node3D.new(); estatua.position = Vector3(-23,0,30); estatua.rotation.y = 0.35; raiz.add_child(estatua)
	caixa(estatua, Vector3(0,1.1,0), Vector3(5.4,2.2,5.4), pedra)
	caixa(estatua, Vector3(0,2.75,0), Vector3(4.1,1.1,4.1), pedra)
	var bronze := material_cor(Color(0.48,0.42,0.34))
	cilindro_taper(estatua, Vector3(0,6.4,0), 0.95, 1.35, 6.4, bronze, 14)
	esfera(estatua, Vector3(0,10.35,0), 0.92, bronze)
	cone(estatua, Vector3(0,11.55,0), 0.82, 1.7, bronze, 12)
	caixa(estatua, Vector3(1.75,7.8,0.4), Vector3(0.42,4.4,0.42), bronze).rotation.z = -0.55
	caixa(estatua, Vector3(2.75,4.9,0.55), Vector3(0.20,4.8,0.62), material_cor(Color(0.72,0.74,0.78)))
	caixa(estatua, Vector3(-1.85,7.0,0.65), Vector3(2.3,3.6,0.32), bronze)
	esfera(estatua, Vector3(-1.85,7.0,0.88), 0.58, material_cor(cont.cor,0.8), Vector3(1,1,0.28))
	# ferraria aberta: forja acesa, bigorna, fole, ferramentas e fumaca
	var ferraria := Node3D.new(); ferraria.position = Vector3(-56,0,16); ferraria.rotation.y = 1.05; raiz.add_child(ferraria)
	caixa(ferraria, Vector3(0,0.25,0), Vector3(15,0.5,11), pedra)
	for sx in [-1,1]:
		for sz in [-1,1]:
			cilindro(ferraria, Vector3(sx*6.7,3.6,sz*4.7), 0.28, 7.2, escura)
	var tel_f := MeshInstance3D.new(); var prism_f := PrismMesh.new()
	prism_f.size = Vector3(16.5,4.2,12.5); tel_f.mesh = prism_f
	tel_f.material_override = material(cont.telhado, Color(1.05,1.03,0.98))
	tel_f.position.y = 9.2; tel_f.rotation.y = PI/2; ferraria.add_child(tel_f)
	caixa(ferraria, Vector3(-4.4,2.2,-2.4), Vector3(5.2,4.4,4.6), pedra)
	esfera(ferraria, Vector3(-4.4,2.15,0.15), 1.35, material_cor(Color(1,0.46,0.14),3.0), Vector3(1.25,0.72,0.55))
	caixa(ferraria, Vector3(-4.4,6.2,-2.4), Vector3(1.7,4.2,1.7), pedra)
	_particulas_detalhe(ferraria, Vector3(-4.4,8.8,-2.4), Color(0.88,0.89,0.92), 18, 2.0, 1.25, 1.25, 3.2, Vector3(0.5,0.3,0.5))
	_particulas_detalhe(ferraria, Vector3(-4.4,2.8,0.4), Color(1,0.62,0.22), 22, 2.6, 1.9, 0.28, 1.2, Vector3(0.8,0.35,0.4))
	caixa(ferraria, Vector3(1.8,1.15,0.8), Vector3(2.6,1.15,1.25), material_cor(Color(0.28,0.29,0.33)))
	cone(ferraria, Vector3(3.65,1.35,0.8), 0.48, 1.7, material_cor(Color(0.42,0.44,0.48)), 10).rotation.z = -PI/2
	caixa(ferraria, Vector3(1.8,0.45,0.8), Vector3(1.5,0.9,1.0), escura)
	caixa(ferraria, Vector3(5.4,1.25,-2.8), Vector3(4.6,0.32,2.0), madeira)
	for i in 5:
		var espada := caixa(ferraria, Vector3(3.8+i*0.8,2.15,-2.8), Vector3(0.14,2.5,0.34), material_cor(Color(0.78,0.81,0.86)))
		espada.rotation.z = 0.18
		caixa(ferraria, Vector3(3.8+i*0.8,0.95,-2.8), Vector3(0.55,0.16,0.42), escura)
	_barril_decor(ferraria, Vector3(5.8,0.5,3.2), 1.0)
	_saco(ferraria, Vector3(-0.8,0.5,3.6), Color(0.32,0.28,0.26), 1.05)
	var luz_forja := OmniLight3D.new()
	luz_forja.light_color = Color(1,0.55,0.24); luz_forja.light_energy = 1.5; luz_forja.omni_range = 24
	luz_forja.position = Vector3(-4.4,3.2,1.2); ferraria.add_child(luz_forja)
	_placa_direcao(ferraria, Vector3(7.8,0.4,5.2), "Ferraria", -0.5)
	# estabulo com cercado, feno, cocho e cavalos
	var estabulo := Node3D.new(); estabulo.position = Vector3(58,0,18); estabulo.rotation.y = -0.95; raiz.add_child(estabulo)
	caixa(estabulo, Vector3(0,3.4,-4.8), Vector3(19,6.8,0.55), material(cont.parede,Color(1.04,1.02,0.97)))
	for sx in [-1,1]:
		caixa(estabulo, Vector3(sx*9.3,3.4,0), Vector3(0.55,6.8,10.5), material(cont.parede,Color(1.04,1.02,0.97)))
		cilindro(estabulo, Vector3(sx*8.8,3.7,5.0), 0.30, 7.4, escura)
	var tel_e := MeshInstance3D.new(); var prism_e := PrismMesh.new()
	prism_e.size = Vector3(21,4.6,13); tel_e.mesh = prism_e
	tel_e.material_override = material(cont.telhado, Color(1.07,1.04,0.99))
	tel_e.position.y = 9.0; tel_e.rotation.y = PI/2; estabulo.add_child(tel_e)
	for i in 4:
		caixa(estabulo, Vector3(-6.8+i*4.5,2.1,4.9), Vector3(0.28,4.2,0.28), escura)
	caixa(estabulo, Vector3(0,3.65,4.9), Vector3(18.5,0.32,0.24), madeira)
	caixa(estabulo, Vector3(0,1.15,4.9), Vector3(18.5,0.32,0.24), madeira)
	for i in 3:
		esfera(estabulo, Vector3(-6.2+i*6.0,0.75,1.8), 1.65, material_cor(Color(0.92,0.76,0.40)), Vector3(1.35,0.62,1.0))
		caixa(estabulo, Vector3(-6.2+i*6.0,0.72,4.15), Vector3(3.6,0.85,1.05), madeira)
	_criar_animal(estabulo, Vector3(-4.6,0.45,0.4), "cavalo", Color(0.48,0.30,0.18), r)
	_criar_animal(estabulo, Vector3(4.8,0.45,-0.4), "cavalo", Color(0.78,0.70,0.62), r)
	_placa_direcao(estabulo, Vector3(10.6,0.2,6.4), "Estábulo", 0.35)
	# lojas com placas, vitrines e produtos; taverna com mesas
	var nomes_lojas := ["Taverna", "Padaria", "Alquimia", "Tecidos"]
	for i in mini(4, _qtd(4)):
		var ang := 0.72 + float(i) * 1.48
		var loja := Node3D.new()
		loja.position = Vector3(cos(ang)*52.0, 0, sin(ang)*45.0)
		loja.rotation.y = -ang + PI/2
		raiz.add_child(loja)
		caixa(loja, Vector3(0,1.35,0), Vector3(7.4,0.35,3.2), madeira)
		caixa(loja, Vector3(0,0.62,0), Vector3(7.0,1.1,2.8), escura)
		for sx in [-1,1]:
			cilindro(loja, Vector3(sx*3.45,2.5,-1.35), 0.15, 5.0, escura)
			cilindro(loja, Vector3(sx*3.45,2.5,1.35), 0.15, 5.0, escura)
		for faixa_i in 6:
			var toldo := caixa(loja, Vector3(-3.0+faixa_i*1.2,5.25,0), Vector3(1.24,0.14,4.1),
				material_cor(cont.cor if faixa_i%2==0 else Color(0.96,0.92,0.84)))
			toldo.rotation.x = 0.28
		for j in 12:
			var px := -3.1 + float(j%6)*1.24
			var pz := -0.75 + float(j/6)*1.5
			if i == 1:
				esfera(loja, Vector3(px,1.85,pz), 0.42, material_cor(Color(0.92,0.68,0.38)), Vector3(1.35,0.62,0.9))
			elif i == 2:
				cilindro_taper(loja, Vector3(px,2.05,pz), 0.16, 0.34, 1.05,
					material_cor([Color(0.35,0.9,0.55),Color(0.55,0.45,1),Color(1,0.45,0.35)][j%3],1.15), 10)
			elif i == 3:
				caixa(loja, Vector3(px,1.9,pz), Vector3(0.95,0.72,0.95),
					material_cor([Color(0.72,0.24,0.30),Color(0.25,0.45,0.78),Color(0.30,0.68,0.42),Color(0.95,0.76,0.34)][j%4]))
			else:
				cilindro(loja, Vector3(px,1.95,pz), 0.30, 0.85, material("madeira"))
				esfera(loja, Vector3(px,2.45,pz), 0.30, material_cor(Color(0.98,0.90,0.72)))
		_placa_direcao(loja, Vector3(4.7,0,1.8), nomes_lojas[i], 0.15)
		_caixa_decor(loja, Vector3(-4.7,0,1.4), 0.95, r.randf()*TAU)
		_saco(loja, Vector3(4.5,0,-1.7), Color(0.76,0.64,0.46), 0.95)
		if i == 0:
			for mesa_i in 3:
				var mp := Vector3(-5.5+mesa_i*5.5,0,5.6)
				cilindro(loja, mp+Vector3(0,1.05,0), 1.35, 0.22, madeira)
				cilindro(loja, mp+Vector3(0,0.5,0), 0.22, 1.0, escura)
				for banco_i in 3:
					var ba := TAU*float(banco_i)/3.0
					cilindro(loja, mp+Vector3(cos(ba)*2.0,0.55,sin(ba)*2.0), 0.48, 1.1, madeira)
				cilindro(loja, mp+Vector3(0.4,1.45,0.2), 0.24, 0.62, material("madeira"))
	# varais com roupas, jardins em fileiras, cercas e lampioes do anel
	for i in _qtd(5):
		var ang_v := 0.35 + float(i)*1.27
		var base_v := Vector3(cos(ang_v)*66.0, 0, sin(ang_v)*57.0)
		var varal := Node3D.new(); varal.position = base_v; varal.rotation.y = -ang_v; raiz.add_child(varal)
		for sx in [-1,1]:
			cilindro(varal, Vector3(sx*4.6,2.4,0), 0.13, 4.8, escura)
		var corda := cilindro(varal, Vector3(0,4.65,0), 0.035, 9.4, escura)
		corda.rotation.z = PI/2
		for j in 5:
			var roupa := caixa(varal, Vector3(-3.6+j*1.8,3.75,0.04), Vector3(1.25,1.75,0.08),
				material_cor([Color(0.92,0.90,0.84),Color(0.55,0.68,0.92),Color(0.86,0.42,0.42),Color(0.48,0.78,0.52),cont.cor][j%5]))
			roupa.set_meta("bandeira", true)
	for i in _qtd(6):
		var ang_j := 0.18 + float(i)*1.05
		var jardim := Node3D.new()
		jardim.position = Vector3(cos(ang_j)*74.0,0,sin(ang_j)*64.0)
		jardim.rotation.y = -ang_j
		raiz.add_child(jardim)
		caixa(jardim, Vector3(0,0.32,0), Vector3(11,0.64,6.5), material("terra",Color(0.72,0.58,0.46)))
		for fila in 3:
			for j in 7:
				var px := -4.5 + j*1.5
				var pz := -2.1 + fila*2.1
				esfera(jardim, Vector3(px,0.95,pz), 0.42, material("folhagem_verde",Color(0.9,1.12,0.82)), Vector3(1,0.78,1))
				if (j+fila) % 2 == 0:
					esfera(jardim, Vector3(px,1.32,pz), 0.20,
						material_cor([Color(1,0.5,0.6),Color(1,0.82,0.35),Color(1,0.55,0.3)][(j+fila)%3],0.75))
		for sx in [-1,1]:
			caixa(jardim, Vector3(sx*5.8,0.85,0), Vector3(0.22,1.7,6.8), escura)
	for i in 10:
		var ang_l := TAU*float(i)/10.0 + 0.18
		_lampiao(raiz, Vector3(cos(ang_l)*46.0,0.25,sin(ang_l)*40.0), i % 3 == 0)
	# muralha/portao da capital, ruas de pedra saindo da praca
	if c.capital:
		for i in 18:
			var ang_m := TAU*float(i)/18.0
			if absf(wrapf(ang_m - PI/2, -PI, PI)) < 0.22: continue
			var seg := caixa(raiz, Vector3(cos(ang_m)*132.0,6.2,sin(ang_m)*118.0), Vector3(43,12.4,4.6), material(cont.parede,Color(1.02,1.0,0.96)))
			seg.rotation.y = -ang_m + PI/2
			for ameia in 5:
				var off := -16.0 + ameia*8.0
				var pos_a := Vector3(cos(ang_m)*132.0 - sin(ang_m)*off, 13.7, sin(ang_m)*118.0 + cos(ang_m)*off)
				var am := caixa(raiz, pos_a, Vector3(4.4,2.8,3.6), material(cont.parede))
				am.rotation.y = -ang_m + PI/2
		for sx in [-1,1]:
			cilindro_taper(raiz, Vector3(sx*13,11,122), 6.4, 7.8, 22, material(cont.parede), 16)
			cone(raiz, Vector3(sx*13,27.5,122), 9.2, 11, material(cont.telhado,Color(1.08,1.05,1.0)), 16)
			_lampiao(raiz, Vector3(sx*8.5,0,116), true)
		caixa(raiz, Vector3(0,20.5,122), Vector3(33,4.2,5.5), pedra)
		esfera(raiz, Vector3(0,20.5,125.2), 2.0, material_cor(cont.cor,1.4), Vector3(1,1,0.32))
		_placa_direcao(raiz, Vector3(10,0,104), c.nome, 0.0)
	for i in 4:
		var ang_r := PI/2 + float(i)*PI/2
		var rua := caixa(raiz, Vector3(cos(ang_r)*82.0,0.20,sin(ang_r)*76.0), Vector3(76,0.32,7.5), material("paralelepipedo",Color(1.02,1.0,0.96)))
		rua.rotation.y = -ang_r
		for marco_i in 4:
			var d := 58.0 + marco_i*17.0
			esfera(raiz, Vector3(cos(ang_r)*d - sin(ang_r)*4.8,0.55,sin(ang_r)*d + cos(ang_r)*4.8), 0.62, pedra, Vector3(1,0.85,1))
	# vida na praca: aldeoes com rotina, animais, borboletas e peixes da fonte
	var nomes_aldeoes := ["Aldeão", "Aldeã", "Guarda", "Mercador ambulante", "Bardo", "Ferreiro aprendiz"]
	var cores_aldeoes := [Color(0.55,0.42,0.30),Color(0.72,0.38,0.48),Color(0.42,0.50,0.68),Color(0.36,0.62,0.42),Color(0.68,0.48,0.78),Color(0.78,0.48,0.28)]
	for i in mini(6, _qtd(6)):
		var ang_n := TAU*float(i)/6.0 + 0.5
		var npc := _criar_npc(raiz, Vector3(cos(ang_n)*27.0,0.35,sin(ang_n)*23.0), nomes_aldeoes[i], cores_aldeoes[i])
		npc.set_meta("rotina_centro", Vector3(0,0.35,0))
		npc.set_meta("rotina_raio", 24.0 + float(i)*2.2)
		npc.set_meta("rotina_vel", 0.055 + float(i)*0.008)
		npc.set_meta("rotina_fase", ang_n)
	for i in _qtd(7):
		var ang_g := r.randf()*TAU
		_criar_animal(raiz, Vector3(cos(ang_g)*r.randf_range(17,42),0.35,sin(ang_g)*r.randf_range(15,36)),
			"galinha", [Color(0.96,0.93,0.86),Color(0.72,0.48,0.30),Color(0.38,0.34,0.34)][i%3], r)
	_criar_animal(raiz, Vector3(-16,0.35,20), "cachorro", Color(0.62,0.44,0.28), r)
	_criar_animal(raiz, Vector3(15,0.35,-18), "cachorro", Color(0.88,0.84,0.78), r)
	for i in _qtd(6):
		var ang_b := r.randf()*TAU
		_criar_animal(raiz, Vector3(cos(ang_b)*r.randf_range(20,52),r.randf_range(2.2,4.6),sin(ang_b)*r.randf_range(18,45)),
			"borboleta", [Color(1,0.55,0.72),Color(0.55,0.75,1),Color(1,0.82,0.38)][i%3], r)
	for i in _qtd(5):
		var ang_p := r.randf()*TAU
		_criar_animal(raiz, Vector3(cos(ang_p)*r.randf_range(26,62),r.randf_range(24,38),sin(ang_p)*r.randf_range(24,55)),
			"passaro", [Color(0.42,0.48,0.62),Color(0.72,0.62,0.50),Color(0.30,0.42,0.55)][i%3], r)
	for i in 3:
		_criar_animal(raiz, Vector3(-2.5+i*2.5,1.55,0), "peixe", Color(1,0.58,0.28), r)
	# entrada sul detalhada (primeiro plano de quem chega a cidade)
	_placa_direcao(raiz, Vector3(9,0,66), c.nome.replace("Capital de ", ""), -0.25)
	_lampiao(raiz, Vector3(-9,0,64), true)
	_caixa_decor(raiz, Vector3(-13,0,58), 1.15, 0.4)
	_caixa_decor(raiz, Vector3(-12.2,1.55,58.4), 0.9, 0.9)
	_barril_decor(raiz, Vector3(13.5,0,57), 1.1)
	_saco(raiz, Vector3(15.2,0,59.5), Color(0.76,0.64,0.46), 1.05)
	_fogueira(raiz, Vector3(-18,0,70), r, false)
	for i in 5:
		_criar_animal(raiz, Vector3(-6+i*3.4,0.35,72+(i%2)*4), "galinha",
			[Color(0.96,0.93,0.86),Color(0.72,0.48,0.30)][i%2], r)
	_criar_animal(raiz, Vector3(17,0.35,68), "cachorro", Color(0.45,0.34,0.24), r)
	for i in 8:
		var px := -24.0 + i*6.8
		esfera(raiz, Vector3(px,0.72,80), 0.95, material("folhagem_verde",Color(0.92,1.10,0.84)), Vector3(1.25,0.72,1.1))
		esfera(raiz, Vector3(px+1.2,1.28,80.6), 0.24,
			material_cor([Color(1,0.5,0.62),Color(1,0.85,0.4),Color(0.85,0.6,1)][i%3],0.85))
		caixa(raiz, Vector3(px,0.85,83.5), Vector3(0.22,1.7,0.22), escura)
	caixa(raiz, Vector3(0,1.35,83.5), Vector3(52,0.2,0.16), madeira)
	caixa(raiz, Vector3(0,0.65,83.5), Vector3(52,0.2,0.16), madeira)
	_particulas_detalhe(raiz, Vector3(0,4.5,0), Color(1,0.86,0.45), 30, 1.15, 0.22, 0.30, 4.2, Vector3(34,3.5,30))
	_sem_sombra_pequenos(raiz)

func _detalhes_porto(raiz: Node3D, p: Dictionary) -> void:
	detalhe_fator = 1.0
	var r := RandomNumberGenerator.new()
	r.seed = int(p.pos.x) ^ int(p.pos.y) ^ 991
	for i in _qtd(9):
		var pos := Vector3(r.randf_range(-8,8),1.25,r.randf_range(2,52))
		if i % 3 == 0:
			_barril_decor(raiz, pos, r.randf_range(0.9,1.25))
		elif i % 3 == 1:
			_caixa_decor(raiz, pos, r.randf_range(0.9,1.3), r.randf()*TAU)
		else:
			_saco(raiz, pos, Color(0.76,0.64,0.46), r.randf_range(0.9,1.2))
	for i in 4:
		_lampiao(raiz, Vector3(-5.8 if i%2==0 else 5.8,1.2,6+i*14), i == 1)
	# redes de pesca, cordas, boias e caixas de peixe
	for i in _qtd(4):
		var pos_rede := Vector3(-7.5,2.6,10+i*13)
		var rede := toro(raiz, pos_rede, 1.65, 2.05, material_cor(Color(0.78,0.72,0.58)))
		rede.rotation.y = PI/2
		rede.scale = Vector3(1,1.25,0.35)
		for j in 4:
			var fio := caixa(raiz, pos_rede+Vector3(0,-1.2+j*0.8,0), Vector3(0.06,0.06,3.5), material_cor(Color(0.82,0.78,0.66)))
			fio.rotation.y = PI/2
		esfera(raiz, pos_rede+Vector3(0,2.35,1.7), 0.38, material_cor(Color(1,0.48,0.28),0.8))
		caixa(raiz, Vector3(6.8,1.75,10+i*13), Vector3(3.2,0.85,2.2), material("madeira"))
		for j in 4:
			esfera(raiz, Vector3(5.9+j*0.62,2.35,10+i*13+r.randf_range(-0.5,0.5)), 0.34,
				material_cor(Color(0.62,0.78,0.88),0.55), Vector3(0.55,0.45,1.35))
	# barcos menores balancando + gaivotas
	for i in 2:
		var barco := Node3D.new()
		barco.position = Vector3(-15-i*8,0.45,28+i*24)
		barco.rotation.y = 0.35+i*0.5
		barco.set_meta("barco", true)
		raiz.add_child(barco)
		caixa(barco, Vector3(0,1.15,0), Vector3(4.6,2.3,13), material("madeira_escura"))
		caixa(barco, Vector3(0,2.5,0), Vector3(5.3,0.4,13.8), material("madeira"))
		cilindro(barco, Vector3(0,7.2,0), 0.24, 10.5, material("madeira_escura"))
		caixa(barco, Vector3(0,7.8,0.25), Vector3(5.8,6.2,0.16), material_cor(Color(0.96,0.92,0.82)))
		_barril_decor(barco, Vector3(1.2,2.7,-4.2), 0.85)
		_caixa_decor(barco, Vector3(-1.1,2.7,3.8), 0.9, 0.4)
	for i in _qtd(6):
		_criar_animal(raiz, Vector3(r.randf_range(-28,28),r.randf_range(17,30),r.randf_range(8,58)),
			"passaro", Color(0.94,0.95,0.96), r)
	_placa_direcao(raiz, Vector3(7.5,1.2,2), p.nome, -0.4)
	_sem_sombra_pequenos(raiz)

func _cogumelos(pai: Node, pos: Vector3, r: RandomNumberGenerator, cor: Color) -> void:
	for i in r.randi_range(3,7):
		var p := pos + Vector3(r.randf_range(-1.5,1.5),0,r.randf_range(-1.5,1.5))
		var alt := r.randf_range(0.45,1.05)
		cilindro_taper(pai, p+Vector3(0,alt/2,0), 0.13, 0.20, alt, material_cor(Color(0.94,0.88,0.76)), 9)
		cone(pai, p+Vector3(0,alt+0.22,0), r.randf_range(0.42,0.72), 0.55, material_cor(cor,0.85), 12)
		esfera(pai, p+Vector3(0.18,alt+0.42,0.12), 0.10, material_cor(Color(1,1,1),0.7))

func _tronco_caido(pai: Node, pos: Vector3, r: RandomNumberGenerator, t: Dictionary) -> void:
	var tronco := Node3D.new(); tronco.position = pos; tronco.rotation.y = r.randf()*TAU; pai.add_child(tronco)
	var corpo_t := cilindro_taper(tronco, Vector3(0,0.62,0), 0.52, 0.72, r.randf_range(5.5,8.5), material("casca"), 13)
	corpo_t.rotation.z = PI/2
	for sx in [-1,1]:
		var topo := cilindro(tronco, Vector3(sx*3.55,0.62,0), 0.54, 0.16, material("madeira"))
		topo.rotation.z = PI/2
	for i in 6:
		esfera(tronco, Vector3(r.randf_range(-3.2,3.2),1.18,r.randf_range(-0.35,0.35)), r.randf_range(0.42,0.78),
			material(t.folha, Color(0.9,1.08,0.84)), Vector3(1.25,0.48,1.0))
	_cogumelos(tronco, Vector3(2.4,0.15,0.8), r, Color(0.92,0.42,0.30))

func _acampamento(pai: Node, pos: Vector3, r: RandomNumberGenerator, cor_tenda: Color) -> void:
	var camp := Node3D.new(); camp.position = pos; camp.rotation.y = r.randf()*TAU; pai.add_child(camp)
	var tenda := MeshInstance3D.new(); var prism := PrismMesh.new()
	prism.size = Vector3(6.8,4.4,7.6); tenda.mesh = prism
	tenda.material_override = material_cor(cor_tenda)
	tenda.position.y = 2.2; tenda.rotation.y = PI/2; camp.add_child(tenda)
	caixa(camp, Vector3(0,1.65,3.86), Vector3(2.3,3.3,0.16), material_cor(Color(0.16,0.12,0.10)))
	for sx in [-1,1]:
		cilindro(camp, Vector3(sx*3.2,1.7,3.7), 0.11, 3.4, material("madeira_escura"))
	_fogueira(camp, Vector3(0,0,7.2), r, true)
	for i in 3:
		var ang := TAU*float(i)/3.0 + 0.5
		var tronco := cilindro(camp, Vector3(cos(ang)*3.4,0.45,7.2+sin(ang)*3.4), 0.42, 3.4, material("casca"))
		tronco.rotation.z = PI/2
		tronco.rotation.y = -ang
	_caixa_decor(camp, Vector3(4.6,0,2.4), 1.0, r.randf()*TAU)
	_barril_decor(camp, Vector3(-4.7,0,2.8), 1.0)
	_saco(camp, Vector3(4.2,0,-2.6), Color(0.70,0.58,0.42), 1.0)
	_lampiao(camp, Vector3(-4.2,0,6.2), false)
	caixa(camp, Vector3(2.9,0.18,7.0), Vector3(2.6,0.18,1.7), material_cor(Color(0.62,0.28,0.30)))

func _ruina_menor(pai: Node, pos: Vector3, r: RandomNumberGenerator, com_tesouro := true) -> void:
	var ruina := Node3D.new(); ruina.position = pos; ruina.rotation.y = r.randf()*TAU; pai.add_child(ruina)
	var pedra_r := material("pedra", Color(1.04,1.0,0.92))
	caixa(ruina, Vector3(0,0.55,0), Vector3(15,1.1,11), pedra_r)
	for i in 5:
		var alt_c: float = [6.5,9.5,4.2,8.2,5.4][i]
		cilindro(ruina, Vector3(-6+i*3,1.1+alt_c/2,-4.2), 0.72, alt_c, pedra_r)
		if i != 2:
			caixa(ruina, Vector3(-6+i*3,1.55+alt_c,-4.2), Vector3(1.9,0.9,1.9), pedra_r)
		cilindro(ruina, Vector3(-6+i*3,1.1+alt_c*0.32,4.2), 0.72, alt_c*0.64, pedra_r)
	caixa(ruina, Vector3(-2.2,11.4,-4.2), Vector3(9.5,1.15,2.1), pedra_r)
	for i in 7:
		esfera(ruina, Vector3(r.randf_range(-7,7),0.55,r.randf_range(-5.5,5.5)), r.randf_range(0.55,1.15), pedra_r, Vector3(1.2,0.62,1))
	for i in 5:
		esfera(ruina, Vector3(r.randf_range(-6.5,6.5),1.25,r.randf_range(-4.5,4.5)), 0.72,
			material("folhagem_verde",Color(0.86,1.05,0.80)), Vector3(1.25,0.52,1.1))
	if com_tesouro:
		var bau := Node3D.new(); bau.position = Vector3(0,1.1,0.6); bau.rotation.y = 0.35; ruina.add_child(bau)
		caixa(bau, Vector3(0,0.72,0), Vector3(2.7,1.45,1.8), material("madeira_escura"))
		var tampa := cilindro(bau, Vector3(0,1.48,0), 0.92, 2.7, material("madeira"))
		tampa.rotation.z = PI/2
		tampa.scale.z = 0.72
		for sx in [-0.85,0.85]:
			caixa(bau, Vector3(sx,1.0,0.94), Vector3(0.34,1.9,0.10), material_cor(Color(1,0.78,0.34),1.1))
		esfera(bau, Vector3(0,1.15,1.0), 0.34, material_cor(Color(1,0.82,0.36),1.8))
		_particulas_detalhe(bau, Vector3(0,2.2,0), Color(1,0.82,0.38), 16, 0.85, 0.35, 0.30, 2.6, Vector3(1.2,0.4,0.8))

func _altar(pai: Node, pos: Vector3, r: RandomNumberGenerator, cor: Color) -> void:
	var altar := Node3D.new(); altar.position = pos; altar.rotation.y = r.randf()*TAU; pai.add_child(altar)
	caixa(altar, Vector3(0,0.45,0), Vector3(7.5,0.9,7.5), material("pedra",Color(1.03,1.0,0.94)))
	caixa(altar, Vector3(0,1.55,0), Vector3(4.8,1.3,3.2), material("pedra"))
	for i in 6:
		var ang := TAU*float(i)/6.0
		var pedra_a := caixa(altar, Vector3(cos(ang)*5.6,2.5,sin(ang)*5.6), Vector3(1.5,5.0,1.2), material("pedra",Color(0.96,0.95,0.92)))
		pedra_a.rotation.y = -ang
		pedra_a.rotation.z = cos(ang)*0.10
	esfera(altar, Vector3(0,3.15,0), 0.85, material("cristal",cor.lightened(0.25),0.2,1.8))
	_particulas_detalhe(altar, Vector3(0,3.8,0), cor, 24, 1.0, 0.45, 0.32, 3.4, Vector3(2.4,0.5,2.4))
	for i in 5:
		var px := -1.8 + i*0.9
		cilindro(altar, Vector3(px,2.65,1.95), 0.16, 0.85, material_cor(Color(0.96,0.90,0.76)))
		esfera(altar, Vector3(px,3.28,1.95), 0.17, material_cor(Color(1,0.68,0.28),2.8), Vector3(0.75,1.25,0.75))
	var luz := OmniLight3D.new()
	luz.light_color = cor; luz.light_energy = 1.05; luz.omni_range = 19
	luz.position = Vector3(0,4.2,0); altar.add_child(luz)

func _ossada(pai: Node, pos: Vector3, r: RandomNumberGenerator, esc := 1.0) -> void:
	var oss := Node3D.new(); oss.position = pos; oss.rotation.y = r.randf()*TAU; oss.scale = Vector3.ONE*esc; pai.add_child(oss)
	var osso := material_cor(Color(0.92,0.88,0.78))
	var espinha := cilindro(oss, Vector3(0,0.75,0), 0.24, 8.5, osso)
	espinha.rotation.z = PI/2
	for i in 6:
		var costela := toro(oss, Vector3(-3.2+i*1.28,0.35,0), 1.15, 1.42, osso)
		costela.rotation.y = PI/2
		costela.scale = Vector3(1,1.25,0.42)
	esfera(oss, Vector3(5.15,0.95,0), 1.05, osso, Vector3(1.25,0.88,0.92))
	for sx in [-1,1]:
		esfera(oss, Vector3(5.75,1.18,sx*0.48), 0.27, material_cor(Color(0.10,0.09,0.08)))
		var chifre := cone(oss, Vector3(4.65,1.95,sx*0.72), 0.28, 2.2, osso, 9)
		chifre.rotation.z = -0.75
		chifre.rotation.x = sx*0.45
	for i in 5:
		var osso_solto := cilindro(oss, Vector3(r.randf_range(-4,4),0.28,r.randf_range(2.2,4.2)), 0.16, 2.3, osso)
		osso_solto.rotation.z = PI/2
		osso_solto.rotation.y = r.randf()*TAU

func _detalhes_chunk(raiz: Node3D, k: Vector2i, origem: Vector2, t: Dictionary) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(abs(k.x*2654435761) ^ abs(k.y*97531) ^ 20261217)
	var centro_local := Vector2(origem.x+CHUNK/2, origem.y+CHUNK/2)
	if mascara_terra(centro_local) < 0.18:
		return
	# LOD de detalhes: longe do jogador so marcos/placas; perto, densidade cheia
	var dist_jog := 0.0
	if player:
		dist_jog = centro_local.distance_to(Vector2(player.global_position.x, player.global_position.z))
	detalhe_fator = 1.0 if dist_jog < 270.0 else (0.45 if dist_jog < 430.0 else 0.16)
	var detalhe := Node3D.new()
	raiz.add_child(detalhe)
	var pontos := []
	for i in 42:
		var x := origem.x + r.randf()*CHUNK
		var z := origem.y + r.randf()*CHUNK
		var h := altura_em(x,z)
		if h < 1.15: continue
		if _dist_cidade_mais_perto(Vector2(x,z)) < 60.0: continue
		pontos.append(Vector3(x-centro_local.x, h, z-centro_local.y))
	if pontos.is_empty():
		return
	var idx := 0
	var proximo = func() -> Vector3:
		var p: Vector3 = pontos[idx % pontos.size()]
		idx += 1
		return p
	# natureza miuda densa: cogumelos, troncos, arbustos com frutos, pedras, ninhos
	for i in _qtd(7):
		_cogumelos(detalhe, proximo.call(), r,
			Color(0.45,0.95,0.82) if t.nome == "Pântano das Brumas" else Color(0.92,0.42,0.30))
	for i in _qtd(4):
		_tronco_caido(detalhe, proximo.call(), r, t)
	for i in _qtd(10):
		var p: Vector3 = proximo.call()
		var folha := material(t.folha, Color(0.86,1.02,0.82).lerp(Color(1.14,1.06,0.80), r.randf()))
		esfera(detalhe, p+Vector3(0,0.72,0), r.randf_range(0.85,1.45), folha, Vector3(1.22,0.74,1.18))
		for j in 6:
			esfera(detalhe, p+Vector3(r.randf_range(-1.0,1.0),r.randf_range(0.75,1.45),r.randf_range(-1.0,1.0)), 0.17,
				material_cor([Color(1,0.42,0.42),Color(1,0.78,0.34),Color(0.72,0.48,1)][j%3],0.8))
	for i in _qtd(8):
		var p2: Vector3 = proximo.call()
		if modelos.has("rock_07") and i % 2 == 0:
			_instanciar_modelo("rock_07", detalhe, p2+Vector3(0,-0.12,0), r.randf_range(5.5,10.5), r.randf()*TAU)
		else:
			for j in 3:
				var rocha := esfera(detalhe, p2+Vector3(r.randf_range(-1.4,1.4),0.42,r.randf_range(-1.4,1.4)),
					r.randf_range(0.55,1.35), material("pedra",Color(0.88,0.89,0.92)), Vector3(1.18,0.70,1))
				rocha.rotation.y = r.randf()*TAU
	for i in _qtd(3):
		var p3: Vector3 = proximo.call()
		var ninho := toro(detalhe, p3+Vector3(0,0.42,0), 0.72, 1.08, material("casca"))
		ninho.scale.y = 0.42
		for j in 3:
			esfera(detalhe, p3+Vector3(r.randf_range(-0.42,0.42),0.68,r.randf_range(-0.42,0.42)), 0.30,
				material_cor(Color(0.82,0.90,0.96)), Vector3(0.82,1.05,0.82))
	# marcos de exploracao: um por chunk, variando deterministicamente
	var sorteio := r.randf()
	var p_marco: Vector3 = proximo.call()
	if sorteio < 0.20:
		_acampamento(detalhe, p_marco, r, [Color(0.72,0.58,0.42),Color(0.42,0.55,0.48),Color(0.62,0.38,0.34)][r.randi()%3])
	elif sorteio < 0.38:
		_ruina_menor(detalhe, p_marco, r, true)
	elif sorteio < 0.52:
		_altar(detalhe, p_marco, r, t.cor)
	elif sorteio < 0.64:
		_ossada(detalhe, p_marco, r, r.randf_range(0.9,1.7))
	elif sorteio < 0.78:
		# caverna: boca escura emoldurada por rochas e cristais
		var cav := Node3D.new(); cav.position = p_marco; cav.rotation.y = r.randf()*TAU; detalhe.add_child(cav)
		esfera(cav, Vector3(0,3.4,-1.5), 5.2, material("pedra",Color(0.62,0.63,0.68)), Vector3(1.35,0.92,0.95))
		esfera(cav, Vector3(0,2.7,2.2), 3.1, material_cor(Color(0.035,0.035,0.05)), Vector3(1.02,1.12,0.55))
		for i in 7:
			var ang := PI*float(i)/6.0
			esfera(cav, Vector3(cos(ang)*4.7,1.0+sin(ang)*4.6,2.5), r.randf_range(0.8,1.35),
				material("pedra",Color(0.80,0.81,0.86)), Vector3(1.1,0.82,1))
		for i in 4:
			cone(cav, Vector3(r.randf_range(-4.5,4.5),1.15,3.6), 0.42, r.randf_range(1.6,2.8),
				material("cristal",t.cor.lightened(0.3),0.2,1.25), 7).rotation.z = r.randf_range(-0.35,0.35)
		_particulas_detalhe(cav, Vector3(0,2.8,3.2), t.cor, 18, 0.75, 0.28, 0.30, 3.2, Vector3(2.6,1.6,0.7))
	elif sorteio < 0.90:
		# penhasco com cachoeira e pocinha de riacho com pedras/juncos/peixes
		var pen := Node3D.new(); pen.position = p_marco; pen.rotation.y = r.randf()*TAU; detalhe.add_child(pen)
		for i in 5:
			esfera(pen, Vector3(-5.5+i*2.75,3.2+sin(i*1.4)*1.1,-3.2), r.randf_range(2.6,4.2),
				material("pedra",Color(0.78,0.79,0.84)), Vector3(1.05,1.25,0.92))
		_cachoeira(pen, Vector3(0,5.2,0.4), 10.5, 4.6)
		var pocinha := cilindro(pen, Vector3(0,0.22,4.6), 6.4, 0.34, material("agua",Color(0.45,0.76,0.96),0.12,0.32))
		pocinha.scale.z = 0.72
		for i in 9:
			var ang := TAU*float(i)/9.0
			esfera(pen, Vector3(cos(ang)*6.2,0.42,4.6+sin(ang)*4.5), r.randf_range(0.5,0.95),
				material("pedra",Color(0.86,0.87,0.90)), Vector3(1.15,0.62,1))
			if i % 2 == 0:
				for j in 3:
					var junco := cilindro(pen, Vector3(cos(ang)*5.7+r.randf_range(-0.4,0.4),1.15,4.6+sin(ang)*4.1), 0.055, 2.3,
						material_cor(Color(0.34,0.62,0.36)))
					junco.rotation.z = r.randf_range(-0.16,0.16)
		for i in 2:
			_criar_animal(pen, Vector3(-2.2+i*4.4,0.55,4.6), "peixe", Color(0.55,0.82,1), r)
	else:
		# carroca quebrada de viajante com carga espalhada
		var carr := Node3D.new(); carr.position = p_marco; carr.rotation.y = r.randf()*TAU; carr.rotation.z = 0.10; detalhe.add_child(carr)
		caixa(carr, Vector3(0,1.55,0), Vector3(5.8,0.35,3.1), material("madeira"))
		for sx in [-1,1]:
			caixa(carr, Vector3(0,2.35,sx*1.5), Vector3(5.8,1.25,0.18), material("madeira_escura"))
		var roda_a := toro(carr, Vector3(-0.4,1.25,1.85), 0.88, 1.28, material("madeira_escura"))
		var roda_b := toro(carr, Vector3(3.4,0.55,3.1), 0.88, 1.28, material("madeira_escura"))
		roda_b.rotation.x = PI/2
		_caixa_decor(carr, Vector3(-1.5,1.75,0), 1.05, 0.3)
		_caixa_decor(carr, Vector3(3.8,0,2.2), 0.95, 0.8)
		_barril_decor(carr, Vector3(-4.2,0,2.6), 1.0)
		_saco(carr, Vector3(1.8,1.75,0.5), Color(0.76,0.64,0.46), 1.0)
		_saco(carr, Vector3(4.6,0,-1.8), Color(0.68,0.56,0.42), 0.95)
	# estradas: placa p/ cidade mais perto + marcos de pedra
	var cidade_perto: Dictionary = CIDADES[0]
	var bd := 1e18
	for c in CIDADES:
		var d: float = centro_local.distance_to(c.pos)
		if d < bd:
			bd = d
			cidade_perto = c
	if bd > 95.0 and bd < 1500.0:
		var p_placa: Vector3 = proximo.call()
		var dir_cidade: Vector2 = (cidade_perto.pos - centro_local).normalized()
		_placa_direcao(detalhe, p_placa, cidade_perto.nome.replace("Capital de ", ""), atan2(dir_cidade.x, dir_cidade.y) - PI/2)
		for i in _qtd(3):
			var p_marco2: Vector3 = proximo.call()
			caixa(detalhe, p_marco2+Vector3(0,0.85,0), Vector3(0.85,1.7,0.85), material("pedra",Color(1.02,1.0,0.94)))
			esfera(detalhe, p_marco2+Vector3(0,1.95,0), 0.34, material_cor(t.cor,0.9))
	# vida e atmosfera por territorio
	for i in _qtd(4):
		var p4: Vector3 = proximo.call()
		_criar_animal(detalhe, p4+Vector3(0,r.randf_range(2.0,4.4),0), "borboleta",
			[Color(1,0.55,0.72),Color(0.55,0.75,1),Color(1,0.82,0.38),t.cor][i%4], r)
	for i in _qtd(3):
		var p5: Vector3 = proximo.call()
		_criar_animal(detalhe, p5+Vector3(0,r.randf_range(20,34),0), "passaro",
			Color(0.42,0.48,0.62) if t.nome != "Tundra de Gelo Azul" else Color(0.94,0.96,0.98), r)
	if t.nome in ["Floresta Âmbar", "Reino de Aethelgard", "Pântano das Brumas"]:
		_particulas_detalhe(detalhe, Vector3(0,13,0),
			Color(1,0.66,0.28) if t.nome == "Floresta Âmbar" else Color(0.62,0.92,0.55),
			70, 1.5, -1.15, 0.42, 5.5, Vector3(52,5,52))
		_particulas_detalhe(detalhe, Vector3(0,2.6,0), Color(0.85,1,0.45), 42, 0.75, 0.30, 0.34, 4.6, Vector3(48,2.2,48))
	if t.nome == "Vale dos Cristais" or t.nome == "Arquipélago Flutuante de Zephyrn":
		for i in _qtd(5):
			var p6: Vector3 = proximo.call()
			var cristal := Node3D.new()
			cristal.position = p6 + Vector3(0, r.randf_range(3.2,6.5), 0)
			detalhe.add_child(cristal)
			cone(cristal, Vector3.ZERO, 0.85, 3.6, material("cristal",t.cor.lightened(0.3),0.2,1.5), 7)
			cone(cristal, Vector3(0,-2.15,0), 0.62, 2.2, material("cristal",t.cor.lightened(0.15),0.2,1.2), 7).rotation.x = PI
			cristal.set_meta("tipo_vida", "cristal")
			cristal.set_meta("centro_vida", cristal.position)
			cristal.set_meta("raio_vida", 0.0)
			cristal.set_meta("vel_vida", 0.4)
			cristal.set_meta("fase_vida", r.randf()*TAU)
			cristal.set_meta("cristal_flutuante", true)
			vida_movel.append(cristal)
	if t.nome == "Deserto de Vidro":
		for i in _qtd(4):
			var p7: Vector3 = proximo.call()
			_ossada(detalhe, p7, r, r.randf_range(0.55,0.9))
	_sem_sombra_pequenos(detalhe)

func _criar_cacto(raiz: Node3D, local: Vector3, r: RandomNumberGenerator) -> void:
	var verde := material_cor(Color(0.20,0.48,0.28))
	var alt := r.randf_range(2.2,3.6)
	cilindro_taper(raiz, local+Vector3(0,alt/2,0), 0.34, 0.42, alt, verde, 12)
	esfera(raiz, local+Vector3(0,alt,0), 0.34, verde)
	for sx in [-1,1]:
		if r.randf() < 0.35: continue
		var braco := cilindro_taper(raiz, local+Vector3(sx*0.62,alt*0.55,0), 0.2, 0.24, 1.1, verde, 10)
		braco.rotation.z = sx*1.25
		cilindro_taper(raiz, local+Vector3(sx*1.05,alt*0.55+0.55,0), 0.18, 0.22, 1.2, verde, 10)
	esfera(raiz, local+Vector3(0,alt+0.38,0), 0.2, material_cor(Color(1,0.5,0.55),0.7))

func _criar_arvore(raiz: Node3D, local: Vector3, t: Dictionary, r: RandomNumberGenerator) -> void:
	# arvore fotografica CC0 (glTF) nos territorios adequados; fallback procedural
	var id_modelo := ""
	if t.nome in ["Tundra de Gelo Azul","Vale dos Cristais"]: id_modelo = "fir_sapling"
	elif t.nome in ["Reino de Aethelgard","Floresta Âmbar","Arquipélago Flutuante de Zephyrn"]: id_modelo = "island_tree_02"
	# modelos densos: so uma fracao das arvores (perto de cidades/qualidade alta)
	var chance_modelo: float = [0.0,0.16,0.34,0.52][int(gfx.arvores)]
	if id_modelo != "" and modelos.has(id_modelo) and r.randf() < chance_modelo:
		var esc_m := r.randf_range(6.5,9.5) if id_modelo == "fir_sapling" else r.randf_range(2.9,4.1)
		var inst := _instanciar_modelo(id_modelo, raiz, local, esc_m, r.randf()*TAU)
		if inst:
			if t.nome == "Floresta Âmbar":
				for filho in inst.find_children("*", "MeshInstance3D", true, false):
					var mi_f := filho as MeshInstance3D
					if mi_f.mesh and mi_f.mesh.get_surface_count() > 0:
						var mat_f = mi_f.get_surface_override_material(0)
						if mat_f == null: mat_f = mi_f.mesh.surface_get_material(0)
						if mat_f is StandardMaterial3D:
							var dup := (mat_f as StandardMaterial3D).duplicate() as StandardMaterial3D
							dup.albedo_color = Color(1.25,0.72,0.38)
							mi_f.set_surface_override_material(0, dup)
			colisao_caixa(raiz, local+Vector3(0,2.6,0), Vector3(1.2,5.2,1.2))
			return
	var arv := Node3D.new(); arv.position = local; arv.rotation.y = r.randf()*TAU
	var escala := r.randf_range(1.05,1.95)
	arv.scale = Vector3.ONE*escala
	raiz.add_child(arv)
	var casca := material("casca", Color(0.9,0.85,0.8).lerp(Color(1.12,1.02,0.9), r.randf()))
	if t.nome == "Deserto de Vidro":
		# palmeira: tronco curvo em segmentos + frondes caidas + cocos
		var p := Vector3.ZERO
		var incl := r.randf_range(0.10,0.24)
		for i in 5:
			var seg := cilindro_taper(arv, p+Vector3(incl*i*i*0.16,0.85,0), 0.30-i*0.035, 0.36-i*0.035, 1.75, casca, 10)
			seg.rotation.z = -incl*(0.4+i*0.32)
			p += Vector3(incl*(i+0.6)*0.62, 1.62, 0)
		var topo := p + Vector3(0,0.4,0)
		var fronde_mat := material("folhagem_verde", Color(0.85,1.12,0.8))
		for i in 11:
			var ang := TAU*float(i)/11.0 + r.randf_range(-0.15,0.15)
			var fr := caixa(arv, topo+Vector3(cos(ang)*1.85,0.55,sin(ang)*1.85), Vector3(4.3,0.12,1.30), fronde_mat)
			fr.rotation.y = -ang
			fr.rotation.z = cos(ang)*0.52
			fr.rotation.x = -sin(ang)*0.52
		for i in 4:
			esfera(arv, topo+Vector3(r.randf_range(-0.5,0.5),-0.35,r.randf_range(-0.5,0.5)), 0.30, material_cor(Color(0.42,0.30,0.16)))
		colisao_caixa(arv, Vector3(0,2.4,0), Vector3(1.0,4.8,1.0))
		return
	# tronco afilado com raizes e galhos
	cilindro_taper(arv, Vector3(0,2.5,0), 0.30, 0.58, 5.0, casca, 12)
	for i in 4:
		var ang := TAU*float(i)/4.0 + r.randf()*0.6
		var raiz_m := cilindro_taper(arv, Vector3(cos(ang)*0.62,0.35,sin(ang)*0.62), 0.10, 0.24, 1.5, casca, 8)
		raiz_m.rotation.z = cos(ang)*0.85
		raiz_m.rotation.x = -sin(ang)*0.85
	var retorcida: bool = t.nome in ["Pântano das Brumas","Terras de Obsidiana"]
	for i in 5:
		var ang := TAU*float(i)/5.0 + r.randf_range(-0.4,0.4)
		var galho := cilindro_taper(arv, Vector3(cos(ang)*1.05,4.6+i*0.42,sin(ang)*1.05), 0.05, 0.17, 2.9, casca, 8)
		galho.rotation.z = cos(ang)*(0.95 if retorcida else 0.72)
		galho.rotation.x = -sin(ang)*(0.95 if retorcida else 0.72)
	if t.nome in ["Tundra de Gelo Azul","Vale dos Cristais"]:
		# pinheiro: camadas de cone verde-azulado com neve por cima
		var pinho := material(t.folha, Color(0.72,0.95,0.92))
		var neve_mat := material("neve", Color(0.96,0.98,1.05))
		for i in 4:
			var raio_c := 2.75-i*0.58
			cone(arv, Vector3(0,4.3+i*1.65,0), raio_c, 3.1, pinho, 16)
			cone(arv, Vector3(0,4.85+i*1.65,0), raio_c*0.72, 2.2, neve_mat, 16)
		esfera(arv, Vector3(0,11.4,0), 0.34, material_cor(Color(0.75,0.9,1),1.4))
	elif t.nome == "Terras de Obsidiana":
		# arvore morta com brasas
		for i in 4:
			esfera(arv, Vector3(r.randf_range(-1.6,1.6),5.6+r.randf_range(0,1.6),r.randf_range(-1.6,1.6)),
				0.22, material_cor(Color(1,0.5,0.2),2.4))
		esfera(arv, Vector3(0,0.4,0), 1.15, material("obsidiana",Color(1.1,0.85,1.15)), Vector3(1.3,0.5,1.3))
	elif t.nome == "Pântano das Brumas":
		var folha_mat := material(t.folha, Color(0.8,0.95,0.78))
		esfera(arv, Vector3(0,6.6,0), 2.5, folha_mat, Vector3(1.3,0.62,1.3))
		esfera(arv, Vector3(1.7,5.9,0.6), 1.6, folha_mat, Vector3(1.2,0.6,1.2))
		esfera(arv, Vector3(-1.6,6.1,-0.5), 1.5, folha_mat, Vector3(1.2,0.6,1.2))
		# musgo pendurado + cogumelos brilhantes
		for i in 7:
			var ang := r.randf()*TAU
			caixa(arv, Vector3(cos(ang)*r.randf_range(1.2,2.6),4.9,sin(ang)*r.randf_range(1.2,2.6)),
				Vector3(0.16,r.randf_range(1.2,2.2),0.16), material_cor(Color(0.35,0.55,0.32)))
		for i in 3:
			esfera(arv, Vector3(r.randf_range(-0.9,0.9),0.35,r.randf_range(-0.9,0.9)), 0.26,
				material_cor(Color(0.45,0.95,0.8),1.8), Vector3(1,0.62,1))
	else:
		# copa em camadas: varias esferas com tons diferentes (nunca um disco liso)
		var tons := [Color(0.82,0.98,0.80), Color(1.0,1.08,0.88), Color(1.14,1.10,0.82), Color(0.92,1.02,0.92)]
		if t.nome == "Floresta Âmbar":
			tons = [Color(1.18,0.92,0.62), Color(1.28,1.02,0.66), Color(1.05,0.80,0.55), Color(1.22,1.10,0.78)]
		esfera(arv, Vector3(0,7.0,0), 2.7, material(t.folha, tons[1]), Vector3(1.18,0.9,1.18))
		esfera(arv, Vector3(0,8.35,0), 1.95, material(t.folha, tons[2]), Vector3(1.1,0.85,1.1))
		for i in 5:
			var ang := TAU*float(i)/5.0 + r.randf_range(-0.35,0.35)
			esfera(arv, Vector3(cos(ang)*2.05,5.9+r.randf_range(-0.3,0.55),sin(ang)*2.05),
				r.randf_range(1.35,1.85), material(t.folha, tons[i%4]), Vector3(1.12,0.82,1.12))
		if t.nome == "Arquipélago Flutuante de Zephyrn":
			esfera(arv, Vector3(0,9.6,0), 0.42, material("cristal",Color(0.7,1,0.9),0.2,1.4))
	colisao_caixa(arv, Vector3(0,2.5,0), Vector3(1.1,5.0,1.1))

func _criar_barril(pai: Node, pos: Vector3) -> RigidBody3D:
	var rb := RigidBody3D.new(); rb.position = pos; rb.mass = 8
	var cs := CollisionShape3D.new(); var sh := CylinderShape3D.new(); sh.radius = 0.55; sh.height = 1.25
	cs.shape = sh; rb.add_child(cs)
	if modelos.has("wooden_barrels_01"):
		_instanciar_modelo("wooden_barrels_01", rb, Vector3(0,-0.62,0), 0.55, randf()*TAU)
	else:
		cilindro(rb, Vector3.ZERO, 0.55, 1.25, material("madeira"))
	rb.set_meta("quebravel", true); rb.set_meta("hp", 20.0)
	pai.add_child(rb)
	return rb

func _atualizar_construcoes() -> void:
	if player == null: return
	for ci in CIDADES.size():
		var c: Dictionary = CIDADES[ci]
		var dist: float = Vector2(player.global_position.x,player.global_position.z).distance_to(c.pos)
		var chave := "cidade" + str(ci)
		if dist < 900.0 and not construcoes.has(chave):
			construcoes[chave] = _criar_cidade(c)
		elif dist > 1400.0 and construcoes.has(chave):
			construcoes[chave].queue_free(); construcoes.erase(chave)
	for pi in PORTOS.size():
		var p: Dictionary = PORTOS[pi]
		var dist2: float = Vector2(player.global_position.x,player.global_position.z).distance_to(p.pos)
		var chave2 := "porto" + str(pi)
		if dist2 < 900.0 and not construcoes.has(chave2):
			construcoes[chave2] = _criar_porto(p)
		elif dist2 > 1400.0 and construcoes.has(chave2):
			construcoes[chave2].queue_free(); construcoes.erase(chave2)

func _criar_cidade(c: Dictionary) -> Node3D:
	var raiz := Node3D.new()
	var cont: Dictionary = CONTINENTES[c.cont]
	var base_y := altura_em(c.pos.x,c.pos.y)
	raiz.position = Vector3(c.pos.x, base_y, c.pos.y)
	add_child(raiz)
	var pedra := material("paralelepipedo", Color(1.08,1.05,1.0))
	var pedra_escura := material("paralelepipedo", Color(0.72,0.74,0.82))
	# praca: disco de pedra + aneis concentricos + raios + borda
	var praca := cilindro(raiz, Vector3(0,0.16,0), 47, 0.34, pedra)
	praca.scale.z = 0.86
	for raio_anel in [14.0, 26.0, 38.0]:
		var anel := toro(raiz, Vector3(0,0.36,0), raio_anel-0.55, raio_anel+0.55, pedra_escura)
		anel.scale = Vector3(1,0.32,0.86)
	var borda := toro(raiz, Vector3(0,0.42,0), 45.6, 47.2, material_cor(cont.cor.darkened(0.1),0.25))
	borda.scale = Vector3(1,0.4,0.86)
	for i in 8:
		var ang := TAU*float(i)/8.0
		var raio_path := caixa(raiz, Vector3(cos(ang)*24,0.35,sin(ang)*24*0.86), Vector3(46,0.10,2.6), pedra_escura)
		raio_path.rotation.y = -ang
	# fonte com borda, agua animada, jatos de particulas e estatua
	cilindro(raiz, Vector3(0,0.75,0), 6.0, 1.5, material("pedra", Color(1.1,1.08,1.02)))
	var borda_fonte := toro(raiz, Vector3(0,1.52,0), 5.35, 6.15, pedra)
	borda_fonte.scale.y = 0.55
	var agua_fonte := cilindro(raiz, Vector3(0,1.42,0), 5.35, 0.22, material("agua",Color(0.55,0.85,1.05),0.12,0.35))
	agua_fonte.set_meta("agua_fonte", true)
	cilindro_taper(raiz, Vector3(0,3.1,0), 0.42, 0.75, 3.4, material("pedra"))
	cilindro(raiz, Vector3(0,4.95,0), 2.15, 0.4, pedra)
	cilindro(raiz, Vector3(0,5.22,0), 1.9, 0.18, material("agua",Color(0.6,0.9,1.05),0.12,0.4))
	esfera(raiz, Vector3(0,6.35,0), 0.85, material_cor(cont.cor,1.1))
	cone(raiz, Vector3(0,7.55,0), 0.42, 1.5, material_cor(Color(1,0.85,0.45),1.2))
	var jato := GPUParticles3D.new()
	jato.amount = [24,60,110,170][int(gfx.particulas)]
	jato.lifetime = 1.15; jato.local_coords = false
	jato.visibility_aabb = AABB(Vector3(-9,-2,-9), Vector3(18,16,18))
	var jppm := ParticleProcessMaterial.new()
	jppm.direction = Vector3(0,1,0); jppm.spread = 13.0
	jppm.initial_velocity_min = 7.5; jppm.initial_velocity_max = 10.5
	jppm.gravity = Vector3(0,-13,0)
	jppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	jppm.emission_sphere_radius = 0.7
	jppm.scale_min = 0.7; jppm.scale_max = 1.3
	jato.process_material = jppm
	var jquad := QuadMesh.new(); jquad.size = Vector2(0.17,0.42)
	var jquad_mat := material_cor(Color(0.75,0.92,1),0.7,0.75).duplicate() as StandardMaterial3D
	jquad_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	jquad.material = jquad_mat
	jato.draw_pass_1 = jquad
	jato.position = Vector3(0,5.5,0)
	raiz.add_child(jato)
	# casas em anel olhando p/ praca
	var r := RandomNumberGenerator.new(); r.seed = int(c.pos.x) ^ int(c.pos.y)
	var qtd := 16 if c.capital else 9
	for i in qtd:
		var ang := TAU*float(i)/float(qtd) + r.randf_range(-0.10,0.10)
		var dist := r.randf_range(64,122) if c.capital else r.randf_range(56,94)
		_criar_casa(raiz, Vector3(cos(ang)*dist,0,sin(ang)*dist), cont, r, c.capital and i==0)
	if c.capital:
		_criar_castelo(raiz, Vector3(0,0,-168), cont)
	# bancas de mercado, bancos, floreiras, cercas, caixas e barris
	for i in 4:
		var ang3 := TAU*float(i)/4.0 + 0.42
		var pos_banca := Vector3(cos(ang3)*34,0,sin(ang3)*34*0.86)
		var banca := Node3D.new(); banca.position = pos_banca; banca.rotation.y = -ang3+PI/2
		raiz.add_child(banca)
		caixa(banca, Vector3(0,1.15,0), Vector3(5.4,0.35,2.6), material("madeira"))
		caixa(banca, Vector3(0,0.55,0), Vector3(5.0,0.9,2.2), material("madeira_escura"))
		for sx in [-2.5,2.5]:
			cilindro(banca, Vector3(sx,2.0,-1.05), 0.13, 4.0, material("madeira_escura"))
			cilindro(banca, Vector3(sx,2.0,1.05), 0.13, 4.0, material("madeira_escura"))
		for faixa_i in 5:
			var toldo := caixa(banca, Vector3(-2.4+faixa_i*1.2,4.25,0), Vector3(1.24,0.14,3.5),
				material_cor(cont.cor if faixa_i%2==0 else Color(0.96,0.92,0.84)))
			toldo.rotation.x = 0.30
		for j in 7:
			esfera(banca, Vector3(r.randf_range(-2.3,2.3),1.62,r.randf_range(-0.8,0.8)), 0.34,
				material_cor([Color(1,0.5,0.3),Color(1,0.8,0.35),Color(0.55,0.85,0.4),Color(0.8,0.5,1)][j%4]))
	for i in 6:
		var ang4 := TAU*float(i)/6.0 + 0.26
		var pos_banco := Vector3(cos(ang4)*19,0,sin(ang4)*19*0.86)
		var banco := caixa(raiz, pos_banco+Vector3(0,0.85,0), Vector3(3.6,0.22,1.0), material("madeira"))
		banco.rotation.y = -ang4
		caixa(raiz, pos_banco+Vector3(0,0.4,0), Vector3(3.2,0.8,0.7), material("pedra"))
		# floreira com flores
		var pos_flor := Vector3(cos(ang4+0.5)*42,0,sin(ang4+0.5)*42*0.86)
		cilindro_taper(raiz, pos_flor+Vector3(0,0.65,0), 1.5, 1.15, 1.3, material("pedra"), 12)
		esfera(raiz, pos_flor+Vector3(0,1.55,0), 1.35, material("folhagem_verde",Color(0.95,1.1,0.9)), Vector3(1.15,0.62,1.15))
		for j in 6:
			esfera(raiz, pos_flor+Vector3(r.randf_range(-1.1,1.1),1.95,r.randf_range(-1.1,1.1)), 0.24,
				material_cor([Color(1,0.5,0.62),Color(1,0.85,0.4),Color(0.85,0.6,1)][j%3],0.7))
	for i in 10:
		var ang5 := r.randf()*TAU
		var pos_caixa := Vector3(cos(ang5)*r.randf_range(48,58),0,sin(ang5)*r.randf_range(42,52))
		if modelos.has("wooden_crate_01") and i % 2 == 0:
			_instanciar_modelo("wooden_crate_01", raiz, pos_caixa, 2.2, r.randf()*TAU)
		else:
			var cx := caixa(raiz, pos_caixa+Vector3(0,0.85,0), Vector3(1.7,1.7,1.7), material("madeira"))
			cx.rotation.y = r.randf()*TAU
		if i % 3 == 0:
			var cx2 := caixa(raiz, pos_caixa+Vector3(0.3,2.4,0.2), Vector3(1.25,1.25,1.25), material("madeira_escura"))
			cx2.rotation.y = r.randf()*TAU
	# bandeiras ondulando + lanternas com poste, vidro quente e luz
	for i in 6:
		var ang2 := TAU*float(i)/6.0
		var pos := Vector3(cos(ang2)*40,0,sin(ang2)*40*0.86)
		cilindro_taper(raiz, pos+Vector3(0,0.5,0), 0.55, 0.75, 1.0, material("pedra"), 10)
		cilindro(raiz, pos+Vector3(0,4.4,0), 0.15, 8.8, material("madeira_escura"))
		esfera(raiz, pos+Vector3(0,9.05,0), 0.30, material_cor(Color(1,0.82,0.4),1.4))
		var band := caixa(raiz, pos+Vector3(1.65,8.05,0), Vector3(3.3,1.85,0.08), material_cor(cont.cor,0.35))
		caixa(band, Vector3(0,0,0.06), Vector3(3.3,0.5,0.03), material_cor(Color(0.97,0.93,0.85),0.3))
		esfera(band, Vector3(-0.7,0,0.08), 0.42, material_cor(Color(1,0.85,0.45),1.0), Vector3(1,1,0.25))
		band.set_meta("bandeira", true)
		# lanterna pendurada
		var braco_l := caixa(raiz, pos+Vector3(-0.85,6.6,0), Vector3(1.9,0.16,0.16), material("madeira_escura"))
		braco_l.rotation.y = -ang2
		var pos_luz := pos + Vector3(cos(ang2+PI/2)*0.0,0,0) + Vector3(-1.7*cos(ang2),6.0,-1.7*sin(ang2)*0.0)
		caixa(raiz, pos+Vector3(-1.7,6.05,0), Vector3(0.72,0.95,0.72), material_cor(Color(1,0.78,0.42),2.6))
		cone(raiz, pos+Vector3(-1.7,6.85,0), 0.72, 0.7, material("madeira_escura"), 4).rotation.y = PI/4
		var luz := OmniLight3D.new(); luz.light_color = Color(1,0.76,0.44); luz.light_energy = 1.05; luz.omni_range = 19
		luz.position = pos+Vector3(-1.7,6.05,0); raiz.add_child(luz)
	# arvores reais emoldurando a praca (hero props CC0)
	var id_arvore_cidade := "fir_sapling" if c.cont == 1 else "island_tree_02"
	if modelos.has(id_arvore_cidade) and c.cont != 2:
		for i in 7:
			var ang_a := TAU*float(i)/7.0 + 0.31
			var pos_a := Vector3(cos(ang_a)*57,0,sin(ang_a)*57*0.86)
			var esc_a := 8.6 if id_arvore_cidade == "fir_sapling" else 4.3
			_instanciar_modelo(id_arvore_cidade, raiz, pos_a, esc_a * r.randf_range(0.85,1.15), r.randf()*TAU)
			cilindro_taper(raiz, pos_a+Vector3(0,0.55,0), 2.6, 3.1, 1.1, material("pedra"), 14)
	# moinho de vento medieval
	var moinho := Node3D.new(); moinho.position = Vector3(-86,0,64); moinho.rotation.y = 0.7; raiz.add_child(moinho)
	cilindro_taper(moinho, Vector3(0,11,0), 5.2, 7.2, 22, material(cont.parede, Color(1.05,1.02,0.98)), 14)
	cone(moinho, Vector3(0,26.5,0), 7.6, 9, material(cont.telhado, Color(1.08,1.05,1.0)), 14)
	caixa(moinho, Vector3(0,3.4,6.4), Vector3(3.2,6.2,0.4), material("madeira_escura"))
	caixa(moinho, Vector3(0,14,5.6), Vector3(2.2,3.0,0.4), material_cor(Color(1,0.82,0.45),2.0))
	var pas := Node3D.new(); pas.position = Vector3(0,21.5,6.2); moinho.add_child(pas)
	pas.add_to_group("moinho_pas")
	for i in 4:
		var pa := caixa(pas, Vector3(0,6.8,0), Vector3(2.6,13.5,0.18), material("madeira"))
		var suporte := Node3D.new(); suporte.rotation.z = i*PI/2 + 0.4; pas.add_child(suporte)
		pas.remove_child(pa); suporte.add_child(pa)
		esfera(pas, Vector3.ZERO, 0.9, material("madeira_escura"))
	# carrocas de mercado com rodas e feno
	for cfg_carroca in [[Vector3(44,0,26),0.5],[Vector3(-38,0,-30),-0.9]]:
		var carroca := Node3D.new(); carroca.position = cfg_carroca[0]; carroca.rotation.y = float(cfg_carroca[1]); raiz.add_child(carroca)
		caixa(carroca, Vector3(0,1.7,0), Vector3(5.6,0.35,3.0), material("madeira"))
		for sx in [-1,1]:
			caixa(carroca, Vector3(0,2.5,sx*1.45), Vector3(5.6,1.3,0.18), material("madeira_escura"))
			var roda := toro(carroca, Vector3(sx*0.4,1.25,1.75), 0.85, 1.25, material("madeira_escura"))
			var roda2 := toro(carroca, Vector3(sx*0.4,1.25,-1.75), 0.85, 1.25, material("madeira_escura"))
		caixa(carroca, Vector3(3.9,1.15,0.8), Vector3(3.4,0.22,0.22), material("madeira_escura")).rotation.z = -0.22
		caixa(carroca, Vector3(3.9,1.15,-0.8), Vector3(3.4,0.22,0.22), material("madeira_escura")).rotation.z = -0.22
		esfera(carroca, Vector3(-0.6,2.9,0), 1.55, material_cor(Color(0.92,0.76,0.42)), Vector3(1.5,0.72,0.95))
		caixa(carroca, Vector3(1.7,2.7,0.5), Vector3(1.5,1.5,1.5), material("madeira")).rotation.y = 0.3
	_detalhes_cidade(raiz, c, cont, r)
	_criar_npc(raiz, Vector3(10,0.35,9), cont.rainha if c.capital else "Guarda da Vila", cont.cor)
	_criar_npc(raiz, Vector3(-13,0.35,11), "Ferreiro(a) — Forja [F]", Color(1,0.6,0.25))
	_criar_npc(raiz, Vector3(17,0.35,-11), "Mercador(a)", Color(0.5,0.9,0.6))
	_criar_npc(raiz, Vector3(-19,0.35,-9), "Curandeiro(a)", Color(0.6,0.85,1))
	var rotulo := Label3D.new(); rotulo.text = c.nome; rotulo.font_size = 92
	rotulo.position = Vector3(0,26,0); rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.modulate = Color(1,0.92,0.7); rotulo.outline_size = 14
	raiz.add_child(rotulo)
	return raiz

func _janela_casa(casa: Node3D, pos: Vector3, rot_y: float) -> void:
	var jan := Node3D.new(); jan.position = pos; jan.rotation.y = rot_y; casa.add_child(jan)
	caixa(jan, Vector3(0,0,0), Vector3(1.9,2.3,0.18), material("madeira_escura"))
	caixa(jan, Vector3(0,0,0.08), Vector3(1.55,1.95,0.12), material_cor(Color(1,0.80,0.42),2.1))
	caixa(jan, Vector3(0,0,0.16), Vector3(0.12,1.95,0.05), material("madeira_escura"))
	caixa(jan, Vector3(0,0,0.16), Vector3(1.55,0.12,0.05), material("madeira_escura"))
	caixa(jan, Vector3(0,1.28,0.12), Vector3(2.2,0.22,0.42), material("madeira"))
	caixa(jan, Vector3(0,-1.32,0.22), Vector3(2.1,0.34,0.55), material("madeira"))
	for i in 4:
		esfera(jan, Vector3(-0.75+i*0.5,-1.02,0.30), 0.20,
			material_cor([Color(1,0.5,0.62),Color(1,0.85,0.4),Color(0.95,0.45,0.35)][i%3],0.8))
	for sx in [-1,1]:
		caixa(jan, Vector3(sx*1.28,0,0.05), Vector3(0.55,2.1,0.10), material("madeira"))

func _criar_casa(raiz: Node3D, pos: Vector3, cont: Dictionary, r: RandomNumberGenerator, grande := false) -> void:
	var casa := Node3D.new(); casa.position = pos
	raiz.add_child(casa)
	if pos.length() > 1.0: casa.look_at(raiz.global_position + Vector3(0,pos.y,0), Vector3.UP)
	var larg := r.randf_range(11,16) * (1.5 if grande else 1.0)
	var alt := r.randf_range(7,11) * (1.4 if grande else 1.0)
	var prof := r.randf_range(10,14)
	var parede := material(cont.parede, Color(1.05,1.02,0.98).lerp(Color(1.14,1.06,0.94), r.randf()))
	var viga := material("madeira_escura")
	# fundacao de pedra + paredes + vigas de madeira (enxaimel)
	caixa(casa, Vector3(0,0.65,0), Vector3(larg+0.9,1.3,prof+0.9), material("pedra",Color(1.05,1.04,1.0)))
	caixa(casa, Vector3(0,alt/2+0.8,0), Vector3(larg,alt,prof), parede)
	for sx in [-1,1]:
		for sz in [-1,1]:
			caixa(casa, Vector3(sx*(larg/2-0.12),alt/2+0.8,sz*(prof/2-0.12)), Vector3(0.5,alt,0.5), viga)
		caixa(casa, Vector3(sx*larg*0.24,alt/2+0.8,prof/2+0.06), Vector3(0.34,alt,0.16), viga)
	caixa(casa, Vector3(0,alt*0.52+0.8,prof/2+0.06), Vector3(larg,0.42,0.16), viga)
	caixa(casa, Vector3(0,alt+0.72,prof/2+0.06), Vector3(larg+0.4,0.5,0.2), viga)
	caixa(casa, Vector3(0,1.45,prof/2+0.06), Vector3(larg,0.42,0.16), viga)
	# telhado com beiral, cumeeira e acabamento
	var telhado := MeshInstance3D.new(); var prism := PrismMesh.new()
	prism.size = Vector3(larg+3.0, alt*0.66, prof+3.0)
	telhado.mesh = prism; telhado.material_override = material(cont.telhado, Color(1.06,1.04,1.0))
	telhado.position.y = alt + 0.8 + alt*0.33; telhado.rotation.y = PI/2
	casa.add_child(telhado)
	var cume := cilindro(casa, Vector3(0,alt+0.8+alt*0.66,0), 0.34, larg+3.1, viga)
	cume.rotation.z = PI/2
	for sx in [-1,1]:
		esfera(casa, Vector3(sx*(larg/2+1.55),alt+0.8+alt*0.66,0), 0.42, material_cor(cont.cor,0.8))
		var beiral := caixa(casa, Vector3(0,alt+0.95,sx*(prof/2+1.35)), Vector3(larg+3.0,0.24,0.5), viga)
	# porta com moldura, macaneta, degrau e lampada
	caixa(casa, Vector3(0,2.85,prof/2+0.10), Vector3(3.0,4.9,0.26), viga)
	caixa(casa, Vector3(0,2.75,prof/2+0.24), Vector3(2.35,4.35,0.22), material("madeira"))
	caixa(casa, Vector3(0,3.9,prof/2+0.38), Vector3(1.1,1.1,0.08), material_cor(Color(1,0.82,0.45),1.9))
	esfera(casa, Vector3(0.82,2.7,prof/2+0.48), 0.16, material_cor(Color(1,0.82,0.4),1.2))
	caixa(casa, Vector3(0,0.35,prof/2+1.05), Vector3(3.6,0.7,2.0), material("pedra"))
	caixa(casa, Vector3(2.05,4.6,prof/2+0.45), Vector3(0.55,0.72,0.55), material_cor(Color(1,0.78,0.42),2.6))
	cone(casa, Vector3(2.05,5.25,prof/2+0.45), 0.55, 0.55, viga, 4).rotation.y = PI/4
	# janelas quentes frente/lados/fundos + segundo andar
	for sx in [-1,1]:
		_janela_casa(casa, Vector3(sx*larg*0.31,alt*0.40+0.8,prof/2+0.10), 0)
		_janela_casa(casa, Vector3(sx*(larg/2+0.10),alt*0.52+0.8,0), sx*PI/2)
		if alt > 8.5:
			_janela_casa(casa, Vector3(sx*larg*0.28,alt*0.80+0.8,prof/2+0.10), 0)
	# chamine com fumaca leve
	var pos_chamine := Vector3(larg*0.32,alt+2.6,-prof*0.2)
	caixa(casa, pos_chamine, Vector3(1.5,4.8,1.5), material(cont.parede,Color(0.92,0.9,0.88)))
	caixa(casa, pos_chamine+Vector3(0,2.55,0), Vector3(1.9,0.4,1.9), material("pedra"))
	var fumaca := GPUParticles3D.new()
	fumaca.amount = [6,14,24,36][int(gfx.particulas)]
	fumaca.lifetime = 3.4; fumaca.local_coords = false
	fumaca.visibility_aabb = AABB(Vector3(-8,-2,-8), Vector3(16,20,16))
	var fppm := ParticleProcessMaterial.new()
	fppm.direction = Vector3(0.22,1,0.08); fppm.spread = 9.0
	fppm.initial_velocity_min = 1.7; fppm.initial_velocity_max = 2.7
	fppm.gravity = Vector3(0,0.55,0)
	fppm.scale_min = 0.8; fppm.scale_max = 2.1
	fppm.color = Color(0.92,0.93,0.96,0.42)
	fumaca.process_material = fppm
	var fquad := QuadMesh.new(); fquad.size = Vector2(1.15,1.15)
	var fquad_mat := material_cor(Color(0.92,0.93,0.96),0,0.30).duplicate() as StandardMaterial3D
	fquad_mat.albedo_texture = textura_suave
	fquad_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	fquad_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fquad.material = fquad_mat
	fumaca.draw_pass_1 = fquad
	fumaca.position = pos_chamine + Vector3(0,2.9,0)
	casa.add_child(fumaca)
	# segundo andar saliente (enxaimel) + dormer no telhado
	if alt > 8.0:
		caixa(casa, Vector3(0,alt*0.78+0.8,prof/2+0.55), Vector3(larg*0.92,alt*0.42,1.1), parede)
		caixa(casa, Vector3(0,alt*0.58+0.8,prof/2+0.62), Vector3(larg*0.96,0.45,1.3), viga)
		for sx in [-1,1]:
			var mao := caixa(casa, Vector3(sx*larg*0.38,alt*0.50+0.8,prof/2+0.35), Vector3(0.34,2.4,0.34), viga)
			mao.rotation.x = 0.6
	var dormer := Node3D.new(); dormer.position = Vector3(-larg*0.26,alt+2.5,prof*0.30); casa.add_child(dormer)
	caixa(dormer, Vector3.ZERO, Vector3(2.6,2.8,2.2), parede)
	_janela_casa(dormer, Vector3(0,0.1,1.15), 0)
	var tel_dormer := MeshInstance3D.new(); var prism_d := PrismMesh.new()
	prism_d.size = Vector3(3.4,1.7,3.0); tel_dormer.mesh = prism_d
	tel_dormer.material_override = material(cont.telhado, Color(1.08,1.05,1.0))
	tel_dormer.position.y = 2.25; tel_dormer.rotation.y = PI/2; dormer.add_child(tel_dormer)
	# toldo listrado sobre a porta + placa pendurada + jardim
	for faixa_i in 5:
		var toldo_c := caixa(casa, Vector3(-2.4+faixa_i*1.2,5.85,prof/2+1.55), Vector3(1.24,0.13,3.1),
			material_cor(cont.cor if faixa_i%2==0 else Color(0.96,0.92,0.84)))
		toldo_c.rotation.x = 0.42
	cilindro(casa, Vector3(-2.9,5.1,prof/2+0.7), 0.10, 1.7, viga).rotation.z = PI/2
	caixa(casa, Vector3(-3.6,4.15,prof/2+0.7), Vector3(1.35,1.05,0.12), material("madeira"))
	esfera(casa, Vector3(-3.6,4.15,prof/2+0.82), 0.34, material_cor(cont.cor,0.9), Vector3(1,1,0.3))
	for i in 8:
		esfera(casa, Vector3(-larg*0.42+i*larg*0.12,0.55,prof/2+2.2), 0.42,
			material("folhagem_verde", Color(0.9,1.08,0.85)), Vector3(1.15,0.7,1.15))
		if i % 2 == 0:
			esfera(casa, Vector3(-larg*0.42+i*larg*0.12,0.95,prof/2+2.35), 0.20,
				material_cor([Color(1,0.5,0.62),Color(1,0.85,0.4),Color(0.85,0.6,1)][i%3],0.8))
	# caminho de pedras ate a porta
	for i in 4:
		var degrau := cilindro(casa, Vector3(sin(i*1.7)*0.35,0.14,prof/2+2.6+i*1.35), 0.95, 0.26, material("pedra",Color(1.05,1.03,0.98)))
		degrau.scale.z = 0.78
	# cerca + caixas/barril ao lado da casa
	for i in 5:
		caixa(casa, Vector3(-larg*0.62+i*1.55,0.95,prof/2+3.4), Vector3(0.22,1.9,0.22), viga)
	caixa(casa, Vector3(-larg*0.62+3.1,1.45,prof/2+3.4), Vector3(7.2,0.2,0.14), material("madeira"))
	caixa(casa, Vector3(-larg*0.62+3.1,0.75,prof/2+3.4), Vector3(7.2,0.2,0.14), material("madeira"))
	caixa(casa, Vector3(larg*0.58,0.85,prof/2+1.3), Vector3(1.7,1.7,1.7), material("madeira")).rotation.y = 0.4
	cilindro(casa, Vector3(larg*0.58+1.9,0.8,prof/2+1.1), 0.62, 1.6, material("madeira"))
	var aro := toro(casa, Vector3(larg*0.58+1.9,1.25,prof/2+1.1), 0.56, 0.68, viga)
	aro.scale.y = 0.35
	colisao_caixa(casa, Vector3(0,alt/2+0.8,0), Vector3(larg,alt+1.6,prof))

func _criar_castelo(raiz: Node3D, pos: Vector3, cont: Dictionary) -> void:
	var cast := Node3D.new(); cast.position = pos; raiz.add_child(cast)
	var parede := material(cont.parede, Color(1.08,1.05,1.0))
	var pedra := material("pedra", Color(1.1,1.08,1.02))
	var viga := material("madeira_escura")
	# muralha frontal com ameias e caminho de ronda
	caixa(cast, Vector3(0,9,26), Vector3(96,18,7), parede)
	caixa(cast, Vector3(0,18.6,26), Vector3(98,1.4,9), pedra)
	for i in 13:
		caixa(cast, Vector3(-45+i*7.5,20.6,29.2), Vector3(4.2,3.0,1.8), parede)
	# portao em arco: pilares, lintel, grades e portas abertas
	for sx in [-1,1]:
		caixa(cast, Vector3(sx*8.5,10,29.8), Vector3(5,20,3.5), pedra)
		esfera(cast, Vector3(sx*8.5,21.2,29.8), 1.5, material_cor(Color(1,0.82,0.45),1.5))
		var porta := caixa(cast, Vector3(sx*7.4,6.5,33.5), Vector3(6.4,13,0.7), material("madeira_escura"))
		porta.rotation.y = sx*0.85
	caixa(cast, Vector3(0,20.5,29.8), Vector3(22,3.4,3.8), pedra)
	for i in 7:
		cilindro(cast, Vector3(-5.4+i*1.8,15.8,30.2), 0.16, 6.5, material_cor(Color(0.25,0.26,0.32)))
	esfera(cast, Vector3(0,20.5,32.1), 1.7, material_cor(cont.cor,1.6), Vector3(1,1,0.35))
	# torres dos cantos + torres da muralha
	for sx in [-1,1]:
		for cfg_t in [[sx*34.0,6.0,52.0,9.5],[sx*47.0,26.0,38.0,7.5]]:
			cilindro_taper(cast, Vector3(cfg_t[0],cfg_t[2]/2,cfg_t[1]), cfg_t[3]*0.86, cfg_t[3], cfg_t[2], parede, 20)
			var anel_t := toro(cast, Vector3(cfg_t[0],cfg_t[2]-1.2,cfg_t[1]), cfg_t[3]*0.82, cfg_t[3]*1.02, pedra)
			anel_t.scale.y = 0.4
			cone(cast, Vector3(cfg_t[0],cfg_t[2]+8.5,cfg_t[1]), cfg_t[3]+2.6, 17, material(cont.telhado,Color(1.08,1.05,1.0)), 20)
			esfera(cast, Vector3(cfg_t[0],cfg_t[2]+17.4,cfg_t[1]), 0.85, material_cor(Color(1,0.85,0.45),1.8))
			for j in 3:
				caixa(cast, Vector3(cfg_t[0],12+j*13,cfg_t[1]+cfg_t[3]*0.92), Vector3(1.9,3.4,0.4),
					material_cor(Color(1,0.82,0.45),2.2))
	# torreao central imponente com pinaculo e cristal
	caixa(cast, Vector3(0,21,-2), Vector3(56,42,36), parede)
	caixa(cast, Vector3(0,42.7,-2), Vector3(59,1.6,39), pedra)
	for i in 8:
		caixa(cast, Vector3(-24.5+i*7,44.8,15.8), Vector3(4.0,3.0,1.8), parede)
	cilindro_taper(cast, Vector3(0,56,-2), 9.5, 12.5, 27, parede, 20)
	cone(cast, Vector3(0,79,-2), 14.5, 20, material(cont.telhado,Color(1.1,1.06,1.0)), 20)
	esfera(cast, Vector3(0,91,-2), 1.9, material("cristal",Color(1,0.9,0.55),0.2,2.0))
	var luz_cristal := OmniLight3D.new(); luz_cristal.light_color = cont.cor
	luz_cristal.light_energy = 1.4; luz_cristal.omni_range = 55
	luz_cristal.position = Vector3(0,91,-2); cast.add_child(luz_cristal)
	# janelas em grade, bandeiroes e tochas
	for linha in 3:
		for i in 7:
			caixa(cast, Vector3(-21+i*7,15+linha*11,16.35), Vector3(2.7,4.6,0.4), viga)
			caixa(cast, Vector3(-21+i*7,15+linha*11,16.55), Vector3(2.1,4.0,0.25),
				material_cor(Color(1,0.82,0.45),2.1))
	for sx in [-1,1]:
		var band := caixa(cast, Vector3(sx*15,30,17.2), Vector3(5.5,15,0.25), material_cor(cont.cor,0.45))
		caixa(band, Vector3(0,2.5,0.18), Vector3(5.5,2.2,0.1), material_cor(Color(0.97,0.93,0.85),0.35))
		esfera(band, Vector3(0,-1.5,0.2), 1.6, material_cor(Color(1,0.85,0.45),1.2), Vector3(1,1,0.25))
		caixa(cast, Vector3(sx*13,10.5,31.8), Vector3(0.9,1.5,0.9), material_cor(Color(1,0.62,0.25),2.8))
		var tocha := OmniLight3D.new(); tocha.light_color = Color(1,0.66,0.34)
		tocha.light_energy = 1.5; tocha.omni_range = 26
		tocha.position = Vector3(sx*13,11.5,32.5); cast.add_child(tocha)
	colisao_caixa(cast, Vector3(0,21,2), Vector3(98,44,62))

func _criar_npc(pai: Node3D, pos: Vector3, nome: String, cor: Color) -> Node3D:
	var npc := Node3D.new(); npc.position = pos; npc.scale = Vector3.ONE*1.3
	npc.rotation.y = atan2(-pos.x, -pos.z) if pos.length() > 2.0 else 0.0
	pai.add_child(npc)
	var arma_tipo := "Cajado" if nome.contains("Curandeiro") else ("Espada" if nome.contains("Guarda") or nome.contains("Capitão") else "Lâminas")
	var refs := {}
	if modelos.has("cavaleiro"):
		var inst_n: Node3D = (modelos["cavaleiro"] as PackedScene).instantiate()
		inst_n.scale = Vector3.ONE * 0.95
		inst_n.rotation.y = PI
		npc.add_child(inst_n)
		_tingir_modelo(inst_n, cor)
		var aps_n := inst_n.find_children("*", "AnimationPlayer", true, false)
		if not aps_n.is_empty():
			var ap_n := aps_n[0] as AnimationPlayer
			if ap_n.has_animation("Idle"):
				ap_n.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
				ap_n.play("Idle")
	else:
		refs = _montar_humanoide(npc, cor, cor.lightened(0.45), arma_tipo, false)
	var rot := Label3D.new(); rot.text = nome; rot.font_size = 38; rot.position.y = 3.35
	rot.billboard = BaseMaterial3D.BILLBOARD_ENABLED; rot.outline_size = 8
	rot.modulate = Color(1,0.96,0.85)
	npc.add_child(rot)
	var marcador := Label3D.new()
	marcador.text = "!" if nome.contains("Forja") or nome.contains("Capitão") else "◆"
	marcador.font_size = 72; marcador.position.y = 3.95
	marcador.billboard = BaseMaterial3D.BILLBOARD_ENABLED; marcador.outline_size = 10
	marcador.modulate = Color(1,0.82,0.3)
	npc.add_child(marcador)
	npc.set_meta("nome", nome)
	npc.set_meta("refs", refs)
	npc.set_meta("marcador", marcador)
	npc.set_meta("fase", randf()*TAU)
	npcs.append(npc)
	return npc

func _criar_porto(p: Dictionary) -> Node3D:
	var raiz := Node3D.new()
	raiz.position = Vector3(p.pos.x, maxf(altura_em(p.pos.x,p.pos.y),1.5), p.pos.y)
	add_child(raiz)
	caixa(raiz, Vector3(0,0.6,26), Vector3(10,1.2,62), material("madeira"))
	for i in 7:
		cilindro(raiz, Vector3(-4.4,0.2,2+i*9), 0.42, 4.5, material("madeira_escura"))
		cilindro(raiz, Vector3(4.4,0.2,2+i*9), 0.42, 4.5, material("madeira_escura"))
	# barco
	var barco := Node3D.new(); barco.position = Vector3(13,0.8,42); barco.set_meta("barco", true); raiz.add_child(barco)
	caixa(barco, Vector3(0,1.6,0), Vector3(7,3.2,22), material("madeira_escura"))
	caixa(barco, Vector3(0,3.5,0), Vector3(8,0.5,23), material("madeira"))
	cilindro(barco, Vector3(0,10,0), 0.32, 15, material("madeira_escura"))
	caixa(barco, Vector3(0,11,0.3), Vector3(8.5,9,0.18), material_cor(Color(0.96,0.92,0.82)))
	_detalhes_porto(raiz, p)
	_criar_npc(raiz, Vector3(0,1.2,8), "Capitão do Porto [F]", Color(0.4,0.7,1))
	var rot := Label3D.new(); rot.text = p.nome; rot.font_size = 80; rot.position.y = 18
	rot.billboard = BaseMaterial3D.BILLBOARD_ENABLED; rot.outline_size = 12
	raiz.add_child(rot)
	return raiz

# ---------- interface ----------
func estilo(cor: Color, raio := 16, borda := Color(0.92,0.76,0.42,0.95)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = cor; s.corner_radius_top_left = raio
	s.corner_radius_top_right = raio; s.corner_radius_bottom_left = raio; s.corner_radius_bottom_right = raio
	s.border_color = borda; s.set_border_width_all(2)
	s.content_margin_left = 14; s.content_margin_right = 14; s.content_margin_top = 10; s.content_margin_bottom = 10
	return s

func rotulo(pai: Node, texto: String, tam := 22, cor := Color.WHITE) -> Label:
	var l := Label.new(); l.text = texto; l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_shadow_color", Color(0,0,0,0.8))
	l.add_theme_constant_override("shadow_offset_x", 2); l.add_theme_constant_override("shadow_offset_y", 2)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pai.add_child(l); return l

func botao(pai: Node, texto: String, tam := 22) -> Button:
	var b := Button.new(); b.text = texto; b.custom_minimum_size = Vector2(150,54); b.size = Vector2(150,54)
	b.add_theme_font_size_override("font_size", tam)
	b.add_theme_stylebox_override("normal", estilo(Color(0.03,0.05,0.09,0.78)))
	b.add_theme_stylebox_override("hover", estilo(Color(0.10,0.14,0.22,0.92)))
	b.add_theme_stylebox_override("pressed", estilo(Color(0.45,0.3,0.1,0.97)))
	b.add_theme_color_override("font_color", Color.WHITE)
	pai.add_child(b); return b

func painel_base(titulo: String) -> VBoxContainer:
	var camada := CanvasLayer.new(); camada.layer = 20; add_child(camada)
	var fundo := ColorRect.new(); fundo.color = Color(0.02,0.05,0.1,0.72)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT); camada.add_child(fundo)
	var painel := PanelContainer.new()
	painel.set_anchors_preset(Control.PRESET_CENTER)
	painel.position = Vector2(-430,-300); painel.size = Vector2(860,600)
	painel.add_theme_stylebox_override("panel", estilo(Color(0.05,0.1,0.18,0.97),20))
	camada.add_child(painel)
	var scroll := ScrollContainer.new(); painel.add_child(scroll)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation",12)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	rotulo(v, titulo, 36, Color(1,0.88,0.55))
	camada.visible = false
	ui[titulo] = camada
	return v

func fechar_paineis() -> void:
	for k in ui:
		if k in ["hud_camada","hud_editor"]: continue
		if ui[k] is CanvasLayer: ui[k].visible = false

func registrar_hud(id: String, controle: Control, fx: float, fy: float) -> void:
	controle.set_meta("hud_id", id)
	hud_elementos[id] = controle
	if not hud_layout.has(id):
		hud_layout[id] = {"fx":fx,"fy":fy,"escala":1.0,"opacidade":1.0,"visivel":true}
	controle.mouse_filter = Control.MOUSE_FILTER_STOP if id != "minimapa" else Control.MOUSE_FILTER_IGNORE

func aplicar_layout_hud() -> void:
	var vp := get_viewport().get_visible_rect().size
	for id in hud_elementos:
		var c: Control = hud_elementos[id]
		var l: Dictionary = hud_layout.get(id, {"fx":0.5,"fy":0.5,"escala":1.0,"opacidade":1.0,"visivel":true})
		c.visible = l.visivel and jogando
		c.modulate.a = l.opacidade
		c.scale = Vector2.ONE * l.escala
		if c.custom_minimum_size.x > 0 and c.custom_minimum_size.y > 0:
			c.size = c.custom_minimum_size
		elif id == "menu":
			c.size = Vector2(452,42)
		var tam: Vector2 = c.size * float(l.escala)
		if tam.x < 10: tam = c.custom_minimum_size * l.escala
		c.position = Vector2(clampf(l.fx*vp.x, 0, maxf(0,vp.x-tam.x)), clampf(l.fy*vp.y, 0, maxf(0,vp.y-tam.y)))

func _criar_ui() -> void:
	var camada := CanvasLayer.new(); camada.layer = 10; add_child(camada)
	ui["hud_camada"] = camada
	# status
	var status := PanelContainer.new(); status.custom_minimum_size = Vector2(348,136); status.size = Vector2(348,136)
	status.add_theme_stylebox_override("panel", estilo(Color(0.02,0.03,0.06,0.66),18))
	camada.add_child(status)
	var sv := VBoxContainer.new(); status.add_child(sv)
	ui["status_txt"] = rotulo(sv, "Paulo • Duelista Nv 2", 18, Color(1,0.9,0.6)); ui["status_txt"].autowrap_mode = TextServer.AUTOWRAP_OFF; ui["status_txt"].clip_text = true
	ui["hp_bar"] = ProgressBar.new(); ui["hp_bar"].custom_minimum_size = Vector2(318,20); sv.add_child(ui["hp_bar"])
	ui["xp_bar"] = ProgressBar.new(); ui["xp_bar"].custom_minimum_size = Vector2(318,12); sv.add_child(ui["xp_bar"])
	ui["postura_bar"] = ProgressBar.new(); ui["postura_bar"].custom_minimum_size = Vector2(318,14); sv.add_child(ui["postura_bar"])
	registrar_hud("status", status, 0.015, 0.02)
	# minimapa
	var mini: Control = load("res://scripts/minimapa.gd").new()
	mini.size = Vector2(182,142); mini.custom_minimum_size = Vector2(182,142); mini.jogo = self; camada.add_child(mini)
	registrar_hud("minimapa", mini, 0.848, 0.02)
	# joystick
	var joy: Control = load("res://scripts/joystick.gd").new()
	joy.size = Vector2(158,158); joy.custom_minimum_size = Vector2(158,158); camada.add_child(joy)
	joy.mudou.connect(func(v): joy_vec = v)
	registrar_hud("joystick", joy, 0.025, 0.7)
	ui["joystick"] = joy
	# botões de combate
	var ataque := botao(camada, "⚔", 34); ataque.custom_minimum_size = Vector2(94,94); ataque.size = Vector2(94,94)
	ataque.pressed.connect(func(): _ataque_basico())
	registrar_hud("ataque", ataque, 0.9, 0.68)
	ui["botoes_skill"] = []
	for i in 4:
		var b := botao(camada, str(i+1), 17); b.clip_text = false
		b.custom_minimum_size = Vector2(86,86); b.size = Vector2(86,86)
		b.add_theme_constant_override("outline_size", 6)
		b.add_theme_color_override("font_outline_color", Color(0,0,0,0.85))
		var idx := i
		b.button_down.connect(func(): _iniciar_mira(idx))
		b.button_up.connect(func(): _soltar_mira(idx))
		camada.add_child(b) if b.get_parent() == null else null
		registrar_hud("skill"+str(i+1), b, 0.775 - (i%2)*0.068, 0.7 - (i/2)*0.125)
		ui["botoes_skill"].append(b)
	var exb := botao(camada, "EX", 28); exb.custom_minimum_size = Vector2(80,80); exb.size = Vector2(80,80)
	exb.pressed.connect(func(): _usar_ex())
	registrar_hud("ex", exb, 0.805, 0.44)
	var dash := botao(camada, "Dash", 20); dash.custom_minimum_size = Vector2(80,58); dash.size = Vector2(80,58)
	dash.pressed.connect(func(): _dash())
	registrar_hud("dash", dash, 0.7, 0.865)
	var interagir := botao(camada, "Falar [F]", 20); interagir.custom_minimum_size = Vector2(122,52); interagir.size = Vector2(122,52)
	interagir.pressed.connect(func(): _interagir())
	registrar_hud("interagir", interagir, 0.45, 0.875)
	var defesa := botao(camada, "🛡 Defesa", 19); defesa.custom_minimum_size = Vector2(108,68); defesa.size = Vector2(108,68)
	defesa.button_down.connect(func(): _iniciar_defesa())
	defesa.button_up.connect(func(): defendendo = false)
	registrar_hud("defesa", defesa, 0.6, 0.72)
	var pulo := botao(camada, "Pulo", 19); pulo.custom_minimum_size = Vector2(86,58); pulo.size = Vector2(86,58)
	pulo.pressed.connect(func(): _pular())
	registrar_hud("pulo", pulo, 0.6, 0.865)
	var gancho := botao(camada, "🪝 Gancho", 18); gancho.custom_minimum_size = Vector2(112,52); gancho.size = Vector2(112,52)
	gancho.pressed.connect(func(): _usar_gancho())
	registrar_hud("gancho", gancho, 0.03, 0.52)
	var ferramenta := botao(camada, "Ferramenta", 17); ferramenta.custom_minimum_size = Vector2(122,52); ferramenta.size = Vector2(122,52)
	ferramenta.pressed.connect(func(): _usar_ferramenta())
	registrar_hud("ferramenta", ferramenta, 0.03, 0.4)
	ui["postura_alvo"] = ProgressBar.new(); ui["postura_alvo"].custom_minimum_size = Vector2(330,22); camada.add_child(ui["postura_alvo"])
	registrar_hud("postura_alvo", ui["postura_alvo"], 0.37, 0.2)
	ui["execucao"] = rotulo(camada, "", 30, Color(1,0.35,0.3)); ui["execucao"].size = Vector2(560,52)
	ui["execucao"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	registrar_hud("execucao", ui["execucao"], 0.28, 0.3)
	# combo / missão / banner / fps
	ui["combo"] = rotulo(camada, "", 40, Color(1,0.8,0.3)); ui["combo"].size = Vector2(320,90)
	registrar_hud("combo", ui["combo"], 0.72, 0.27)
	ui["missao"] = rotulo(camada, "", 19, Color(0.9,0.95,1)); ui["missao"].size = Vector2(330,64); ui["missao"].custom_minimum_size = Vector2(330,64)
	registrar_hud("missao", ui["missao"], 0.015, 0.215)
	ui["banner"] = rotulo(camada, "", 38, Color(1,0.9,0.6)); ui["banner"].size = Vector2(760,60)
	ui["banner"].add_theme_constant_override("outline_size", 10)
	ui["banner"].add_theme_color_override("font_outline_color", Color(0.05,0.03,0.08,0.9))
	ui["banner"].horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	registrar_hud("banner", ui["banner"], 0.2, 0.16)
	ui["fps"] = rotulo(camada, "", 18, Color(0.7,1,0.8)); ui["fps"].size = Vector2(180,30)
	registrar_hud("fps", ui["fps"], 0.45, 0.015)
	# menu rápido
	var menu := HBoxContainer.new(); menu.add_theme_constant_override("separation",8); camada.add_child(menu)
	for item in [["Mapa","mapa"],["Bolsa","bolsa"],["Forja","forja"],["Chat","chat"],["Config","config"]]:
		var mb := botao(menu, item[0], 18); mb.custom_minimum_size = Vector2(86,42); mb.size = Vector2(86,42)
		var destino: String = item[1]
		mb.pressed.connect(func(): _abrir_painel(destino))
	registrar_hud("menu", menu, 0.345, 0.012)
	_criar_paineis()
	get_viewport().size_changed.connect(aplicar_layout_hud)
	aplicar_layout_hud()

func _criar_paineis() -> void:
	# início
	var ini := painel_base("AETHERIA 3D")
	rotulo(ini, "✦ Crônicas do Reino ✦\nMMORPG instalável • 3 continentes • 3 reinos • mundo 20550×20550\nIlhas flutuantes, torre de cristal, dragão e duas luas. Sem montarias: a pé, barcos, dirigível e portais.", 22, Color(1,0.9,0.62))
	ui["inicio_info"] = rotulo(ini, "", 22, Color(1,0.9,0.6))
	var continuar := botao(ini, "▶  Continuar aventura", 28)
	continuar.pressed.connect(func(): _comecar())
	rotulo(ini, "Escolha sua classe (troca o personagem inicial):", 22)
	var linha := HBoxContainer.new(); ini.add_child(linha)
	for c in CLASSES:
		var cb := botao(linha, c, 21)
		var nome_classe: String = c
		cb.pressed.connect(func(): _aplicar_classe(nome_classe); _atualizar_inicio())
	var cfg_b := botao(ini, "⚙  Configurações / Editar HUD / Atalhos PC", 22)
	cfg_b.pressed.connect(func(): _abrir_painel("config"))
	rotulo(ini, "PC: WASD mover • mouse câmera/mira • Shift correr • Espaço esquiva • L defender/defletir • J pulo • G gancho • T ferramenta • 1-4 skills • F interagir/execução", 18)
	# configurações
	var cfg := painel_base("Configurações")
	ui["cfg_info"] = rotulo(cfg, "", 22)
	_criar_secao_graficos(cfg)
	var hud_b := botao(cfg, "🎛  Editar HUD", 26)
	hud_b.pressed.connect(func(): _entrar_editor_hud())
	rotulo(cfg, "Atalhos de PC (sempre ativos):\nWASD/setas mover • mouse arrastar câmera • roda zoom • Shift correr • Espaço dash\n1-4 ou Q/E/R habilidades (segure e mire com o mouse) • X/V EX • F interagir/execução • Tab alvo\nL/Ctrl defender (toque no instante certo = deflexão perfeita) • Espaço esquiva/contra-estocada • J pulo (varredura) • G gancho • T ferramenta da classe • Z furtivo • clique esquerdo atacar\nM mapa • B/I bolsa • C personagem • K habilidades • Enter chat • Esc menu/fechar", 20)
	var voltar := botao(cfg, "Voltar", 22); voltar.pressed.connect(func(): fechar_paineis(); if not jogando: _mostrar_inicio())
	# mapa / bolsa / forja / viagem / chat / personagem: conteúdo dinâmico
	ui["mapa_v"] = painel_base("Mapa-múndi — Aetheria 20550×20550")
	ui["bolsa_v"] = painel_base("Bolsa e equipamentos")
	ui["forja_v"] = painel_base("Forja — comprar, melhorar e criar armas")
	ui["viagem_v"] = painel_base("Viagem — barcos, dirigível e portais")
	ui["personagem_v"] = painel_base("Personagem e habilidades")
	var chat_v := painel_base("Chat")
	ui["chat_log"] = rotulo(chat_v, "Sistema: Bem-vindo a Aetheria!\n", 20)
	ui["chat_log"].custom_minimum_size = Vector2(780,300)
	var chat_linha := HBoxContainer.new(); chat_v.add_child(chat_linha)
	ui["chat_input"] = LineEdit.new(); ui["chat_input"].custom_minimum_size = Vector2(620,52)
	ui["chat_input"].placeholder_text = "Digite e aperte Enter..."
	chat_linha.add_child(ui["chat_input"])
	var enviar := botao(chat_linha, "Enviar", 20)
	enviar.pressed.connect(func(): _enviar_chat())
	ui["chat_input"].text_submitted.connect(func(_t): _enviar_chat())
	var fechar_chat := botao(chat_v, "Fechar", 20); fechar_chat.pressed.connect(func(): fechar_paineis())
	# barra do editor de HUD
	var camada_ed := CanvasLayer.new(); camada_ed.layer = 30; add_child(camada_ed)
	var barra := PanelContainer.new(); barra.set_anchors_preset(Control.PRESET_CENTER_TOP)
	barra.position = Vector2(-460,8); barra.size = Vector2(920,150)
	barra.add_theme_stylebox_override("panel", estilo(Color(0.05,0.1,0.18,0.95)))
	camada_ed.add_child(barra)
	var bv := VBoxContainer.new(); barra.add_child(bv)
	ui["hud_editor_info"] = rotulo(bv, "Editor de HUD: arraste os elementos. Toque num elemento para selecionar.", 20, Color(1,0.9,0.6))
	var bl := HBoxContainer.new(); bv.add_child(bl)
	var lb_tam := rotulo(bl, "Tamanho", 18); lb_tam.autowrap_mode = TextServer.AUTOWRAP_OFF; lb_tam.custom_minimum_size = Vector2(92,40)
	ui["hud_tamanho"] = HSlider.new(); ui["hud_tamanho"].min_value = 0.55; ui["hud_tamanho"].max_value = 1.8; ui["hud_tamanho"].step = 0.05; ui["hud_tamanho"].value = 1
	ui["hud_tamanho"].custom_minimum_size = Vector2(170,40); bl.add_child(ui["hud_tamanho"])
	var lb_op := rotulo(bl, "Opacidade", 18); lb_op.autowrap_mode = TextServer.AUTOWRAP_OFF; lb_op.custom_minimum_size = Vector2(104,40)
	ui["hud_opacidade"] = HSlider.new(); ui["hud_opacidade"].min_value = 0.25; ui["hud_opacidade"].max_value = 1; ui["hud_opacidade"].step = 0.05; ui["hud_opacidade"].value = 1
	ui["hud_opacidade"].custom_minimum_size = Vector2(170,40); bl.add_child(ui["hud_opacidade"])
	var ocultar := botao(bl, "Ocultar/mostrar", 17)
	ocultar.pressed.connect(func(): _hud_alternar_visivel())
	var bl2 := HBoxContainer.new(); bv.add_child(bl2)
	var salvar := botao(bl2, "Salvar HUD", 20); salvar.pressed.connect(func(): _sair_editor_hud(true))
	var cancelar := botao(bl2, "Cancelar", 20); cancelar.pressed.connect(func(): _sair_editor_hud(false))
	var restaurar := botao(bl2, "Restaurar padrão", 20); restaurar.pressed.connect(func(): _hud_restaurar())
	ui["hud_tamanho"].value_changed.connect(func(v): _hud_ajustar("escala", v))
	ui["hud_opacidade"].value_changed.connect(func(v): _hud_ajustar("opacidade", v))
	camada_ed.visible = false
	ui["hud_editor"] = camada_ed

func _mostrar_inicio() -> void:
	fechar_paineis()
	ui["AETHERIA 3D"].visible = true
	_atualizar_inicio()
	aplicar_layout_hud()

func _atualizar_inicio() -> void:
	if ui.has("inicio_info"):
		ui["inicio_info"].text = "Personagem salvo: Paulo • " + classe_atual + " • Nível " + str(nivel) + " • " + str(ouro) + " de ouro"

func _comecar() -> void:
	fechar_paineis()
	jogando = true
	aplicar_layout_hud()
	_banner(territorio_em(Vector2(player.global_position.x,player.global_position.z)).nome)
	_atualizar_hud()

func _abrir_painel(nome: String) -> void:
	fechar_paineis()
	match nome:
		"config": ui["Configurações"].visible = true; _atualizar_config()
		"mapa": ui["Mapa-múndi — Aetheria 20550×20550"].visible = true; _atualizar_mapa()
		"bolsa": ui["Bolsa e equipamentos"].visible = true; _atualizar_bolsa()
		"forja": ui["Forja — comprar, melhorar e criar armas"].visible = true; _atualizar_forja()
		"viagem": ui["Viagem — barcos, dirigível e portais"].visible = true; _atualizar_viagem()
		"chat": ui["Chat"].visible = true; ui["chat_input"].grab_focus()
		"personagem": ui["Personagem e habilidades"].visible = true; _atualizar_personagem()

func _atualizar_config() -> void:
	var preset_txt: String = "Personalizado" if bool(gfx.personalizado) else qualidade_nomes[int(gfx.preset)]
	ui["cfg_info"].text = "Gráficos: " + preset_txt + " • Resolução " + str(resolucoes[int(gfx.resolucao)].x) + "×" + str(resolucoes[int(gfx.resolucao)].y) + " • Escala " + str(int(gfx.escala_render)) + "% • FPS " + ("Ilimitado" if fps_limite==0 else str(fps_limite)) + "\nCelular: somente tela deitada. Analógico move só o personagem, nunca a câmera."
	if ui.has("gfx_impacto"):
		var custo: int = int(gfx.texturas)+int(gfx.sombras)+int(gfx.vegetacao)+int(gfx.arvores)+int(gfx.agua)+int(gfx.nuvens)+int(gfx.particulas)+int(gfx.visao)+int(gfx.antialias)+int(gfx.reflexos)
		ui["gfx_impacto"].text = "Impacto estimado no desempenho: " + ("leve ✅" if custo <= 9 else ("médio ⚖" if custo <= 19 else "pesado 🔥 — pode baixar o FPS")) + "  (tudo aplica na hora e fica salvo)"

func _banner(texto: String) -> void:
	if ui.has("banner"):
		ui["banner"].text = texto
		ui["banner"].modulate.a = 1.0

func _atualizar_hud() -> void:
	if not ui.has("status_txt"): return
	ui["status_txt"].text = "Paulo • " + classe_atual + " Nv " + str(nivel) + " • " + str(ouro) + "g • EX " + str(int(ex_carga)) + "%"
	ui["hp_bar"].max_value = hp_max; ui["hp_bar"].value = hp
	ui["xp_bar"].max_value = 100 + nivel*60; ui["xp_bar"].value = xp
	if ui.has("postura_bar"):
		ui["postura_bar"].max_value = postura_max; ui["postura_bar"].value = postura
	if ui.has("postura_alvo"):
		var alvo_postura: Node3D = _inimigo_relevante()
		ui["postura_alvo"].visible = jogando and alvo_postura != null and float(alvo_postura.get_meta("postura",0.0)) > 1.0
		if alvo_postura:
			ui["postura_alvo"].max_value = float(alvo_postura.get_meta("postura_max",100.0))
			ui["postura_alvo"].value = float(alvo_postura.get_meta("postura",0.0))
	if ui.has("execucao"):
		ui["execucao"].text = _texto_execucao()
	ui["missao"].text = "🎯 " + missao.texto + " (" + str(missao.feito) + "/" + str(missao.alvo) + ")"
	var nomes_curtos := {
		"Corte Ígneo":"Ígneo","Onda de Choque":"Onda","Investida":"Invest.","Fúria do Reino":"Fúria",
		"Flecha do Vento":"Flecha","Chuva de Folhas":"Chuva","Tiro Perfurante":"Perfur.","Tempestade Verde":"Tempest.",
		"Corte Fantasma":"Fantasma","Dança das Lâminas":"Dança","Estocada Celeste":"Estocada","Eclipse Violeta":"Eclipse",
		"Talismã Flamejante":"Talismã","Círculo de Runas":"Runas","Espírito Guardião":"Espírito","Juízo Celestial":"Juízo"}
	for i in 4:
		var b: Button = ui["botoes_skill"][i]
		var s: Dictionary = CLASSES[classe_atual].skills[i]
		var curto: String = nomes_curtos.get(s.n, s.n.split(" ")[0])
		b.tooltip_text = s.n + "  [" + str(i+1) + "]"
		b.text = curto + "\n" + (str(ceil(cooldowns[i])) + "s" if cooldowns[i] > 0 else "[" + str(i+1) + "]")
		b.add_theme_font_size_override("font_size", 16 if curto.length() > 7 else 18)
		b.modulate = Color(0.55,0.55,0.6) if cooldowns[i] > 0 else Color.WHITE

# ---------- gameplay ----------
func _process(delta: float) -> void:
	tempo += delta
	dia = fmod(dia + delta/420.0, 1.0)
	_atualizar_sol_clima(delta)
	if ui.has("banner") and ui["banner"].modulate.a > 0:
		ui["banner"].modulate.a = maxf(0, ui["banner"].modulate.a - delta*0.22)
	if ui.has("fps"):
		ui["fps"].text = str(Engine.get_frames_per_second()) + " FPS"
		ui["fps"].visible = bool(gfx.contador_fps) and jogando
	if camera:
		var fov_alvo := 58.0
		if bool(gfx.motion_blur) and player:
			fov_alvo += clampf(player.velocity.length()*0.22, 0.0, 9.0)
		camera.fov = lerpf(camera.fov, fov_alvo, clampf(delta*6.0,0.0,1.0))
	if not jogando: 
		_atualizar_camera(delta)
		return
	_atualizar_chunks()
	_atualizar_camera(delta)
	_atualizar_combo(delta)
	for i in 4: cooldowns[i] = maxf(0, cooldowns[i]-delta)
	energia = minf(100, energia + delta*9)
	defesa_tempo += delta; dash_tempo = maxf(0,dash_tempo-delta); pulo_tempo = maxf(0,pulo_tempo-delta)
	atordoado = maxf(0,atordoado-delta); ferramenta_cd = maxf(0,ferramenta_cd-delta); gancho_cd = maxf(0,gancho_cd-delta)
	ataque_buffer = maxf(0,ataque_buffer-delta)
	if not defendendo: postura = maxf(0, postura - delta*(16.0 if hp > hp_max*0.5 else 9.0))
	if gancho_ativo > 0:
		gancho_ativo -= delta
		player.velocity = (gancho_alvo - player.global_position).normalized()*42.0
		_efeito(player.global_position+Vector3(0,2,0), Color(0.9,0.85,0.6), 3, 3, 0.3)
	ex_carga = minf(100, ex_carga + delta*1.1)
	if mirando >= 0: _atualizar_indicador()
	_atualizar_vida_movel(delta)
	_atualizar_inimigos(delta)
	_atualizar_projeteis(delta)
	_atualizar_drops(delta)
	# nuvens derivam e sempre envolvem o jogador (wrap nos dois sentidos)
	if nuvens:
		for n in nuvens.get_children():
			n.position.x += float(n.get_meta("vel",2.0))*delta
			if n.position.x > player.global_position.x + 2700: n.position.x -= 5400
			if n.position.x < player.global_position.x - 2700: n.position.x += 5400
			if n.position.z > player.global_position.z + 2700: n.position.z -= 5400
			if n.position.z < player.global_position.z - 2700: n.position.z += 5400
	if dragao and player:
		var ang_d := tempo*0.045
		var centro_d := Vector3(-4200,0,900)
		dragao.global_position = centro_d + Vector3(cos(ang_d)*780, 235+sin(tempo*0.35)*22, sin(ang_d)*780)
		dragao.rotation.y = -ang_d
		for filho_d in dragao.get_children():
			if filho_d.has_meta("asa_dragao"):
				filho_d.rotation.z = float(filho_d.get_meta("asa_dragao")) * (0.30 + sin(tempo*2.6)*0.38)
	for pas_m in get_tree().get_nodes_in_group("moinho_pas"):
		(pas_m as Node3D).rotation.z += delta*0.45
	if luas and player:
		luas.global_position = Vector3(player.global_position.x, 0, player.global_position.z)
	if oceano:
		oceano.global_position.x = snappedf(player.global_position.x, 400.0)
		oceano.global_position.z = snappedf(player.global_position.z, 400.0)
	# NPCs: respiracao, balanco de bracos e marcador pulsante
	for npc in npcs.duplicate():
		if not is_instance_valid(npc):
			npcs.erase(npc); continue
		if npc.global_position.distance_to(player.global_position) > 260.0: continue
		var fase_n: float = float(npc.get_meta("fase",0.0))
		var refs_n: Dictionary = npc.get_meta("refs", {})
		if refs_n.has("braco_dir"):
			refs_n["braco_dir"].rotation.x = sin(tempo*1.6+fase_n)*0.13 - 0.10
			refs_n["braco_esq"].rotation.x = sin(tempo*1.6+fase_n+PI)*0.13 - 0.10
			refs_n["cabeca"].rotation.y = sin(tempo*0.55+fase_n)*0.28
			refs_n["capa"].rotation.x = 0.12 + sin(tempo*2.2+fase_n)*0.05
		if npc.has_meta("rotina_centro"):
			var centro_r: Vector3 = npc.get_meta("rotina_centro")
			var ang_r := tempo * float(npc.get_meta("rotina_vel",0.06)) + float(npc.get_meta("rotina_fase",0.0))
			var raio_r: float = float(npc.get_meta("rotina_raio",24.0))
			npc.position = centro_r + Vector3(cos(ang_r)*raio_r, absf(sin(tempo*5.2+fase_n))*0.10, sin(ang_r)*raio_r*0.86)
			npc.rotation.y = -ang_r
		var marcador: Label3D = npc.get_meta("marcador", null)
		if marcador:
			marcador.position.y = 3.95 + sin(tempo*2.6+fase_n)*0.14
	if chuva:
		chuva.global_position = player.global_position + Vector3(0,42,0)
	# física visual: barcos balançam, bandeiras ondulam, dirigível flutua
	for chave in construcoes:
		var raiz_c: Node3D = construcoes[chave]
		if not is_instance_valid(raiz_c): continue
		for filho in raiz_c.get_children():
			if filho.has_meta("barco"):
				filho.position.y = 0.8 + sin(tempo*1.3)*0.35
				filho.rotation.z = sin(tempo*0.9)*0.045
				filho.rotation.x = cos(tempo*1.1)*0.03
			if filho.has_meta("bandeira"):
				filho.rotation.y = sin(tempo*3.2 + filho.position.x)*0.35
				filho.scale.x = 1.0 + sin(tempo*5.0 + filho.position.z)*0.08
	_atualizar_hud()

func _physics_process(delta: float) -> void:
	if not jogando or player == null: return
	var entrada := Vector2.ZERO
	if ui["chat_input"].has_focus() == false:
		entrada.x = Input.get_axis("mover_esq","mover_dir")
		entrada.y = Input.get_axis("mover_frente","mover_tras")
	if joy_vec.length() > 0.05: entrada = joy_vec
	var frente := Vector3(-sin(cam_yaw),0,-cos(cam_yaw))
	var direita := Vector3(cos(cam_yaw),0,-sin(cam_yaw))
	var dir := (direita*entrada.x + frente*(-entrada.y))
	if dir.length() > 1: dir = dir.normalized()
	var surf := superficie(Vector2(player.global_position.x,player.global_position.z))
	var vel_base: float = CLASSES[classe_atual].vel
	if Input.is_action_pressed("correr") and not furtivo: vel_base *= 1.55
	if furtivo: vel_base *= 0.48
	if atordoado > 0: vel_base = 0.0
	match surf:
		"lama": vel_base *= 0.62
		"areia": vel_base *= 0.78
		"gelo": vel_base *= 1.08
		"agua": vel_base *= 0.55
	var acel := 7.0 if surf != "gelo" else 2.2 # gelo escorrega
	if gancho_ativo <= 0:
		player.velocity.x = lerpf(player.velocity.x, dir.x*vel_base, clampf(acel*delta,0,1))
		player.velocity.z = lerpf(player.velocity.z, dir.z*vel_base, clampf(acel*delta,0,1))
	if surf == "agua" and player.global_position.y < 1.4:
		player.velocity.y = lerpf(player.velocity.y, 1.2, delta*3) # flutua/nada
		player.velocity.x += sin(tempo*0.7)*delta*1.4 # correnteza
	elif not player.is_on_floor():
		player.velocity.y -= 26.0*delta
	else:
		player.velocity.y = -2.0
	player.move_and_slide()
	# empurra objetos físicos
	for i in player.get_slide_collision_count():
		var col := player.get_slide_collision(i)
		if col.get_collider() is RigidBody3D:
			(col.get_collider() as RigidBody3D).apply_central_impulse(-col.get_normal()*160.0*delta*60.0)
	_animar_personagem(delta, dir)
	# segurança: nunca cai do mundo
	if player.global_position.y < -30:
		_teleportar(Vector3(-4200,0,940))

func _animar_personagem(delta: float, dir: Vector3) -> void:
	var velocidade := Vector2(player.velocity.x, player.velocity.z).length()
	var correndo := velocidade > 12.5
	if dir.length() > 0.1:
		var alvo_yaw := atan2(dir.x, dir.z)
		corpo.rotation.y = lerp_angle(corpo.rotation.y, alvo_yaw, clampf(delta*13,0,1))
	if anim_jogador:
		var desejada := "Idle"
		if velocidade > 12.5: desejada = "Run"
		elif velocidade > 1.2: desejada = "Walk"
		if desejada != anim_atual and not anim_jogador.current_animation in ["SwordSlash","Roll","Jump","RecieveHit"]:
			anim_jogador.play(desejada, 0.22); anim_atual = desejada
		anim_jogador.speed_scale = clampf(velocidade/9.0, 0.75, 1.65) if desejada != "Idle" else 1.0
	anim_fase += delta * (2.2 + velocidade*0.92)
	var bal := sin(anim_fase)
	var amp := clampf(velocidade/11.0, 0.0, 1.35)
	if perna_dir:
		perna_dir.rotation.x = bal*0.78*amp
		perna_esq.rotation.x = -bal*0.78*amp
		canela_dir.rotation.x = maxf(0.0, -cos(anim_fase))*1.05*amp + 0.06
		canela_esq.rotation.x = maxf(0.0, cos(anim_fase))*1.05*amp + 0.06
	if braco_dir and not defendendo:
		braco_dir.rotation.x = lerpf(braco_dir.rotation.x, -bal*0.62*amp - 0.12, clampf(delta*14,0,1))
		braco_esq.rotation.x = bal*0.62*amp - 0.12
		antebraco_dir.rotation.x = -0.55 - maxf(0.0,bal)*0.4*amp
		antebraco_esq.rotation.x = -0.55 - maxf(0.0,-bal)*0.4*amp
	if defendendo and braco_dir:
		braco_dir.rotation.x = lerpf(braco_dir.rotation.x, -1.85, clampf(delta*18,0,1))
		antebraco_dir.rotation.x = -0.35
		braco_esq.rotation.x = -0.9
	var agachado := 0.30 if furtivo else 0.0
	corpo.position.y = absf(cos(anim_fase))*0.13*amp + sin(tempo*2.1)*0.025 - agachado
	corpo.rotation.x = lerpf(corpo.rotation.x, (0.16 if correndo else 0.05)*amp + (0.34 if furtivo else 0.0), clampf(delta*8,0,1))
	if cabeca_node:
		cabeca_node.rotation.y = sin(tempo*0.7)*0.10*(1.0-amp)
		cabeca_node.rotation.x = -corpo.rotation.x*0.55
	if capa_node:
		capa_node.rotation.x = 0.14 + amp*0.42 + sin(tempo*3.1)*0.05
		var baixo: Node3D = capa_node.get_child(1) if capa_node.get_child_count() > 1 else null
		if baixo: baixo.rotation.x = sin(anim_fase*0.9)*0.16*amp + 0.10

func _atualizar_camera(delta: float) -> void:
	if player == null: return
	var alvo := player.global_position + Vector3(0,2.9,0)
	var desloc := Vector3(sin(cam_yaw)*cos(cam_pitch), -sin(cam_pitch), cos(cam_yaw)*cos(cam_pitch)) * cam_dist
	# leve deslocamento de ombro p/ personagem nao tampar o centro da tela
	var direita := Vector3(cos(cam_yaw),0,-sin(cam_yaw))
	var destino := alvo + desloc + direita*0.85
	if cam_pos_suave == Vector3.ZERO or cam_pos_suave.distance_to(destino) > 90.0:
		cam_pos_suave = destino
	else:
		cam_pos_suave = cam_pos_suave.lerp(destino, clampf(delta*10.5,0,1))
	camera_rig.global_position = alvo
	camera.global_position = cam_pos_suave
	if cam_shake > 0.003:
		camera.global_position += Vector3(randf_range(-1,1), randf_range(-1,1), randf_range(-1,1)) * cam_shake
		cam_shake = lerpf(cam_shake, 0.0, clampf(delta*7.5,0,1))
	camera.look_at(alvo + direita*0.35, Vector3.UP)

func _input(event: InputEvent) -> void:
	if editando_hud:
		_input_editor_hud(event)
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed: cam_dist = clampf(cam_dist-2.0, 6.5, 42)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed: cam_dist = clampf(cam_dist+2.0, 6.5, 42)
		if event.button_index == MOUSE_BUTTON_RIGHT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseMotion:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or (event.button_mask & MOUSE_BUTTON_MASK_RIGHT):
			cam_yaw -= event.relative.x*0.005
			cam_pitch = clampf(cam_pitch - event.relative.y*0.004, -1.25, -0.12)
		if mirando >= 0: _mirar_com_mouse()
	if event is InputEventScreenDrag:
		# arrastar no lado direito gira a câmera; joystick fica à esquerda e nunca gira
		if event.position.x > get_viewport().get_visible_rect().size.x*0.45 and mirando < 0:
			cam_yaw -= event.relative.x*0.006
			cam_pitch = clampf(cam_pitch - event.relative.y*0.005, -1.25, -0.12)
	if event.is_action_pressed("menu"):
		if jogando: _abrir_painel("config")
	if not jogando: return
	if ui["chat_input"].has_focus():
		if event.is_action_pressed("menu"): ui["chat_input"].release_focus(); fechar_paineis()
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		ataque_buffer = 0.22; _ataque_basico()
	if event.is_action_pressed("defender"): _iniciar_defesa()
	if event.is_action_released("defender"): defendendo = false
	if event.is_action_pressed("pular"): _pular()
	if event.is_action_pressed("gancho"): _usar_gancho()
	if event.is_action_pressed("ferramenta"): _usar_ferramenta()
	if event.is_action_pressed("furtivo"):
		furtivo = not furtivo; _banner("Furtivo ligado — aproxime-se pelas costas" if furtivo else "Furtivo desligado")
	if event.is_action_pressed("dash"):
		if _perigo_tipo() == "varredura": _pular()
		else: _dash()
	if event.is_action_pressed("interagir"): _interagir()
	if event.is_action_pressed("mapa"): _abrir_painel("mapa")
	if event.is_action_pressed("bolsa"): _abrir_painel("bolsa")
	if event.is_action_pressed("personagem"): _abrir_painel("personagem")
	if event.is_action_pressed("habilidades"): _abrir_painel("personagem")
	if event.is_action_pressed("chat"): _abrir_painel("chat")
	if event.is_action_pressed("alvo"): _trocar_alvo()
	if event.is_action_pressed("ex"): _usar_ex()
	for i in 4:
		var acao := "skill" + str(i+1)
		if event.is_action_pressed(acao): _iniciar_mira(i)
		if event.is_action_released(acao): _soltar_mira(i)

func _dash() -> void:
	if atordoado > 0: return
	dash_tempo = 0.28
	var frente := -corpo.global_transform.basis.z
	frente.y = 0; frente = frente.normalized()
	player.velocity.x = frente.x*34; player.velocity.z = frente.z*34
	_efeito(player.global_position+Vector3(0,1.4,0), CLASSES[classe_atual].cor, 26, 7)
	combo_tempo = maxf(combo_tempo, 1.2)

func _trocar_alvo() -> void:
	var melhor: Node3D = null; var bd := 70.0
	for e in inimigos:
		if is_instance_valid(e):
			var d: float = player.global_position.distance_to(e.global_position)
			if d < bd: bd = d; melhor = e
	alvo_atual = melhor
	if alvo_atual: _banner("Alvo: " + str(alvo_atual.get_meta("nome")))

func _iniciar_mira(idx: int) -> void:
	if not jogando or cooldowns[idx] > 0: return
	mirando = idx
	mira_dir = -corpo.global_transform.basis.z; mira_dir.y = 0; mira_dir = mira_dir.normalized()
	mira_pos = player.global_position + mira_dir*12
	indicador.visible = true
	var cor: Color = CLASSES[classe_atual].cor
	indicador.material_override = material_cor(cor, 0.7, 0.42)
	_atualizar_indicador()

func _mirar_com_mouse() -> void:
	if mirando < 0: return
	var mp := get_viewport().get_mouse_position()
	var origem := camera.project_ray_origin(mp)
	var dir := camera.project_ray_normal(mp)
	if absf(dir.y) > 0.02:
		var t := (player.global_position.y - origem.y)/dir.y
		if t > 0:
			var ponto := origem + dir*t
			var delta := ponto - player.global_position; delta.y = 0
			if delta.length() > 1.0:
				mira_dir = delta.normalized()
				mira_pos = player.global_position + mira_dir*minf(delta.length(), CLASSES[classe_atual].skills[mirando].alc)
	_atualizar_indicador()

func _atualizar_indicador() -> void:
	if mirando < 0: return
	# arrastar a partir do botão também mira (toque)
	var s: Dictionary = CLASSES[classe_atual].skills[mirando]
	var alc: float = s.alc
	if s.tipo == "area":
		indicador.scale = Vector3(6.5,1,6.5)
		indicador.position = mira_pos + Vector3(0,0.25,0)
	elif s.tipo == "cone":
		indicador.scale = Vector3(alc*0.55,1,alc*0.55)
		indicador.position = player.global_position + mira_dir*alc*0.45 + Vector3(0,0.25,0)
	else:
		indicador.scale = Vector3(1.6,1,alc*0.5)
		indicador.position = player.global_position + mira_dir*alc*0.5 + Vector3(0,0.25,0)
		indicador.rotation.y = atan2(mira_dir.x, mira_dir.z)
	corpo.rotation.y = atan2(mira_dir.x, mira_dir.z)

func _soltar_mira(idx: int) -> void:
	if mirando != idx: return
	indicador.visible = false
	mirando = -1
	_usar_skill(idx, mira_dir, mira_pos)

func _cancelar_mira() -> void:
	mirando = -1; indicador.visible = false

func _ataque_basico() -> void:
	if not jogando or atordoado > 0: return
	if _tentar_execucao(): return
	cadeia_ataque = (cadeia_ataque + 1) % 4
	var dir := -corpo.global_transform.basis.z; dir.y = 0; dir = dir.normalized()
	_animar_ataque()
	_efeito(player.global_position+dir*2.4+Vector3(0,1.6,0), CLASSES[classe_atual].cor, 34, 9)
	_anel(player.global_position+dir*2.2, CLASSES[classe_atual].cor2, 3.2)
	if classe_atual == "Duelista":
		_efeito(player.global_position+Vector3(0,1.6,0), Color(0.72,0.4,1), 42, 6)
	_quebrar_barris_perto(dir)
	var acertou := false
	for e in inimigos.duplicate():
		if is_instance_valid(e) and player.global_position.distance_to(e.global_position) < 5.2:
			var para: Vector3 = (e.global_position-player.global_position).normalized()
			if dir.dot(para) > 0.25:
				_danificar(e, (16.0+cadeia_ataque*2.5)*_mult_arma(), dir*9); acertou = true
	if acertou: _registrar_hit("ataque")

func _usar_skill(idx: int, dir: Vector3, pos_alvo: Vector3) -> void:
	if cooldowns[idx] > 0 or energia < 14: return
	var s: Dictionary = CLASSES[classe_atual].skills[idx]
	cooldowns[idx] = s.cd; energia -= 14
	corpo.rotation.y = atan2(dir.x, dir.z)
	_animar_ataque()
	var cor: Color = CLASSES[classe_atual].cor
	var cor2: Color = CLASSES[classe_atual].cor2
	var dano: float = s.dano * _mult_arma() * (1.0 + minf(combo,60)*0.006)
	_banner("✦ " + s.n)
	if s.tipo == "linha":
		_lancar_projetil(dir, dano, cor, s.alc)
		_flash(player.global_position+dir*2.2+Vector3(0,2.2,0), cor2, 1.15, 0.25)
	elif s.tipo == "cone":
		var centro := player.global_position+dir*5.5+Vector3(0,1.8,0)
		_efeito(centro, cor, 120, 16, 0.95)
		_efeito(centro+dir*3.0, cor2, 70, 12, 0.8)
		_flash(centro, cor, 2.6, 0.4)
		_anel(player.global_position+dir*3.0, cor, 5.5)
		_luz_temp(centro, cor, 2.6, 20, 0.55)
		cam_shake = maxf(cam_shake, 0.10)
		for e in inimigos.duplicate():
			if is_instance_valid(e):
				var delta: Vector3 = e.global_position-player.global_position
				if delta.length() < s.alc and dir.dot(delta.normalized()) > 0.45:
					_danificar(e, dano, dir*14); _registrar_hit("skill"+str(idx))
	else:
		_efeito(pos_alvo+Vector3(0,1.4,0), cor, 150, 18, 1.05)
		_efeito(pos_alvo+Vector3(0,3.2,0), cor2, 80, 11, 0.9)
		_pilar(pos_alvo, cor, 4.6, 13.0)
		_flash(pos_alvo+Vector3(0,2.2,0), cor2, 3.2, 0.45)
		_anel(pos_alvo, cor, 8.5)
		_luz_temp(pos_alvo+Vector3(0,3,0), cor, 3.2, 26, 0.7)
		cam_shake = maxf(cam_shake, 0.14)
		for e in inimigos.duplicate():
			if is_instance_valid(e) and e.global_position.distance_to(pos_alvo) < 8.5:
				_danificar(e, dano, (e.global_position-pos_alvo).normalized()*12); _registrar_hit("skill"+str(idx))
	_atualizar_hud()

func _usar_ex() -> void:
	if ex_carga < 100:
		_banner("EX em " + str(int(ex_carga)) + "% — faça combos para carregar!")
		return
	ex_carga = 0
	var cor: Color = CLASSES[classe_atual].cor
	var cor2: Color = CLASSES[classe_atual].cor2
	_slowmo(0.32, 0.5)
	_efeito(player.global_position+Vector3(0,2.4,0), cor2, 260, 26, 1.25)
	_efeito(player.global_position+Vector3(0,4.5,0), cor, 160, 17, 1.1)
	_pilar(player.global_position, cor2, 6.5, 24.0)
	_flash(player.global_position+Vector3(0,2.6,0), cor2, 4.6, 0.6)
	_anel(player.global_position, cor2, 16)
	_anel(player.global_position, cor, 11)
	_luz_temp(player.global_position+Vector3(0,4,0), cor2, 4.5, 38, 0.95)
	cam_shake = maxf(cam_shake, 0.30)
	for e in inimigos.duplicate():
		if is_instance_valid(e) and player.global_position.distance_to(e.global_position) < 17:
			_danificar(e, 95.0*_mult_arma(), (e.global_position-player.global_position).normalized()*20)
			_registrar_hit("ex")
	_banner("✦ EX — " + classe_atual + " ✦")

func _animar_ataque() -> void:
	if anim_jogador and anim_jogador.has_animation("SwordSlash"):
		anim_jogador.speed_scale = 1.55
		anim_jogador.play("SwordSlash", 0.06)
		anim_atual = ""
		_trilha_arma()
		return
	if braco_dir == null: return
	var tw := create_tween()
	braco_dir.rotation.x = -2.55
	braco_dir.rotation.z = -0.5
	if antebraco_dir: antebraco_dir.rotation.x = -0.25
	tw.set_parallel(true)
	tw.tween_property(braco_dir, "rotation:x", 0.55, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(braco_dir, "rotation:z", 0.10, 0.20)
	tw.chain().tween_property(braco_dir, "rotation:x", -0.12, 0.26)
	_trilha_arma()

func _mult_arma() -> float:
	if arma_equipada.is_empty(): return 1.0
	return float(arma_equipada.get("dano",20.0))/20.0

func _lancar_projetil(dir: Vector3, dano: float, cor: Color, alc: float) -> void:
	var p := MeshInstance3D.new()
	var s := SphereMesh.new(); s.radius = 0.46; s.height = 0.92; s.radial_segments = 16; s.rings = 10
	p.mesh = s
	p.material_override = material_cor(cor.lightened(0.35), 3.2)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(p)
	p.global_position = player.global_position + Vector3(0,2.3,0) + dir*1.6
	var halo := esfera(p, Vector3.ZERO, 0.95, material_cor(cor, 1.8, 0.32))
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var luz := OmniLight3D.new(); luz.light_color = cor; luz.light_energy = 2.2; luz.omni_range = 14
	p.add_child(luz)
	projeteis.append({"node":p,"vel":dir*46+Vector3(0,4.5,0),"dano":dano,"vida":alc/42.0,"cor":cor})

func _atualizar_projeteis(delta: float) -> void:
	for pr in projeteis.duplicate():
		var n: MeshInstance3D = pr.node
		pr.vel.y -= 13.0*delta # gravidade do projétil
		n.global_position += pr.vel*delta
		pr.vida -= delta
		_efeito(n.global_position, pr.cor, 3, 2.6, 0.42)
		var bateu := false
		for e in inimigos.duplicate():
			if is_instance_valid(e) and n.global_position.distance_to(e.global_position+Vector3(0,1.4,0)) < 2.1:
				_danificar(e, pr.dano, pr.vel.normalized()*11); _registrar_hit("projetil"); bateu = true; break
		if bateu or pr.vida <= 0 or n.global_position.y < altura_em(n.global_position.x,n.global_position.z):
			_efeito(n.global_position, pr.cor, 24, 7)
			n.queue_free(); projeteis.erase(pr)

func _efeito(pos: Vector3, cor: Color, qtd: int, vel: float, vida := 0.75) -> void:
	var p := GPUParticles3D.new()
	p.amount = maxi(2,int(qtd * [0.3,0.65,1.1,1.6][int(gfx.particulas)]))
	p.lifetime = vida; p.one_shot = true; p.explosiveness = 0.94
	p.visibility_aabb = AABB(Vector3(-16,-16,-16), Vector3(32,32,32))
	var ppm := ParticleProcessMaterial.new()
	ppm.direction = Vector3(0,1,0); ppm.spread = 180
	ppm.initial_velocity_min = vel*0.45; ppm.initial_velocity_max = vel*1.15
	ppm.gravity = Vector3(0,-8.5,0)
	ppm.damping_min = 1.2; ppm.damping_max = 2.6
	ppm.scale_min = 0.55; ppm.scale_max = 1.25
	ppm.angular_velocity_min = -320; ppm.angular_velocity_max = 320
	ppm.color = cor
	var grad := Gradient.new()
	grad.set_color(0, Color(cor.r,cor.g,cor.b,1))
	grad.set_color(1, Color(cor.r,cor.g,cor.b,0))
	var gt := GradientTexture1D.new(); gt.gradient = grad
	ppm.color_ramp = gt
	p.process_material = ppm
	var quad := QuadMesh.new(); quad.size = Vector2(0.30,0.30)
	var quad_mat_efeito := material_cor(cor, 2.3, 0.95).duplicate() as StandardMaterial3D
	quad_mat_efeito.albedo_texture = textura_suave
	quad_mat_efeito.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quad_mat_efeito.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	quad_mat_efeito.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	quad_mat_efeito.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	quad_mat_efeito.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = quad_mat_efeito
	p.draw_pass_1 = quad
	add_child(p); p.global_position = pos; p.emitting = true
	efeitos.append({"node":p,"vida":vida+0.3})

func _flash(pos: Vector3, cor: Color, raio: float, vida := 0.32) -> void:
	var mi := esfera(self, pos, raio, material_cor(cor, 3.2, 0.55))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE*2.1, vida).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(mi, "transparency", 1.0, vida)
	tw.chain().tween_callback(mi.queue_free)

func _luz_temp(pos: Vector3, cor: Color, energia: float, alcance: float, vida := 0.5) -> void:
	if int(gfx.particulas) == 0: energia *= 0.5
	var luz := OmniLight3D.new()
	luz.light_color = cor; luz.light_energy = energia; luz.omni_range = alcance
	add_child(luz); luz.global_position = pos
	var tw := create_tween()
	tw.tween_property(luz, "light_energy", 0.0, vida)
	tw.tween_callback(luz.queue_free)

func _pilar(pos: Vector3, cor: Color, raio: float, altura: float) -> void:
	var mi := cilindro_taper(self, pos+Vector3(0,altura/2,0), raio*0.55, raio, altura,
		material_cor(cor, 2.0, 0.34), 24)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(1.55,1.12,1.55), 0.55)
	tw.tween_property(mi, "transparency", 1.0, 0.55)
	tw.chain().tween_callback(mi.queue_free)

func _trilha_arma() -> void:
	# arco translucido da lamina na frente do personagem
	var cor: Color = CLASSES[classe_atual].cor
	var dir := -corpo.global_transform.basis.z; dir.y = 0; dir = dir.normalized()
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = 2.15; tm.outer_radius = 3.05
	tm.rings = 24; tm.ring_segments = 6
	mi.mesh = tm
	mi.material_override = material_cor(cor.lightened(0.35), 2.2, 0.42)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.global_position = player.global_position + dir*1.7 + Vector3(0,2.0,0)
	mi.rotation.y = atan2(dir.x, dir.z)
	mi.rotation.z = randf_range(-0.7,0.7)
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE*1.45, 0.30)
	tw.tween_property(mi, "transparency", 1.0, 0.30)
	tw.tween_property(mi, "rotation:z", mi.rotation.z + 1.9, 0.30)
	tw.chain().tween_callback(mi.queue_free)

func _slowmo(escala: float, duracao_real: float) -> void:
	Engine.time_scale = escala
	var tw := create_tween(); tw.set_ignore_time_scale(true)
	tw.tween_interval(duracao_real)
	tw.tween_callback(func(): Engine.time_scale = 1.0)

func _anel(pos: Vector3, cor: Color, raio: float) -> void:
	for cfg_anel in [[1.0,0.0],[0.68,0.10]]:
		var mi := MeshInstance3D.new()
		var tm := TorusMesh.new(); tm.inner_radius = raio*cfg_anel[0]*0.92; tm.outer_radius = raio*cfg_anel[0]
		tm.rings = 40; tm.ring_segments = 8
		mi.mesh = tm; mi.material_override = material_cor(cor,2.1,0.62)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi); mi.global_position = pos+Vector3(0,0.4+cfg_anel[1],0)
		mi.scale = Vector3(1,0.42,1)
		var tw := create_tween(); tw.set_parallel(true)
		tw.tween_property(mi,"scale",Vector3(1.85,0.42,1.85),0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi,"transparency",1.0,0.6)
		tw.chain().tween_callback(mi.queue_free)

func _registrar_hit(tipo: String) -> void:
	combo += 1; combo_tempo = 3.2
	combo_variedade[tipo] = true
	melhor_combo = maxi(melhor_combo, combo)
	ex_carga = minf(100, ex_carga + 2.2 + combo_variedade.size()*0.35)
	if combo in [10,25,50,80]:
		_banner("🔥 Combo " + str(combo) + "! Bônus de dano e drop!")
		ouro += combo/2
	_atualizar_combo_ui()

func _estilo_combo() -> String:
	var pontos := combo + combo_variedade.size()*6
	if pontos >= 90: return "S"
	if pontos >= 60: return "A"
	if pontos >= 38: return "B"
	if pontos >= 20: return "C"
	if pontos >= 8: return "D"
	return ""

func _atualizar_combo_ui() -> void:
	if combo >= 3:
		ui["combo"].text = str(combo) + " HITS\nEstilo " + _estilo_combo()
	else:
		ui["combo"].text = ""

func _atualizar_combo(delta: float) -> void:
	if combo > 0:
		combo_tempo -= delta
		if combo_tempo <= 0:
			if combo >= 15: _banner("Combo final: " + str(combo) + " hits • Estilo " + _estilo_combo())
			combo = 0; combo_variedade.clear(); _atualizar_combo_ui()
	for e in efeitos.duplicate():
		e.vida -= delta
		if e.vida <= 0:
			if is_instance_valid(e.node): e.node.queue_free()
			efeitos.erase(e)

# ---------- inimigos e drops ----------
var spawn_timer := 0.0
func _atualizar_inimigos(delta: float) -> void:
	spawn_timer -= delta
	var perto_capital := false
	for c in CIDADES:
		if Vector2(player.global_position.x,player.global_position.z).distance_to(c.pos) < 95: perto_capital = true
	if spawn_timer <= 0 and inimigos.size() < 13 and not perto_capital:
		spawn_timer = 2.4
		jogando = true
	_spawn_inimigo()
	for e in inimigos.duplicate():
		if not is_instance_valid(e):
			inimigos.erase(e); continue
		var delta_p: Vector3 = player.global_position - e.global_position
		var dist := delta_p.length()
		if dist > 240:
			e.queue_free(); inimigos.erase(e); continue
		var vel: Vector3 = e.get_meta("vel")
		vel.y -= 24*delta
		# postura regenera se ficar sem apanhar; alerta por distância/furtividade
		e.set_meta("sem_apanhar", float(e.get_meta("sem_apanhar",0.0))+delta)
		if float(e.get_meta("sem_apanhar",0.0)) > 2.2 and not bool(e.get_meta("quebrado",false)):
			e.set_meta("postura", maxf(0.0, float(e.get_meta("postura",0.0))-delta*7.0))
		if dist < (13.0 if furtivo else 52.0): e.set_meta("alerta", true)
		if bool(e.get_meta("quebrado",false)):
			e.set_meta("quebrado_tempo", float(e.get_meta("quebrado_tempo",0.0))-delta)
			if float(e.get_meta("quebrado_tempo",0.0)) <= 0:
				e.set_meta("quebrado", false); e.set_meta("postura", 0.0)
		if dist < 52 and dist > 3.1 and bool(e.get_meta("alerta",false)) and not bool(e.get_meta("quebrado",false)):
			var dir := delta_p.normalized(); dir.y = 0
			var v: float = e.get_meta("velocidade")
			vel.x = dir.x*v; vel.z = dir.z*v
			e.rotation.y = atan2(dir.x,dir.z)
		else:
			vel.x = lerpf(vel.x,0,delta*4); vel.z = lerpf(vel.z,0,delta*4)
		e.global_position += vel*delta
		var chao := altura_em(e.global_position.x,e.global_position.z)
		if e.global_position.y < chao:
			e.global_position.y = chao; vel.y = 0
		e.set_meta("vel", vel)
		_animar_monstro(e, delta)
		var cd: float = e.get_meta("ataque_cd") - delta
		e.set_meta("ataque_cd", cd)
		# ataque com preparação (telegraph) e perigo sinalizado
		if float(e.get_meta("preparando",0.0)) > 0:
			e.set_meta("preparando", float(e.get_meta("preparando"))-delta)
			if float(e.get_meta("preparando")) <= 0:
				_resolver_ataque_inimigo(e, dist)
		elif dist < 3.6 and cd <= 0 and bool(e.get_meta("alerta",false)) and not bool(e.get_meta("quebrado",false)):
			e.set_meta("ataque_cd", rng.randf_range(1.15,1.7))
			var tipo := "normal"
			if rng.randf() < 0.38: tipo = ["estocada","varredura","agarrao"][rng.randi()%3]
			e.set_meta("ataque_tipo", tipo); e.set_meta("preparando", 0.62 if tipo != "normal" else 0.42)
			var simbolo: Label3D = e.get_meta("perigo_label")
			simbolo.visible = tipo != "normal"
			simbolo.text = "⚠ " + {"estocada":"ESTOCADA — esquive p/ frente","varredura":"VARREDURA — pule","agarrao":"AGARRÃO — esquive"}.get(tipo,"")
			_efeito(e.global_position+Vector3(0,2.6,0), Color(1,0.3,0.25) if tipo != "normal" else Color(1,0.8,0.4), 14, 5)

func _animar_monstro(e: Node3D, delta: float) -> void:
	var vel: Vector3 = e.get_meta("vel", Vector3.ZERO)
	var velocidade := Vector2(vel.x, vel.z).length()
	var fase: float = tempo*8.5 + float(e.get_meta("semente",0.0))*6.0
	var amp := clampf(velocidade/5.5, 0.0, 1.25)
	var pernas: Array = e.get_meta("pernas", [])
	for i in pernas.size():
		var perna: Node3D = pernas[i]
		if is_instance_valid(perna):
			perna.rotation.x = sin(fase + (PI if i % 2 == 0 else 0.0) + (0.7 if i >= 2 else 0.0)) * 0.72 * amp
	var corpo_m: Node3D = e.get_meta("corpo_monstro", null)
	if corpo_m and is_instance_valid(corpo_m):
		var quebrado: bool = bool(e.get_meta("quebrado",false))
		corpo_m.position.y = absf(sin(fase))*0.16*amp + sin(tempo*2.4+float(e.get_meta("semente",0.0)))*0.05
		corpo_m.rotation.z = lerpf(corpo_m.rotation.z, 0.34 if quebrado else sin(fase)*0.045*amp, clampf(delta*7,0,1))
		corpo_m.rotation.x = lerpf(corpo_m.rotation.x, 0.30 if quebrado else (0.10 if float(e.get_meta("preparando",0.0)) > 0 else 0.0), clampf(delta*9,0,1))
		for filho in corpo_m.get_children():
			if filho.has_meta("asa"):
				filho.rotation.z = float(filho.get_meta("asa")) * (0.48 + sin(tempo*6.2)*0.30)
	# barras sempre de frente p/ camera, largura = fracao
	var larg: float = float(e.get_meta("barra_larg", 2.2))
	var frac_hp := clampf(float(e.get_meta("hp",1.0))/maxf(1.0,float(e.get_meta("hp_max",1.0))), 0.0, 1.0)
	var frac_pos := clampf(float(e.get_meta("postura",0.0))/maxf(1.0,float(e.get_meta("postura_max",100.0))), 0.0, 1.0)
	for cfg_barra in [["barra_hp",frac_hp],["barra_postura",frac_pos]]:
		var barra: MeshInstance3D = e.get_meta(cfg_barra[0], null)
		if barra and is_instance_valid(barra):
			var frac: float = cfg_barra[1]
			barra.scale.x = maxf(0.001, frac)
			barra.position.x = -larg*(1.0-frac)/2.0
	var barras_node: Node3D = e.get_meta("barras_node", null)
	if barras_node and is_instance_valid(barras_node) and camera:
		barras_node.rotation.y = atan2(camera.global_position.x-e.global_position.x,
			camera.global_position.z-e.global_position.z) - e.rotation.y
	var fg_pos: MeshInstance3D = e.get_meta("barra_postura", null)
	if fg_pos and is_instance_valid(fg_pos):
		fg_pos.material_override = material_cor(Color(1,0.78,0.25).lerp(Color(1,0.22,0.16), frac_pos), 1.5)
		fg_pos.visible = frac_pos > 0.01 or bool(e.get_meta("quebrado",false))

func _spawn_inimigo() -> void:
	var t := territorio_em(Vector2(player.global_position.x,player.global_position.z))
	var ang := rng.randf()*TAU; var dist := rng.randf_range(38,68)
	var pos := player.global_position + Vector3(cos(ang)*dist,0,sin(ang)*dist)
	pos.y = altura_em(pos.x,pos.z)
	if pos.y < 0.6: return
	var chefe := rng.randf() < 0.045
	var elite := chefe or rng.randf() < 0.12
	var nomes := {"Reino de Aethelgard":"Javali Selvagem","Floresta Âmbar":"Espírito Âmbar","Pântano das Brumas":"Sapo das Brumas",
		"Vale dos Cristais":"Golem de Cristal","Tundra de Gelo Azul":"Lobo Glacial","Arquipélago Flutuante de Zephyrn":"Guardião do Céu",
		"Deserto de Vidro":"Escorpião de Vidro","Terras de Obsidiana":"Demônio de Obsidiana"}
	var nivel_min := int(t.nivel.split("-")[0])
	var hp_e := (55.0 + nivel_min*7.0) * (3.2 if elite else 1.0)
	var e := Node3D.new(); add_child(e); e.global_position = pos
	var cor: Color = t.cor.darkened(0.34)
	var cor_clara: Color = cor.lightened(0.22)
	var esc := 2.3 if chefe else (1.68 if elite else 1.08)
	var corpo_m := Node3D.new(); e.add_child(corpo_m)
	# corpo com barriga, dorso e cabeca com focinho/maxilar/dentes
	esfera(corpo_m, Vector3(0,1.30*esc,0), 0.98*esc, material("casca", cor.lightened(0.55)), Vector3(1.12,0.92,1.38))
	esfera(corpo_m, Vector3(0,1.02*esc,0.28*esc), 0.80*esc, material_cor(cor_clara), Vector3(0.92,0.72,1.12))
	esfera(corpo_m, Vector3(0,1.78*esc,-0.25*esc), 0.82*esc, material_cor(cor.darkened(0.18)), Vector3(1.05,0.72,1.15))
	esfera(corpo_m, Vector3(0,1.98*esc,0.88*esc), 0.56*esc, material_cor(cor_clara))
	caixa(corpo_m, Vector3(0,1.82*esc,1.38*esc), Vector3(0.62,0.42,0.62)*esc, material_cor(cor))
	caixa(corpo_m, Vector3(0,1.60*esc,1.42*esc), Vector3(0.56,0.20,0.58)*esc, material_cor(cor.darkened(0.28)))
	for sx in [-1,1]:
		for dente in 2:
			var dt := cone(corpo_m, Vector3(sx*(0.16+dente*0.17)*esc,1.66*esc,1.62*esc), 0.07*esc, 0.30*esc,
				material_cor(Color(0.96,0.93,0.85)), 6)
			dt.rotation.x = PI
		# olhos brilhantes + sobrancelha ameacadora
		esfera(corpo_m, Vector3(sx*0.24*esc,2.10*esc,1.34*esc), 0.115*esc, material_cor(Color(1,0.28,0.18),3.0))
		var sobr := caixa(corpo_m, Vector3(sx*0.26*esc,2.28*esc,1.30*esc), Vector3(0.34,0.09,0.12)*esc, material_cor(cor.darkened(0.4)))
		sobr.rotation.z = -sx*0.5
		# chifres curvos
		var chifre := cone(corpo_m, Vector3(sx*0.46*esc,2.62*esc,0.72*esc), 0.15*esc, 1.0*esc,
			material_cor(Color(0.93,0.88,0.76)), 10)
		chifre.rotation.z = sx*0.62; chifre.rotation.x = -0.35
	# espinhos/cristais no dorso por territorio
	for i in 5:
		var z_esp := (0.75-i*0.42)*esc
		var mat_esp := material_cor(cor.darkened(0.35))
		if t.nome in ["Vale dos Cristais","Tundra de Gelo Azul"]:
			mat_esp = material("cristal", Color(0.8,0.9,1), 0.2, 1.1)
		elif t.nome == "Terras de Obsidiana":
			mat_esp = material_cor(Color(1,0.5,0.22), 1.8)
		elif t.nome == "Floresta Âmbar":
			mat_esp = material_cor(Color(1,0.68,0.25), 0.9)
		var esp := cone(corpo_m, Vector3(0,(2.28-absf(i-2)*0.14)*esc,z_esp), 0.17*esc, (0.85-absf(i-2)*0.13)*esc, mat_esp, 7)
		esp.rotation.x = -0.32
	# juba de espinhos menores + presas laterais + narinas
	for i in 9:
		var esp2 := cone(corpo_m, Vector3(sin(i*2.4)*0.55*esc,(2.05-absf(i-4)*0.10)*esc,(0.85-i*0.26)*esc), 0.10*esc, 0.55*esc, material_cor(cor.darkened(0.45)), 6)
		esp2.rotation.x = -0.4; esp2.rotation.z = sin(i*2.4)*0.4
	for sx in [-1,1]:
		var presa := cone(corpo_m, Vector3(sx*0.34*esc,1.52*esc,1.66*esc), 0.09*esc, 0.62*esc, material_cor(Color(0.97,0.94,0.86)), 7)
		presa.rotation.x = 0.25
		esfera(corpo_m, Vector3(sx*0.17*esc,1.94*esc,1.72*esc), 0.075*esc, material_cor(Color(0.12,0.08,0.08)))
	# pernas articuladas (pivo no quadril)
	var pernas := []
	for sx in [-1,1]:
		for sz in [0.62,-0.68]:
			var perna := Node3D.new(); perna.position = Vector3(sx*0.58*esc,1.05*esc,sz*esc)
			corpo_m.add_child(perna)
			caixa(perna, Vector3(0,-0.42*esc,0), Vector3(0.36,0.88,0.40)*esc, material_cor(cor.darkened(0.30)))
			caixa(perna, Vector3(0,-0.92*esc,0.14*esc), Vector3(0.42,0.22,0.62)*esc, material_cor(cor.darkened(0.45)))
			for garra in [-1,0,1]:
				var gr := cone(perna, Vector3(garra*0.14*esc,-0.98*esc,0.52*esc), 0.06*esc, 0.30*esc,
					material_cor(Color(0.92,0.89,0.80)), 6)
				gr.rotation.x = PI/2
			pernas.append(perna)
	# cauda / asas / ferrão conforme o territorio
	if t.nome == "Deserto de Vidro":
		var p_cauda := Vector3(0,1.7*esc,-1.25*esc)
		for i in 5:
			p_cauda += Vector3(0,0.42*esc,-0.30*esc) if i < 3 else Vector3(0,0.30*esc,0.34*esc)
			esfera(corpo_m, p_cauda, (0.34-i*0.035)*esc, material_cor(cor.darkened(0.1+i*0.05)))
		cone(corpo_m, p_cauda+Vector3(0,0.42*esc,0.30*esc), 0.14*esc, 0.7*esc,
			material_cor(Color(0.75,0.95,0.55),1.6), 8).rotation.x = 0.7
		for sx in [-1,1]:
			esfera(corpo_m, Vector3(sx*1.05*esc,1.15*esc,1.05*esc), 0.42*esc, material_cor(cor.darkened(0.22)), Vector3(1,0.8,1.25))
			cone(corpo_m, Vector3(sx*1.25*esc,1.30*esc,1.62*esc), 0.20*esc, 0.75*esc, material_cor(cor.darkened(0.35)), 8).rotation.x = PI/2
	elif t.nome in ["Terras de Obsidiana","Arquipélago Flutuante de Zephyrn"]:
		for sx in [-1,1]:
			var asa := caixa(corpo_m, Vector3(sx*1.55*esc,2.15*esc,-0.45*esc), Vector3(2.3,0.10,1.25)*esc,
				material_cor(cor.darkened(0.42), 0.35, 0.92))
			asa.rotation.z = sx*0.48; asa.rotation.y = -sx*0.35
			asa.set_meta("asa", sx)
	else:
		var cauda := cilindro_taper(corpo_m, Vector3(0,1.55*esc,-1.55*esc), 0.07*esc, 0.20*esc, 1.5*esc,
			material_cor(cor.darkened(0.3)), 8)
		cauda.rotation.x = 1.05
		esfera(corpo_m, Vector3(0,1.95*esc,-2.15*esc), 0.30*esc, material_cor(cor_clara))
	if elite:
		var coroa := toro(corpo_m, Vector3(0,2.62*esc,0.85*esc), 0.34*esc, 0.46*esc, material_cor(Color(1,0.82,0.35),1.6))
		coroa.rotation.x = -0.25
		var luz_e := OmniLight3D.new(); luz_e.light_color = cor.lightened(0.4)
		luz_e.light_energy = 1.1; luz_e.omni_range = 10*esc
		luz_e.position = Vector3(0,2.2*esc,0); corpo_m.add_child(luz_e)
	# monstro real CC0 animado (Quaternius) quando disponivel
	var id_monstro: String = {"Tundra de Gelo Azul":"monstro_yeti","Terras de Obsidiana":"monstro_demonio",
		"Pântano das Brumas":"monstro_aranha","Arquipélago Flutuante de Zephyrn":"monstro_dragao",
		"Vale dos Cristais":"monstro_yeti","Deserto de Vidro":"monstro_aranha"}.get(t.nome, "")
	if id_monstro != "" and modelos.has(id_monstro):
		for filho_m in corpo_m.get_children(): filho_m.queue_free()
		pernas = []
		var inst_m: Node3D = (modelos[id_monstro] as PackedScene).instantiate()
		inst_m.scale = Vector3.ONE * esc * 1.55
		inst_m.rotation.y = PI
		corpo_m.add_child(inst_m)
		var aps_m := inst_m.find_children("*", "AnimationPlayer", true, false)
		if not aps_m.is_empty():
			var ap_m := aps_m[0] as AnimationPlayer
			for nome_anim_m in ap_m.get_animation_list():
				var ln := nome_anim_m.to_lower()
				if ln.contains("walk") or ln.contains("run") or ln.contains("idle") or ln.contains("fly"):
					ap_m.get_animation(nome_anim_m).loop_mode = Animation.LOOP_LINEAR
					ap_m.play(nome_anim_m)
					break
	var rot := Label3D.new()
	rot.text = ("👑 CHEFE " if chefe else ("★ " if elite else "")) + nomes.get(t.nome,"Monstro") + "  Nv " + str(nivel_min+rng.randi_range(0,8))
	rot.font_size = 40; rot.position.y = 3.85*esc; rot.billboard = BaseMaterial3D.BILLBOARD_ENABLED; rot.outline_size = 9
	e.add_child(rot)
	# barras de vida (verde) e postura (amarela->vermelha) sobre a cabeca
	var barras := Node3D.new(); barras.position.y = 3.42*esc; e.add_child(barras)
	var fundo_hp := caixa(barras, Vector3.ZERO, Vector3(1.95*esc,0.20,0.06), material_cor(Color(0.08,0.08,0.12),0,0.82))
	fundo_hp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fg_hp := caixa(barras, Vector3(0,0,0.05), Vector3(1.86*esc,0.14,0.06), material_cor(Color(0.35,0.95,0.42),1.1))
	fg_hp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fundo_pos := caixa(barras, Vector3(0,-0.34*esc,0), Vector3(1.95*esc,0.24,0.06), material_cor(Color(0.10,0.06,0.06),0,0.85))
	fundo_pos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fg_pos := caixa(barras, Vector3(0,-0.34*esc,0.05), Vector3(1.86*esc,0.17,0.06), material_cor(Color(1,0.78,0.25),1.5))
	fg_pos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	e.set_meta("nome", rot.text); e.set_meta("hp", hp_e); e.set_meta("hp_max", hp_e)
	e.set_meta("dano", 6.0+nivel_min*0.55); e.set_meta("velocidade", rng.randf_range(4.2,6.4))
	e.set_meta("vel", Vector3.ZERO); e.set_meta("ataque_cd", 0.0); e.set_meta("elite", elite)
	e.set_meta("semente", rng.randf()*10)
	e.set_meta("postura", 0.0); e.set_meta("postura_max", (260.0 if chefe else (150.0 if elite else 85.0)) + nivel_min*2.0)
	e.set_meta("quebrado", false); e.set_meta("quebrado_tempo", 0.0); e.set_meta("sem_apanhar", 0.0)
	e.set_meta("alerta", false); e.set_meta("preparando", 0.0); e.set_meta("ataque_tipo", "normal")
	e.set_meta("chefe", chefe); e.set_meta("fases", 3 if chefe else 1)
	e.set_meta("pernas", pernas); e.set_meta("corpo_monstro", corpo_m)
	e.set_meta("barra_hp", fg_hp); e.set_meta("barra_postura", fg_pos)
	e.set_meta("barra_larg", 1.86*esc)
	e.set_meta("barras_node", barras); e.set_meta("esc", esc)
	var perigo := Label3D.new(); perigo.text = "⚠ PERIGO"; perigo.font_size = 68
	perigo.position.y = 4.85*esc; perigo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	perigo.modulate = Color(1,0.25,0.2); perigo.outline_size = 13; perigo.visible = false
	e.add_child(perigo); e.set_meta("perigo_label", perigo)
	inimigos.append(e)

func _danificar(e: Node3D, dano: float, impulso: Vector3) -> void:
	if not is_instance_valid(e): return
	var crit := rng.randf() < 0.18
	if crit: dano *= 1.8
	var hp_e: float = e.get_meta("hp") - dano
	e.set_meta("hp", hp_e); e.set_meta("alerta", true); e.set_meta("sem_apanhar", 0.0)
	_aplicar_postura_inimigo(e, dano*0.62)
	var vel: Vector3 = e.get_meta("vel") + impulso + Vector3(0,4.5,0)
	e.set_meta("vel", vel)
	_texto_flutuante(e.global_position+Vector3(0,3.4,0), ("CRIT " if crit else "") + str(int(dano)),
		Color(1,0.55,0.2) if crit else Color.WHITE)
	_efeito(e.global_position+Vector3(0,1.5,0), Color(1,0.75,0.35), 30, 9)
	_debris(e.global_position+Vector3(0,1.6,0), Color(0.85,0.7,0.5))
	if hp_e <= 0:
		_matar_inimigo(e)

func _matar_inimigo(e: Node3D) -> void:
	var pos := e.global_position
	_debris(pos+Vector3(0,1.4,0), Color(0.7,0.55,0.4))
	var elite: bool = e.get_meta("elite")
	_efeito(pos+Vector3(0,1.6,0), Color(1,0.85,0.4), 70, 12)
	inimigos.erase(e); e.queue_free()
	ganhar_xp(28 if elite else 14)
	missao.feito += 1
	if missao.feito >= missao.alvo:
		ouro += missao.recompensa
		_banner("🎯 Missão completa! +" + str(missao.recompensa) + " de ouro")
		missao = {"texto":"Explore um novo território e derrote 8 monstros","alvo":8,"feito":0,"recompensa":220}
	_sortear_drops(pos, elite)
	_atualizar_hud(); _salvar_jogo()

func _receber_dano(dano: float) -> void:
	hp -= dano
	postura = minf(postura_max, postura + dano*0.8)
	if postura >= postura_max and atordoado <= 0:
		atordoado = 1.25; postura = 0; _banner("⚠ Sua postura quebrou! Você está vulnerável!")
	combo = maxi(0, combo-6); combo_tempo = minf(combo_tempo,1.4); _atualizar_combo_ui()
	_texto_flutuante(player.global_position+Vector3(0,3.6,0), "-" + str(int(dano)), Color(1,0.4,0.35))
	if hp <= 0:
		hp = hp_max; combo = 0
		_banner("Você caiu... renascendo na Capital de Aethelgard")
		_teleportar(Vector3(-4200,0,940))
	_atualizar_hud()

func ganhar_xp(qtd: float) -> void:
	xp += qtd
	while xp >= 100+nivel*60:
		xp -= 100+nivel*60; nivel += 1
		hp_max += 12; hp = hp_max
		_banner("⭐ Nível " + str(nivel) + "!")
		_efeito(player.global_position+Vector3(0,2.4,0), Color(1,0.9,0.4), 110, 13)
		_montar_corpo()

func _texto_flutuante(pos: Vector3, texto: String, cor: Color) -> void:
	var crit := texto.begins_with("CRIT") or texto.contains("PERFEITA") or texto.contains("FATAL")
	var l := Label3D.new(); l.text = texto
	l.font_size = 104 if crit else 68
	l.modulate = cor
	l.outline_size = 16 if crit else 12
	l.outline_modulate = Color(0.08,0.04,0.10,0.92)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	add_child(l); l.global_position = pos + Vector3(randf_range(-0.5,0.5),0,0)
	l.scale = Vector3.ONE*0.55
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(l,"scale",Vector3.ONE*(1.25 if crit else 1.0),0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(l,"position:y",pos.y+3.0,0.95)
	tw.tween_property(l,"modulate:a",0.0,0.95).set_delay(0.18)
	tw.chain().tween_callback(l.queue_free)

func _sortear_drops(pos: Vector3, elite: bool) -> void:
	var bonus := 1.0 + minf(combo,80)*0.006
	_criar_drop(pos, {"tipo":"ouro","nome":"Ouro","qtd":int(rng.randi_range(14,42)*bonus*(3 if elite else 1)),"raridade":0})
	if rng.randf() < 0.42*bonus:
		_criar_drop(pos, {"tipo":"pocao","nome":"Poção de Vida","qtd":1,"raridade":1})
	if rng.randf() < 0.55:
		var mats := ["Madeira Âmbar","Cristal Azul","Areia de Vidro","Obsidiana Bruta","Gelo Eterno","Erva do Pântano"]
		_criar_drop(pos, {"tipo":"material","nome":mats[rng.randi()%mats.size()],"qtd":rng.randi_range(1,3),"raridade":rng.randi_range(0,2)})
	if elite or rng.randf() < 0.16*bonus:
		_criar_drop(pos, _gerar_arma(classe_atual, elite))

func _gerar_arma(classe: String, elite := false) -> Dictionary:
	var rar := 0
	var sorte := rng.randf() + (0.42 if elite else 0.0) + minf(combo,80)*0.002
	if sorte > 0.97: rar = 3
	elif sorte > 0.82: rar = 2
	elif sorte > 0.5: rar = 1
	var bases := {"Guerreiro":["Espada do Amanhecer","Machado de Guerra","Lâmina Real"],
		"Arqueiro":["Arco do Vento","Arco Âmbar","Arco Celeste"],
		"Duelista":["Lâminas do Eclipse","Adagas Gêmeas","Katana Violeta"],
		"Taoista":["Cajado de Runas","Talismã Ancestral","Cajado Celestial"]}
	var nome: String = bases[classe][rng.randi()%3]
	return {"tipo":"arma","nome":nome,"classe":classe,"raridade":rar,
		"dano":roundf(rng.randf_range(18,30)*RARIDADES[rar].mult + nivel*1.6),
		"critico":rng.randi_range(3,18),"elemento":["Fogo","Gelo","Raio","Vento","Luz","Sombra"][rng.randi()%6],
		"poder":PODERES_ARMA[rng.randi()%PODERES_ARMA.size()],"nivel_melhoria":0,"qtd":1}

func _criar_drop(pos: Vector3, item: Dictionary) -> void:
	var rb := RigidBody3D.new(); rb.mass = 1.2
	var cs := CollisionShape3D.new(); var sh := SphereShape3D.new(); sh.radius = 0.42; cs.shape = sh
	rb.add_child(cs)
	var cor: Color = RARIDADES[item.raridade].cor
	if item.tipo == "ouro":
		cilindro(rb, Vector3.ZERO, 0.42, 0.16, material_cor(Color(1,0.8,0.25),1.4))
	elif item.tipo == "arma":
		caixa(rb, Vector3.ZERO, Vector3(0.16,1.7,0.34), material_cor(cor,1.8))
	else:
		esfera(rb, Vector3.ZERO, 0.42, material_cor(cor,1.2))
	var feixe := cilindro_taper(rb, Vector3(0,7.0,0), 0.16, 0.44, 14.0, material_cor(cor,1.7,0.42), 16)
	feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var feixe_interno := cilindro_taper(rb, Vector3(0,7.0,0), 0.07, 0.20, 14.0, material_cor(cor.lightened(0.55),2.6,0.55), 12)
	feixe_interno.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gema := cone(rb, Vector3(0,1.55,0), 0.42, 0.95, material_cor(cor,2.4), 6)
	gema.rotation.x = PI
	gema.set_meta("gema_drop", true)
	if item.raridade >= 2:
		var luz_drop := OmniLight3D.new(); luz_drop.light_color = cor
		luz_drop.light_energy = 1.6; luz_drop.omni_range = 11
		luz_drop.position.y = 1.6; rb.add_child(luz_drop)
	if item.raridade >= 2:
		var rot := Label3D.new(); rot.text = item.nome; rot.font_size = 40; rot.position.y = 1.6
		rot.billboard = BaseMaterial3D.BILLBOARD_ENABLED; rot.modulate = cor; rot.outline_size = 8
		rb.add_child(rot)
	add_child(rb)
	rb.global_position = pos + Vector3(rng.randf_range(-1,1),2.2,rng.randf_range(-1,1))
	rb.apply_central_impulse(Vector3(rng.randf_range(-3,3),7,rng.randf_range(-3,3)))
	rb.set_meta("item", item); rb.set_meta("idade", 0.0)
	drops.append(rb)
	if drops.size() > 60:
		var velho = drops.pop_front()
		if is_instance_valid(velho): velho.queue_free()

func _atualizar_drops(delta: float) -> void:
	for d in drops.duplicate():
		if not is_instance_valid(d):
			drops.erase(d); continue
		d.set_meta("idade", float(d.get_meta("idade"))+delta)
		var dist: float = d.global_position.distance_to(player.global_position)
		for filho in d.get_children():
			if filho.has_meta("gema_drop"):
				filho.rotation.y += delta*3.4
				filho.position.y = 1.55 + sin(tempo*3.2)*0.22
		if float(d.get_meta("idade")) > 0.7 and dist < 7.5:
			d.global_position = d.global_position.lerp(player.global_position+Vector3(0,1.8,0), delta*7)
		if dist < 2.0 and float(d.get_meta("idade")) > 0.7:
			_coletar_drop(d)
		elif float(d.get_meta("idade")) > 120:
			d.queue_free(); drops.erase(d)

func _coletar_drop(d: RigidBody3D) -> void:
	var item: Dictionary = d.get_meta("item")
	drops.erase(d); d.queue_free()
	if item.tipo == "ouro":
		ouro += item.qtd
		_texto_flutuante(player.global_position+Vector3(0,3.4,0), "+" + str(item.qtd) + " ouro", Color(1,0.85,0.35))
	else:
		inventario.append(item)
		_banner("🎁 " + item.nome + " (" + RARIDADES[item.raridade].n + ")")
	_atualizar_hud(); _salvar_jogo()

# ---------- interação / painéis dinâmicos ----------
func _interagir() -> void:
	if _tentar_execucao(): return
	var p := Vector2(player.global_position.x,player.global_position.z)
	for porto in PORTOS:
		if p.distance_to(porto.pos) < 55:
			_abrir_painel("viagem"); return
	for c in CIDADES:
		if p.distance_to(c.pos) < 85:
			visitados[c.nome] = true
			if c.nome.begins_with("Zephyrn"):
				_abrir_painel("viagem"); return
			_abrir_painel("forja"); return
	_banner("Aproxime-se de uma cidade, forja ou porto e aperte F.")

func _limpar_v(v: VBoxContainer) -> void:
	for f in v.get_children():
		if f is Label and f.text.begins_with("Mapa-múndi"): continue
		f.queue_free()

func _atualizar_mapa() -> void:
	var v: VBoxContainer = ui["mapa_v"]
	_limpar_v(v)
	await get_tree().process_frame
	rotulo(v, "3 continentes separados pelo oceano • viaje a pé dentro do reino; barco/dirigível/portal entre reinos.", 20)
	for c in CONTINENTES:
		rotulo(v, "👑 " + c.nome + " — " + c.rainha, 25, c.cor)
	for t in TERRITORIOS:
		rotulo(v, "• " + t.nome + "  (Nível " + t.nivel + ")  —  " + CONTINENTES[t.cont].nome, 20)
	rotulo(v, "Viagem rápida (cidades visitadas):", 22, Color(1,0.9,0.6))
	for c in CIDADES:
		var b := botao(v, ("✦ " if visitados.has(c.nome) else "🔒 ") + c.nome, 20)
		b.disabled = not visitados.has(c.nome)
		var destino: Dictionary = c
		b.pressed.connect(func(): fechar_paineis(); _teleportar(Vector3(destino.pos.x,0,destino.pos.y+42)))
	var fechar := botao(v, "Fechar", 20); fechar.pressed.connect(func(): fechar_paineis())

func _atualizar_bolsa() -> void:
	var v: VBoxContainer = ui["bolsa_v"]
	_limpar_v(v)
	await get_tree().process_frame
	rotulo(v, "Ouro: " + str(ouro) + "   •   Arma equipada: " + (arma_equipada.get("nome","nenhuma")), 22, Color(1,0.9,0.6))
	if inventario.is_empty():
		rotulo(v, "Bolsa vazia. Derrote monstros e abra baús para conseguir drops!", 20)
	for i in inventario.size():
		var item: Dictionary = inventario[i]
		var texto: String = item.nome + " x" + str(item.get("qtd",1)) + " • " + RARIDADES[item.raridade].n
		if item.tipo == "arma":
			texto += " • Dano " + str(item.dano) + " • " + item.elemento + "\nPoder: " + item.poder
		rotulo(v, texto, 19, RARIDADES[item.raridade].cor)
		var linha := HBoxContainer.new(); v.add_child(linha)
		var idx := i
		if item.tipo == "arma":
			var eq := botao(linha, "Equipar", 18)
			eq.pressed.connect(func(): arma_equipada = inventario[idx]; _banner("⚔ " + arma_equipada.nome + " equipada!"); _atualizar_bolsa(); _salvar_jogo())
		if item.tipo == "pocao":
			var usar := botao(linha, "Usar poção", 18)
			usar.pressed.connect(func(): hp = minf(hp_max,hp+55); inventario.remove_at(idx); _atualizar_hud(); _atualizar_bolsa())
		var vender := botao(linha, "Vender", 18)
		vender.pressed.connect(func():
			ouro += int(18*pow(2.2,inventario[idx].raridade)); inventario.remove_at(idx); _atualizar_hud(); _atualizar_bolsa(); _salvar_jogo())
	var fechar := botao(v, "Fechar", 20); fechar.pressed.connect(func(): fechar_paineis())

func _atualizar_forja() -> void:
	var v: VBoxContainer = ui["forja_v"]
	_limpar_v(v)
	await get_tree().process_frame
	rotulo(v, "Ouro: " + str(ouro) + " • Cada arma tem poder exclusivo. Você criará várias armas aqui!", 21, Color(1,0.9,0.6))
	var comprar := botao(v, "Comprar arma aleatória da sua classe (120 ouro)", 20)
	comprar.pressed.connect(func():
		if ouro >= 120:
			ouro -= 120; inventario.append(_gerar_arma(classe_atual)); _atualizar_hud(); _atualizar_forja(); _salvar_jogo()
		else: _banner("Ouro insuficiente."))
	if not arma_equipada.is_empty():
		var custo := 90 + int(arma_equipada.get("nivel_melhoria",0))*70
		var melhorar := botao(v, "Melhorar " + arma_equipada.nome + " +" + str(int(arma_equipada.get("nivel_melhoria",0))+1) + " (" + str(custo) + " ouro)", 20)
		melhorar.pressed.connect(func():
			if ouro >= custo:
				ouro -= custo; arma_equipada.dano = roundf(arma_equipada.dano*1.16)
				arma_equipada.nivel_melhoria = int(arma_equipada.get("nivel_melhoria",0))+1
				_banner("🔨 Arma melhorada! Dano " + str(arma_equipada.dano)); _atualizar_forja(); _salvar_jogo())
	rotulo(v, "Criar sua arma:", 23, Color(1,0.9,0.6))
	var nome_input := LineEdit.new(); nome_input.placeholder_text = "Nome da arma (ex.: Lâmina do Paulo)"
	nome_input.custom_minimum_size = Vector2(640,52); v.add_child(nome_input)
	var poder_opt := OptionButton.new()
	for p in PODERES_ARMA: poder_opt.add_item(p)
	poder_opt.custom_minimum_size = Vector2(640,52); v.add_child(poder_opt)
	var criar := botao(v, "Criar arma (200 ouro)", 21)
	criar.pressed.connect(func():
		if ouro < 200: _banner("Ouro insuficiente para criar."); return
		ouro -= 200
		var nova := _gerar_arma(classe_atual, true)
		if nome_input.text.strip_edges() != "": nova.nome = nome_input.text.strip_edges()
		nova.poder = PODERES_ARMA[poder_opt.selected]
		inventario.append(nova); _banner("⚔ Arma criada: " + nova.nome); _atualizar_hud(); _atualizar_forja(); _salvar_jogo())
	var fechar := botao(v, "Fechar", 20); fechar.pressed.connect(func(): fechar_paineis())

func _atualizar_viagem() -> void:
	var v: VBoxContainer = ui["viagem_v"]
	_limpar_v(v)
	await get_tree().process_frame
	rotulo(v, "Sem montarias: a pé com corrida, barcos nos portos, dirigível para Zephyrn e portais.", 21)
	for porto in PORTOS:
		var b := botao(v, "⛵ Barco para " + porto.nome, 21)
		var destino: Dictionary = porto
		b.pressed.connect(func():
			fechar_paineis(); _banner("⛵ Travessia de barco...")
			await get_tree().create_timer(1.1).timeout
			_teleportar(Vector3(destino.pos.x,0,destino.pos.y+18)))
	var dir_b := botao(v, "🎈 Dirigível para Zephyrn, Cidade do Céu", 21)
	dir_b.pressed.connect(func():
		fechar_paineis(); _banner("🎈 Voando de dirigível...")
		await get_tree().create_timer(1.1).timeout
		visitados["Zephyrn, Cidade do Céu"] = true
		_teleportar(Vector3(2700,0,-4550)))
	for c in CIDADES:
		if visitados.has(c.nome):
			var pb := botao(v, "🌀 Portal: " + c.nome, 20)
			var destino2: Dictionary = c
			pb.pressed.connect(func(): fechar_paineis(); _teleportar(Vector3(destino2.pos.x,0,destino2.pos.y+42)))
	var fechar := botao(v, "Fechar", 20); fechar.pressed.connect(func(): fechar_paineis())

func _atualizar_personagem() -> void:
	var v: VBoxContainer = ui["personagem_v"]
	_limpar_v(v)
	await get_tree().process_frame
	rotulo(v, "Paulo • " + classe_atual + " • Nível " + str(nivel), 27, Color(1,0.9,0.6))
	rotulo(v, "HP " + str(int(hp)) + "/" + str(int(hp_max)) + " • Ouro " + str(ouro) + " • Melhor combo " + str(melhor_combo), 21)
	rotulo(v, "Arma: " + arma_equipada.get("nome","nenhuma") + "\nPoder: " + arma_equipada.get("poder","—"), 21)
	for i in 4:
		var s: Dictionary = CLASSES[classe_atual].skills[i]
		rotulo(v, str(i+1) + ". " + s.n + " — " + s.tipo + ", dano " + str(s.dano) + ", recarga " + str(s.cd) + "s (segure e mire)", 20)
	var fechar := botao(v, "Fechar", 20); fechar.pressed.connect(func(): fechar_paineis())

func _enviar_chat() -> void:
	var texto: String = ui["chat_input"].text.strip_edges()
	if texto == "": return
	ui["chat_input"].text = ""
	ui["chat_log"].text += "Paulo: " + texto + "\n"
	var respostas := ["Aventureiro: Bora caçar no Pântano das Brumas?","Guarda: Os portos ligam os três reinos.","Ferreira: Traga materiais que eu forjo sua arma!","Aventureira: Combo S dá drop melhor!"]
	ui["chat_log"].text += respostas[rng.randi()%respostas.size()] + "\n"

# ---------- HUD editor / qualidade / clima / save ----------
var hud_backup := {}
var hud_selecionado := ""
func _entrar_editor_hud() -> void:
	fechar_paineis()
	if not jogando:
		jogando = true
	hud_backup = hud_layout.duplicate(true)
	editando_hud = true
	ui["hud_editor"].visible = true
	aplicar_layout_hud()
	_banner("Editor de HUD: arraste os elementos")

func _sair_editor_hud(salvar: bool) -> void:
	if not salvar:
		hud_layout = hud_backup.duplicate(true)
	editando_hud = false
	ui["hud_editor"].visible = false
	aplicar_layout_hud()
	if salvar: _salvar_jogo()

func _hud_restaurar() -> void:
	hud_layout.clear()
	# recria padrões conhecidos
	var padroes := {"status":[0.015,0.02],"minimapa":[0.83,0.02],"joystick":[0.03,0.68],"ataque":[0.9,0.68],
		"skill1":[0.775,0.7],"skill2":[0.707,0.7],"skill3":[0.775,0.575],"skill4":[0.707,0.575],"ex":[0.805,0.44],
		"dash":[0.7,0.865],"interagir":[0.45,0.875],"combo":[0.72,0.27],"missao":[0.015,0.22],"banner":[0.2,0.1],
		"fps":[0.45,0.015],"menu":[0.34,0.015],"defesa":[0.6,0.72],"pulo":[0.6,0.865],"gancho":[0.03,0.52],"ferramenta":[0.03,0.4],"postura_alvo":[0.37,0.2],"execucao":[0.28,0.3]}
	for id in padroes:
		hud_layout[id] = {"fx":padroes[id][0],"fy":padroes[id][1],"escala":1.0,"opacidade":1.0,"visivel":true}
	aplicar_layout_hud()

func _hud_ajustar(chave: String, valor: float) -> void:
	if hud_selecionado == "" or not hud_layout.has(hud_selecionado): return
	hud_layout[hud_selecionado][chave] = valor
	aplicar_layout_hud()

func _hud_alternar_visivel() -> void:
	if hud_selecionado == "" or not hud_layout.has(hud_selecionado): return
	hud_layout[hud_selecionado].visivel = not hud_layout[hud_selecionado].visivel
	aplicar_layout_hud()
	# no editor, mostra fantasmas dos ocultos para poder reativar
	if hud_elementos.has(hud_selecionado):
		hud_elementos[hud_selecionado].visible = true
		hud_elementos[hud_selecionado].modulate.a = 0.35

func _input_editor_hud(event: InputEvent) -> void:
	var vp := get_viewport().get_visible_rect().size
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			for id in hud_elementos:
				var c: Control = hud_elementos[id]
				if Rect2(c.global_position, c.size*c.scale).has_point(event.position):
					hud_selecionado = id; arrastando_hud = id
					arrasto_offset = event.position - c.global_position
					ui["hud_editor_info"].text = "Selecionado: " + id + " — arraste, ajuste tamanho/opacidade ou oculte."
					ui["hud_tamanho"].value = hud_layout[id].escala
					ui["hud_opacidade"].value = hud_layout[id].opacidade
					break
		else:
			arrastando_hud = ""
	elif event is InputEventMouseMotion and arrastando_hud != "":
		var c2: Control = hud_elementos[arrastando_hud]
		var nova: Vector2 = event.position - arrasto_offset
		hud_layout[arrastando_hud].fx = clampf(nova.x/vp.x, 0, 0.97)
		hud_layout[arrastando_hud].fy = clampf(nova.y/vp.y, 0, 0.97)
		c2.visible = true
		aplicar_layout_hud()
	elif event is InputEventScreenTouch:
		var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = event.pressed; ev.position = event.position
		_input_editor_hud(ev)
	elif event is InputEventScreenDrag and arrastando_hud != "":
		var ev2 := InputEventMouseMotion.new(); ev2.position = event.position
		_input_editor_hud(ev2)

func _aplicar_qualidade() -> void:
	Engine.max_fps = fps_limite
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(gfx.vsync) else DisplayServer.VSYNC_DISABLED)
	# resolução / modo de tela (desktop) e escala de renderização (todos)
	if OS.has_feature("windows") or OS.has_feature("linux") or OS.has_feature("macos"):
		match int(gfx.modo_tela):
			0:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				DisplayServer.window_set_size(resolucoes[int(gfx.resolucao)])
			1: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			2: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	get_viewport().scaling_3d_scale = clampf(float(gfx.escala_render)/100.0, 0.4, 1.6)
	get_viewport().msaa_3d = [Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X,Viewport.MSAA_8X][int(gfx.antialias)] as Viewport.MSAA
	if ui.has("fps"): ui["fps"].visible = bool(gfx.contador_fps) and jogando
	# sombras
	sol.shadow_enabled = int(gfx.sombras) > 0
	sol.directional_shadow_max_distance = float(gfx.sombra_dist)
	sol.shadow_blur = [0.6,1.0,1.6,2.4][int(gfx.sombras)]
	sol.shadow_opacity = [0.0,0.55,0.75,0.9][int(gfx.sombras)]
	sol.shadow_blur = [0.7,1.3,1.9,2.6][int(gfx.sombras)]
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if int(gfx.sombras) >= 2 else DirectionalLight3D.SHADOW_ORTHOGONAL
	# ambiente: bloom, brilho, reflexos, névoa/visão
	if ambiente and ambiente.environment:
		var env: Environment = ambiente.environment
		env.glow_enabled = bool(gfx.bloom)
		env.glow_intensity = [0.18,0.42,0.60,0.82][int(gfx.iluminacao)]
		env.tonemap_exposure = [0.92,0.98,1.02,1.05][int(gfx.iluminacao)]
		env.adjustment_enabled = true
		env.adjustment_brightness = float(gfx.brilho)
		env.adjustment_contrast = 1.045
		env.adjustment_saturation = 1.03
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if int(gfx.reflexos) > 0 else Environment.REFLECTION_SOURCE_DISABLED
		env.ambient_light_energy = [0.30,0.45,0.58,0.70][int(gfx.iluminacao)]
		env.ssao_enabled = int(gfx.iluminacao) >= 1 and str(ProjectSettings.get_setting("rendering/renderer/rendering_method")) == "forward_plus"
		env.ssao_intensity = [0.0,0.8,1.15,1.5][int(gfx.iluminacao)]
		env.ssil_enabled = int(gfx.iluminacao) >= 2 and str(ProjectSettings.get_setting("rendering/renderer/rendering_method")) == "forward_plus"
		env.volumetric_fog_enabled = int(gfx.iluminacao) >= 1 and str(ProjectSettings.get_setting("rendering/renderer/rendering_method")) == "forward_plus"
		fog_base = [0.00085,0.00042,0.00026,0.00015][int(gfx.visao)] * (1.7 if bool(gfx.dof) else 1.0)
		env.fog_density = fog_base
	if camera:
		camera.far = [900.0,1600.0,2600.0,4200.0][int(gfx.visao)]
		var attrs := CameraAttributesPractical.new()
		attrs.dof_blur_far_enabled = bool(gfx.dof)
		attrs.dof_blur_far_distance = 90.0
		attrs.dof_blur_amount = 0.08
		camera.attributes = attrs
	# agua (shader) e reflexos
	agua_vel = [0.35,0.8,1.25,1.8][int(gfx.agua)]
	if oceano and oceano.material_override is ShaderMaterial:
		var osm: ShaderMaterial = oceano.material_override
		osm.set_shader_parameter("velocidade", agua_vel)
		osm.set_shader_parameter("detalhe", [0.25,0.7,1.0,1.35][int(gfx.agua)])
		var alfa_agua: float = [0.96,0.92,0.89,0.85][int(gfx.agua)]
		osm.set_shader_parameter("cor_profunda", Color(0.015,0.16,0.30,alfa_agua))
		osm.set_shader_parameter("cor_rasa", Color(0.05,0.42,0.55,alfa_agua-0.03))
	# texturas / anisotrópico nos materiais já criados
	var filtro: BaseMaterial3D.TextureFilter = [BaseMaterial3D.TEXTURE_FILTER_LINEAR,BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC,BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC][int(gfx.anisotropico)]
	for chave in mat_cache:
		var m: StandardMaterial3D = mat_cache[chave]
		m.texture_filter = filtro
		if m.albedo_texture != null:
			m.uv1_scale = Vector3.ONE * [0.30,0.42,0.55,0.70][int(gfx.texturas)]
		m.metallic_specular = [0.18,0.42,0.62,0.85][int(gfx.reflexos)]
	# nuvens: quantidade visivel conforme a aba de graficos
	if nuvens:
		var frac: float = [0.0,0.45,0.8,1.0][int(gfx.nuvens)]
		var total: int = nuvens.get_child_count()
		for i in total:
			nuvens.get_child(i).visible = float(i) < float(total)*frac
	# vento da grama acompanha a vegetacao
	for chave_grama in grama_mats:
		(grama_mats[chave_grama] as ShaderMaterial).set_shader_parameter("vento", [0.4,0.85,1.15,1.4][int(gfx.vegetacao)])
	# chuva/partículas ambientes
	if chuva: chuva.amount = [220,520,900,1400][int(gfx.particulas)]
	chunk_atual = Vector2i(99999,99999)
	_atualizar_chunks(true)

func _atualizar_sol_clima(delta: float) -> void:
	# sol acima do horizonte durante o dia (a formula antiga apontava a luz
	# para cima e o terreno so recebia o ambiente azul-esverdeado)
	var altura_sol := sin(dia*TAU)
	var ang_dia := (dia-0.25)*TAU
	sol.rotation_degrees = Vector3(-(16.0+46.0*clampf(altura_sol,0.0,1.0)), rad_to_deg(ang_dia)*0.85-30.0, 0)
	var dia_fator := clampf(altura_sol*1.6+0.35, 0.0, 1.0)
	sol.light_energy = clampf(0.14 + altura_sol*0.95, 0.10, 1.08) * [0.85,1.0,1.07,1.13][int(gfx.iluminacao)]
	sol.light_color = Color(1,0.62,0.38).lerp(Color(1,0.96,0.87), clampf(altura_sol+0.30,0,1))
	sol.shadow_opacity = [0.0,0.62,0.78,0.90][int(gfx.sombras)] * clampf(dia_fator+0.25,0.25,1.0)
	if player == null: return
	var t := territorio_em(Vector2(player.global_position.x,player.global_position.z))
	var clima: String = t.clima
	# nevoa e ceu por territorio (deserto quente/dourado, pantano densa, norte fria)
	var fog_cor := Color(0.78,0.84,0.90)
	var fog_mult := 1.0
	var ceu_topo := Color(0.08,0.30,0.70)
	var ceu_horiz := Color(0.70,0.81,0.92)
	match t.nome:
		"Deserto de Vidro":
			fog_cor = Color(0.96,0.80,0.55); fog_mult = 1.35
			ceu_topo = Color(0.16,0.42,0.78); ceu_horiz = Color(0.98,0.84,0.62)
		"Pântano das Brumas":
			fog_cor = Color(0.55,0.66,0.60); fog_mult = 3.1
			ceu_topo = Color(0.20,0.36,0.42); ceu_horiz = Color(0.62,0.72,0.68)
		"Tundra de Gelo Azul", "Vale dos Cristais":
			fog_cor = Color(0.82,0.89,0.98); fog_mult = 1.25
			ceu_topo = Color(0.14,0.36,0.74); ceu_horiz = Color(0.86,0.91,0.98)
		"Terras de Obsidiana":
			fog_cor = Color(0.52,0.42,0.52); fog_mult = 2.0
			ceu_topo = Color(0.24,0.20,0.38); ceu_horiz = Color(0.78,0.55,0.48)
		"Floresta Âmbar":
			fog_cor = Color(0.92,0.78,0.58); fog_mult = 1.15
			ceu_horiz = Color(0.95,0.84,0.66)
		"Arquipélago Flutuante de Zephyrn":
			fog_cor = Color(0.72,0.90,0.90); fog_mult = 0.8
			ceu_topo = Color(0.12,0.46,0.72); ceu_horiz = Color(0.80,0.94,0.94)
	if ambiente and ambiente.environment:
		var env: Environment = ambiente.environment
		var noite := clampf(0.45-altura_sol,0,1)
		env.fog_light_color = fog_cor.lerp(Color(0.10,0.14,0.24), noite*0.85)
		env.fog_density = lerpf(env.fog_density, fog_base*fog_mult, clampf(delta*1.6,0,1))
		env.ambient_light_energy = [0.30,0.45,0.58,0.70][int(gfx.iluminacao)] * lerpf(0.42,1.0,dia_fator)
		if env.sky and env.sky.sky_material is ProceduralSkyMaterial:
			var sm: ProceduralSkyMaterial = env.sky.sky_material
			sm.sky_top_color = ceu_topo.lerp(Color(0.015,0.04,0.13), noite)
			var por_do_sol := clampf(1.0-absf(altura_sol),0,1)
			sm.sky_horizon_color = ceu_horiz.lerp(Color(0.98,0.52,0.30), por_do_sol*0.55).lerp(Color(0.05,0.08,0.18), noite*0.8)
			sm.ground_horizon_color = sm.sky_horizon_color.darkened(0.12)
			sm.sun_angle_max = lerpf(30.0, 19.0, dia_fator)
	# aurora boreal + estrelas no norte ao entardecer/noite
	var forca_aurora := 0.0
	if t.cont == 1:
		forca_aurora = clampf(0.35-altura_sol, 0.0, 1.0)
		if t.nome == "Tundra de Gelo Azul": forca_aurora *= 1.25
	if aurora:
		aurora.visible = forca_aurora > 0.03
		if aurora.visible:
			aurora.global_position = Vector3(player.global_position.x, 40.0, player.global_position.z-1250.0)
			for cortina in aurora.get_children():
				(cortina.material_override as ShaderMaterial).set_shader_parameter("forca", clampf(forca_aurora,0,1)*1.2)
	if estrelas:
		estrelas.visible = altura_sol < 0.08
		if estrelas.visible:
			estrelas.global_position = player.global_position
	# precipitacao por clima (chuva, neve, cinzas, folhas ambar, poeira)
	chuva.emitting = jogando and clima in ["tempestade","neve","cinzas","folhas","poeira"]
	if chuva.emitting:
		var ppm: ParticleProcessMaterial = chuva.process_material
		var quad_mat: StandardMaterial3D = (chuva.draw_pass_1 as QuadMesh).material
		match clima:
			"neve":
				ppm.initial_velocity_min = 6; ppm.initial_velocity_max = 11
				ppm.direction = Vector3(0.35,-1,0.1); ppm.spread = 16
				quad_mat.albedo_color = Color(1,1,1,0.92)
				(chuva.draw_pass_1 as QuadMesh).size = Vector2(0.22,0.22)
			"cinzas":
				ppm.initial_velocity_min = 4.5; ppm.initial_velocity_max = 8.5
				ppm.direction = Vector3(0.4,-1,0.15); ppm.spread = 18
				quad_mat.albedo_color = Color(0.55,0.48,0.48,0.85)
				(chuva.draw_pass_1 as QuadMesh).size = Vector2(0.20,0.20)
			"folhas":
				ppm.initial_velocity_min = 2.6; ppm.initial_velocity_max = 5.2
				ppm.direction = Vector3(0.55,-1,0.25); ppm.spread = 26
				quad_mat.albedo_color = Color(1,0.62,0.20,0.96)
				(chuva.draw_pass_1 as QuadMesh).size = Vector2(0.34,0.26)
			"poeira":
				ppm.initial_velocity_min = 9; ppm.initial_velocity_max = 16
				ppm.direction = Vector3(0.95,-0.35,0.3); ppm.spread = 20
				quad_mat.albedo_color = Color(0.96,0.80,0.52,0.55)
				(chuva.draw_pass_1 as QuadMesh).size = Vector2(0.30,0.10)
			_:
				ppm.initial_velocity_min = 36; ppm.initial_velocity_max = 50
				ppm.direction = Vector3(0.14,-1,0); ppm.spread = 5
				quad_mat.albedo_color = Color(0.75,0.88,1,0.72)
				(chuva.draw_pass_1 as QuadMesh).size = Vector2(0.06,0.80)
	# cor das nuvens por clima/horario (materiais compartilhados; visibilidade
	# continua sendo da aba de graficos — nao sobrescrever aqui)
	if not nuvens_mats.is_empty():
		var tinta := Color.WHITE
		match clima:
			"tempestade": tinta = Color(0.42,0.46,0.56)
			"cinzas": tinta = Color(0.58,0.50,0.50)
			"poeira": tinta = Color(1.02,0.88,0.68)
			"neve": tinta = Color(0.94,0.97,1.04)
			"folhas": tinta = Color(1.04,0.92,0.80)
		if altura_sol < 0.22:
			tinta = tinta.lerp(Color(1.05,0.62,0.46), clampf(0.55-absf(altura_sol),0,0.55))
		if altura_sol < -0.25:
			tinta = tinta.lerp(Color(0.30,0.36,0.52), 0.75)
		for m in nuvens_mats:
			var base: Color = m.get_meta("base")
			(m as ShaderMaterial).set_shader_parameter("cor", Color(base.r*tinta.r, base.g*tinta.g, base.b*tinta.b, base.a))

func _salvar_jogo() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("jogador","classe",classe_atual)
	cfg.set_value("jogador","nivel",nivel)
	cfg.set_value("jogador","xp",xp)
	cfg.set_value("jogador","ouro",ouro)
	cfg.set_value("jogador","inventario",inventario)
	cfg.set_value("jogador","arma",arma_equipada)
	cfg.set_value("jogador","visitados",visitados)
	cfg.set_value("jogador","melhor_combo",melhor_combo)
	cfg.set_value("config","qualidade",qualidade)
	cfg.set_value("config","fps",fps_limite)
	cfg.set_value("config","gfx",gfx)
	cfg.set_value("hud","layout",hud_layout)
	cfg.save(SAVE_PATH)

func _carregar_jogo() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		classe_atual = cfg.get_value("jogador","classe","Duelista")
		nivel = cfg.get_value("jogador","nivel",2)
		xp = cfg.get_value("jogador","xp",40.0)
		ouro = cfg.get_value("jogador","ouro",250)
		inventario = cfg.get_value("jogador","inventario",[])
		arma_equipada = cfg.get_value("jogador","arma",{})
		visitados = cfg.get_value("jogador","visitados",{"Capital de Aethelgard":true})
		melhor_combo = cfg.get_value("jogador","melhor_combo",0)
		qualidade = cfg.get_value("config","qualidade",1)
		fps_limite = cfg.get_value("config","fps",144)
		var gfx_salvo = cfg.get_value("config","gfx",{})
		if gfx_salvo is Dictionary:
			for k in gfx_salvo: gfx[k] = gfx_salvo[k]
		qualidade = int(gfx.preset)
		var layout = cfg.get_value("hud","layout",{})
		if layout is Dictionary and not layout.is_empty():
			for k in layout: hud_layout[k] = layout[k]
	if arma_equipada.is_empty():
		arma_equipada = _gerar_arma(classe_atual)
		arma_equipada.nome = "Lâminas do Eclipse" if classe_atual == "Duelista" else arma_equipada.nome
	_aplicar_qualidade()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_salvar_jogo()

# ---------- testes e capturas ----------
func _rodar_selftest() -> void:
	var falhas := []
	if territorio_em(Vector2(-4200,900)).nome != "Reino de Aethelgard": falhas.append("territorio capital")
	if territorio_em(Vector2(6200,4400)).nome != "Terras de Obsidiana": falhas.append("territorio obsidiana")
	if altura_em(-4200,900) < 2: falhas.append("altura capital")
	if altura_em(0,0) > 2: falhas.append("oceano deveria ser baixo")
	if CONTINENTES.size() != 3: falhas.append("continentes")
	if TERRITORIOS.size() != 8: falhas.append("territorios")
	if CLASSES.size() != 4: falhas.append("classes")
	combo = 0; combo_variedade.clear()
	_registrar_hit("a"); _registrar_hit("b")
	if combo != 2: falhas.append("combo")
	var arma := _gerar_arma("Duelista", true)
	if not arma.has("poder"): falhas.append("arma sem poder")
	_salvar_jogo()
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK: falhas.append("save")
	if hud_elementos.size() < 12: falhas.append("hud elementos")
	jogando = true
	_spawn_inimigo()
	if inimigos.size() > 0:
		var e0: Node3D = inimigos[inimigos.size()-1]
		_aplicar_postura_inimigo(e0, 9999.0)
		if not bool(e0.get_meta("quebrado",false)): falhas.append("postura inimigo nao quebra")
	_aplicar_preset_gfx(3)
	if int(gfx.texturas) != 3: falhas.append("preset ultra")
	_aplicar_preset_gfx(1)
	_iniciar_defesa()
	if not defendendo: falhas.append("defesa")
	defendendo = false
	jogando = true
	_iniciar_mira(0)
	if mirando != 0: falhas.append("mira")
	_cancelar_mira()
	_atualizar_hud()
	if cam_dist > 13.0: falhas.append("camera longe")
	for b in ui["botoes_skill"]:
		if b.text.length() > 16: falhas.append("rotulo skill longo: " + b.text)
	if falhas.is_empty():
		print("AETHERIA_SELFTEST_PASS")
	else:
		push_error("AETHERIA_SELFTEST_FAIL: " + ", ".join(falhas))
		print("AETHERIA_SELFTEST_FAIL: " + ", ".join(falhas))
	get_tree().quit(0 if falhas.is_empty() else 1)

func _preparar_screenshot() -> void:
	jogando = true
	fechar_paineis()
	_aplicar_preset_gfx(2) # Alto p/ mostrar o visual novo
	match screenshot_modo:
		"capital":
			dia = 0.465
			_teleportar(Vector3(-4200,0,972), true)
			cam_yaw = 0.42; cam_pitch = -0.22; cam_dist = 10.5
			corpo.rotation.y = 0.55
		"combate":
			dia = 0.455
			_teleportar(Vector3(-5980,0,2640), true)
			cam_yaw = 0.65; cam_pitch = -0.34; cam_dist = 11.5
			corpo.rotation.y = 2.55
			for i in 5: _spawn_inimigo()
			postura = 42; combo = 48; combo_tempo = 99; combo_variedade = {"a":true,"b":true,"c":true}; _atualizar_combo_ui()
			ex_carga = 100
			if inimigos.size() > 0:
				var e0: Node3D = inimigos[0]
				e0.global_position = player.global_position + Vector3(-3.4,0,-3.2)
				e0.global_position.y = altura_em(e0.global_position.x, e0.global_position.z)
				e0.rotation.y = atan2(player.global_position.x-e0.global_position.x, player.global_position.z-e0.global_position.z)
				e0.set_meta("postura", float(e0.get_meta("postura_max"))*0.86)
				e0.set_meta("alerta", false)
				e0.set_meta("velocidade", 0.0)
				alvo_atual = e0
			for i in range(1, inimigos.size()):
				var ei: Node3D = inimigos[i]
				var ang_i := -1.15 + float(i)*0.62
				ei.global_position = player.global_position + Vector3(sin(ang_i)*13.5,0,-cos(ang_i)*13.5)
				ei.global_position.y = altura_em(ei.global_position.x, ei.global_position.z)
				ei.rotation.y = atan2(player.global_position.x-ei.global_position.x, player.global_position.z-ei.global_position.z)
				ei.set_meta("alerta", false)
				ei.set_meta("velocidade", 0.0)
			_criar_drop(player.global_position+Vector3(3.4,0,-1.6), _gerar_arma("Duelista", true))
			_banner("⚔ Deflexão perfeita — postura do inimigo quase quebrada!")
		"floresta":
			dia = 0.455
			_teleportar(Vector3(-5980,0,2640), true)
			cam_yaw = 0.65; cam_pitch = -0.30; cam_dist = 11.5
			corpo.rotation.y = 2.55
		"norte":
			dia = 0.525 # crepusculo: aurora boreal visivel sobre a tundra
			_teleportar(Vector3(700,0,-6185), true)
			cam_yaw = 0.35; cam_pitch = -0.27; cam_dist = 12.5
			corpo.rotation.y = 0.5
		"deserto":
			dia = 0.44 # manha ensolarada: areia dourada, palmeiras e oasis
			_teleportar(Vector3(4600,0,1635), true)
			cam_yaw = 0.35; cam_pitch = -0.30; cam_dist = 12.5
			corpo.rotation.y = 0.45
		"graficos":
			dia = 0.36
			_teleportar(Vector3(-4200,0,972), true)
			cam_yaw = 0.42; cam_pitch = -0.30; cam_dist = 12.5
			_abrir_painel("config")
		"hud":
			dia = 0.36
			_teleportar(Vector3(-4200,0,972), true)
			cam_yaw = 0.42; cam_pitch = -0.22; cam_dist = 10.5
			corpo.rotation.y = 0.55
			_entrar_editor_hud()
	aplicar_layout_hud()
	_atualizar_sol_clima(0.5)
	await get_tree().create_timer(2.2).timeout
	_atualizar_chunks(true)
	_atualizar_sol_clima(0.5)
	if screenshot_modo == "combate":
		hp = hp_max; postura = 42; combo = 48; combo_tempo = 99; _atualizar_combo_ui()
		_banner("⚔ Deflexão perfeita!")
		# efeitos disparados logo antes da captura p/ estarem vivos na foto
		var cor_c: Color = CLASSES[classe_atual].cor
		_animar_ataque()
		_efeito(player.global_position+Vector3(-1.8,2.4,-1.7), Color(1,0.9,0.45), 150, 18, 0.95)
		_flash(player.global_position+Vector3(-1.8,2.4,-1.7), Color(1,0.88,0.5), 1.9, 0.5)
		_efeito(player.global_position+Vector3(0,2.0,0), cor_c, 110, 12, 1.0)
		_anel(player.global_position, cor_c, 5.0)
		_lancar_projetil(Vector3(-0.62,0,-0.78).normalized(), 30.0, cor_c, 30.0)
		_texto_flutuante(player.global_position+Vector3(0,4.6,0), "DEFLEXÃO PERFEITA!", Color(1,0.85,0.35))
		_texto_flutuante(player.global_position+Vector3(-3.4,5.4,-3.2), "CRIT 148", Color(1,0.55,0.2))
		await get_tree().create_timer(0.14).timeout
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var caminho := "user://screenshot_" + screenshot_modo + ".png"
	img.save_png(caminho)
	print("AETHERIA_SCREENSHOT " + ProjectSettings.globalize_path(caminho))
	get_tree().quit()

func _iniciar_defesa() -> void:
	if not jogando or atordoado > 0: return
	defendendo = true
	defesa_tempo = 0.0
	cadeia_ataque = 0

func _pular() -> void:
	if not jogando or atordoado > 0: return
	pulo_tempo = 0.42
	player.velocity.y = 13.5
	_efeito(player.global_position+Vector3(0,0.4,0), Color(0.9,0.9,1), 16, 5)

func _inimigo_relevante() -> Node3D:
	if alvo_atual and is_instance_valid(alvo_atual): return alvo_atual
	var melhor: Node3D = null
	var bd := 42.0
	for e in inimigos:
		if is_instance_valid(e):
			var d: float = player.global_position.distance_to(e.global_position)
			if d < bd: bd = d; melhor = e
	return melhor

func _perigo_tipo() -> String:
	for e in inimigos:
		if is_instance_valid(e) and float(e.get_meta("preparando",0.0)) > 0:
			return str(e.get_meta("ataque_tipo","normal"))
	return ""

func _texto_execucao() -> String:
	for e in inimigos:
		if not is_instance_valid(e): continue
		var dist: float = player.global_position.distance_to(e.global_position)
		if dist < 5.5 and bool(e.get_meta("quebrado",false)):
			return "🔴 POSTURA QUEBRADA — aperte F ou ataque: GOLPE FATAL!"
		if dist < 4.8 and not bool(e.get_meta("alerta",false)) and _pelas_costas(e):
			return "🥷 Pelas costas — aperte F ou ataque: EXECUÇÃO FURTIVA!"
	return ""

func _pelas_costas(e: Node3D) -> bool:
	var frente_e := -e.global_transform.basis.z
	frente_e.y = 0
	var para_jogador: Vector3 = player.global_position - e.global_position
	para_jogador.y = 0
	if para_jogador.length() < 0.1: return false
	return frente_e.normalized().dot(para_jogador.normalized()) < -0.45

func _tentar_execucao() -> bool:
	for e in inimigos.duplicate():
		if not is_instance_valid(e): continue
		var dist: float = player.global_position.distance_to(e.global_position)
		if dist < 5.5 and bool(e.get_meta("quebrado",false)):
			_golpe_fatal(e, false)
			return true
		if dist < 4.8 and not bool(e.get_meta("alerta",false)) and _pelas_costas(e):
			_golpe_fatal(e, true)
			return true
	return false

func _golpe_fatal(e: Node3D, furtivo_exec: bool) -> void:
	var fases: int = int(e.get_meta("fases",1))
	_animar_ataque()
	_slowmo(0.28, 0.55)
	_efeito(e.global_position+Vector3(0,2.2,0), Color(1,0.3,0.25), 220, 20, 1.1)
	_efeito(e.global_position+Vector3(0,3.4,0), Color(1,0.85,0.5), 110, 13, 0.9)
	_flash(e.global_position+Vector3(0,2.4,0), Color(1,0.45,0.35), 3.4, 0.5)
	_anel(e.global_position, Color(1,0.35,0.3), 7.5)
	_luz_temp(e.global_position+Vector3(0,3,0), Color(1,0.4,0.3), 3.6, 26, 0.8)
	cam_shake = maxf(cam_shake, 0.34)
	_tocar_deflexao(true)
	_registrar_hit("execucao")
	if fases > 1:
		e.set_meta("fases", fases-1)
		e.set_meta("quebrado", false)
		e.set_meta("postura", 0.0)
		e.set_meta("hp", float(e.get_meta("hp_max"))*0.65)
		e.set_meta("velocidade", float(e.get_meta("velocidade"))*1.18)
		e.set_meta("dano", float(e.get_meta("dano"))*1.2)
		_banner("👑 O chefe entra na fase " + str(4-fases) + "! Postura restaurada!")
		_texto_flutuante(e.global_position+Vector3(0,4.4,0), "FASE " + str(4-fases), Color(1,0.45,0.3))
	else:
		_banner("🥷 Execução furtiva!" if furtivo_exec else "🔴 GOLPE FATAL!")
		_matar_inimigo(e)

func _aplicar_postura_inimigo(e: Node3D, qtd: float) -> void:
	if not is_instance_valid(e) or bool(e.get_meta("quebrado",false)): return
	var nova: float = float(e.get_meta("postura",0.0)) + qtd
	e.set_meta("postura", nova)
	if nova >= float(e.get_meta("postura_max",100.0)):
		e.set_meta("quebrado", true)
		e.set_meta("quebrado_tempo", 3.2)
		e.set_meta("preparando", 0.0)
		var simbolo: Label3D = e.get_meta("perigo_label", null)
		if simbolo: simbolo.visible = false
		_banner("🔴 Postura do inimigo quebrada — GOLPE FATAL com F!")
		_efeito(e.global_position+Vector3(0,2.6,0), Color(1,0.4,0.3), 170, 17, 1.05)
		_efeito(e.global_position+Vector3(0,4.0,0), Color(1,0.8,0.4), 80, 11, 0.9)
		_flash(e.global_position+Vector3(0,2.8,0), Color(1,0.5,0.35), 3.0, 0.45)
		_anel(e.global_position, Color(1,0.4,0.3), 6.5)
		_luz_temp(e.global_position+Vector3(0,3,0), Color(1,0.45,0.3), 3.0, 24, 0.7)
		_texto_flutuante(e.global_position+Vector3(0,5.2,0), "POSTURA QUEBRADA!", Color(1,0.42,0.32))
		cam_shake = maxf(cam_shake, 0.26)
		_tocar_deflexao(true)

func _resolver_ataque_inimigo(e: Node3D, dist: float) -> void:
	var simbolo: Label3D = e.get_meta("perigo_label", null)
	if simbolo: simbolo.visible = false
	var tipo: String = str(e.get_meta("ataque_tipo","normal"))
	e.set_meta("ataque_tipo", "normal")
	if dist > 4.6:
		return
	var dano: float = float(e.get_meta("dano")) * (1.7 if tipo != "normal" else 1.0)
	# respostas específicas aos ataques perigosos
	if tipo == "estocada" and dash_tempo > 0:
		_banner("🦶 Contra-estocada perfeita! Postura do inimigo destruída!")
		_aplicar_postura_inimigo(e, 55.0)
		_efeito(player.global_position+Vector3(0,1.2,0), Color(1,0.85,0.4), 70, 12)
		_tocar_deflexao(true)
		_registrar_hit("contra_estocada")
		return
	if tipo == "varredura" and pulo_tempo > 0:
		_banner("🦘 Você pulou a varredura!")
		_aplicar_postura_inimigo(e, 26.0)
		_registrar_hit("pulo_varredura")
		return
	if tipo == "agarrao" and dash_tempo > 0:
		_banner("💨 Você escapou do agarrão!")
		return
	if tipo != "normal":
		# perigo não se defende normalmente: dano cheio
		_receber_dano(dano)
		return
	if defendendo:
		if defesa_tempo <= 0.2:
			# deflexão perfeita: faíscas, som metálico, postura do inimigo sobe muito
			_aplicar_postura_inimigo(e, 34.0)
			var ponto_deflexao := player.global_position + (e.global_position-player.global_position).normalized()*1.6 + Vector3(0,2.3,0)
			_efeito(ponto_deflexao, Color(1,0.9,0.45), 150, 19, 0.85)
			_efeito(ponto_deflexao, Color(1,1,0.92), 60, 12, 0.6)
			_flash(ponto_deflexao, Color(1,0.88,0.5), 1.9, 0.34)
			_anel(player.global_position, Color(1,0.85,0.4), 3.6)
			_luz_temp(ponto_deflexao, Color(1,0.85,0.45), 2.8, 18, 0.45)
			cam_shake = maxf(cam_shake, 0.13)
			_texto_flutuante(player.global_position+Vector3(0,4.4,0), "DEFLEXÃO PERFEITA!", Color(1,0.85,0.35))
			_tocar_deflexao(false)
			ex_carga = minf(100, ex_carga+7)
			_registrar_hit("deflexao")
		else:
			postura = minf(postura_max, postura + 17.0)
			_efeito(player.global_position+Vector3(0,2,0), Color(0.85,0.85,0.9), 28, 8)
			_tocar_deflexao(false)
			if postura >= postura_max and atordoado <= 0:
				atordoado = 1.25; postura = 0
				_banner("⚠ Sua postura quebrou! Você está vulnerável!")
		return
	_receber_dano(dano)

func _tocar_deflexao(grave: bool) -> void:
	if som_deflexao == null:
		som_deflexao = AudioStreamPlayer.new()
		add_child(som_deflexao)
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_8_BITS
		wav.mix_rate = 22050
		var dados := PackedByteArray()
		for i in 3969:
			var t := float(i)/22050.0
			var env := exp(-t*26.0)
			var v := sin(t*TAU*2380.0)*0.55 + sin(t*TAU*3570.0)*0.3 + sin(t*TAU*1190.0)*0.35
			dados.append(int(clampf(128.0 + v*env*105.0, 0.0, 255.0)))
		wav.data = dados
		som_deflexao.stream = wav
	som_deflexao.pitch_scale = 0.62 if grave else randf_range(0.96,1.08)
	som_deflexao.play()

func _usar_gancho() -> void:
	if not jogando or gancho_cd > 0 or atordoado > 0: return
	gancho_cd = 2.2
	var frente := -corpo.global_transform.basis.z
	frente.y = 0
	frente = frente.normalized()
	# ponto alto à frente: telhado/perto de cidade, copa de árvore ou saliência
	var alvo: Vector3 = player.global_position + frente*30.0 + Vector3(0,17,0)
	var p := Vector2(player.global_position.x, player.global_position.z)
	for c in CIDADES:
		if p.distance_to(c.pos) < 170.0:
			alvo = Vector3(c.pos.x, altura_em(c.pos.x,c.pos.y)+24.0, c.pos.y) + frente*18.0
			break
	gancho_alvo = alvo
	gancho_ativo = 0.62
	_efeito(alvo, Color(1,0.9,0.55), 36, 7)
	_banner("🪝 Gancho!")
	_tocar_deflexao(false)

func _usar_ferramenta() -> void:
	if not jogando or ferramenta_cd > 0 or atordoado > 0: return
	if energia < 22:
		_banner("Ferramenta precisa de 22 de energia")
		return
	ferramenta_cd = 5.0
	energia -= 22
	var cor: Color = CLASSES[classe_atual].cor
	match classe_atual:
		"Guerreiro":
			_banner("🔥 Ferramenta: Escudo de Brasas")
			_anel(player.global_position, Color(1,0.55,0.2), 9)
			for e in inimigos.duplicate():
				if is_instance_valid(e) and player.global_position.distance_to(e.global_position) < 10:
					_danificar(e, 26.0*_mult_arma(), (e.global_position-player.global_position).normalized()*13)
					_aplicar_postura_inimigo(e, 30.0)
		"Arqueiro":
			_banner("💥 Ferramenta: Flechas Explosivas")
			var dir := -corpo.global_transform.basis.z
			dir.y = 0
			for ang in [-0.22,0.0,0.22]:
				_lancar_projetil(dir.rotated(Vector3.UP, ang).normalized(), 34.0*_mult_arma(), Color(1,0.65,0.25), 42.0)
		"Duelista":
			_banner("🌑 Ferramenta: Shuriken Sombria")
			var alvo: Node3D = _inimigo_relevante()
			if alvo:
				var atras: Vector3 = alvo.global_position + alvo.global_transform.basis.z*3.4
				atras.y = altura_em(atras.x,atras.z)+1.2
				player.global_position = atras
				corpo.rotation.y = atan2((alvo.global_position-atras).x,(alvo.global_position-atras).z)
				_aplicar_postura_inimigo(alvo, 24.0)
			_efeito(player.global_position+Vector3(0,2,0), Color(0.65,0.4,1), 70, 12)
		_:
			_banner("✨ Ferramenta: Talismã Purificador")
			hp = minf(hp_max, hp+30)
			postura = 0
			_efeito(player.global_position+Vector3(0,2.2,0), Color(0.55,0.85,1), 90, 11)
	_registrar_hit("ferramenta")
	_atualizar_hud()

# ---------- aba Gráficos completa ----------
func _gfx_mudou(reconstruir := false) -> void:
	if gfx.has("brilho_pct"): gfx.brilho = float(gfx.brilho_pct)/100.0
	gfx.personalizado = true
	_aplicar_qualidade()
	if reconstruir:
		for k in chunks.keys():
			chunks[k].queue_free()
		chunks.clear()
		chunk_atual = Vector2i(99999,99999)
		_atualizar_chunks(true)
	_salvar_jogo()
	_atualizar_config()
	_atualizar_botoes_gfx()

func _aplicar_preset_gfx(nivel_preset: int) -> void:
	gfx.preset = nivel_preset
	gfx.personalizado = false
	qualidade = nivel_preset
	var itens := ["texturas","sombras","vegetacao","arvores","agua","nuvens","particulas","iluminacao","visao","antialias","anisotropico","reflexos","personagens"]
	for item in itens:
		gfx[item] = nivel_preset
	gfx.sombra_dist = [180.0,420.0,700.0,950.0][nivel_preset]
	gfx.escala_render = [65.0,85.0,100.0,115.0][nivel_preset]
	gfx.bloom = nivel_preset > 0
	gfx.dof = nivel_preset >= 3
	gfx.motion_blur = nivel_preset >= 2
	_aplicar_qualidade()
	for k in chunks.keys():
		chunks[k].queue_free()
	chunks.clear()
	chunk_atual = Vector2i(99999,99999)
	_atualizar_chunks(true)
	_salvar_jogo()
	_atualizar_config()
	_atualizar_botoes_gfx()

func _nome_nivel(v: int) -> String:
	return ["Desligado/Baixo","Médio","Alto","Ultra"][clampi(v,0,3)]

func _atualizar_botoes_gfx() -> void:
	if not ui.has("gfx_botoes"): return
	for item in ui["gfx_botoes"]:
		var b: Button = ui["gfx_botoes"][item]
		var rotulo_item: String = b.get_meta("rotulo")
		if item in ["bloom","dof","motion_blur","contador_fps","vsync"]:
			b.text = rotulo_item + ": " + ("Ligado ✅" if bool(gfx[item]) else "Desligado")
		elif item == "resolucao":
			b.text = rotulo_item + ": " + str(resolucoes[int(gfx.resolucao)].x) + "×" + str(resolucoes[int(gfx.resolucao)].y) + " ▸"
		elif item == "modo_tela":
			b.text = rotulo_item + ": " + ["Janela","Tela cheia","Tela cheia exclusiva"][int(gfx.modo_tela)] + " ▸"
		else:
			b.text = rotulo_item + ": " + _nome_nivel(int(gfx[item])) + " ▸"
	if ui.has("gfx_escala_valor"):
		ui["gfx_escala_valor"].text = str(int(gfx.escala_render)) + "%"
	if ui.has("gfx_brilho_valor"):
		ui["gfx_brilho_valor"].text = str(int(float(gfx.brilho)*100)) + "%"
	if ui.has("gfx_sombra_valor"):
		ui["gfx_sombra_valor"].text = str(int(gfx.sombra_dist)) + " m"

func _linha_gfx(pai: VBoxContainer, item: String, rotulo_item: String, reconstruir := false) -> void:
	var b := botao(pai, rotulo_item, 19)
	b.custom_minimum_size = Vector2(560,48)
	b.size = Vector2(560,48)
	b.set_meta("rotulo", rotulo_item)
	b.pressed.connect(func():
		if item in ["bloom","dof","motion_blur","contador_fps","vsync"]:
			gfx[item] = not bool(gfx[item])
		elif item == "resolucao":
			gfx.resolucao = (int(gfx.resolucao)+1) % resolucoes.size()
		elif item == "modo_tela":
			gfx.modo_tela = (int(gfx.modo_tela)+1) % 3
		else:
			gfx[item] = (int(gfx[item])+1) % 4
		_gfx_mudou(reconstruir))
	ui["gfx_botoes"][item] = b

func _slider_gfx(pai: VBoxContainer, rotulo_item: String, minimo: float, maximo: float, valor: float, chave: String, chave_valor: String) -> void:
	var linha := HBoxContainer.new()
	pai.add_child(linha)
	var l := rotulo(linha, rotulo_item, 19)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.custom_minimum_size = Vector2(300,42)
	var sl := HSlider.new()
	sl.min_value = minimo; sl.max_value = maximo; sl.step = 1.0; sl.value = valor
	sl.custom_minimum_size = Vector2(300,42)
	linha.add_child(sl)
	ui[chave_valor] = rotulo(linha, "", 19); ui[chave_valor].autowrap_mode = TextServer.AUTOWRAP_OFF; ui[chave_valor].custom_minimum_size = Vector2(76,42)
	sl.value_changed.connect(func(v):
		gfx[chave] = v
		_gfx_mudou(false))

func _criar_secao_graficos(cfg: VBoxContainer) -> void:
	ui["gfx_botoes"] = {}
	rotulo(cfg, "🎨 GRÁFICOS — abaixe ou aumente a qualidade de tudo", 26, Color(1,0.88,0.55))
	var presets := HBoxContainer.new()
	cfg.add_child(presets)
	for q in 4:
		var gb := botao(presets, qualidade_nomes[q], 20)
		gb.custom_minimum_size = Vector2(150,50); gb.size = Vector2(150,50)
		var qq := q
		gb.pressed.connect(func(): _aplicar_preset_gfx(qq))
	ui["gfx_impacto"] = rotulo(cfg, "", 18, Color(0.75,1,0.8))
	_linha_gfx(cfg, "resolucao", "🖥 Resolução do jogo")
	_slider_gfx(cfg, "Escala de renderização", 40, 150, float(gfx.escala_render), "escala_render", "gfx_escala_valor")
	_linha_gfx(cfg, "modo_tela", "Modo de tela (Windows)")
	_linha_gfx(cfg, "texturas", "Texturas (detalhe)", true)
	_linha_gfx(cfg, "sombras", "Sombras (qualidade)")
	_slider_gfx(cfg, "Distância das sombras", 80, 1000, float(gfx.sombra_dist), "sombra_dist", "gfx_sombra_valor")
	_linha_gfx(cfg, "vegetacao", "Vegetação / grama (densidade)", true)
	_linha_gfx(cfg, "arvores", "Árvores e folhagens", true)
	_linha_gfx(cfg, "agua", "Água e mares (ondas/reflexo)")
	_linha_gfx(cfg, "nuvens", "Nuvens")
	_linha_gfx(cfg, "particulas", "Efeitos e partículas")
	_linha_gfx(cfg, "iluminacao", "Iluminação")
	_linha_gfx(cfg, "visao", "Distância de visão / chunks", true)
	_linha_gfx(cfg, "antialias", "Antialiasing (serrilhado)")
	_linha_gfx(cfg, "anisotropico", "Filtro de textura / anisotrópico")
	_linha_gfx(cfg, "bloom", "Pós: Bloom (brilho)")
	_linha_gfx(cfg, "dof", "Pós: Profundidade de campo")
	_linha_gfx(cfg, "motion_blur", "Pós: Motion blur (velocidade)")
	_linha_gfx(cfg, "reflexos", "Reflexos")
	_linha_gfx(cfg, "personagens", "Personagens e monstros")
	_linha_gfx(cfg, "contador_fps", "Contador de FPS")
	_linha_gfx(cfg, "vsync", "VSync (sincronização vertical)")
	_slider_gfx(cfg, "Brilho / gama", 60, 150, float(gfx.brilho)*100.0, "brilho_pct", "gfx_brilho_valor")
	# slider de brilho usa %; converte ao aplicar
	rotulo(cfg, "Limite de FPS:", 20)
	var f_linha := HBoxContainer.new()
	cfg.add_child(f_linha)
	for f in fps_opcoes:
		var fb := botao(f_linha, "Ilimitado" if f==0 else str(f), 17)
		fb.custom_minimum_size = Vector2(92,46); fb.size = Vector2(92,46)
		var ff: int = f
		fb.pressed.connect(func(): fps_limite = ff; gfx.personalizado = true; _aplicar_qualidade(); _salvar_jogo(); _atualizar_config())
	var restaurar := botao(cfg, "↩ Restaurar gráficos padrão (Médio)", 20)
	restaurar.pressed.connect(func():
		gfx.resolucao = 2; gfx.modo_tela = 0; gfx.brilho = 1.0; fps_limite = 144
		_aplicar_preset_gfx(1))
	_atualizar_botoes_gfx()

func _debris(pos: Vector3, cor: Color) -> void:
	for i in 5:
		var rb := RigidBody3D.new()
		rb.mass = 0.6
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new(); sh.size = Vector3(0.32,0.32,0.32); cs.shape = sh
		rb.add_child(cs)
		caixa(rb, Vector3.ZERO, Vector3(0.32,0.32,0.32), material_cor(cor))
		add_child(rb)
		rb.global_position = pos
		rb.apply_central_impulse(Vector3(rng.randf_range(-5,5), rng.randf_range(5,10), rng.randf_range(-5,5)))
		rb.apply_torque_impulse(Vector3(rng.randf_range(-2,2),rng.randf_range(-2,2),rng.randf_range(-2,2)))
		efeitos.append({"node":rb,"vida":2.4})

func _quebrar_barris_perto(dir: Vector3) -> void:
	# barris/caixas físicos quebráveis perto do golpe
	for chave in chunks:
		var raiz_c: Node3D = chunks[chave]
		if not is_instance_valid(raiz_c): continue
		for filho in raiz_c.get_children().duplicate():
			if filho is RigidBody3D and filho.has_meta("quebravel"):
				if player.global_position.distance_to(filho.global_position) < 5.5:
					var hp_b: float = float(filho.get_meta("hp",20.0)) - 22.0
					filho.set_meta("hp", hp_b)
					filho.apply_central_impulse(dir*14.0 + Vector3(0,7,0))
					if hp_b <= 0:
						_debris(filho.global_position, Color(0.62,0.42,0.24))
						_efeito(filho.global_position, Color(1,0.8,0.45), 36, 8)
						_criar_drop(filho.global_position, {"tipo":"ouro","nome":"Ouro","qtd":rng.randi_range(8,30),"raridade":0})
						filho.queue_free()
