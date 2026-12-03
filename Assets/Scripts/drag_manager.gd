extends Node

signal arrastre_finalizado(pieza: CharacterBody3D)
signal pieza_seleccionada_cambiada(pieza: CharacterBody3D)

@onready var camara: Camera3D = get_viewport().get_camera_3d()
# La diferencia entre arrastrando y seleccionada es que 
# seleccionada permanece por más de que no se esté arrastrando la pieza
var arrastrando: CharacterBody3D = null
var arrastrando_offset: Vector3
var seleccionada: CharacterBody3D = null:
	set(nueva_pieza):
		if seleccionada == nueva_pieza:
			return
		_aplicar_highlight(seleccionada, false)
		seleccionada = nueva_pieza
		if is_instance_valid(seleccionada):
			_aplicar_highlight(seleccionada, true, Paleta.HIGHLIGHT_SELECCION)
		pieza_seleccionada_cambiada.emit(seleccionada)
		
		
func _snap_check() -> void:
	for rc: RayCast3D in arrastrando.get_node("rcs").get_children():
		if rc.is_colliding():
			var punto := rc.get_collision_point() - rc.global_position
			if not arrastrando.test_move(arrastrando.global_transform, punto):
				arrastrando.get_node("modelo").position = punto
				return
	arrastrando.get_node("modelo").position = Vector3.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and arrastrando:
		var m := camara.project_position(event.position, 0) - arrastrando_offset - arrastrando.global_position
		m.z = 0
		arrastrando.move_and_collide(m)
	
		_snap_check()
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var mouse : Vector2 = event.position
			var query := PhysicsRayQueryParameters3D.create(
				camara.project_ray_origin(mouse),
				camara.project_ray_origin(mouse) + camara.project_ray_normal(mouse) * 1000.0
			)
			var res := camara.get_world_3d().direct_space_state.intersect_ray(query)
			
			if res and res.collider is CharacterBody3D:
				arrastrando = res.collider
				seleccionada = res.collider
				arrastrando_offset = res.position - arrastrando.global_position
				
		elif arrastrando:
			var modelo = arrastrando.get_node_or_null("modelo")
			if modelo:
				arrastrando.global_position = modelo.global_position
				modelo.position = Vector3.ZERO
			
			arrastre_finalizado.emit(arrastrando)
			arrastrando = null
			
func rotar_pieza_sobre_su_centro(pieza: CharacterBody3D, delta_rad: float) -> void:
	var meshes := pieza.find_children("*", "MeshInstance3D", true, false)
	if meshes.is_empty():
		pieza.rotate_z(delta_rad)
		return
	
	var mesh := meshes[0] as MeshInstance3D
	var centro_local := mesh.get_aabb().get_center()
	var centro_global_antes := mesh.to_global(centro_local)
	
	pieza.rotate_z(delta_rad)
	
	var centro_global_despues := mesh.to_global(centro_local)
	pieza.global_position += (centro_global_antes - centro_global_despues)

func rotar_seleccionada_a(angulo_rad: float) -> void:
	if not is_instance_valid(seleccionada):
		return
	var delta_angulo := angle_difference(seleccionada.rotation.z, angulo_rad)
	if not rotar_y_colisionar(seleccionada, delta_angulo):
		# Si chocó, devuelve el slider al ángulo en el que quedó frenada la pieza
		pieza_seleccionada_cambiada.emit(seleccionada)

func rotar_y_colisionar(pieza: CharacterBody3D, delta_rad: float) -> bool:
	var transform_anterior := pieza.global_transform
	rotar_pieza_sobre_su_centro(pieza, delta_rad)
	
	if pieza.test_move(pieza.global_transform, Vector3.ZERO, null, 0.0):
		pieza.global_transform = transform_anterior
		return false
	
	return true
	
func _aplicar_highlight(pieza: CharacterBody3D, aplicar: bool, color: Color = Paleta.HIGHLIGHT_SELECCION) -> void:
	if not is_instance_valid(pieza):
		return
	var meshes := pieza.find_children("*", "MeshInstance3D", true, false)
	if meshes.is_empty():
		return
	var mesh := meshes[0] as MeshInstance3D
	
	var mat := mesh.get_active_material(0) as StandardMaterial3D
	if not mat:
		mat = StandardMaterial3D.new()
		mesh.set_surface_override_material(0, mat)
	elif mesh.get_surface_override_material(0) == null:
		mat = mat.duplicate() as StandardMaterial3D
		mesh.set_surface_override_material(0, mat)
	
	if not pieza.has_meta("color_original"):
		pieza.set_meta("color_original", mat.albedo_color)
	
	var color_base: Color = pieza.get_meta("color_original")
	mat.albedo_color = color_base * color if aplicar else color_base
	
func iluminar_victoria(piezas: Array[CharacterBody3D]) -> void:
	for pieza in piezas:
		_aplicar_highlight(pieza, true, Paleta.HIGHLIGHT_VICTORIA)
	
