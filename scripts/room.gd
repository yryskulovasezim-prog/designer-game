class_name Room
extends Node3D

## One room: floor + walls (with windows), skirting, ceiling, a ceiling lamp with
## a wall light switch, a floating name label and a plain grey 2D padlock while
## locked. Rooms can be any size, so the house is not a uniform grid.

const Cat := preload("res://scripts/catalog.gd")

enum State { LOCKED, ACTIVE, DONE }

const TEX_M := 2.0
const WALL_H := 2.9
const T := 0.12

var room_id: String
var label: String
var interior: Vector2
var windows := 2          # 0 = none, 1 = back wall, 2 = back + side wall
var wallpaper_id := ""
var floor_id := ""
var state: int = State.LOCKED
var floor_index := 0
var slot := 0
var accent := Color(0.96, 0.93, 0.93)
var light_on := true
var items: Array = []

var _wall_data: Array = []
var _floor_mesh: MeshInstance3D
var _floor_mat: ShaderMaterial
var _body: StaticBody3D
var _lock: Node3D
var _ceil: MeshInstance3D
var _lamp: OmniLight3D
var _switch_knob: MeshInstance3D
var _name_lbl: Label3D
var _all_meshes: Array = []
var _dark_mat: StandardMaterial3D
var _active_mat: StandardMaterial3D
var _shown := true
var _interior_mode := false
var _lock_t := 0.0

func _init(p_id := "", p_label := "", p_size := Vector2(6, 5)) -> void:
	room_id = p_id
	label = p_label
	interior = p_size
	name = p_id

func build() -> void:
	_dark_mat = StandardMaterial3D.new()
	_dark_mat.albedo_color = Color(0.70, 0.74, 0.82, 0.42)
	_dark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_active_mat = StandardMaterial3D.new()
	_active_mat.albedo_color = Color(0.99, 0.76, 0.82, 0.22)
	_active_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_active_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var hx := interior.x / 2.0
	var hz := interior.y / 2.0

	# ---- floor ----
	var fm := BoxMesh.new()
	fm.size = Vector3(interior.x, 0.2, interior.y)
	_floor_mesh = MeshInstance3D.new()
	_floor_mesh.mesh = fm
	_floor_mesh.position = Vector3(0, -0.1, 0)
	_floor_mat = Cat.surface(Color(0.88, 0.79, 0.66), null, Vector2.ONE)
	_floor_mesh.material_override = _floor_mat
	add_child(_floor_mesh)
	_all_meshes.append(_floor_mesh)

	# ---- walls (0 = -z, 1 = +z, 2 = -x, 3 = +x) ----
	var wl := interior.x + 2.0 * T
	var dl := interior.y + 2.0 * T
	_add_wall(Vector3(wl, WALL_H, T), Vector3(0, WALL_H / 2.0, -hz - T / 2.0), wl, true, windows >= 1, Vector3(0, 0, -1))
	_add_wall(Vector3(wl, WALL_H, T), Vector3(0, WALL_H / 2.0, hz + T / 2.0), wl, true, false, Vector3(0, 0, 1))
	_add_wall(Vector3(T, WALL_H, dl), Vector3(-hx - T / 2.0, WALL_H / 2.0, 0), dl, false, windows >= 2, Vector3(-1, 0, 0))
	_add_wall(Vector3(T, WALL_H, dl), Vector3(hx + T / 2.0, WALL_H / 2.0, 0), dl, false, false, Vector3(1, 0, 0))

	_add_skirting()

	# ---- ceiling ----
	var cm := BoxMesh.new()
	cm.size = Vector3(interior.x + 2.0 * T, 0.14, interior.y + 2.0 * T)
	_ceil = MeshInstance3D.new()
	_ceil.mesh = cm
	_ceil.position = Vector3(0, WALL_H + 0.07, 0)
	_ceil.material_override = Cat.surface(Color(1.0, 0.99, 0.97), null, Vector2.ONE)
	_ceil.visible = false
	add_child(_ceil)

	# ---- collision ----
	_body = StaticBody3D.new()
	_body.name = "Body"
	_body.collision_layer = 1
	_body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(interior.x, WALL_H, interior.y)
	cs.shape = sh
	cs.position = Vector3(0, WALL_H / 2.0, 0)
	_body.add_child(cs)
	_body.set_meta("room_id", room_id)
	add_child(_body)

	_build_lamp()
	_build_switch()
	_build_lock()
	_build_label()
	_refresh_look()
	_refresh_light()

# ---------------------------------------------------------------- geometry --
func _add_wall(size: Vector3, pos: Vector3, u_len: float, horizontal: bool, window: bool, out: Vector3) -> void:
	if not window:
		_wall_piece(size, pos, u_len, out)
		return
	var y0 := 0.95
	var wh := 1.05
	var ww := 1.35
	_wall_piece(Vector3(size.x, y0, size.z), pos + Vector3(0, -WALL_H / 2.0 + y0 / 2.0, 0), u_len, out)
	var above_h := WALL_H - y0 - wh
	_wall_piece(Vector3(size.x, above_h, size.z), pos + Vector3(0, y0 + wh + above_h / 2.0 - WALL_H / 2.0, 0), u_len, out)
	var L := size.x if horizontal else size.z
	var side := (L - ww) / 2.0
	var off := (ww + side) / 2.0
	for s in [-1.0, 1.0]:
		var d := Vector3(s * off, y0 + wh / 2.0 - WALL_H / 2.0, 0) if horizontal else Vector3(0, y0 + wh / 2.0 - WALL_H / 2.0, s * off)
		var sz := Vector3(side, wh, size.z) if horizontal else Vector3(size.x, wh, side)
		_wall_piece(sz, pos + d, side, out)
	_add_window(pos + Vector3(0, y0 + wh / 2.0 - WALL_H / 2.0, 0), horizontal, ww, wh)

func _wall_piece(size: Vector3, pos: Vector3, u_len: float, out: Vector3) -> void:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	var mat := Cat.surface(accent, null, Vector2.ONE)
	mi.material_override = mat
	add_child(mi)
	_wall_data.append({"mesh": mi, "mat": mat, "u": u_len, "v": WALL_H, "out": out})
	_all_meshes.append(mi)

func _add_window(center: Vector3, horizontal: bool, ww: float, wh: float) -> void:
	var frame_mat := Cat.mat(Color(0.98, 0.97, 0.95), "matte")
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.80, 0.90, 0.97, 0.30)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var fr := 0.07
	var ft := T + 0.05
	var axis := Vector3(1, 0, 0) if horizontal else Vector3(0, 0, 1)
	var top_sz := Vector3(ww + 2.0 * fr, fr, ft) if horizontal else Vector3(ft, fr, ww + 2.0 * fr)
	var side_sz := Vector3(fr, wh, ft) if horizontal else Vector3(ft, wh, fr)
	_add_pane(top_sz, center + Vector3(0, wh / 2.0 + fr / 2.0, 0), frame_mat)
	_add_pane(top_sz, center + Vector3(0, -(wh / 2.0 + fr / 2.0), 0), frame_mat)
	for s in [-1.0, 1.0]:
		_add_pane(side_sz, center + axis * (s * (ww / 2.0 + fr / 2.0)), frame_mat)
	_add_pane(Vector3(0.04, wh, ft) if horizontal else Vector3(ft, wh, 0.04), center, frame_mat)
	_add_pane(Vector3(ww, 0.04, ft) if horizontal else Vector3(ft, 0.04, ww), center, frame_mat)
	_add_pane(Vector3(ww, wh, 0.02) if horizontal else Vector3(0.02, wh, ww), center, glass_mat)

func _add_pane(sz: Vector3, p: Vector3, mat: Material) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = p
	mi.material_override = mat
	add_child(mi)

func _add_skirting() -> void:
	var hx := interior.x / 2.0
	var hz := interior.y / 2.0
	var wmat := Cat.surface(Color(0.99, 0.98, 0.97), null, Vector2.ONE)
	var parts := [
		[Vector3(interior.x, 0.15, 0.05), Vector3(0, 0.075, -hz + 0.03)],
		[Vector3(interior.x, 0.15, 0.05), Vector3(0, 0.075, hz - 0.03)],
		[Vector3(0.05, 0.15, interior.y), Vector3(-hx + 0.03, 0.075, 0)],
		[Vector3(0.05, 0.15, interior.y), Vector3(hx - 0.03, 0.075, 0)],
	]
	for p in parts:
		_add_pane(p[0], p[1], wmat)

# ---------------------------------------------------------- lamp & switch ---
func _build_lamp() -> void:
	_lamp = OmniLight3D.new()
	_lamp.position = Vector3(0, WALL_H - 0.4, 0)
	_lamp.light_color = Color(1.0, 0.93, 0.82)
	_lamp.omni_range = maxf(interior.x, interior.y) * 1.5
	_lamp.light_energy = 1.0
	_lamp.omni_attenuation = 1.0
	_lamp.shadow_enabled = false
	add_child(_lamp)

	var sh := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.17
	sm.height = 0.34
	sm.radial_segments = 18
	sm.rings = 10
	sh.mesh = sm
	sh.scale = Vector3(1.0, 0.7, 1.0)
	sh.position = Vector3(0, WALL_H - 0.34, 0)
	sh.material_override = Cat.mat(Color(0.98, 0.96, 0.92), "matte")
	add_child(sh)

	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.albedo_color = Color(1.0, 0.95, 0.82)
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color(1.0, 0.88, 0.62)
	bulb_mat.emission_energy_multiplier = 1.4
	var bulb := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = 0.09
	bm.height = 0.18
	bulb.mesh = bm
	bulb.position = Vector3(0, WALL_H - 0.46, 0)
	bulb.material_override = bulb_mat
	add_child(bulb)

func _build_switch() -> void:
	var body := StaticBody3D.new()
	body.name = "Switch"
	body.collision_layer = 2
	body.collision_mask = 0
	body.set_meta("switch", true)
	body.set_meta("room_id", room_id)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.18, 0.26, 0.14)
	cs.shape = sh
	body.add_child(cs)
	var plate := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.17, 0.25, 0.04)
	plate.mesh = bm
	plate.material_override = Cat.mat(Color(0.98, 0.97, 0.95), "matte")
	body.add_child(plate)
	_switch_knob = MeshInstance3D.new()
	var km := BoxMesh.new()
	km.size = Vector3(0.075, 0.13, 0.03)
	_switch_knob.mesh = km
	_switch_knob.position = Vector3(0, 0.03, 0.035)
	_switch_knob.material_override = Cat.mat(Color(0.86, 0.87, 0.89), "matte")
	body.add_child(_switch_knob)
	body.position = Vector3(-interior.x / 2.0 + 0.55, 1.25, -interior.y / 2.0 + 0.10)
	add_child(body)

func toggle_light() -> void:
	light_on = not light_on
	if _switch_knob != null:
		_switch_knob.rotation.x = -0.32 if light_on else 0.32
	_refresh_light()

func _refresh_light() -> void:
	if _lamp != null:
		if not light_on or not _shown:
			_lamp.light_energy = 0.0
		else:
			_lamp.light_energy = 1.15 if _interior_mode else 0.45

# ------------------------------------------------------------------- lock ---
func _build_lock() -> void:
	_lock = Node3D.new()
	_lock.name = "Lock"
	var tex := Cat.texture("lock_grey")
	var spr := Sprite3D.new()
	spr.name = "Icon"
	spr.texture = tex
	spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	spr.shaded = false
	spr.transparent = true
	spr.modulate = Color(1.0, 1.0, 1.0, 0.92)
	if tex != null:
		spr.pixel_size = 0.95 / float(tex.get_height())
	_lock.add_child(spr)
	_lock.position = Vector3(0, 1.25, 0)
	add_child(_lock)

func _build_label() -> void:
	_name_lbl = Label3D.new()
	_name_lbl.name = "Name"
	_name_lbl.text = label
	_name_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name_lbl.font_size = 90
	_name_lbl.pixel_size = 0.0042
	_name_lbl.modulate = Color(0.34, 0.29, 0.34)
	_name_lbl.outline_size = 20
	_name_lbl.outline_modulate = Color(1, 1, 1, 0.92)
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Comic Sans MS", "Chalkboard SE", "Arial Unicode MS", "Arial"])
	_name_lbl.font = f
	_name_lbl.position = Vector3(0, WALL_H + 0.6, 0)
	_name_lbl.visible = false
	add_child(_name_lbl)

func _process(delta: float) -> void:
	if _lock != null and _lock.visible:
		_lock_t += delta
		_lock.position.y = 1.25 + sin(_lock_t * 1.7) * 0.06

# --------------------------------------------------------------- states -----
func set_state(s: int) -> void:
	state = s
	_refresh_look()

func set_shown(on: bool) -> void:
	_shown = on
	visible = on
	if _body != null:
		_body.collision_layer = 1 if on else 0
	_show_all_walls()
	_refresh_look()
	_refresh_light()

## Interior mode: ceiling shown, name label hidden, walls may be culled later so
## the player can look at the room from outside / above.
func set_interior(on: bool) -> void:
	_interior_mode = on
	if _ceil != null:
		_ceil.visible = on
	_show_all_walls()
	_refresh_look()
	_refresh_light()

func _show_all_walls() -> void:
	for w in _wall_data:
		(w["mesh"] as MeshInstance3D).visible = true

## Hide the walls between the camera and the room when looking from outside.
func update_view(cam_pos: Vector3) -> void:
	var local := cam_pos - global_position
	var hx := interior.x / 2.0 + T
	var hz := interior.y / 2.0 + T
	var inside := absf(local.x) < hx and absf(local.z) < hz and local.y > -0.3 and local.y < WALL_H + 0.35
	for w in _wall_data:
		var m: MeshInstance3D = w["mesh"]
		if inside:
			m.visible = true
		else:
			var out: Vector3 = w["out"]
			m.visible = (cam_pos - m.global_position).normalized().dot(out) < -0.08

func _refresh_look() -> void:
	var overlay = null
	if state == State.LOCKED:
		overlay = _dark_mat
	elif state == State.ACTIVE:
		overlay = _active_mat
	for m in _all_meshes:
		(m as MeshInstance3D).material_overlay = overlay
	if _lock != null:
		_lock.visible = _shown and state == State.LOCKED
	if _name_lbl != null:
		_name_lbl.visible = _shown and not _interior_mode

# -------------------------------------------------------------- finishes ----
func set_wallpaper(id: String) -> void:
	wallpaper_id = id
	var tex := Cat.texture(id) if id != "" else null
	for w in _wall_data:
		var mat: ShaderMaterial = w["mat"]
		if tex != null:
			mat.set_shader_parameter("tex", tex)
			mat.set_shader_parameter("uv_scale", Vector2(float(w["u"]) / TEX_M, float(w["v"]) / TEX_M))
			mat.set_shader_parameter("albedo", Color.WHITE)
		else:
			mat.set_shader_parameter("tex", Cat.white())
			mat.set_shader_parameter("uv_scale", Vector2.ONE)
			mat.set_shader_parameter("albedo", accent)

func set_floor(id: String) -> void:
	floor_id = id
	var tex := Cat.texture(id) if id != "" else null
	if tex != null:
		_floor_mat.set_shader_parameter("tex", tex)
		_floor_mat.set_shader_parameter("uv_scale", Vector2(interior.x / TEX_M, interior.y / TEX_M))
		_floor_mat.set_shader_parameter("albedo", Color.WHITE)
	else:
		_floor_mat.set_shader_parameter("tex", Cat.white())
		_floor_mat.set_shader_parameter("uv_scale", Vector2.ONE)
		_floor_mat.set_shader_parameter("albedo", Color(0.88, 0.79, 0.66))

func is_finished() -> bool:
	return wallpaper_id != "" and floor_id != ""

# -------------------------------------------------------------- geometry ----
func world_rect() -> Rect2:
	var gp := global_position
	return Rect2(gp.x - interior.x / 2.0, gp.z - interior.y / 2.0, interior.x, interior.y)

## Inner faces of the four walls, in world space (for wall-mounted snapping).
func walls_world() -> Array:
	var gp := global_position
	var hx := interior.x / 2.0
	var hz := interior.y / 2.0
	return [
		{"normal": Vector3(0, 0, 1), "axis": "z", "coord": gp.z - hz, "min": gp.x - hx, "max": gp.x + hx},
		{"normal": Vector3(0, 0, -1), "axis": "z", "coord": gp.z + hz, "min": gp.x - hx, "max": gp.x + hx},
		{"normal": Vector3(1, 0, 0), "axis": "x", "coord": gp.x - hx, "min": gp.z - hz, "max": gp.z + hz},
		{"normal": Vector3(-1, 0, 0), "axis": "x", "coord": gp.x + hx, "min": gp.z - hz, "max": gp.z + hz},
	]