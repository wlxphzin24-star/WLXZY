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
var mat_cache := {}
var rng := RandomNumberGenerator.new()
var player: CharacterBody3D
var corpo: Node3D
var braco_dir: Node3D
var arma_mesh: MeshInstance3D
var camera_rig: Node3D
var camera: Camera3D
var sol: DirectionalLight3D
var ambiente: WorldEnvironment
var oceano: MeshInstance3D
var nuvens: Node3D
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
var dia := 0.38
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
var cam_pitch := -0.5
var cam_dist := 17.0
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
	_teleportar(Vector3(-4200, 0, 940), true)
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
	var nomes := ["grama","terra","areia","neve","pedra","lama","obsidiana","cristal","folhas_ambar","folhagem_verde","folhagem_ambar","folhagem_neve","folhagem_pantano","casca","tijolo_vermelho","pedra_gelo","arenito","paralelepipedo","madeira","madeira_escura","telha_vermelha","telha_azul","telha_dourada","agua"]
	for n in nomes:
		var p: String = "res://assets/texturas/" + n + ".png"
		if ResourceLoader.exists(p): tex[n] = load(p)

func material(nome_tex: String, cor := Color.WHITE, rug := 0.92, emissao := 0.0) -> StandardMaterial3D:
	var chave := nome_tex + "|" + str(cor) + "|" + str(emissao)
	if mat_cache.has(chave): return mat_cache[chave]
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	if tex.has(nome_tex):
		m.albedo_texture = tex[nome_tex]
		m.uv1_scale = Vector3(3,3,3)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = rug
	m.metallic = 0.04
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
	match t.nome:
		"Tundra de Gelo Azul": base += 16.0 + maxf(0.0, ruido(x*0.5,z*0.5))*22.0
		"Vale dos Cristais": base += 10.0
		"Deserto de Vidro": base += 5.0 + sin(x*0.02)*3.0
		"Terras de Obsidiana": base += 12.0 + maxf(0.0, ruido(x*0.4,z*0.4))*18.0
		"Pântano das Brumas": base = 2.2 + ruido(x,z)*1.2
		"Floresta Âmbar": base += 6.0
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
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.18,0.42,0.78); sm.sky_horizon_color = Color(0.75,0.85,0.95)
	sm.ground_bottom_color = Color(0.16,0.24,0.3); sm.ground_horizon_color = Color(0.7,0.8,0.88)
	sm.sun_angle_max = 18.0
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.fog_enabled = true
	env.fog_light_color = Color(0.72,0.82,0.92)
	env.fog_density = 0.00055
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.35
	ambiente.environment = env
	add_child(ambiente)
	sol = DirectionalLight3D.new()
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 420.0
	sol.light_energy = 1.25
	sol.rotation_degrees = Vector3(-52,-35,0)
	add_child(sol)
	# oceano gigante
	oceano = MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(MAP_SIZE*1.4, MAP_SIZE*1.4); pm.subdivide_width = 8; pm.subdivide_depth = 8
	oceano.mesh = pm
	var om := StandardMaterial3D.new()
	om.albedo_color = Color(0.08,0.38,0.62,0.86)
	if tex.has("agua"): om.albedo_texture = tex["agua"]; om.uv1_scale = Vector3(900,900,900)
	om.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	om.roughness = 0.18; om.metallic = 0.25
	oceano.material_override = om
	oceano.position.y = 0.0
	add_child(oceano)
	# nuvens volumétricas em camadas (esferas achatadas translúcidas)
	nuvens = Node3D.new(); add_child(nuvens)
	var r := RandomNumberGenerator.new(); r.seed = 777
	for i in 90:
		var n := MeshInstance3D.new()
		var s := SphereMesh.new(); s.radius = r.randf_range(28,85); s.height = s.radius*0.62; s.radial_segments = 14; s.rings = 8
		n.mesh = s
		var cm := StandardMaterial3D.new()
		cm.albedo_color = Color(1,1,1,0.52); cm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; cm.no_depth_test = false
		n.material_override = cm
		n.position = Vector3(r.randf_range(-2600,2600), r.randf_range(190,330), r.randf_range(-2600,2600))
		n.scale.y = 0.42
		n.set_meta("vel", r.randf_range(1.2,3.4))
		nuvens.add_child(n)
	# chuva/neve/cinzas
	chuva = GPUParticles3D.new()
	chuva.amount = 900; chuva.lifetime = 1.4; chuva.local_coords = false
	var ppm := ParticleProcessMaterial.new()
	ppm.direction = Vector3(0.12,-1,0); ppm.spread = 4.0; ppm.initial_velocity_min = 34; ppm.initial_velocity_max = 48
	ppm.gravity = Vector3.ZERO; ppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	ppm.emission_box_extents = Vector3(70,4,70)
	chuva.process_material = ppm
	var quad := QuadMesh.new(); quad.size = Vector2(0.05,0.7)
	quad.material = material_cor(Color(0.75,0.88,1),0,0.55)
	chuva.draw_pass_1 = quad
	chuva.emitting = false
	add_child(chuva)
	# indicador de mira
	indicador = MeshInstance3D.new()
	var cm2 := CylinderMesh.new(); cm2.top_radius = 1; cm2.bottom_radius = 1; cm2.height = 0.12; cm2.radial_segments = 40
	indicador.mesh = cm2; indicador.visible = false
	add_child(indicador)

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
	corpo = Node3D.new(); corpo.scale = Vector3.ONE*1.28; player.add_child(corpo)
	camera_rig = Node3D.new(); add_child(camera_rig)
	camera = Camera3D.new(); camera.fov = 58; camera.far = 2600
	camera_rig.add_child(camera)
	add_child(player)
	_montar_corpo()

func _montar_corpo() -> void:
	for f in corpo.get_children(): f.queue_free()
	var dados: Dictionary = CLASSES[classe_atual]
	var cor: Color = dados.cor; var cor2: Color = dados.cor2
	var pele := material_cor(Color(0.92,0.72,0.56))
	var roupa := material_cor(cor.darkened(0.25))
	var metal := material_cor(Color(0.72,0.75,0.8))
	caixa(corpo, Vector3(-0.28,0.5,0), Vector3(0.34,1.0,0.38), material_cor(Color(0.22,0.2,0.28)))
	caixa(corpo, Vector3(0.28,0.5,0), Vector3(0.34,1.0,0.38), material_cor(Color(0.22,0.2,0.28)))
	caixa(corpo, Vector3(0,1.45,0), Vector3(0.85,1.05,0.5), roupa)
	caixa(corpo, Vector3(0,1.5,0.28), Vector3(0.7,0.75,0.1), metal)
	esfera(corpo, Vector3(0,2.32,0), 0.36, pele)
	caixa(corpo, Vector3(0,2.58,-0.04), Vector3(0.78,0.28,0.78), material_cor(cor.darkened(0.4)))
	# detalhes: olhos, ombreiras, cinto, botas e capa
	esfera(corpo, Vector3(-0.13,2.36,0.34), 0.055, material_cor(Color(0.08,0.08,0.12)))
	esfera(corpo, Vector3(0.13,2.36,0.34), 0.055, material_cor(Color(0.08,0.08,0.12)))
	esfera(corpo, Vector3(-0.58,1.92,0), 0.3, metal, Vector3(1,0.72,1))
	esfera(corpo, Vector3(0.58,1.92,0), 0.3, metal, Vector3(1,0.72,1))
	caixa(corpo, Vector3(0,0.98,0), Vector3(0.9,0.18,0.56), material_cor(Color(0.32,0.2,0.1)))
	caixa(corpo, Vector3(-0.28,0.09,0.08), Vector3(0.38,0.18,0.58), material_cor(Color(0.16,0.12,0.1)))
	caixa(corpo, Vector3(0.28,0.09,0.08), Vector3(0.38,0.18,0.58), material_cor(Color(0.16,0.12,0.1)))
	var capa := caixa(corpo, Vector3(0,1.35,-0.36), Vector3(0.86,1.65,0.09), material_cor(cor.darkened(0.45)))
	capa.rotation.x = 0.16
	caixa(corpo, Vector3(-0.62,1.45,0), Vector3(0.3,1.0,0.34), roupa)
	braco_dir = Node3D.new(); braco_dir.position = Vector3(0.62,1.9,0); corpo.add_child(braco_dir)
	caixa(braco_dir, Vector3(0,-0.45,0), Vector3(0.3,1.0,0.34), roupa)
	arma_mesh = caixa(braco_dir, Vector3(0,-1.15,0.35), Vector3(0.12,1.7,0.28), material_cor(cor2, 1.6))
	arma_mesh.rotation.x = 1.15
	var luz := OmniLight3D.new(); luz.light_color = cor; luz.light_energy = 0.7; luz.omni_range = 7
	luz.position = Vector3(0,2.2,0); corpo.add_child(luz)
	var nome := Label3D.new(); nome.text = "Paulo  Nv " + str(nivel); nome.font_size = 42
	nome.position = Vector3(0,3.15,0); nome.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	nome.modulate = Color.WHITE; nome.outline_size = 8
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

func _criar_chunk(k: Vector2i) -> Node3D:
	var raiz := Node3D.new()
	var origem := Vector2(k.x*CHUNK, k.y*CHUNK)
	var centro_p := origem + Vector2(CHUNK/2,CHUNK/2)
	var t := territorio_em(centro_p)
	var n := 13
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
			uvs.append(Vector2(x/26.0,z/26.0))
			var v := 1.02 + 0.14*sin(x*0.08)*cos(z*0.07)
			var cor := Color(v,v,v)
			if h < 1.2: cor = Color(0.95,0.88,0.66) # areia da praia
			elif h > 34.0: cor = Color(1.05,1.05,1.08)
			cores.append(cor)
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
	var m := StandardMaterial3D.new()
	if tex.has(t.chao): m.albedo_texture = tex[t.chao]
	var tint := Color(1.45,1.45,1.4)
	match t.chao:
		"neve": tint = Color(1.75,1.85,2.0)
		"areia": tint = Color(1.8,1.6,1.25)
		"obsidiana": tint = Color(1.7,1.45,1.9)
		"grama": tint = Color(1.12,1.28,1.05)
		"cristal": tint = Color(1.6,1.5,1.95)
	m.albedo_color = tint
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.96
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mi.material_override = m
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

func _povoar_chunk(raiz: Node3D, k: Vector2i, origem: Vector2, t: Dictionary) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(abs(k.x*73856093) ^ abs(k.y*19349663) ^ 20261217)
	var centro_p := origem + Vector2(CHUNK/2,CHUNK/2)
	var perto_cidade := false
	for c in CIDADES:
		if centro_p.distance_to(c.pos) < 260.0: perto_cidade = true
	var qtd_arvores: int = [2,6,11,17][int(gfx.arvores)]
	var qtd_grama: int = [4,16,34,58][int(gfx.vegetacao)]
	if perto_cidade: qtd_arvores /= 2; qtd_grama /= 2
	for i in qtd_arvores:
		var x := origem.x + r.randf()*CHUNK; var z := origem.y + r.randf()*CHUNK
		var h := altura_em(x,z)
		if h < 1.0: continue
		_criar_arvore(raiz, Vector3(x-(origem.x+CHUNK/2),h,z-(origem.y+CHUNK/2)), t, r)
	for i in qtd_grama:
		var x := origem.x + r.randf()*CHUNK; var z := origem.y + r.randf()*CHUNK
		var h := altura_em(x,z)
		if h < 0.8: continue
		var altura_grama := 0.55 if perto_cidade else r.randf_range(0.9,1.7) # opção C
		var g := caixa(raiz, Vector3(x-(origem.x+CHUNK/2),h+altura_grama/2,z-(origem.y+CHUNK/2)),
			Vector3(0.08,altura_grama,0.5), material(t.folha), r.randf()*TAU)
		g.rotation.z = r.randf_range(-0.16,0.16)
	for i in [1,3,6,9][int(gfx.vegetacao)]:
		var x := origem.x + r.randf()*CHUNK; var z := origem.y + r.randf()*CHUNK
		var h := altura_em(x,z)
		if h < 0.5: continue
		var local := Vector3(x-(origem.x+CHUNK/2),h,z-(origem.y+CHUNK/2))
		if t.nome == "Vale dos Cristais" or t.nome == "Arquipélago Flutuante de Zephyrn":
			var cr := cilindro(raiz, local+Vector3(0,1.8,0), 0.55, 3.8, material("cristal",Color(0.8,0.7,1),0.25,0.7))
			cr.rotation.z = r.randf_range(-0.35,0.35)
		elif t.nome == "Deserto de Vidro":
			cilindro(raiz, local+Vector3(0,1.4,0), 0.42, 2.8, material_cor(Color(0.25,0.55,0.3)))
		elif t.nome == "Terras de Obsidiana" and r.randf() < 0.4:
			esfera(raiz, local+Vector3(0,0.25,0), 1.1, material("obsidiana",Color(1,0.55,0.25),0.4,1.4), Vector3(1.6,0.35,1.6))
		else:
			esfera(raiz, local+Vector3(0,0.5,0), r.randf_range(0.8,2.0), material("pedra"), Vector3(1,0.72,1))
	# barris/caixas físicos perto de cidades
	if perto_cidade:
		for i in 3:
			_criar_barril(raiz, Vector3(r.randf_range(-50,50), 8, r.randf_range(-50,50)))

func _criar_arvore(raiz: Node3D, local: Vector3, t: Dictionary, r: RandomNumberGenerator) -> void:
	var arv := Node3D.new(); arv.position = local; arv.rotation.y = r.randf()*TAU
	var escala := r.randf_range(0.85,1.7)
	arv.scale = Vector3.ONE*escala
	raiz.add_child(arv)
	var tronco := cilindro(arv, Vector3(0,2.2,0), 0.42, 4.4, material("casca"))
	tronco.rotation.z = r.randf_range(-0.06,0.06)
	for i in 3:
		var galho := cilindro(arv, Vector3(r.randf_range(-0.8,0.8),4.2+i*0.5,r.randf_range(-0.8,0.8)), 0.16, 2.4, material("casca"))
		galho.rotation.z = r.randf_range(0.5,1.0) * (1 if i%2==0 else -1)
	var folha_mat := material(t.folha)
	if t.nome == "Tundra de Gelo Azul":
		for i in 3:
			var cone := MeshInstance3D.new(); var cm := CylinderMesh.new()
			cm.top_radius = 0.12; cm.bottom_radius = 2.3-i*0.55; cm.height = 2.8; cm.radial_segments = 14
			cone.mesh = cm; cone.material_override = folha_mat; cone.position.y = 4.4+i*1.55
			arv.add_child(cone)
	elif t.nome == "Terras de Obsidiana":
		esfera(arv, Vector3(0,5.6,0), 1.7, material_cor(Color(0.16,0.13,0.16)), Vector3(1.25,0.8,1.25))
	else:
		esfera(arv, Vector3(0,5.9,0), 2.45, folha_mat, Vector3(1.15,0.92,1.15))
		esfera(arv, Vector3(1.35,5.0,0.5), 1.65, folha_mat)
		esfera(arv, Vector3(-1.3,5.2,-0.4), 1.55, folha_mat)
	colisao_caixa(arv, Vector3(0,2.2,0), Vector3(1.0,4.4,1.0))

func _criar_barril(pai: Node, pos: Vector3) -> RigidBody3D:
	var rb := RigidBody3D.new(); rb.position = pos; rb.mass = 8
	var cs := CollisionShape3D.new(); var sh := CylinderShape3D.new(); sh.radius = 0.55; sh.height = 1.25
	cs.shape = sh; rb.add_child(cs)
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
	# praça de pedra (opção C: pedra na cidade)
	var praca := cilindro(raiz, Vector3(0,0.18,0), 46, 0.36, material("paralelepipedo"))
	praca.scale.z = 0.82
	# fonte
	cilindro(raiz, Vector3(0,0.8,0), 5.2, 1.2, material("pedra"))
	cilindro(raiz, Vector3(0,1.45,0), 4.6, 0.25, material("agua",Color(0.6,0.85,1),0.15,0.25))
	cilindro(raiz, Vector3(0,3.2,0), 0.5, 4.2, material("pedra"))
	esfera(raiz, Vector3(0,5.6,0), 1.1, material_cor(cont.cor,0.8))
	var r := RandomNumberGenerator.new(); r.seed = int(c.pos.x) ^ int(c.pos.y)
	var qtd := 16 if c.capital else 9
	for i in qtd:
		var ang := TAU*float(i)/float(qtd) + r.randf_range(-0.12,0.12)
		var dist := r.randf_range(58,118) if c.capital else r.randf_range(48,88)
		_criar_casa(raiz, Vector3(cos(ang)*dist,0,sin(ang)*dist), cont, r, c.capital and i==0)
	if c.capital:
		_criar_castelo(raiz, Vector3(0,0,-150), cont)
	# bandeiras, lanternas, NPCs, forja
	for i in 6:
		var ang2 := TAU*float(i)/6.0
		var pos := Vector3(cos(ang2)*40,0,sin(ang2)*40)
		cilindro(raiz, pos+Vector3(0,4,0), 0.14, 8, material("madeira_escura"))
		var band := caixa(raiz, pos+Vector3(1.5,7.2,0), Vector3(3,1.7,0.08), material_cor(cont.cor,0.25))
		band.set_meta("bandeira", true)
		var luz := OmniLight3D.new(); luz.light_color = Color(1,0.78,0.45); luz.light_energy = 0.9; luz.omni_range = 16
		luz.position = pos+Vector3(0,5.6,0); raiz.add_child(luz)
		esfera(raiz, pos+Vector3(0,5.6,0), 0.42, material_cor(Color(1,0.8,0.45),2.2))
	_criar_npc(raiz, Vector3(10,0,8), cont.rainha if c.capital else "Guarda da Vila", cont.cor)
	_criar_npc(raiz, Vector3(-12,0,10), "Ferreiro(a) — Forja [F]", Color(1,0.6,0.25))
	_criar_npc(raiz, Vector3(16,0,-10), "Mercador(a)", Color(0.5,0.9,0.6))
	_criar_npc(raiz, Vector3(-18,0,-8), "Curandeiro(a)", Color(0.6,0.85,1))
	var rotulo := Label3D.new(); rotulo.text = c.nome; rotulo.font_size = 96
	rotulo.position = Vector3(0,24,0); rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.modulate = Color(1,0.92,0.7); rotulo.outline_size = 14
	raiz.add_child(rotulo)
	return raiz

func _criar_casa(raiz: Node3D, pos: Vector3, cont: Dictionary, r: RandomNumberGenerator, grande := false) -> void:
	var casa := Node3D.new(); casa.position = pos
	raiz.add_child(casa)
	if pos.length() > 1.0: casa.look_at(raiz.global_position + Vector3(0,pos.y,0), Vector3.UP)
	var larg := r.randf_range(11,16) * (1.5 if grande else 1.0)
	var alt := r.randf_range(7,11) * (1.4 if grande else 1.0)
	var prof := r.randf_range(10,14)
	caixa(casa, Vector3(0,alt/2,0), Vector3(larg,alt,prof), material(cont.parede))
	var telhado := MeshInstance3D.new(); var prism := PrismMesh.new()
	prism.size = Vector3(larg+2.2, alt*0.62, prof+2.2)
	telhado.mesh = prism; telhado.material_override = material(cont.telhado)
	telhado.position.y = alt + alt*0.31; telhado.rotation.y = PI/2
	casa.add_child(telhado)
	caixa(casa, Vector3(0,2.1,prof/2+0.12), Vector3(2.2,4.2,0.24), material("madeira_escura"))
	for sx in [-1,1]:
		caixa(casa, Vector3(sx*larg*0.3,alt*0.58,prof/2+0.12), Vector3(1.7,2.0,0.2),
			material_cor(Color(1,0.82,0.45),1.8))
	caixa(casa, Vector3(larg*0.32,alt+2.2,-prof*0.2), Vector3(1.4,4.4,1.4), material(cont.parede))
	colisao_caixa(casa, Vector3(0,alt/2,0), Vector3(larg,alt,prof))

func _criar_castelo(raiz: Node3D, pos: Vector3, cont: Dictionary) -> void:
	var cast := Node3D.new(); cast.position = pos; raiz.add_child(cast)
	caixa(cast, Vector3(0,17,0), Vector3(52,34,34), material(cont.parede))
	for sx in [-1,1]:
		cilindro(cast, Vector3(sx*30,24,0), 8, 48, material(cont.parede))
		var cone := MeshInstance3D.new(); var cm := CylinderMesh.new()
		cm.top_radius = 0.2; cm.bottom_radius = 10; cm.height = 16; cm.radial_segments = 18
		cone.mesh = cm; cone.material_override = material(cont.telhado); cone.position = Vector3(sx*30,56,0)
		cast.add_child(cone)
	caixa(cast, Vector3(0,7,17.4), Vector3(9,14,0.6), material("madeira_escura"))
	for i in 7:
		caixa(cast, Vector3(-21+i*7,24,17.4), Vector3(2.6,4.4,0.4), material_cor(Color(1,0.82,0.45),2.0))
	colisao_caixa(cast, Vector3(0,17,0), Vector3(54,34,36))

func _criar_npc(pai: Node3D, pos: Vector3, nome: String, cor: Color) -> Node3D:
	var npc := Node3D.new(); npc.position = pos; pai.add_child(npc)
	caixa(npc, Vector3(0,1.35,0), Vector3(0.82,1.7,0.5), material_cor(cor.darkened(0.2)))
	esfera(npc, Vector3(0,2.55,0), 0.36, material_cor(Color(0.92,0.72,0.56)))
	caixa(npc, Vector3(-0.62,1.35,0), Vector3(0.28,1.5,0.32), material_cor(cor.darkened(0.35)))
	caixa(npc, Vector3(0.62,1.35,0), Vector3(0.28,1.5,0.32), material_cor(cor.darkened(0.35)))
	var rot := Label3D.new(); rot.text = nome; rot.font_size = 40; rot.position.y = 3.5
	rot.billboard = BaseMaterial3D.BILLBOARD_ENABLED; rot.outline_size = 8
	npc.add_child(rot)
	npc.set_meta("nome", nome)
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
	_criar_npc(raiz, Vector3(0,1.2,8), "Capitão do Porto [F]", Color(0.4,0.7,1))
	var rot := Label3D.new(); rot.text = p.nome; rot.font_size = 80; rot.position.y = 18
	rot.billboard = BaseMaterial3D.BILLBOARD_ENABLED; rot.outline_size = 12
	raiz.add_child(rot)
	return raiz

# ---------- interface ----------
func estilo(cor: Color, raio := 14, borda := Color(0.85,0.7,0.4,0.9)) -> StyleBoxFlat:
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
	b.add_theme_stylebox_override("normal", estilo(Color(0.08,0.16,0.28,0.92)))
	b.add_theme_stylebox_override("hover", estilo(Color(0.14,0.3,0.48,0.97)))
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
	var status := PanelContainer.new(); status.custom_minimum_size = Vector2(302,132); status.size = Vector2(302,132)
	status.add_theme_stylebox_override("panel", estilo(Color(0.04,0.1,0.18,0.82)))
	camada.add_child(status)
	var sv := VBoxContainer.new(); status.add_child(sv)
	ui["status_txt"] = rotulo(sv, "Paulo • Duelista Nv 2", 19, Color(1,0.9,0.6)); ui["status_txt"].autowrap_mode = TextServer.AUTOWRAP_OFF; ui["status_txt"].clip_text = true
	ui["hp_bar"] = ProgressBar.new(); ui["hp_bar"].custom_minimum_size = Vector2(272,20); sv.add_child(ui["hp_bar"])
	ui["xp_bar"] = ProgressBar.new(); ui["xp_bar"].custom_minimum_size = Vector2(272,12); sv.add_child(ui["xp_bar"])
	ui["postura_bar"] = ProgressBar.new(); ui["postura_bar"].custom_minimum_size = Vector2(272,14); sv.add_child(ui["postura_bar"])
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
		var b := botao(camada, str(i+1), 16); b.clip_text = true; b.custom_minimum_size = Vector2(74,74); b.size = Vector2(74,74)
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
	rotulo(ini, "MMORPG instalável • 3 continentes • 3 reinos • mundo 20550×20550\nSem montarias: a pé, barcos, dirigível e portais.", 22)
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
	for i in 4:
		var b: Button = ui["botoes_skill"][i]
		var s: Dictionary = CLASSES[classe_atual].skills[i]
		b.text = s.n.split(" ")[0] + ("\n" + str(ceil(cooldowns[i])) if cooldowns[i] > 0 else "")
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
	_atualizar_inimigos(delta)
	_atualizar_projeteis(delta)
	_atualizar_drops(delta)
	# nuvens e barcos/bandeiras
	if nuvens:
		for n in nuvens.get_children():
			n.position.x += n.get_meta("vel")*delta
			if n.position.x > player.global_position.x + 2800: n.position.x -= 5600
			if n.position.z > player.global_position.z + 2800: n.position.z -= 5600
			if n.position.z < player.global_position.z - 2800: n.position.z += 5600
	if oceano and tex.has("agua"):
		oceano.material_override.uv1_offset.x += delta*0.004*agua_vel
		oceano.material_override.uv1_offset.y += delta*0.0025*agua_vel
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
	if dir.length() > 0.1:
		var alvo_yaw := atan2(dir.x, dir.z)
		corpo.rotation.y = lerp_angle(corpo.rotation.y, alvo_yaw, delta*12)
		corpo.position.y = absf(sin(tempo*11))*0.14
		braco_dir.rotation.x = sin(tempo*11)*0.45
	else:
		corpo.position.y = sin(tempo*2.2)*0.04
	# segurança: nunca cai do mundo
	if player.global_position.y < -30:
		_teleportar(Vector3(-4200,0,940))

func _atualizar_camera(delta: float) -> void:
	if player == null: return
	var alvo := player.global_position + Vector3(0,3.2,0)
	camera_rig.global_position = camera_rig.global_position.lerp(alvo, clampf(delta*9,0,1)) if camera_rig.global_position.length() > 0.1 else alvo
	var desloc := Vector3(sin(cam_yaw)*cos(cam_pitch), -sin(cam_pitch), cos(cam_yaw)*cos(cam_pitch)) * cam_dist
	camera.global_position = alvo + desloc
	camera.look_at(alvo, Vector3.UP)

func _input(event: InputEvent) -> void:
	if editando_hud:
		_input_editor_hud(event)
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed: cam_dist = clampf(cam_dist-2.5, 10, 60)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed: cam_dist = clampf(cam_dist+2.5, 10, 60)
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
	var dano: float = s.dano * _mult_arma() * (1.0 + minf(combo,60)*0.006)
	if s.tipo == "linha":
		_lancar_projetil(dir, dano, cor, s.alc)
	elif s.tipo == "cone":
		_efeito(player.global_position+dir*5+Vector3(0,1.6,0), cor, 70, 13)
		for e in inimigos.duplicate():
			if is_instance_valid(e):
				var delta: Vector3 = e.global_position-player.global_position
				if delta.length() < s.alc and dir.dot(delta.normalized()) > 0.45:
					_danificar(e, dano, dir*14); _registrar_hit("skill"+str(idx))
	else:
		_efeito(pos_alvo+Vector3(0,1.2,0), cor, 90, 15)
		_anel(pos_alvo, cor, 7.5)
		for e in inimigos.duplicate():
			if is_instance_valid(e) and e.global_position.distance_to(pos_alvo) < 8.5:
				_danificar(e, dano, (e.global_position-pos_alvo).normalized()*12); _registrar_hit("skill"+str(idx))
	_atualizar_hud()

func _usar_ex() -> void:
	if ex_carga < 100: 
		_banner("EX em " + str(int(ex_carga)) + "% — faça combos para carregar!")
		return
	ex_carga = 0
	var cor: Color = CLASSES[classe_atual].cor2
	_efeito(player.global_position+Vector3(0,2,0), cor, 160, 22)
	_anel(player.global_position, cor, 15)
	for e in inimigos.duplicate():
		if is_instance_valid(e) and player.global_position.distance_to(e.global_position) < 17:
			_danificar(e, 95.0*_mult_arma(), (e.global_position-player.global_position).normalized()*20)
			_registrar_hit("ex")
	_banner("✦ EX — " + classe_atual + " ✦")

func _animar_ataque() -> void:
	var tw := create_tween()
	braco_dir.rotation.x = -2.4
	tw.tween_property(braco_dir, "rotation:x", 0.7, 0.16)
	tw.tween_property(braco_dir, "rotation:x", 0.0, 0.22)

func _mult_arma() -> float:
	if arma_equipada.is_empty(): return 1.0
	return float(arma_equipada.get("dano",20.0))/20.0

func _lancar_projetil(dir: Vector3, dano: float, cor: Color, alc: float) -> void:
	var p := MeshInstance3D.new()
	var s := SphereMesh.new(); s.radius = 0.42; s.height = 0.84; p.mesh = s
	p.material_override = material_cor(cor, 2.6)
	add_child(p)
	p.global_position = player.global_position + Vector3(0,2.1,0) + dir*1.4
	var luz := OmniLight3D.new(); luz.light_color = cor; luz.light_energy = 1.6; luz.omni_range = 11
	p.add_child(luz)
	projeteis.append({"node":p,"vel":dir*46+Vector3(0,4.5,0),"dano":dano,"vida":alc/42.0,"cor":cor})

func _atualizar_projeteis(delta: float) -> void:
	for pr in projeteis.duplicate():
		var n: MeshInstance3D = pr.node
		pr.vel.y -= 13.0*delta # gravidade do projétil
		n.global_position += pr.vel*delta
		pr.vida -= delta
		if int(tempo*30) % 2 == 0: _efeito(n.global_position, pr.cor, 2, 2.2, 0.35)
		var bateu := false
		for e in inimigos.duplicate():
			if is_instance_valid(e) and n.global_position.distance_to(e.global_position+Vector3(0,1.4,0)) < 2.1:
				_danificar(e, pr.dano, pr.vel.normalized()*11); _registrar_hit("projetil"); bateu = true; break
		if bateu or pr.vida <= 0 or n.global_position.y < altura_em(n.global_position.x,n.global_position.z):
			_efeito(n.global_position, pr.cor, 24, 7)
			n.queue_free(); projeteis.erase(pr)

func _efeito(pos: Vector3, cor: Color, qtd: int, vel: float, vida := 0.75) -> void:
	var p := GPUParticles3D.new()
	p.amount = maxi(1,int(qtd * [0.25,0.6,1.0,1.45][int(gfx.particulas)])); p.lifetime = vida; p.one_shot = true; p.explosiveness = 0.92
	var ppm := ParticleProcessMaterial.new()
	ppm.direction = Vector3(0,1,0); ppm.spread = 180
	ppm.initial_velocity_min = vel*0.45; ppm.initial_velocity_max = vel
	ppm.gravity = Vector3(0,-9,0); ppm.scale_min = 0.06; ppm.scale_max = 0.2
	ppm.color = cor
	p.process_material = ppm
	var quad := QuadMesh.new(); quad.size = Vector2(0.32,0.32)
	quad.material = material_cor(cor, 1.8, 0.9)
	p.draw_pass_1 = quad
	add_child(p); p.global_position = pos; p.emitting = true
	efeitos.append({"node":p,"vida":vida+0.25})

func _anel(pos: Vector3, cor: Color, raio: float) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new(); tm.inner_radius = raio*0.86; tm.outer_radius = raio
	mi.mesh = tm; mi.material_override = material_cor(cor,1.6,0.75)
	add_child(mi); mi.global_position = pos+Vector3(0,0.35,0); mi.rotation.x = PI/2
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(mi,"scale",Vector3(1.7,1.7,1.7),0.55)
	tw.tween_property(mi,"transparency",1.0,0.55)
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
		e.position.y += absf(sin(tempo*7+float(e.get_meta("semente"))))*0.008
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
	var cor: Color = t.cor.darkened(0.18)
	var esc := 2.25 if chefe else (1.65 if elite else 1.0)
	esfera(e, Vector3(0,1.25*esc,0), 0.95*esc, material_cor(cor), Vector3(1.15,0.9,1.35))
	esfera(e, Vector3(0,1.95*esc,0.85*esc), 0.55*esc, material_cor(cor.lightened(0.12)))
	esfera(e, Vector3(-0.22*esc,2.05*esc,1.32*esc), 0.11, material_cor(Color(1,0.25,0.2),2.2))
	esfera(e, Vector3(0.22*esc,2.05*esc,1.32*esc), 0.11, material_cor(Color(1,0.25,0.2),2.2))
	for sx in [-1,1]:
		caixa(e, Vector3(sx*0.55*esc,0.45*esc,0.55*esc), Vector3(0.34,0.9,0.34)*esc, material_cor(cor.darkened(0.3)))
		caixa(e, Vector3(sx*0.55*esc,0.45*esc,-0.6*esc), Vector3(0.34,0.9,0.34)*esc, material_cor(cor.darkened(0.3)))
		var chifre := cilindro(e, Vector3(sx*0.42*esc,2.55*esc,0.7*esc), 0.1, 0.85*esc, material_cor(Color(0.92,0.88,0.78)))
		chifre.rotation.z = sx*0.55
	var rot := Label3D.new()
	rot.text = ("👑 CHEFE " if chefe else ("★ " if elite else "")) + nomes.get(t.nome,"Monstro") + "  Nv " + str(nivel_min+rng.randi_range(0,8))
	rot.font_size = 38; rot.position.y = 3.5*esc; rot.billboard = BaseMaterial3D.BILLBOARD_ENABLED; rot.outline_size = 8
	e.add_child(rot)
	e.set_meta("nome", rot.text); e.set_meta("hp", hp_e); e.set_meta("hp_max", hp_e)
	e.set_meta("dano", 6.0+nivel_min*0.55); e.set_meta("velocidade", rng.randf_range(4.2,6.4))
	e.set_meta("vel", Vector3.ZERO); e.set_meta("ataque_cd", 0.0); e.set_meta("elite", elite)
	e.set_meta("semente", rng.randf()*10)
	e.set_meta("postura", 0.0); e.set_meta("postura_max", (260.0 if chefe else (150.0 if elite else 85.0)) + nivel_min*2.0)
	e.set_meta("quebrado", false); e.set_meta("quebrado_tempo", 0.0); e.set_meta("sem_apanhar", 0.0)
	e.set_meta("alerta", false); e.set_meta("preparando", 0.0); e.set_meta("ataque_tipo", "normal")
	e.set_meta("chefe", chefe); e.set_meta("fases", 3 if chefe else 1)
	var perigo := Label3D.new(); perigo.text = "⚠ PERIGO"; perigo.font_size = 64
	perigo.position.y = 4.6*esc; perigo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	perigo.modulate = Color(1,0.25,0.2); perigo.outline_size = 12; perigo.visible = false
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
	var l := Label3D.new(); l.text = texto; l.font_size = 54; l.modulate = cor
	l.outline_size = 10; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(l); l.global_position = pos
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(l,"position:y",pos.y+2.4,0.85)
	tw.tween_property(l,"modulate:a",0.0,0.85)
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
	var feixe := cilindro(rb, Vector3(0,4.2,0), 0.3, 8.4, material_cor(cor,0.9,0.34))
	feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	sol.light_energy = [0.95,1.15,1.3,1.45][int(gfx.iluminacao)]
	# ambiente: bloom, brilho, reflexos, névoa/visão
	if ambiente and ambiente.environment:
		var env: Environment = ambiente.environment
		env.glow_enabled = bool(gfx.bloom)
		env.glow_intensity = [0.15,0.35,0.55,0.8][int(gfx.iluminacao)]
		env.adjustment_enabled = true
		env.adjustment_brightness = float(gfx.brilho)
		env.adjustment_contrast = 1.02
		env.adjustment_saturation = 1.08
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if int(gfx.reflexos) > 0 else Environment.REFLECTION_SOURCE_DISABLED
		env.ambient_light_energy = [0.5,0.75,0.95,1.1][int(gfx.iluminacao)]
		env.fog_density = [0.0011,0.00055,0.00032,0.00018][int(gfx.visao)] * (1.9 if bool(gfx.dof) else 1.0)
	if camera:
		camera.far = [900.0,1600.0,2600.0,4200.0][int(gfx.visao)]
		var attrs := CameraAttributesPractical.new()
		attrs.dof_blur_far_enabled = bool(gfx.dof)
		attrs.dof_blur_far_distance = 90.0
		attrs.dof_blur_amount = 0.08
		camera.attributes = attrs
	# água e reflexos
	agua_vel = [0.35,0.8,1.25,1.8][int(gfx.agua)]
	if oceano and oceano.material_override:
		var om: StandardMaterial3D = oceano.material_override
		om.roughness = [0.65,0.35,0.18,0.07][int(gfx.agua)]
		om.metallic = [0.0,0.15,0.35,0.6][int(gfx.reflexos)]
		om.albedo_color.a = [0.94,0.88,0.82,0.76][int(gfx.agua)]
	# texturas / anisotrópico nos materiais já criados
	var filtro: BaseMaterial3D.TextureFilter = [BaseMaterial3D.TEXTURE_FILTER_LINEAR,BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC,BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC][int(gfx.anisotropico)]
	for chave in mat_cache:
		var m: StandardMaterial3D = mat_cache[chave]
		m.texture_filter = filtro
		m.uv1_scale = Vector3.ONE * [1.6,3.0,4.6,6.5][int(gfx.texturas)]
		m.metallic = [0.0,0.04,0.1,0.18][int(gfx.reflexos)]
	# nuvens: quantidade visível e opacidade
	if nuvens:
		var frac: float = [0.0,0.45,0.8,1.0][int(gfx.nuvens)]
		var total: int = nuvens.get_child_count()
		for i in total:
			nuvens.get_child(i).visible = float(i) < float(total)*frac
	# chuva/partículas ambientes
	if chuva: chuva.amount = [220,520,900,1400][int(gfx.particulas)]
	chunk_atual = Vector2i(99999,99999)
	_atualizar_chunks(true)

func _atualizar_sol_clima(delta: float) -> void:
	var ang := dia*TAU - PI/2
	sol.rotation_degrees = Vector3(rad_to_deg(ang)*0.72, -35, 0)
	var altura_sol := sin(dia*TAU)
	sol.light_energy = clampf(0.22 + altura_sol*1.15, 0.12, 1.35)
	sol.light_color = Color(1,0.72,0.48).lerp(Color(1,0.97,0.9), clampf(altura_sol+0.25,0,1))
	if ambiente and ambiente.environment and ambiente.environment.sky:
		var sm: ProceduralSkyMaterial = ambiente.environment.sky.sky_material
		var noite := clampf(0.5-altura_sol,0,1)
		sm.sky_top_color = Color(0.18,0.42,0.78).lerp(Color(0.02,0.05,0.16), noite)
		sm.sky_horizon_color = Color(0.75,0.85,0.95).lerp(Color(0.85,0.45,0.3), clampf(1-absf(altura_sol),0,1)*0.75)
	if player == null: return
	var t := territorio_em(Vector2(player.global_position.x,player.global_position.z))
	var clima: String = t.clima
	chuva.emitting = jogando and clima in ["tempestade","neve","cinzas","folhas"]
	if chuva.emitting:
		var ppm: ParticleProcessMaterial = chuva.process_material
		match clima:
			"neve": ppm.initial_velocity_min = 7; ppm.initial_velocity_max = 12; ppm.color = Color(1,1,1,0.9)
			"cinzas": ppm.initial_velocity_min = 5; ppm.initial_velocity_max = 9; ppm.color = Color(0.45,0.4,0.4,0.8)
			"folhas": ppm.initial_velocity_min = 3; ppm.initial_velocity_max = 6; ppm.color = Color(1,0.62,0.2,0.95)
			_: ppm.initial_velocity_min = 34; ppm.initial_velocity_max = 48; ppm.color = Color(0.75,0.88,1,0.75)
	# cor das nuvens por clima/horário
	if nuvens:
		var cor_nuvem := Color(1,1,1,0.52)
		match clima:
			"tempestade": cor_nuvem = Color(0.32,0.36,0.44,0.78)
			"cinzas": cor_nuvem = Color(0.42,0.36,0.34,0.72)
			"poeira": cor_nuvem = Color(0.92,0.78,0.55,0.5)
			"neve": cor_nuvem = Color(0.9,0.94,1,0.66)
		if altura_sol < 0.18: cor_nuvem = cor_nuvem.lerp(Color(1,0.55,0.38,0.62), 0.55)
		for n in nuvens.get_children():
			n.visible = qualidade > 0 or n.get_index() % 3 == 0
			(n.material_override as StandardMaterial3D).albedo_color = cor_nuvem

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
	if falhas.is_empty():
		print("AETHERIA_SELFTEST_PASS")
	else:
		push_error("AETHERIA_SELFTEST_FAIL: " + ", ".join(falhas))
		print("AETHERIA_SELFTEST_FAIL: " + ", ".join(falhas))
	get_tree().quit(0 if falhas.is_empty() else 1)

func _preparar_screenshot() -> void:
	jogando = true
	fechar_paineis()
	qualidade = 2
	match screenshot_modo:
		"capital":
			_teleportar(Vector3(-4200,0,1010), true); cam_yaw = 0.25; cam_pitch = -0.42; cam_dist = 21
		"combate":
			_teleportar(Vector3(-6000,0,2700), true); cam_yaw = 0.7; cam_pitch = -0.5; cam_dist = 16
			for i in 5: _spawn_inimigo()
			postura = 42; combo = 48; combo_variedade = {"a":true,"b":true,"c":true}; _atualizar_combo_ui()
			_efeito(player.global_position+Vector3(3,2,3), Color(0.72,0.4,1), 90, 14)
			_criar_drop(player.global_position+Vector3(4,0,2), _gerar_arma("Duelista", true))
			if inimigos.size() > 0:
				var e0: Node3D = inimigos[0]
				e0.global_position = player.global_position + Vector3(4.5,0,3.5)
				e0.set_meta("postura", float(e0.get_meta("postura_max"))*0.86)
				e0.set_meta("alerta", true)
				alvo_atual = e0
			_efeito(player.global_position+Vector3(1.6,2.2,1.2), Color(1,0.9,0.45), 90, 15)
			_texto_flutuante(player.global_position+Vector3(0,4.2,0), "DEFLEXÃO PERFEITA!", Color(1,0.85,0.35))
			_banner("⚔ Deflexão perfeita — postura do inimigo quase quebrada!")
		"norte":
			_teleportar(Vector3(200,0,-5050), true); cam_yaw = -0.3; cam_pitch = -0.4; cam_dist = 23; dia = 0.44
		"deserto":
			_teleportar(Vector3(5200,0,2850), true); cam_yaw = 2.6; cam_pitch = -0.42; cam_dist = 22; dia = 0.42
		"graficos":
			_teleportar(Vector3(-4200,0,1010), true)
			_abrir_painel("config")
		"hud":
			_teleportar(Vector3(-4200,0,1010), true); cam_yaw = 0.25; cam_pitch = -0.42
			_entrar_editor_hud()
	_aplicar_qualidade()
	aplicar_layout_hud()
	await get_tree().create_timer(2.2).timeout
	_atualizar_chunks(true)
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var caminho := "user://screenshot_" + screenshot_modo + ".png"
	img.save_png(caminho)
	print("AETHERIA_SCREENSHOT " + ProjectSettings.globalize_path(caminho))
	get_tree().quit()

# ---------- combate de postura / deflexão / perigo / gancho / furtivo ----------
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
	_efeito(e.global_position+Vector3(0,2,0), Color(1,0.3,0.25), 130, 16)
	_anel(e.global_position, Color(1,0.35,0.3), 6.5)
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
		_efeito(e.global_position+Vector3(0,2.4,0), Color(1,0.4,0.3), 80, 12)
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
			_efeito(player.global_position+Vector3(0,2,0), Color(1,0.9,0.45), 85, 15)
			_texto_flutuante(player.global_position+Vector3(0,3.8,0), "DEFLEXÃO PERFEITA!", Color(1,0.85,0.35))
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
