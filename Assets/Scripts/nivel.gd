extends Node3D

func _ready() -> void:
	$JuegoUI.angulo_slider_cambiado.connect($DragManager.rotar_seleccionada_a)
	$DragManager.pieza_seleccionada_cambiada.connect($JuegoUI.actualizar_slider_desde_pieza)

func _process(delta: float) -> void:
	pass
