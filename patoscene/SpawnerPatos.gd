extends Node
#ESTE era para que aparecieran al azar, pero no se si sea util a fin de cuentas, creo que complicaria
#el código y podrían haber errores
@export var pato_estatico_scene: PackedScene
#@export var pato_perseguidor_scene: PackedScene
@export var pelotita_scene: PackedScene

var posiciones_posibles = [
	200,340,480
]

var pato_estatico: Node2D

func _ready():
	if pato_estatico_scene:
		pato_estatico = pato_estatico_scene.instantiate()
		add_child(pato_estatico)
		pato_estatico.lane_positions = posiciones_posibles
		pato_estatico.pelotita_scene = pelotita_scene
