extends Control
var jogo: Node = null

func _ready() -> void:
	custom_minimum_size = Vector2(190, 150)
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true

func _process(_d: float) -> void:
	queue_redraw()

func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, Color(0.04, 0.12, 0.22, 0.82))
	draw_rect(rect, Color(0.85, 0.7, 0.4, 0.95), false, 3.0)
	if jogo == null or jogo.player == null: return
	var centro_mundo := Vector2(jogo.player.global_position.x, jogo.player.global_position.z)
	var escala := size.x / 12500.0
	for c in jogo.CONTINENTES:
		var p: Vector2 = size / 2 + (c.centro - centro_mundo) * escala
		draw_circle(p, c.raio * escala, Color(0.25, 0.55, 0.32, 0.85))
	for t in jogo.TERRITORIOS:
		var p2: Vector2 = size / 2 + (t.centro - centro_mundo) * escala
		if rect.has_point(p2): draw_circle(p2, 5, t.cor)
	for c2 in jogo.CIDADES:
		var p3: Vector2 = size / 2 + (c2.pos - centro_mundo) * escala
		if rect.has_point(p3): draw_circle(p3, 4, Color(1, 0.85, 0.35))
	for e in jogo.inimigos:
		if is_instance_valid(e):
			var pe: Vector2 = size / 2 + (Vector2(e.global_position.x, e.global_position.z) - centro_mundo) * escala
			if rect.has_point(pe): draw_circle(pe, 3, Color(1, 0.3, 0.25))
	draw_circle(size / 2, 6, Color.WHITE)
	draw_arc(size / 2, 9, 0, TAU, 24, Color(0.4, 0.8, 1), 2.0)
	var t_atual: Dictionary = jogo.territorio_em(centro_mundo)
	draw_string(get_theme_default_font(), Vector2(8, 20), t_atual.nome, HORIZONTAL_ALIGNMENT_LEFT, size.x - 16, 15, Color.WHITE)
