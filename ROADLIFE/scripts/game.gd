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
	var wheels := truck_wheels if vehicle == truck else car_wheels
	var radius := 0.53 if vehicle == truck else 0.40
	_animate_wheel_set(wheels, speed, radius, delta)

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
	_animate_wheel_set(trailer_wheels, trailer_speed, 0.45, delta)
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
	_box(self, Vector3(0, -0.6, 25), Vector3(240, 1, 300), Color(0.30, 0.43, 0.29), "Terrain")
	_box(self, Vector3(0, -0.03, 35), Vector3(12, 0.12, 270), Color(0.17, 0.18, 0.19), "Main road")
	_box(self, Vector3(-44, -0.02, 10), Vector3(70, 0.14, 12), Color(0.19, 0.20, 0.21), "Fuel road")
	_box(self, Vector3(35, -0.02, -20), Vector3(65, 0.14, 13), Color(0.19, 0.20, 0.21), "Town road")
	for z in range(-90, 171, 12):
		_box(self, Vector3(0, 0.045, z), Vector3(0.16, 0.02, 5), Color(0.88, 0.82, 0.58), "Road marking")
	_building(Vector3(0, 0, -40), Vector3(30, 9, 24), Color(0.55, 0.43, 0.31), "ГРУЗОВАЯ БАЗА")
	_building(Vector3(0, 0, 126), Vector3(36, 11, 28), Color(0.48, 0.51, 0.53), "СКЛАД")
	_building(Vector3(-53, 0, 7), Vector3(15, 6, 12), Color(0.75, 0.67, 0.43), "АЗС")
	for i in range(8):
		var z := -60.0 + i * 27.0
		_building(Vector3(34, 0, z), Vector3(13, 5.5, 15), Color(0.68, 0.52, 0.39), "Дом")
		_building(Vector3(-35, 0, z + 8), Vector3(12, 5, 13), Color(0.60, 0.66, 0.70), "Дом")
	for i in range(42):
		var x := -105.0 + float((i * 37) % 205)
		var z := -105.0 + float((i * 53) % 260)
		if absf(x) < 14.0 or (x > -82.0 and x < -6.0 and absf(z - 10.0) < 9.0) or (x > 0.0 and x < 70.0 and absf(z + 20.0) < 9.0):
			continue
		_tree(Vector3(x, 0, z), 0.8 + float(i % 4) * 0.18)
	_marker(Vector3(0, 0.15, -22), Color(0.15, 0.85, 0.55))
	_marker(Vector3(0, 0.15, 105), Color(0.25, 0.65, 1.0))

func _make_vehicle(vehicle_name: String, pos: Vector3, is_truck: bool, paint: Color) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.name = vehicle_name
	body.position = pos
	add_child(body)
	var collision := CollisionShape3D.new()
	collision.name = "VehicleCollision"
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.45, 2.25, 6.2) if is_truck else Vector3(2.15, 1.35, 4.9)
	collision.shape = shape
	collision.position.y = 1.12 if is_truck else 0.68
	body.add_child(collision)
	if is_truck:
		_box(body, Vector3(0, 1.45, 0.25), Vector3(2.35, 1.75, 2.55), paint, "Cab")
		_box(body, Vector3(0, 2.36, 0.28), Vector3(2.22, 0.16, 2.48), paint.darkened(0.12), "Roof")
		_box(body, Vector3(0, 1.0, -2.05), Vector3(2.3, 0.72, 1.85), paint, "Hood")
		_box(body, Vector3(0, 1.05, -2.99), Vector3(2.15, 0.48, 0.12), Color(0.08, 0.09, 0.10), "Grille")
		_box(body, Vector3(0, 0.66, -3.02), Vector3(2.42, 0.22, 0.22), Color(0.62, 0.64, 0.64), "Bumper")
		_box(body, Vector3(-0.77, 1.32, -3.07), Vector3(0.42, 0.22, 0.08), Color(1.0, 0.86, 0.58), "Left lamp")
		_box(body, Vector3(0.77, 1.32, -3.07), Vector3(0.42, 0.22, 0.08), Color(1.0, 0.86, 0.58), "Right lamp")
		var glass := _box(body, Vector3(0, 1.66, -1.06), Vector3(2.12, 1.0, 0.06), Color(0.1, 0.17, 0.21), "Windshield")
		glass.material_override = _glass()
		_box(body, Vector3(0, 0.95, 0.18), Vector3(1.92, 0.18, 1.05), Color(0.09, 0.10, 0.11), "Dashboard")
		_box(body, Vector3(-0.48, 0.77, 0.95), Vector3(0.62, 0.82, 0.62), Color(0.16, 0.17, 0.17), "Driver seat")
		_box(body, Vector3(0.48, 0.77, 0.95), Vector3(0.62, 0.82, 0.62), Color(0.16, 0.17, 0.17), "Passenger seat")
		_box(body, Vector3(-1.18, 0.58, 0.35), Vector3(0.22, 0.34, 1.25), Color(0.16, 0.17, 0.18), "Fuel tank")
	else:
		_box(body, Vector3(0, 0.62, 0), Vector3(2.04, 0.58, 4.72), paint, "Lower body")
		_box(body, Vector3(0, 0.83, -0.15), Vector3(1.92, 0.36, 3.72), paint.lightened(0.04), "Shoulder line")
		_box(body, Vector3(0, 1.13, 0.20), Vector3(1.72, 0.64, 2.35), paint.darkened(0.08), "Cabin")
		var windscreen := _box(body, Vector3(0, 1.16, -0.94), Vector3(1.62, 0.48, 0.06), Color(0.1, 0.17, 0.21), "Windscreen")
		windscreen.material_override = _glass()
		var rear_glass := _box(body, Vector3(0, 1.19, 1.38), Vector3(1.56, 0.40, 0.06), Color(0.1, 0.17, 0.21), "Rear glass")
		rear_glass.material_override = _glass()
		_box(body, Vector3(0, 0.48, -2.39), Vector3(1.95, 0.18, 0.12), Color(0.12, 0.13, 0.14), "Front splitter")
		_box(body, Vector3(0, 0.86, 2.405), Vector3(1.55, 0.055, 0.055), Color(0.82, 0.045, 0.035), "Rear light")
		_box(body, Vector3(0, 0.96, 0.18), Vector3(1.6, 0.14, 0.82), Color(0.10, 0.10, 0.11), "Dashboard")
		_box(body, Vector3(-0.42, 0.72, 0.65), Vector3(0.55, 0.70, 0.55), Color(0.12, 0.12, 0.13), "Driver seat")
		_box(body, Vector3(0.42, 0.72, 0.65), Vector3(0.55, 0.70, 0.55), Color(0.12, 0.12, 0.13), "Passenger seat")
	var axle_positions := [-2.0, 1.25, 2.45] if is_truck else [-1.55, 1.55]
	for z in axle_positions:
		for side in [-1.0, 1.0]:
			var radius := 0.53 if is_truck else 0.40
			var wheel := _cylinder(Color(0.035, 0.04, 0.045), radius, 0.34 if is_truck else 0.27)
			wheel.position = Vector3(side * (1.25 if is_truck else 1.02), radius, z)
			wheel.rotation_degrees.z = 90
			wheel.name = "Wheel_%s_%s" % [str(z), str(side)]
			body.add_child(wheel)
			(truck_wheels if is_truck else car_wheels).append(wheel)
			var hub := _cylinder(Color(0.58, 0.60, 0.62), radius * 0.48, 0.36 if is_truck else 0.29)
			hub.position = wheel.position
			hub.rotation_degrees.z = 90
			body.add_child(hub)
			(truck_wheels if is_truck else car_wheels).append(hub)
	return body

func _make_trailer() -> CharacterBody3D:
	var root := CharacterBody3D.new()
	root.name = "Independent trailer"
	root.position = truck.global_position + Vector3(0, 0, 8.0)
	root.collision_layer = 2
	root.collision_mask = 1
	add_child(root)
	var collision := CollisionShape3D.new()
	collision.name = "TrailerCollision"
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.55, 3.5, 9.3)
	collision.shape = shape
	collision.position.y = 1.75
	root.add_child(collision)
	_box(root, Vector3(0, 1.82, 0), Vector3(2.5, 3.35, 9.0), Color(0.78, 0.79, 0.75), "Trailer body")
	_box(root, Vector3(0, 3.53, 0), Vector3(2.58, 0.14, 9.08), Color(0.63, 0.66, 0.65), "Trailer roof")
	_box(root, Vector3(0, 1.80, 4.53), Vector3(2.42, 3.1, 0.10), Color(0.70, 0.72, 0.70), "Rear doors")
	for side in [-1.0, 1.0]:
		for z in [-3.2, -2.2, 2.2, 3.2]:
			var wheel := _cylinder(Color(0.035, 0.04, 0.045), 0.45, 0.28)
			wheel.position = Vector3(side * 1.30, 0.48, z)
			wheel.rotation_degrees.z = 90
			root.add_child(wheel)
			trailer_wheels.append(wheel)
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

func _building(pos: Vector3, size: Vector3, color: Color, title: String) -> void:
	var root := StaticBody3D.new()
	root.position = pos
	root.name = title
	add_child(root)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size + Vector3(0, 0.5, 0)
	collision.shape = shape
	collision.position.y = size.y * 0.5
	root.add_child(collision)
	_box(root, Vector3(0, size.y * 0.5, 0), size, color, title)
	_box(root, Vector3(0, size.y + 0.12, 0), Vector3(size.x + 0.8, 0.25, size.z + 0.8), color.darkened(0.35), "Roof")
	for x in [-size.x * 0.28, size.x * 0.28]:
		_box(root, Vector3(x, size.y * 0.58, size.z * 0.5 + 0.015), Vector3(2, 1.7, 0.05), Color(0.12, 0.19, 0.23), "Window")
	_box(root, Vector3(0, 1.15, size.z * 0.5 + 0.04), Vector3(2, 2.3, 0.08), Color(0.22, 0.20, 0.17), "Door")

func _tree(pos: Vector3, scale_value: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.scale = Vector3.ONE * scale_value
	add_child(root)
	var trunk := _cylinder(Color(0.30, 0.20, 0.12), 0.28, 2.2)
	trunk.position.y = 1.1
	root.add_child(trunk)
	var crown := _cone(Color(0.19, 0.34, 0.19), 1.5, 3.0)
	crown.position.y = 3.0
	root.add_child(crown)

func _marker(pos: Vector3, color: Color) -> void:
	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.4
	mesh.bottom_radius = 1.4
	mesh.height = 0.12
	marker.mesh = mesh
	marker.position = pos
	marker.material_override = _material(color)
	add_child(marker)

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
