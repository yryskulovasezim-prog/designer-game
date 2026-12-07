class_name House
extends Node3D

## Builds the house. Rooms have DIFFERENT sizes and purposes (a wide living room,
## a narrow toilet...), laid out in rows with gaps, so the footprint is not a
## boring uniform grid.

const RoomS := preload("res://scripts/room.gd")
const Cat := preload("res://scripts/catalog.gd")

const ACCENTS := [
	Color(0.98, 0.60, 0.70),
	Color(0.56, 0.88, 0.64),
	Color(0.58, 0.76, 0.99),
	Color(0.74, 0.63, 0.98),
	Color(0.99, 0.83, 0.44),
	Color(0.48, 0.89, 0.91),
	Color(0.99, 0.68, 0.52),
]

const FLOOR_GAP := 3.9    # vertical distance between floors
const GAP := 0.6          # gap between neighbouring rooms

## Purpose -> footprint. The bigger the room, the more it can hold.
const ROOM_TYPES := [
	{"label": "Гостиная", "size": Vector2(7.2, 5.8), "win": 2},
	{"label": "Кухня", "size": Vector2(6.2, 5.2), "win": 2},
	{"label": "Спальня", "size": Vector2(5.6, 4.8), "win": 1},
	{"label": "Детская", "size": Vector2(4.8, 4.4), "win": 1},
	{"label": "Кабинет", "size": Vector2(4.4, 4.0), "win": 1},
	{"label": "Ванная", "size": Vector2(3.6, 4.2), "win": 1},
	{"label": "Туалет", "size": Vector2(2.6, 3.2), "win": 1},
]

var difficulty := 1
var floors: Array = []  # Array of Array[Room]
var rooms: Array = []   # flat
var slabs: Array = []

func build(diff: int) -> void:
	difficulty = diff
	for c in get_children():
		remove_child(c)
		c.queue_free()
	floors.clear()
	rooms.clear()
	slabs.clear()

	var plan := _plan(diff)
	for fi in range(plan.size()):
		var count: int = plan[fi]
		var rows: Array = _rows_for(count)
		var arr: Array = []
		var z_cursor := 0.0
		for row in rows:
			var depth := 0.0
			var total_w := 0.0
			for it in row:
				depth = maxf(depth, (it["size"] as Vector2).y)
				total_w += (it["size"] as Vector2).x
			total_w += GAP * float(row.size() - 1)
			var x_cursor := -total_w / 2.0
			for it in row:
				var sz: Vector2 = it["size"]
				var idx: int = it["index"]
				var room: Node3D = RoomS.new("f%d_r%d" % [fi, idx], it["label"], sz)
				room.floor_index = fi
				room.slot = idx
				room.windows = int(it.get("win", 1))
				room.accent = ACCENTS[(fi * 3 + idx) % ACCENTS.size()]
				room.position = Vector3(x_cursor + sz.x / 2.0, fi * FLOOR_GAP, z_cursor + sz.y / 2.0)
				room.build()
				add_child(room)
				arr.append(room)
				rooms.append(room)
				x_cursor += sz.x + GAP
			z_cursor += depth + GAP

		_center_floor(arr)
		# nearest-to-camera room first, so the active room is always in front
		arr.sort_custom(func(a, b): return (a.position.x + a.position.z) > (b.position.x + b.position.z))
		_build_slab(fi, arr)
		floors.append(arr)

func _rows_for(count: int) -> Array:
	var rows: Array = []
	var row: Array = []
	var row_w := 0.0
	for i in range(count):
		var t: Dictionary = ROOM_TYPES[i % ROOM_TYPES.size()]
		var w: float = (t["size"] as Vector2).x
		if row.size() > 0 and row_w + w > 15.5:
			rows.append(row)
			row = []
			row_w = 0.0
		row.append({"label": t["label"], "size": t["size"], "win": t.get("win", 1), "index": i})
		row_w += w + GAP
	if row.size() > 0:
		rows.append(row)
	return rows

func _center_floor(arr: Array) -> void:
	if arr.is_empty():
		return
	var minv := Vector2(INF, INF)
	var maxv := Vector2(-INF, -INF)
	for r in arr:
		var hs: Vector2 = r.interior / 2.0
		minv.x = minf(minv.x, r.position.x - hs.x)
		minv.y = minf(minv.y, r.position.z - hs.y)
		maxv.x = maxf(maxv.x, r.position.x + hs.x)
		maxv.y = maxf(maxv.y, r.position.z + hs.y)
	var c := (minv + maxv) / 2.0
	for r in arr:
		r.position.x -= c.x
		r.position.z -= c.y

func _build_slab(fi: int, arr: Array) -> void:
	var minv := Vector2(INF, INF)
	var maxv := Vector2(-INF, -INF)
	for r in arr:
		var hs: Vector2 = r.interior / 2.0
		minv.x = minf(minv.x, r.position.x - hs.x)
		minv.y = minf(minv.y, r.position.z - hs.y)
		maxv.x = maxf(maxv.x, r.position.x + hs.x)
		maxv.y = maxf(maxv.y, r.position.z + hs.y)
	var slab := MeshInstance3D.new()
	var sm := BoxMesh.new()
	sm.size = Vector3(maxv.x - minv.x + 1.2, 0.5, maxv.y - minv.y + 1.2)
	slab.mesh = sm
	slab.position = Vector3((minv.x + maxv.x) / 2.0, fi * FLOOR_GAP - 0.4, (minv.y + maxv.y) / 2.0)
	slab.material_override = Cat.surface(Color(0.90, 0.87, 0.83), null, Vector2.ONE)
	add_child(slab)
	slabs.append(slab)

func _plan(diff: int) -> Array:
	match diff:
		1: return [3, 2]
		2: return [4, 3]
		3: return [5, 4]
		_: return [6, 5]

func floor_count() -> int:
	return floors.size()

func rooms_of(fi: int) -> Array:
	return floors[fi] if fi >= 0 and fi < floors.size() else []

func floor_center(fi: int) -> Vector3:
	var arr := rooms_of(fi)
	if arr.is_empty():
		return Vector3.ZERO
	var c := Vector3.ZERO
	for r in arr:
		c += r.position
	return c / float(arr.size())

## Radius (xz) of a floor, used to frame the camera.
func floor_radius(fi: int) -> float:
	var arr := rooms_of(fi)
	var m := 3.0
	for r in arr:
		var hs: Vector2 = r.interior
		m = maxf(m, absf(r.position.x) + hs.x * 0.6)
		m = maxf(m, absf(r.position.z) + hs.y * 0.6)
	return m

func room_by_id(rid: String):
	for r in rooms:
		if r.room_id == rid:
			return r
	return null

func show_floor_slab(fi: int) -> void:
	for i in range(slabs.size()):
		slabs[i].visible = (i == fi)
