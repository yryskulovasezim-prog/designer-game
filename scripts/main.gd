class_name MainGame
extends Node3D

const Cat := preload("res://scripts/catalog.gd")
const HouseS := preload("res://scripts/house.gd")
const CamS := preload("res://scripts/orbit_camera.gd")
const UI := preload("res://scripts/game_ui.gd")
const SfxS := preload("res://scripts/sfx.gd")
const RoomS := preload("res://scripts/room.gd")
const IconR := preload("res://scripts/icons.gd")

const GRID := 0.25
const YAW_HOUSE := deg_to_rad(32.0)

var ui: UI
var camera: CamS
var sfx: SfxS
var icons: IconR
var house: HouseS
var items_root: Node3D

# progression
var house_no := 1
var level := 0
var money := 0
var floor_index := 0
var current_room: RoomS = null
var in_room := false

# placement
var placing: Node3D = null
var placing_def_id := ""
var placing_wall := false
var placing_mount := 0.0
var placing_yaw := 0.0
var placing_size := Vector3.ONE
var selected: Node3D = null

var tool_kind := ""
var tool_id := ""

# input
var _rmb_down := false
var _rmb_dragged := false
var _rmb_accum := 0.0
var _mmb_down := false

var _placed: Array = []
var _ghost_mat: StandardMaterial3D
var _overlay_mat: StandardMaterial3D
var _sel_mat: StandardMaterial3D
var _busy := false

func _ready() -> void:
	_setup_env()
	Input.set_custom_mouse_cursor(_small_paw(42), Input.CURSOR_ARROW, Vector2(19, 19))
	Input.set_custom_mouse_cursor(_small_paw(42), Input.CURSOR_POINTING_HAND, Vector2(19, 19))

	sfx = SfxS.new()
	sfx.name = "Sfx"
	add_child(sfx)

	icons = IconR.new()
	icons.name = "Icons"
	add_child(icons)

	items_root = Node3D.new()
	items_root.name = "Items"
	add_child(items_root)

	house = HouseS.new()
	house.name = "House"
	add_child(house)

	camera = CamS.new()
	camera.name = "Camera"
	add_child(camera)
	camera.current = true

	var cam_light := OmniLight3D.new()
	cam_light.name = "CamLight"
	cam_light.light_energy = 0.8
	cam_light.light_color = Color(1.0, 0.97, 0.92)
	cam_light.omni_range = 9.0
	cam_light.omni_attenuation = 1.1
	cam_light.shadow_enabled = false
	cam_light.position = Vector3(0, 0.2, 0)
	camera.add_child(cam_light)

	_build_materials()

	ui = UI.new()
	ui.name = "UI"
	ui.icons = icons
	add_child(ui)
	ui.box_toggled.connect(_on_box_toggled)
	ui.item_picked.connect(_on_item_picked)
	ui.tool_picked.connect(_on_tool_picked)
	ui.back_pressed.connect(_exit_room)
	ui.finish_pressed.connect(_finish_room)
	ui.move_pressed.connect(_on_move_pressed)
	ui.remove_pressed.connect(_on_remove_pressed)
	ui.color_picked.connect(_on_color_picked)
	ui.item_closed.connect(_deselect)
	ui.rotate_left.connect(_on_rotate_left)
	ui.rotate_right.connect(_on_rotate_right)
	ui.flip_pressed.connect(_flip_current)
	ui.door_pressed.connect(_on_door_pressed)

	_start_house()
	ui.toast("Сделай уютной комнату «%s»!" % _active_room().label)

func _small_paw(size: int) -> Texture2D:
	var tex: Texture2D = Cat.texture("cursor_paw")
	if tex == null:
		return null
	var img := tex.get_image()
	img.resize(size, size, Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)

func _build_materials() -> void:
	_ghost_mat = StandardMaterial3D.new()
	_ghost_mat.albedo_color = Color(0.4, 0.95, 0.5, 0.45)
	_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay_mat = StandardMaterial3D.new()
	_overlay_mat.albedo_color = Color(1.0, 0.92, 0.4, 0.4)
	_overlay_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_overlay_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sel_mat = StandardMaterial3D.new()
	_sel_mat.albedo_color = Color(0.5, 0.9, 1.0, 0.45)
	_sel_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_sel_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func _setup_env() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.74, 0.86, 0.96)
	sky_mat.sky_horizon_color = Color(0.93, 0.94, 0.96)
	sky_mat.ground_horizon_color = Color(0.90, 0.90, 0.92)
	sky_mat.ground_bottom_color = Color(0.86, 0.87, 0.90)
	sky_mat.sun_angle_max = 24.0
	sky_mat.sun_curve = 0.12
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.22
	env.ambient_light_color = Color(0.96, 0.95, 1.0)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.82
	env.glow_enabled = true
	env.glow_intensity = 0.22
	env.ssao_enabled = true
	env.ssao_radius = 0.9
	env.ssao_intensity = 1.7
	env.ssao_power = 1.6
	env.fog_enabled = false
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.18
	env.adjustment_contrast = 1.18
	env.adjustment_brightness = 0.99
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.light_color = Color(1.0, 0.98, 0.94)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.shadow_opacity = 0.55
	sun.directional_shadow_max_distance = 90.0
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.rotation_degrees = Vector3(-30, 140, 0)
	fill.light_color = Color(0.92, 0.95, 1.0)
	fill.light_energy = 0.15
	fill.shadow_enabled = false
	add_child(fill)

# ------------------------------------------------------------ house flow ----
func _start_house() -> void:
	_busy = false
	in_room = false
	current_room = null
	house.build(house_no)
	floor_index = 0
	for fi in range(house.floors.size()):
		for i in range(house.rooms_of(fi).size()):
			var r: RoomS = house.rooms_of(fi)[i]
			r.set_state(RoomS.State.ACTIVE if (fi == 0 and i == 0) else RoomS.State.LOCKED)
	_show_floor(0)
	_refresh_visibility()
	_house_cam(true)
	ui.set_in_room(false)
	_update_hud()
	_update_finish()

func _show_floor(fi: int) -> void:
	floor_index = fi
	_refresh_visibility()

func _refresh_visibility() -> void:
	for r in house.rooms:
		var sh := false
		if in_room:
			sh = (r == current_room)
		else:
			sh = (r.floor_index == floor_index)
		r.set_shown(sh)
		r.set_interior(in_room and r == current_room)
	house.show_floor_slab(floor_index)
	_refresh_item_visibility()

func _refresh_item_visibility() -> void:
	for it in _placed:
		var fi: int = it.get_meta("floor", 0)
		var rid: String = it.get_meta("room", "")
		var v := false
		if in_room:
			v = (fi == floor_index and rid == current_room.room_id)
		else:
			v = (fi == floor_index)
		it.visible = v
		var body := it.get_node_or_null("Body") as StaticBody3D
		if body != null:
			body.collision_layer = 2 if v else 0

func _house_cam(instant := false) -> void:
	camera.set_in_place(false)
	camera.set_limits(deg_to_rad(12.0), deg_to_rad(85.0), 4.0, 90.0)
	camera.zoom_speed = 1.6
	camera.pan_scale = 0.0016
	var c := house.floor_center(floor_index)
	var d := house.floor_radius(floor_index) * 1.9
	camera.set_view(c, YAW_HOUSE, deg_to_rad(44.0), d, instant)

func _enter_room(room: RoomS) -> void:
	in_room = true
	current_room = room
	_deselect()
	_refresh_visibility()
	camera.set_in_place(false)
	camera.set_limits(deg_to_rad(-60.0), deg_to_rad(85.0), 0.15, 16.0)
	camera.zoom_speed = 0.9
	camera.pan_scale = 0.009
	var p: Vector3 = room.global_position + Vector3(0, 1.5, 0)
	var d := clampf(minf(room.interior.x, room.interior.y) * 0.32, 0.7, 1.8)
	camera.set_view(p, YAW_HOUSE, deg_to_rad(3.0), d)
	ui.set_in_room(true)
	ui.set_room_label("%s — %s" % [room.label, "готово" if room.state == RoomS.State.DONE else "украшаем"])
	_update_finish()
	sfx.play("click")

func _exit_room() -> void:
	if placing != null:
		_cancel_placement()
	_deselect()
	in_room = false
	current_room = null
	_refresh_visibility()
	_house_cam()
	ui.set_in_room(false)
	_update_hud()

func _finish_room() -> void:
	if current_room == null or current_room.state != RoomS.State.ACTIVE:
		return
	if not _room_ready(current_room):
		ui.toast("Комната ещё не готова")
		sfx.play("error")
		return
	current_room.set_state(RoomS.State.DONE)
	level += 1
	var reward := 20 + level * 5
	money += reward
	sfx.play("complete")
	ui.toast("Комната готова! +%d монет" % reward)
	_advance()
	_exit_room()
	_update_hud()

func _advance() -> void:
	var arr := house.rooms_of(floor_index)
	var next: RoomS = null
	for r in arr:
		if r.state == RoomS.State.LOCKED:
			next = r
			break
	if next != null:
		next.set_state(RoomS.State.ACTIVE)
		sfx.play("unlock")
		return
	# floor complete
	money += 60
	sfx.play("unlock")
	ui.toast("Этаж готов! +60 монет")
	if floor_index + 1 < house.floors.size():
		floor_index += 1
		for i in range(house.rooms_of(floor_index).size()):
			var r: RoomS = house.rooms_of(floor_index)[i]
			r.set_state(RoomS.State.ACTIVE if i == 0 else RoomS.State.LOCKED)
		_refresh_visibility()
		_house_cam()
	else:
		money += 250
		sfx.play("coin")
		ui.toast("Дом готов! Премия +250 монет")
		_start_next_house()

func _start_next_house() -> void:
	if _busy:
		return
	_busy = true
	var t := get_tree().create_timer(3.5)
	t.timeout.connect(_next_house)

func _next_house() -> void:
	house_no += 1
	for it in _placed:
		it.queue_free()
	_placed.clear()
	_start_house()
	ui.toast("Новый дом — сложнее! Соберите больше мебели.")

func _active_room():
	for r in house.rooms_of(floor_index):
		if r.state == RoomS.State.ACTIVE:
			return r
	return null

func _room_ready(room: RoomS) -> bool:
	if not room.is_finished():
		return false
	return room.items.size() >= _required_items()

func _required_items() -> int:
	return 2 + floor_index + (house_no - 1)

func _update_finish() -> void:
	var show_panel := in_room and current_room != null
	var ok := current_room != null and _room_ready(current_room)
	var active := current_room != null and current_room.state == RoomS.State.ACTIVE
	var wall_ok := current_room != null and current_room.wallpaper_id != ""
	var floor_ok := current_room != null and current_room.floor_id != ""
	var cnt := current_room.items.size() if current_room != null else 0
	var txt := "Обои: %s   Пол: %s   Предметы: %d/%d" % [
		"есть" if wall_ok else "нет",
		"есть" if floor_ok else "нет",
		cnt, _required_items()]
	ui.set_finish(show_panel and active, ok, txt)

func _update_hud() -> void:
	var fl_total := house.floor_count()
	var arr := house.rooms_of(floor_index)
	var idx := 1
	for i in range(arr.size()):
		if arr[i].state == RoomS.State.ACTIVE:
			idx = i + 1
	ui.set_hud(level, money, floor_index + 1, fl_total, idx, arr.size())

# ------------------------------------------------------------------ input ---
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		match mb.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if mb.pressed:
					camera.zoom(mb.factor)
			MOUSE_BUTTON_WHEEL_DOWN:
				if mb.pressed:
					camera.zoom(-mb.factor)
			MOUSE_BUTTON_RIGHT:
				if mb.pressed:
					_rmb_down = true
					_rmb_dragged = false
					_rmb_accum = 0.0
				else:
					_rmb_down = false
					if not _rmb_dragged:
						_on_right_click()
			MOUSE_BUTTON_MIDDLE:
				_mmb_down = mb.pressed
			MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_on_left_click()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _rmb_down:
			_rmb_accum += mm.relative.length()
			if _rmb_accum > 6.0:
				_rmb_dragged = true
			if _rmb_dragged:
				camera.orbit(mm.relative.x, mm.relative.y)
		elif _mmb_down:
			camera.pan(mm.relative.x, mm.relative.y)
	elif event is InputEventKey and event.pressed and not (event as InputEventKey).echo:
		var k := event as InputEventKey
		match k.keycode:
			KEY_R:
				if placing != null:
					placing_yaw += PI / 2.0
					sfx.play("rotate", 1.0)
			KEY_F:
				_flip_current()
			KEY_DELETE, KEY_BACKSPACE:
				if selected != null:
					_delete_item(selected)
			KEY_ESCAPE:
				if placing != null:
					_cancel_placement()
				elif selected != null:
					_deselect()
				elif in_room:
					tool_kind = ""
					ui.set_active_tool("", "")

func _on_left_click() -> void:
	if placing != null:
		_update_placement()
		_confirm_placement()
		return
	if in_room:
		if tool_kind != "":
			_apply_tool(current_room)
			return
		var hit := _raycast(2)
		if not hit.is_empty():
			var col = hit["collider"]
			if col != null and col.has_meta("switch"):
				var sw_room: RoomS = house.room_by_id(str(col.get_meta("room_id", "")))
				if sw_room != null:
					sw_room.toggle_light()
					sfx.play("click")
					return
			var it: Node3D = _item_from_collider(col)
			if it != null and it == selected and _item_has_doors(it):
				_toggle_doors(it)
				return
			_select(it)
			return
		_deselect()
		return
	# house view: pick a room
	var r_hit := _raycast(1)
	if not r_hit.is_empty():
		var room = _room_from_collider(r_hit["collider"])
		if room != null:
			if room.state == RoomS.State.LOCKED:
				ui.toast("Эта комната ещё закрыта")
				sfx.play("error")
			else:
				_enter_room(room)

func _on_right_click() -> void:
	if placing != null:
		_cancel_placement()
		return
	if selected != null:
		_delete_item(selected)
		return
	if in_room:
		tool_kind = ""
		ui.set_active_tool("", "")

# -------------------------------------------------------------- ray helpers -
func _mouse_ground():
	var mp := get_viewport().get_mouse_position()
	var from := camera.project_ray_origin(mp)
	var dir := camera.project_ray_normal(mp)
	return Plane(Vector3.UP, 0.0).intersects_ray(from, dir)

func _raycast(mask: int) -> Dictionary:
	var mp := get_viewport().get_mouse_position()
	var from := camera.project_ray_origin(mp)
	var to := from + camera.project_ray_normal(mp) * 600.0
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.collision_mask = mask
	q.collide_with_areas = false
	return get_world_3d().direct_space_state.intersect_ray(q)

func _room_from_collider(col):
	if col == null or not col.has_meta("room_id"):
		return null
	return house.room_by_id(col.get_meta("room_id"))

func _item_from_collider(col):
	if col == null:
		return null
	var p = col.get_parent()
	if p != null and p.has_meta("def_id"):
		return p
	return null

# -------------------------------------------------------------- UI hooks ----
func _on_box_toggled(cat: String) -> void:
	sfx.play("click")
	if cat == "repair":
		ui.open_catalog(cat)
	else:
		ui.open_catalog(cat)

func _on_item_picked(_cat: String, id: String) -> void:
	start_placement(id)
	ui.close_catalog()

func _on_tool_picked(kind: String, id: String) -> void:
	tool_kind = kind
	tool_id = id
	ui.set_active_tool(kind, id)
	sfx.play("click")

func _on_move_pressed() -> void:
	if selected != null:
		_pick_up(selected)

func _on_remove_pressed() -> void:
	if selected != null:
		_delete_item(selected)

func _on_color_picked(color: Color) -> void:
	if selected != null:
		_recolor(selected, color)
		sfx.play("click")

func _on_rotate_left() -> void:
	_rotate_selected(deg_to_rad(45.0))

func _on_rotate_right() -> void:
	_rotate_selected(deg_to_rad(-45.0))

func _rotate_selected(amount: float) -> void:
	if selected == null:
		return
	selected.rotation.y = wrapf(selected.rotation.y + amount, -PI, PI)
	sfx.play("rotate", 1.0)

# --------------------------------------------------------------- placement --
func start_placement(id: String) -> void:
	if current_room == null:
		return
	var def: Dictionary = Cat.get_def(id)
	if def.is_empty():
		return
	var lv: int = def.get("level", 0)
	var cost: int = def.get("cost", 0)
	if lv > level:
		ui.toast("Откроется на уровне %d" % lv)
		sfx.play("error")
		return
	if cost > money:
		ui.toast("Не хватает монет (%d)" % cost)
		sfx.play("error")
		return
	if placing != null:
		_cancel_placement()
	money -= cost
	var node: Node3D = Cat.build(id)
	if node == null:
		return
	node.set_meta("def_id", id)
	node.set_meta("room", current_room.room_id)
	node.set_meta("floor", floor_index)
	node.set_meta("cost", cost)
	items_root.add_child(node)

	var aabb: AABB = Cat.compute_aabb(node)
	var size := aabb.size
	size.x = maxf(size.x, 0.1)
	size.y = maxf(size.y, 0.1)
	size.z = maxf(size.z, 0.1)
	var body := StaticBody3D.new()
	body.name = "Body"
	body.collision_layer = 0
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	cs.position = aabb.get_center()
	body.add_child(cs)
	node.add_child(body)

	placing = node
	placing_def_id = id
	placing_wall = def.get("wall", false)
	placing_mount = def.get("mount", 1.5)
	placing_yaw = 0.0
	placing_size = size
	_add_ghost(node, size)
	_update_placement()
	_update_hud()

func _add_ghost(node: Node3D, size: Vector3) -> void:
	var g := MeshInstance3D.new()
	g.name = "Ghost"
	var bm := BoxMesh.new()
	bm.size = Vector3(size.x, 0.03, size.z)
	g.mesh = bm
	g.position = Vector3(0, 0.02, 0)
	g.material_override = _ghost_mat
	node.add_child(g)

func _kill_ghost(node: Node3D) -> void:
	var g := node.get_node_or_null("Ghost")
	if g != null:
		g.queue_free()

func _confirm_placement() -> void:
	if placing == null:
		return
	var body := placing.get_node_or_null("Body") as StaticBody3D
	if body != null:
		body.collision_layer = 2
	_kill_ghost(placing)
	_placed.append(placing)
	current_room.items.append(placing)
	placing = null
	placing_def_id = ""
	sfx.play("place")
	_update_finish()
	_update_hud()

func _cancel_placement() -> void:
	if placing == null:
		return
	var cost: int = placing.get_meta("cost", 0)
	money += cost
	_kill_ghost(placing)
	placing.queue_free()
	placing = null
	placing_def_id = ""
	_update_hud()

func _pick_up(item: Node3D) -> void:
	if item == null:
		return
	var id: String = str(item.get_meta("def_id", ""))
	if id == "":
		return
	_deselect()
	var rid: String = str(item.get_meta("room", ""))
	var room: RoomS = house.room_by_id(rid)
	if room != null:
		room.items.erase(item)
	_placed.erase(item)
	var body := item.get_node_or_null("Body") as StaticBody3D
	if body != null:
		body.collision_layer = 0
	placing = item
	placing_def_id = id
	var def: Dictionary = Cat.get_def(id)
	placing_wall = def.get("wall", false)
	placing_mount = def.get("mount", 1.5)
	placing_yaw = item.rotation.y
	var aabb: AABB = Cat.compute_aabb(item)
	placing_size = aabb.size
	if item.get_node_or_null("Ghost") == null:
		_add_ghost(item, aabb.size)
	sfx.play("pickup")
	_update_finish()
	_update_placement()

func _delete_item(item: Node3D) -> void:
	if item == null:
		return
	if item == placing:
		_cancel_placement()
		return
	if item == selected:
		_deselect()
	var rid: String = str(item.get_meta("room", ""))
	var room: RoomS = house.room_by_id(rid)
	if room != null:
		room.items.erase(item)
	_placed.erase(item)
	item.queue_free()
	sfx.play("pickup", 0.8)
	_update_finish()
	_update_hud()

func _apply_tool(room: RoomS) -> void:
	if room == null:
		return
	if tool_kind == "wallpaper":
		room.set_wallpaper(tool_id)
	elif tool_kind == "floor":
		room.set_floor(tool_id)
	sfx.play("place", 1.2)
	_update_finish()

# -------------------------------------------------- placement solver (free) -
func _update_placement() -> void:
	if placing == null or current_room == null:
		return
	var g = _mouse_ground()
	if g == null:
		return
	var p: Vector3 = g
	p.x = round(p.x / GRID) * GRID
	p.z = round(p.z / GRID) * GRID
	var hx := placing_size.x / 2.0
	var hz := placing_size.z / 2.0

	if placing_wall:
		var w := _nearest_wall(p)
		if w.is_empty():
			return
		var n: Vector3 = w["normal"]
		var along := clampf(p.x, float(w["min"]), float(w["max"])) if w["axis"] == "z" else clampf(p.z, float(w["min"]), float(w["max"]))
		var wp := _wall_point(w, along)
		var pos := wp + n * (hz + 0.01)
		placing.position = Vector3(round(pos.x / GRID) * GRID, placing_mount, round(pos.z / GRID) * GRID)
		placing.rotation = Vector3(0, atan2(n.x, n.z), 0)
		return

	# Furniture snapping for small decor items: check if placing a decor item
	# and if a nightstand or table is nearby, snap to furniture top
	var placing_def: Dictionary = Cat.get_def(placing_def_id)
	var placing_cat: String = placing_def.get("cat", "")
	var snap_y: float = -1.0
	if placing_cat == "decor":
		for furniture in current_room.items:
			var furn_def_id: String = furniture.get_meta("def_id", "")
			if "nightstand" in furn_def_id or "table" in furn_def_id:
				var furn_aabb: AABB = Cat.compute_aabb(furniture)
				var furn_top_y: float = furn_aabb.position.y + furn_aabb.size.y
				var furn_pos: Vector3 = furniture.global_position
				if abs(p.x - furn_pos.x) < 0.3 and abs(p.z - furn_pos.z) < 0.3:
					snap_y = furn_top_y
					break

	var ex := hx
	var ez := hz
	if not is_zero_approx(fmod(absf(placing_yaw), PI)):
		ex = hz
		ez = hx
	var rect: Rect2 = current_room.world_rect()
	p.x = clampf(p.x, rect.position.x + ex, rect.end.x - ex)
	p.z = clampf(p.z, rect.position.y + ez, rect.end.y - ez)
	if snap_y >= 0.0:
		placing.position = Vector3(p.x, snap_y, p.z)
	else:
		placing.position = Vector3(p.x, placing_mount, p.z)
	placing.rotation = Vector3(0, placing_yaw, 0)

func _nearest_wall(p: Vector3) -> Dictionary:
	var best := {}
	var best_d := INF
	for w in current_room.walls_world():
		var n: Vector3 = w["normal"]
		var along := clampf(p.x, float(w["min"]), float(w["max"])) if w["axis"] == "z" else clampf(p.z, float(w["min"]), float(w["max"]))
		var d := absf((p - _wall_point(w, along)).dot(n))
		if d < best_d:
			best_d = d
			best = w
	return best

func _wall_point(w: Dictionary, along: float) -> Vector3:
	if w["axis"] == "z":
		return Vector3(along, 0, float(w["coord"]))
	return Vector3(float(w["coord"]), 0, along)

# --------------------------------------------------------------- selection --
func _select(item: Node3D) -> void:
	if item == null:
		_deselect()
		return
	if selected == item:
		return
	_deselect()
	selected = item
	_set_overlay(item, _sel_mat)
	ui.show_item_panel(str(Cat.get_def(str(item.get_meta("def_id", ""))).get("label", "")), _item_has_doors(item))
	sfx.play("click")

func _item_has_doors(item: Node3D) -> bool:
	if item == null:
		return false
	for c in item.get_children():
		if c is Node3D and c.has_meta("door"):
			return true
	return false

## Swing the doors of a wardrobe / fridge / drawer open or shut.
func _toggle_doors(item: Node3D) -> void:
	var any := false
	for c in item.get_children():
		if c is Node3D and c.has_meta("door"):
			var d := c as Node3D
			var is_open := absf(d.rotation.y) > 0.05
			var target := 0.0 if is_open else float(d.get_meta("open_angle", deg_to_rad(105.0)))
			var tw := create_tween()
			tw.tween_property(d, "rotation:y", target, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			any = true
	if any:
		sfx.play("click")

func _on_door_pressed() -> void:
	if selected != null:
		_toggle_doors(selected)

func _deselect() -> void:
	if selected != null:
		_set_overlay(selected, null)
	selected = null
	ui.hide_item_panel()

func _recolor(item: Node3D, color: Color) -> void:
	var meshes: Array = []
	_collect_meshes(item, meshes)
	for m in meshes:
		var mi := m as MeshInstance3D
		if mi.get_meta("tint", false):
			mi.material_override = Cat.mat(color, str(mi.get_meta("kind", "matte")))

func _set_overlay(item: Node3D, mat) -> void:
	var meshes: Array = []
	_collect_meshes(item, meshes)
	for m in meshes:
		(m as MeshInstance3D).material_overlay = mat

func _collect_meshes(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is MeshInstance3D:
			out.append(c)
		_collect_meshes(c, out)

# ------------------------------------------------------------------ update --
func _process(delta: float) -> void:
	if in_room and current_room != null:
		current_room.update_view(camera.global_position)
	if in_room:
		var ty := 0.0
		var tp := 0.0
		if Input.is_key_pressed(KEY_LEFT):
			ty += 1.7
		if Input.is_key_pressed(KEY_RIGHT):
			ty -= 1.7
		if Input.is_key_pressed(KEY_UP):
			tp -= 1.1
		if Input.is_key_pressed(KEY_DOWN):
			tp += 1.1
		if not is_zero_approx(ty) or not is_zero_approx(tp):
			camera.turn(ty * delta, tp * delta)
	var rot := 0.0
	if Input.is_key_pressed(KEY_Q):
		rot += 1.0
	if Input.is_key_pressed(KEY_E):
		rot -= 1.0
	if not is_zero_approx(rot):
		_rotate_current(rot * 1.9 * delta)
	if placing != null:
		_update_placement()

## Free rotation: turn the item under the cursor (while placing) or the
## selected item, smoothly through a full 360°.
func _rotate_current(amount: float) -> void:
	if placing != null:
		placing_yaw = wrapf(placing_yaw + amount, -PI, PI)
		_update_placement()
	elif selected != null:
		selected.rotation.y = wrapf(selected.rotation.y + amount, -PI, PI)

## Flip (mirror) the item being placed or the selected one — like turning a piece
## of furniture around to face the other way.
func _flip_current() -> void:
	var target: Node3D = placing if placing != null else selected
	if target == null:
		return
	target.scale.x = -target.scale.x
	sfx.play("rotate", 1.3)
