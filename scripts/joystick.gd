extends Control
signal mudou(vetor)
var vetor := Vector2.ZERO
var ativo := false
var centro := Vector2(90, 90)
var raio := 78.0

func _ready() -> void:
	custom_minimum_size = Vector2(180, 180)
	mouse_filter = MOUSE_FILTER_STOP

func _draw() -> void:
	draw_circle(centro, raio, Color(0.05, 0.1, 0.18, 0.42))
	draw_arc(centro, raio, 0, TAU, 48, Color(0.75, 0.85, 1, 0.75), 3.0)
	draw_circle(centro + vetor * raio * 0.62, 34, Color(0.85, 0.9, 1, 0.72))
	draw_arc(centro + vetor * raio * 0.62, 34, 0, TAU, 40, Color.WHITE, 2.0)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		ativo = event.pressed
		if ativo: _atualizar(event.position)
		else: vetor = Vector2.ZERO; mudou.emit(vetor); queue_redraw()
		accept_event()
	elif event is InputEventScreenDrag and ativo:
		_atualizar(event.position); accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		ativo = event.pressed
		if ativo: _atualizar(event.position)
		else: vetor = Vector2.ZERO; mudou.emit(vetor); queue_redraw()
		accept_event()
	elif event is InputEventMouseMotion and ativo:
		_atualizar(event.position); accept_event()

func _atualizar(pos: Vector2) -> void:
	var d := pos - centro
	if d.length() > raio: d = d.normalized() * raio
	vetor = d / raio
	if vetor.length() < 0.12: vetor = Vector2.ZERO
	mudou.emit(vetor)
	queue_redraw()
