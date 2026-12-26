extends Node3D

const TRUCK_MAX_SPEED := 22.0
const CAR_MAX_SPEED := 34.0
var truck: CharacterBody3D
var car: CharacterBody3D
var trailer: CharacterBody3D
var active_vehicle: CharacterBody3D
var camera: Camera3D
var camera_mode := 2
var money := 2500
var cargo_loaded := false
var event_label: Label
var speed_label: Label
var status_label: Label
var money_label: Label
var truck_wheels: Array[MeshInstance3D] = []
var car_wheels: Array[MeshInstance3D] = []
var trailer_wheels: Array[MeshInstance3D] = []
var truck_animator: AnimationPlayer
var car_animator: AnimationPlayer
var trailer_animator: AnimationPlayer
var truck_wheel_nodes: Array[Node3D] = []
var car_wheel_nodes: Array[Node3D] = []

func _ready() -> void:
	_build_environment()
	_build_map()
	truck = _make_vehicle("Truck", Vector3(0, 0.12, -5), true, Color(0.72, 0.16, 0.12))
	car = _make_vehicle("Panamera", Vector3(22, 0.12, -5), false, Color(0.10, 0.22, 0.38))
	car.visible = false
	(car.get_node("VehicleCollision") as CollisionShape3D).disabled = true
	trailer = _make_trailer()
	active_vehicle = truck
	_build_camera()
	_build_hud()
	_update_hud()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_TAB:
				_switch_vehicle()
				get_viewport().set_input_as_handled()
			KEY_1: _set_camera(1)
			KEY_2: _set_camera(2)
			KEY_3: _set_camera(3)
	if event.is_action_pressed("interact"):
		_interact()
		get_viewport().set_input_as_handled()

func _physics_process(delta: float) -> void:
	_drive(truck, delta, TRUCK_MAX_SPEED, 3.2, 1.65)
	_drive(car, delta, CAR_MAX_SPEED, 6.0, 2.45)
	_update_trailer(delta)
	_update_camera(delta)
	_update_hud()

func _drive(vehicle: CharacterBody3D, delta: float, max_speed: float, acceleration: float, steering: float) -> void:
	if vehicle != active_vehicle:
		vehicle.velocity = Vector3.ZERO
		return
	var throttle := Input.get_action_strength("accelerate")
	var reverse := Input.get_action_strength("reverse")
	var steer := Input.get_action_strength("right") - Input.get_action_strength("left")
	var forward := -vehicle.global_basis.z
	var right := vehicle.global_basis.x
	var longitudinal := vehicle.velocity.dot(forward)
	var lateral := vehicle.velocity.dot(right)
	var target := throttle * max_speed - reverse * max_speed * 0.28
	if Input.is_action_pressed("brake"):
		longitudinal = move_toward(longitudinal, 0.0, 12.0 * delta)
	else:
		var rate := acceleration if absf(throttle - reverse) > 0.01 else 1.25
		longitudinal = move_toward(longitudinal, target, rate * delta)
	var ratio := clampf(absf(longitudinal) / max_speed, 0.0, 1.0)
	var steering_factor := lerpf(1.0, 0.38, ratio)
	var direction := -1.0 if longitudinal < -0.25 else 1.0
	vehicle.rotate_y(-steer * steering * steering_factor * direction * delta)
	lateral = move_toward(lateral, 0.0, (5.0 if vehicle == truck else 8.0) * delta)
	forward = -vehicle.global_basis.z
	right = vehicle.global_basis.x
	vehicle.velocity = forward * longitudinal + right * lateral
	vehicle.velocity.y = 0.0
	vehicle.move_and_slide()
	_animate_vehicle_wheels(vehicle, longitudinal, delta)
	if vehicle.global_position.y < 0.12:
		vehicle.global_position.y = 0.12


func _animate_vehicle_wheels(vehicle: CharacterBody3D, speed: float, delta: float) -> void:
	var wheels := truck_wheel_nodes if vehicle == truck else car_wheel_nodes
	var spin := -speed / 0.55 * delta
	for wheel in wheels:
		if is_instance_valid(wheel):
			wheel.rotate_object_local(Vector3.RIGHT, spin)

func _animate_wheel_set(wheels: Array[MeshInstance3D], speed: float, radius: float, delta: float) -> void:
	var spin := -speed / maxf(radius, 0.01) * delta
	for wheel in wheels:
		if is_instance_valid(wheel):
			wheel.rotate_object_local(Vector3.RIGHT, spin)

func _switch_vehicle() -> void:
	var use_car := active_vehicle == truck
	active_vehicle = car if use_car else truck
	truck.visible = not use_car
	car.visible = use_car
	(truck.get_node("VehicleCollision") as CollisionShape3D).set_deferred("disabled", use_car)
	(car.get_node("VehicleCollision") as CollisionShape3D).set_deferred("disabled", not use_car)
	trailer.visible = not use_car
	(trailer.get_node("TrailerCollision") as CollisionShape3D).set_deferred("disabled", use_car)
	_show_event("Транспорт: " + ("Panamera" if use_car else "Грузовик с прицепом"))

func _interact() -> void:
	var p := active_vehicle.global_position
	if p.distance_to(Vector3(0, 0, -22)) < 14.0:
		if cargo_loaded:
			_show_event("Груз уже загружен.")
		else:
			cargo_loaded = true
			_show_event("Груз загружен. Доставь его на склад.")
	elif p.distance_to(Vector3(0, 0, 105)) < 16.0:
		if cargo_loaded:
			cargo_loaded = false
			money += 4200
			_show_event("Доставка завершена: +₽ 4 200")
		else:
			_show_event("Сначала возьми груз на базе.")
	elif p.distance_to(Vector3(-44, 0, 10)) < 14.0:
		money = maxi(0, money - 180)
		_show_event("Заправка: −₽ 180")
	else:
		_show_event("Рядом нет доступных действий.")
	_update_hud()

func _update_trailer(delta: float) -> void:
	if active_vehicle != truck:
		trailer.velocity = Vector3.ZERO
		return
	var hitch := truck.global_position + truck.global_basis * Vector3(0, 0.75, 3.0)
	var desired := hitch + truck.global_basis * Vector3(0, 0, 4.7)
	var offset := desired - trailer.global_position
	trailer.velocity += (offset * 5.0 - trailer.velocity * 2.7) * delta
	trailer.velocity.y = 0.0
	trailer.move_and_slide()
	var trailer_speed := trailer.velocity.dot(-trailer.global_basis.z)
	if is_instance_valid(trailer_animator):
		trailer_animator.speed_scale = clampf(absf(trailer_speed) / 8.0, 0.0, 3.0) * (-1.0 if trailer_speed < 0.0 else 1.0)
	var to_hitch := hitch - trailer.global_position
	if to_hitch.length() > 0.2:
		var yaw := atan2(-to_hitch.x, -to_hitch.z)
		trailer.rotation.y = lerp_angle(trailer.rotation.y, yaw, clampf(delta * 3.0, 0.0, 1.0))
	trailer.global_position.y = 0.12

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.82)
	environment.ambient_light_energy = 0.8
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

func _build_map() -> void:
	# All visible world geometry is imported GLB artwork. Collision shapes remain invisible physics only.
	var grass_path := "res://assets/world/grass.glb"
	for x in range(-114, 115, 12):
		for z in range(-144, 145, 12):
			_spawn_model(grass_path, Vector3(x, -0.08, z), Vector3(6, 1, 6))

	var road_path := "res://assets/world/road.glb"
	for z in range(-90, 171, 12):
		_spawn_model(road_path, Vector3(0, 0, z), Vector3(6, 1, 6))
	for x in range(-80, -7, 12):
		_spawn_model(road_path, Vector3(x, 0, 10), Vector3(6, 1, 6), PI * 0.5)
	for x in range(0, 73, 12):
		_spawn_model(road_path, Vector3(x, 0, -20), Vector3(6, 1, 6), PI * 0.5)

	_spawn_model("res://assets/world/warehouse.glb", Vector3(0, 0, -40), Vector3(12, 12, 12))
	_spawn_model("res://assets/world/warehouse.glb", Vector3(0, 0, 126), Vector3(14, 12, 14))
	_spawn_model("res://assets/world/fuel_station.glb", Vector3(-53, 0, 7), Vector3(7.5, 7.5, 7.5))

	var house_paths := [
		"res://assets/world/house_a.glb",
		"res://assets/world/house_b.glb",
		"res://assets/world/house_c.glb"
	]
	for i in range(8):
		var z := -60.0 + i * 27.0
		_spawn_model(house_paths[i % house_paths.size()], Vector3(34, 0, z), Vector3(6, 6, 6), float(i % 4) * PI * 0.5)
		_spawn_model(house_paths[(i + 1) % house_paths.size()], Vector3(-35, 0, z + 8), Vector3(6, 6, 6), float((i + 2) % 4) * PI * 0.5)

	for i in range(42):
		var x := -105.0 + float((i * 37) % 205)
		var z := -105.0 + float((i * 53) % 260)
		if absf(x) < 14.0 or (x > -82.0 and x < -6.0 and absf(z - 10.0) < 9.0) or (x > 0.0 and x < 70.0 and absf(z + 20.0) < 9.0):
			continue
		_tree(Vector3(x, 0, z), 0.9 + float(i % 4) * 0.12)

	for z in range(-72, 160, 36):
		_spawn_model("res://assets/world/streetlight.glb", Vector3(-8.5, 0, z), Vector3(2.2, 2.2, 2.2))
		_spawn_model("res://assets/world/streetlight.glb", Vector3(8.5, 0, z), Vector3(2.2, 2.2, 2.2))
	_spawn_model("res://assets/world/trash_bin.glb", Vector3(39, 0, -12), Vector3(1.8, 1.8, 1.8))
	_spawn_model("res://assets/world/bus_stop.glb", Vector3(28, 0, 26), Vector3(2.2, 2.2, 2.2))

	_marker(Vector3(0, 0, -22), Color(0.15, 0.85, 0.55))
	_marker(Vector3(0, 0, 105), Color(0.25, 0.65, 1.0))

func _spawn_model(model_path: String, pos: Vector3, model_scale: Vector3 = Vector3.ONE, yaw: float = 0.0) -> Node3D:
	if not ResourceLoader.exists(model_path):
		push_error("Missing 3D asset: " + model_path + ". Run INSTALL_3D_ASSETS.bat, then reopen the Godot project.")
		return null
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_error("Could not load 3D asset: " + model_path)
		return null
	var instance := packed.instantiate() as Node3D
	if instance == null:
		push_error("3D asset root is not Node3D: " + model_path)
		return null
	instance.position = pos
	instance.scale = model_scale
	instance.rotation.y = yaw
	add_child(instance)
	return instance

func _make_vehicle(vehicle_name: String, pos: Vector3, is_truck: bool, _paint: Color) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.name = vehicle_name
	body.position = pos
	add_child(body)

	var collision := CollisionShape3D.new()
	collision.name = "VehicleCollision"
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.3, 4.0, 16.6) if is_truck else Vector3(2.1, 1.5, 4.8)
	collision.shape = shape
	collision.position.y = shape.size.y * 0.5
	body.add_child(collision)

	var model_path := "res://assets/vehicles/european_rig.glb" if is_truck else "res://assets/world/car.glb"
	var visual := _spawn_model(model_path, Vector3.ZERO, Vector3.ONE if is_truck else Vector3(2.8, 2.8, 2.8))
	if visual == null:
		return body
	visual.name = "VehicleVisual"
	visual.reparent(body, false)
	visual.position = Vector3.ZERO
	var wheel_nodes: Array[Node3D] = []
	for candidate in visual.find_children("*", "Node3D", true, false):
		var lower_name := candidate.name.to_lower()
		if lower_name.begins_with("wheel") or lower_name.begins_with("trailer_wheel"):
			wheel_nodes.append(candidate as Node3D)
	if is_truck:
		truck_wheel_nodes = wheel_nodes
	else:
		car_wheel_nodes = wheel_nodes
	return body

func _make_trailer() -> CharacterBody3D:
	# The imported European articulated rig already contains its matching semitrailer.
	# This invisible helper remains only for the prototype's existing hitch-follow logic.
	var root := CharacterBody3D.new()
	root.name = "Trailer physics helper"
	root.position = truck.global_position + Vector3(0, 0, 8.0)
	root.collision_layer = 2
	root.collision_mask = 1
	root.visible = false
	add_child(root)
	var collision := CollisionShape3D.new()
	collision.name = "TrailerCollision"
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.55, 3.9, 13.75)
	collision.shape = shape
	collision.position.y = 1.95
	root.add_child(collision)
	return root

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.fov = 76
	add_child(camera)
	camera.current = true
	camera.position = Vector3(0, 4, 10)

func _set_camera(mode: int) -> void:
	camera_mode = mode
	_show_event("Камера: " + ["", "САЛОН", "СЗАДИ", "СПЕРЕДИ"][mode])

func _update_camera(delta: float) -> void:
	var vehicle_basis := active_vehicle.global_basis
	var target: Vector3
	var look_at_point := active_vehicle.global_position + Vector3(0, 1.2, 0)
	if camera_mode == 1:
		var local_eye := Vector3(-0.48, 1.78, -0.35) if active_vehicle == truck else Vector3(-0.45, 1.22, -0.28)
		target = active_vehicle.global_transform * local_eye
		look_at_point = target + (-vehicle_basis.z) * 18.0
	elif camera_mode == 3:
		target = active_vehicle.global_position + vehicle_basis * Vector3(0, 2.7, -8.0)
	else:
		target = active_vehicle.global_position + vehicle_basis * Vector3(0, 3.8, 9.5)
	var blend := 1.0 - exp(-7.0 * maxf(delta, 0.016))
	camera.global_position = camera.global_position.lerp(target, blend)
	camera.look_at(look_at_point, Vector3.UP)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 20)
	panel.custom_minimum_size = Vector2(340, 125)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "MY TRUCK SIMULATOR"
	title.add_theme_font_size_override("font_size", 18)
	column.add_child(title)
	status_label = Label.new()
	column.add_child(status_label)
	money_label = Label.new()
	column.add_child(money_label)
	event_label = Label.new()
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(event_label)
	var speed_panel := PanelContainer.new()
	speed_panel.anchor_left = 1.0
	speed_panel.anchor_right = 1.0
	speed_panel.offset_left = -190
	speed_panel.offset_right = -20
	speed_panel.offset_top = 20
	speed_panel.offset_bottom = 82
	layer.add_child(speed_panel)
	speed_label = Label.new()
	speed_label.text = "000 km/h"
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speed_label.add_theme_font_size_override("font_size", 24)
	speed_panel.add_child(speed_label)

func _update_hud() -> void:
	if not is_instance_valid(active_vehicle) or not is_instance_valid(speed_label):
		return
	speed_label.text = "%03d км/ч" % int(round(active_vehicle.velocity.length() * 3.6))
	status_label.text = ("ГРУЗОВИК + ПРИЦЕП" if active_vehicle == truck else "PANAMERA") + " | КАМЕРА " + str(camera_mode) + (" | ГРУЗ ВЗЯТ" if cargo_loaded else " | СВОБОДЕН")
	money_label.text = "Баланс: ₽ " + _format_money(money)

func _format_money(value: int) -> String:
	var raw := str(value)
	var result := ""
	for i in range(raw.length()):
		result += raw[i]
		if (raw.length() - i - 1) % 3 == 0 and i != raw.length() - 1:
			result += " "
	return result

func _show_event(message: String) -> void:
	if is_instance_valid(event_label):
		event_label.text = message

func _box(parent: Node, pos: Vector3, size: Vector3, color: Color, node_name: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance

func _tree(pos: Vector3, scale_value: float) -> void:
	var model_path := "res://assets/nature/pine_tree.glb" if int(round((pos.x + pos.z) * 10.0)) % 2 == 0 else "res://assets/nature/broadleaf_tree.glb"
	var tree := _spawn_model(model_path, pos, Vector3.ONE * scale_value, float(int(pos.x * 13.0) % 6) * 0.4)
	if tree != null:
		tree.name = "Pine tree" if model_path.contains("pine") else "Broadleaf tree"

func _marker(pos: Vector3, _color: Color) -> void:
	_spawn_model("res://assets/world/stop_sign.glb", pos, Vector3(1.8, 1.8, 1.8))

func _cylinder(color: Color, radius: float, height: float) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(color)
	return node

func _cone(color: Color, radius: float, height: float) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 7
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(color)
	return node

func _glass() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.25, 0.29, 0.42)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.roughness = 0.12
	material.metallic = 0.18
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
