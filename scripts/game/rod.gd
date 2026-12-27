extends Node2D
# Rod.gd — Cuerda + Carnada (Godot 4.x)
@onready var otter: CharacterBody2D = $".."

signal movement_finished(level: int)

@export var level_lengths := PackedFloat32Array([0.0, 250.0, 340.0,470.0]) # largos por nivel (px)
@export var move_time := 0.25


@onready var origin: Marker2D = $Origin
@onready var line: Line2D = $Line
@onready var bait: Node2D = $Bait
@onready var hud: Control = get_tree().current_scene.get_node_or_null("UILayer/HUD")
var fish_hooked: Area2D = null
var dorado_en:= false
var level := 0            # 0 = retraída, 1 = media, 2 = profunda
var rope_len := 0.0
var tween: Tween
var fish_caught_count: int = 0 # pa contar los peces capturados

func _ready() -> void:
	# Asegurar que la cuerda se vea siempre por encima del escenario
	line.width = max(6.0, line.width)
	line.antialiased = false
	if line.default_color == Color(1,1,1,1): # si está blanco puro y tu fondo es claro, ponlo oscuro
		line.default_color = Color8(40, 25, 10)
	line.z_as_relative = false
	line.z_index = 90
	bait.z_as_relative = false
	bait.z_index = 91
	
	rope_len = level_lengths[0]
	_redraw()
	set_process(false)

func _process(_dt: float) -> void:
	_redraw()

func _redraw() -> void:
	var start := origin.global_position
	var end := start + Vector2(0, rope_len)

	line.clear_points()
	line.add_point(to_local(start))
	line.add_point(to_local(end))

	bait.global_position = end

func lower_one_level() -> void:
	if level < level_lengths.size() - 1:
		if level == 0:
			SfxControler.splash()
		_set_level(level + 1)
		SfxControler.canas()


func raise_one_level() -> void:
	if level > 0:
		_set_level(level - 1)
		SfxControler.canas()

func _set_level(new_level: int) -> void:
	level = clamp(new_level, 0, level_lengths.size() - 1)
	var target := level_lengths[level]
	if tween and tween.is_running():
		tween.kill()
	set_process(true)
	tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "rope_len", target, move_time)
	tween.finished.connect(func():
		_redraw()
		set_process(false)
		emit_signal("movement_finished", level)
	)

func is_moving() -> bool:
	return tween != null and tween.is_running()

func is_retracted() -> bool:
	return level == 0 and not is_moving()

func notify_fish_caught() -> void:
	var cantidad:= 0
	if(dorado_en):
		cantidad = 10
		if(otter.vida < 3):
			otter.take_life()
		SfxControler.pezcardorado()
	else:
		cantidad = 1
		SfxControler.pezcar()
	
	fish_caught_count += cantidad
	if hud and hud.has_method("set_fish_count"):
		hud.set_fish_count(fish_caught_count)
	ScoreManager.score += cantidad
	
	
	
