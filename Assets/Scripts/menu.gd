extends Control


func _ready() -> void:
	pass


func _process(delta: float) -> void:
	pass


func _on_boton_jugar_button_down() -> void:
	get_tree().change_scene_to_file("res://Scenes/ui_niveles.tscn")
