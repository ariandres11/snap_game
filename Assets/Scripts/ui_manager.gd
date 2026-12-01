extends Control

signal angulo_slider_cambiado(angulo_rad: float)


func _ready() -> void:
	$VSlider.editable = false


func _process(delta: float) -> void:
	pass


func _on_puzzle_completado() -> void:
	$PanelGanaste.show()


func _on_v_slider_value_changed(value: float) -> void:
	angulo_slider_cambiado.emit(deg_to_rad(value))

func actualizar_slider_desde_pieza(pieza: CharacterBody3D) -> void:
	if is_instance_valid(pieza):
		$VSlider.editable = true
		$VSlider.set_value_no_signal(rad_to_deg(pieza.rotation.z))
	else:
		$VSlider.editable = false
		$VSlider.set_value_no_signal(0.0)
