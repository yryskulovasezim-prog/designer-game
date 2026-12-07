extends Node3D

@export var chunk_size: float = 100.0
@export var render_distance: int = 3

# Car Settings
@export var engine_power: float = 800.0
@export var braking_power: float = 50.0
@export var steering_speed: float = 1.5
@export var max_steering_angle: float = 0.6

# Runtime References
var player_car: VehicleBody3D
var chase_camera: Camera3D
var active_chunks: Dictionary = {}
var steering_val: float = 0.0

func _ready() -> void:
	setup_player()
	setup_camera()

func setup_player() -> void:
	# 1. Create VehicleBody3D
	player_car = VehicleBody3D.new()
	player_car.name = "PlayerCar"
	player_car.global_transform.origin = Vector3(0, 5, 0)
	add_child(player_car)
	
	# 2. Collision Shape
	var collision = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size = Vector3(2.0, 1.0, 4.0)
	collision.shape = box
	player_car.add_child(collision)
	
	# 3. Visual Mesh (Red Supercar Box)
	var mesh_inst = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = Vector3(2.0, 1.0, 4.0)
	mesh_inst.mesh = mesh
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.1, 0.1)
	mesh_inst.material_override = mat
	player_car.add_child(mesh_inst)
	
	# 4. Wheels
	var wheel_positions = [
		Vector3(-1.0, -0.5, 1.3),
		Vector3(1.0, -0.5, 1.3),
		Vector3(-1.0, -0.5, -1.3),
		Vector3(1.0, -0.5, -1.3)
	]
	for i in range(4):
		var wheel = VehicleWheel3D.new()
		wheel.name = "Wheel_" + str(i)
		wheel.position = wheel_positions[i]
		wheel.use_as_steering = (i < 2) # Front wheels steer
		wheel.use_as_traction = (i >= 2) # Rear wheels drive
		player_car.add_child(wheel)

func setup_camera() -> void:
	chase_camera = Camera3D.new()
	chase_camera.name = "ChaseCamera"
	chase_camera.current = true
	add_child(chase_camera)

func _physics_process(delta: float) -> void:
	if not player_car:
		return
		
	# --- 1. CAR CONTROLS ---
	player_car.engine_force = 0.0
	player_car.brake = 0.0
	
	if Input.is_action_pressed("move_forward"):
		player_car.engine_force = engine_power
	elif Input.is_action_pressed("move_backward"):
		player_car.engine_force = -engine_power * 0.5
		
	if Input.is_action_pressed("handbrake"):
		player_car.brake = braking_power * 2.0
	elif Input.is_action_pressed("move_backward") and player_car.linear_velocity.dot(player_car.transform.basis.z) > 0:
		player_car.brake = braking_power

	var target_steering = 0.0
	if Input.is_action_pressed("turn_left"):
		target_steering = max_steering_angle
	elif Input.is_action_pressed("turn_right"):
		target_steering = -max_steering_angle
		
	steering_val = move_toward(steering_val, target_steering, steering_speed * delta)
	player_car.steering = steering_val

	if Input.is_action_just_pressed("reset_car"):
		player_car.global_transform.origin = Vector3(0, 5, 0)
		player_car.linear_velocity = Vector3.ZERO
		player_car.angular_velocity = Vector3.ZERO
		player_car.rotation = Vector3.ZERO

	# --- 2. CHASE CAMERA ---
	var distance = 6.0
	var height = 2.5
	var smoothness = 10.0
	var target_pos = player_car.global_transform.origin - (player_car.global_transform.basis.z * distance) + Vector3(0, height, 0)
	chase_camera.global_transform.origin = chase_camera.global_transform.origin.lerp(target_pos, smoothness * delta)
	
	var look_at_pos = player_car.global_transform.origin + Vector3(0, 1.0, 0)
	chase_camera.look_at(look_at_pos, Vector3.UP)

	# --- 3. INFINITE WORLD GENERATION ---
	update_world_chunks()

func update_world_chunks() -> void:
	var player_chunk = Vector2i(
		floor((player_car.global_transform.origin.x + chunk_size / 2.0) / chunk_size),
		floor((player_car.global_transform.origin.z + chunk_size / 2.0) / chunk_size)
	)
	
	var needed_chunks = []
	for x in range(-render_distance, render_distance + 1):
		for z in range(-render_distance, render_distance + 1):
			var chunk_pos = player_chunk + Vector2i(x, z)
			needed_chunks.append(chunk_pos)
			if not active_chunks.has(chunk_pos):
				spawn_chunk(chunk_pos)
				
	var existing_chunks = active_chunks.keys()
	for chunk_pos in existing_chunks:
		if not chunk_pos in needed_chunks:
			active_chunks[chunk_pos].queue_free()
			active_chunks.erase(chunk_pos)

func spawn_chunk(pos: Vector2i) -> void:
	var chunk_node = Node3D.new()
	chunk_node.name = "Chunk_" + str(pos.x) + "_" + str(pos.y)
	add_child(chunk_node)
	
	var world_pos = Vector3(pos.x * chunk_size, 0, pos.y * chunk_size)
	chunk_node.global_transform.origin = world_pos
	
	# Terrain Ground Plane
	var mesh_instance = MeshInstance3D.new()
	var plane_mesh = PlaneMesh.new()
	plane_mesh.size = Vector2(chunk_size, chunk_size)
	mesh_instance.mesh = plane_mesh
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.2, 0.25, 0.2)
	mesh_instance.material_override = material
	chunk_node.add_child(mesh_instance)
	
	# Procedural Road Segment
	var road_instance = MeshInstance3D.new()
	var box_mesh = BoxMesh.new()
	box_mesh.size = Vector3(chunk_size, 0.1, 10.0)
	road_instance.mesh = box_mesh
	
	var road_mat = StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.1, 0.1, 0.1)
	road_instance.material_override = road_mat
	chunk_node.add_child(road_instance)
	
	active_chunks[pos] = chunk_node
