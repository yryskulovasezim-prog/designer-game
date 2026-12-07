class_name Catalog
extends RefCounted

## Aesthetic Furniture Catalog.
## Cute pastel styling inspired by cozy interior decor & Animal Crossing,
## with soft rounded shapes, warm pastel palettes, and charming details.

const TOON := preload("res://scripts/toon.gdshader")
const TEX_M := 2.0

# --------------------------------------------------------------- palette ----
const C_WOOD_L := Color(0.92, 0.84, 0.70)      # Light Birch
const C_WOOD_M := Color(0.82, 0.68, 0.52)      # Honey Oak
const C_WOOD_D := Color(0.60, 0.46, 0.35)      # Warm Walnut
const C_WALNUT := Color(0.46, 0.34, 0.25)
const C_WHITE := Color(0.98, 0.98, 0.98)
const C_CREAM := Color(0.98, 0.95, 0.90)       # Butter Cream
const C_BEIGE := Color(0.93, 0.88, 0.82)
const C_SAKURA := Color(1.0, 0.84, 0.89)       # Sakura Pink
const C_PINK := Color(0.96, 0.68, 0.76)         # Strawberry Milk
const C_PEACH := Color(1.0, 0.86, 0.78)        # Cute Peach
const C_CORAL := Color(0.95, 0.64, 0.58)
const C_TERRA := Color(0.88, 0.50, 0.40)
const C_BUTTER := Color(1.0, 0.94, 0.74)       # Buttercup Yellow
const C_MUSTARD := Color(0.94, 0.78, 0.38)
const C_MINT := Color(0.78, 0.94, 0.86)         # Mint Green
const C_SAGE := Color(0.70, 0.84, 0.70)        # Soft Sage
const C_SAGE_D := Color(0.44, 0.62, 0.46)
const C_SKY := Color(0.80, 0.90, 1.0)           # Baby Sky Blue
const C_BLUE := Color(0.60, 0.78, 0.92)
const C_NAVY := Color(0.35, 0.45, 0.65)
const C_LILAC := Color(0.90, 0.82, 0.98)       # Pastel Lilac
const C_LAV := Color(0.76, 0.68, 0.92)         # Lavender
const C_TEAL := Color(0.46, 0.78, 0.78)
const C_OLIVE := Color(0.68, 0.70, 0.44)
const C_BROWN := Color(0.58, 0.42, 0.30)       # Teddy Bear Brown
const C_TAN := Color(0.84, 0.72, 0.58)         # Fawn Tan
const C_GRAY_L := Color(0.93, 0.93, 0.95)
const C_GRAY := Color(0.75, 0.75, 0.78)
const C_GRAY_D := Color(0.52, 0.52, 0.56)
const C_BLACK := Color(0.24, 0.24, 0.28)
const C_METAL := Color(0.86, 0.88, 0.90)
const C_GOLD := Color(0.92, 0.78, 0.48)        # Warm Rose Gold / Brass

const COLORS := {
	"Белый": C_WHITE,
	"Кремовый": C_CREAM,
	"Бежевый": C_BEIGE,
	"Сакура": C_SAKURA,
	"Розовый": C_PINK,
	"Персик": C_PEACH,
	"Сливочный": C_BUTTER,
	"Мята": C_MINT,
	"Шалфей": C_SAGE,
	"Небесный": C_SKY,
	"Голубой": C_BLUE,
	"Сирень": C_LILAC,
	"Лаванда": C_LAV,
	"Светлое дерево": C_WOOD_L,
	"Тёплый дуб": C_WOOD_M,
	"Орех": C_WOOD_D,
	"Мишка Тедди": C_TAN,
	"Серый": C_GRAY,
	"Золото": C_GOLD,
}

const WALLPAPERS := {
	"wp_bears_pastel": "Мишки пастель 🧸",
	"wp_flowers_and_bears": "Цветочки и мишки 🌸",
	"wp_cloud_stars": "Облака и звёзды ☁️",
	"wp_botanical_chintz": "Ботанический ситец 🌿",
	"wp_vintage_floral": "Винтажные розы 🌹",
	"wp_starry_night": "Звёздная ночь ✨",
	"wp_floral": "Нежные цветы 🌷",
	"wp_beige": "Уютный крем 🍦",
	"wp_sage": "Шалфейный узор 🍃",
	"wp_blue_stripe": "Пастельная полоска 🎀",
	"wp_damask": "Нежный дамаск 👑",
	"wp_terracotta": "Тёплая терракота 🥐",
}

const FLOORS := {
	"fl_oak": "Светлый паркет 🪵",
	"fl_walnut": "Тёплый орех 🌰",
	"fl_tile": "Светлая плитка 🪟",
	"fl_carpet2": "Мягкий ковролин ☁️",
	"fl_terrazzo": "Пастельное терраццо 🍧",
	"fl_marble": "Белый мрамор 🏛️",
}

static func tex_path(id: String) -> String:
	return "res://assets/generated/%s.png" % id

static func texture(id: String) -> Texture2D:
	var p := tex_path(id)
	if ResourceLoader.exists(p):
		return load(p) as Texture2D
	return null

# ------------------------------------------------------------- materials ----
const TEXES := {
	"plain": "",
	"wood": "tex_wood",
	"fabric": "tex_fabric",
	"matte": "tex_matte",
	"metal": "tex_metal",
	"marble": "tex_marble",
}
const UVS := {
	"plain": 1.0,
	"wood": 3.0,
	"fabric": 4.0,
	"matte": 3.0,
	"metal": 4.0,
	"marble": 2.0,
}

static var _white_tex: ImageTexture
static var _tex_cache: Dictionary = {}
static var _mat_cache: Dictionary = {}

static func white() -> ImageTexture:
	if _white_tex == null:
		var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
		img.fill(Color.WHITE)
		_white_tex = ImageTexture.create_from_image(img)
	return _white_tex

static func _tex(kind: String) -> Texture2D:
	var id: String = TEXES.get(kind, "")
	if id == "":
		return white()
	if not _tex_cache.has(id):
		_tex_cache[id] = texture(id)
	if _tex_cache[id] == null:
		return white()
	return _tex_cache[id]

static func mat(color: Color, kind := "matte") -> ShaderMaterial:
	var key := color.to_html() + "|" + kind
	if not _mat_cache.has(key):
		var m := ShaderMaterial.new()
		m.shader = TOON
		m.set_shader_parameter("albedo", color)
		m.set_shader_parameter("tex", _tex(kind))
		var u: float = UVS.get(kind, 1.0)
		m.set_shader_parameter("uv_scale", Vector2(u, u))
		_mat_cache[key] = m
	return _mat_cache[key]

static func surface(color: Color, tex: Texture2D, uv: Vector2) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = TOON
	m.set_shader_parameter("albedo", color)
	m.set_shader_parameter("tex", tex if tex != null else white())
	m.set_shader_parameter("uv_scale", uv)
	return m

static func _pick(arr: Array, i: int) -> Color:
	return arr[i % arr.size()]

# ---------------------------------------------------------- mesh helpers ----
static func _mi(mesh: Mesh, pos: Vector3, color: Color, kind: String, rot := Vector3.ZERO, tint := true) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.position = pos
	n.rotation = rot
	n.material_override = mat(color, kind)
	n.set_meta("tint", tint)
	n.set_meta("kind", kind)
	return n

static func _box(size: Vector3, pos: Vector3, color: Color, kind := "matte", rot := Vector3.ZERO, tint := true) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mi(m, pos, color, kind, rot, tint)

static func _cyl(rt: float, rb: float, h: float, pos: Vector3, color: Color, kind := "wood", rot := Vector3.ZERO, sides := 16, tint := true) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = rt
	m.bottom_radius = rb
	m.height = h
	m.radial_segments = sides
	m.rings = 0
	return _mi(m, pos, color, kind, rot, tint)

static func _ball(r: float, pos: Vector3, color: Color, kind := "matte", tint := true) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 18
	m.rings = 10
	return _mi(m, pos, color, kind, Vector3.ZERO, tint)

## Soft squashed sphere - for cushions, poufs, rugs, fluffy details.
static func _soft(size: Vector3, pos: Vector3, color: Color, kind := "fabric", rot := Vector3.ZERO, tint := true) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 20
	m.rings = 12
	var n := _mi(m, pos, color, kind, rot, tint)
	n.scale = size
	return n

static func _door(w: float, h: float, thick: float, hinge: Vector3, dx: float, color: Color, kind := "wood", open_deg := 105.0) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = "Door"
	pivot.set_meta("door", true)
	pivot.position = hinge
	pivot.set_meta("open_angle", -dx * deg_to_rad(open_deg))
	pivot.add_child(_box(Vector3(w, h, thick), Vector3(dx * w / 2.0, 0.0, 0.0), color, kind))
	pivot.add_child(_ball(0.026, Vector3(dx * (w - 0.06), 0.0, thick * 0.5 + 0.02), C_GOLD, "metal"))
	return pivot

static func _legs(hw: float, hd: float, h: float, color: Color, kind := "wood") -> Array:
	var out: Array = []
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			out.append(_cyl(0.028, 0.022, h, Vector3(sx * hw, h / 2.0, sz * hd), color, kind, Vector3.ZERO, 10))
	return out

# ------------------------------------------------------------ aabb ----------
static func compute_aabb(root: Node3D) -> AABB:
	return _aabb_of(root, Transform3D.IDENTITY)

static func _aabb_of(n: Node, xf: Transform3D) -> AABB:
	var result := AABB()
	var first := true
	for c in n.get_children():
		var t := xf
		if c is Node3D:
			t = xf * (c as Node3D).transform
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
			var w: AABB = t * (c as MeshInstance3D).mesh.get_aabb()
			w.size = Vector3(absf(w.size.x), absf(w.size.y), absf(w.size.z))
			if first:
				result = w
				first = false
			else:
				result = result.merge(w)
		if c is Node3D and c.get_child_count() > 0:
			var sub := _aabb_of(c, t)
			if sub.size != Vector3.ZERO:
				if first:
					result = sub
					first = false
				else:
					result = result.merge(sub)
	return result

# =========================================================== families ======
static func _families() -> Array:
	return [
		# ---------------------------------------------------------- living --
		{"id": "sofa", "cat": "living", "names": ["Диван «Облако»", "Диван «Сакура»", "Диван «Сканди»"], "build": _b_sofa},
		{"id": "sofacorner", "cat": "living", "names": ["Угловой диван «Люкс»", "Угловой диван «Мята»"], "build": _b_sofacorner},
		{"id": "armchair", "cat": "living", "names": ["Кресло «Плюш»", "Кресло «Мишка»", "Кресло «Сканди»"], "build": _b_armchair},
		{"id": "pouf", "cat": "living", "names": ["Пуфик «Булочка»", "Пуфик «Зефир»"], "build": _b_pouf},
		{"id": "beanbag", "cat": "living", "names": ["Кресло-мешок «Мята»", "Кресло-мешок «Черника»"], "build": _b_beanbag},
		{"id": "coffee", "cat": "living", "names": ["Журнальный столик «Пряник»", "Столик «Пенёк»", "Столик «Марбл»"], "build": _b_coffee},
		{"id": "sideboard", "cat": "living", "names": ["Сервант «Классик»", "Сервант «Пастель»"], "build": _b_sideboard},
		{"id": "tv", "cat": "living", "names": ["ТВ-тумба «Дуб»", "Ретро-ТВ «Милашка»"], "build": _b_tv},
		{"id": "shelf", "cat": "living", "names": ["Стеллаж «Домик»", "Стеллаж «Лесенка»", "Этажерка «Лёгкая»"], "build": _b_shelf},
		{"id": "side", "cat": "living", "names": ["Столик «Крошка»", "Столик «Грибок»"], "build": _b_side},
		{"id": "fireplace", "cat": "living", "names": ["Камин «Уют»", "Камин «Мрамор»"], "build": _b_fireplace},

		# --------------------------------------------------------- bedroom --
		{"id": "bed", "cat": "bedroom", "names": ["Кровать «Зефир»", "Кровать «Облачко»", "Кровать «Сканди»", "Кровать «Принцесса»"], "build": _b_bed},
		{"id": "wardrobe", "cat": "bedroom", "names": ["Шкаф «Крем»", "Шкаф «Дуб»", "Шкаф «Сакура»"], "build": _b_wardrobe},
		{"id": "nightstand", "cat": "bedroom", "names": ["Тумбочка «Дуб»", "Тумбочка «Крем»", "Тумбочка «Ретро»", "Тумбочка «Ночная»"], "build": _b_nightstand},
		{"id": "dresser", "cat": "bedroom", "names": ["Комод «Классик»", "Комод «Воздушный»", "Комод «Розовый»"], "build": _b_dresser},
		{"id": "desk", "cat": "bedroom", "names": ["Письменный стол «Уют»", "Стол «Секретер»"], "build": _b_desk},
		{"id": "officechair", "cat": "bedroom", "names": ["Кресло «Бант»", "Стул «Сканди»"], "build": _b_officechair},
		{"id": "lamp", "cat": "bedroom", "names": ["Лампа «Грибок»", "Лампа «Шарик»", "Торшер «Лучик»"], "build": _b_lamp},
		{"id": "vanity", "cat": "bedroom", "names": ["Трюмо «Роза»", "Туалетный столик"], "build": _b_vanity},

		# --------------------------------------------------------- kitchen --
		{"id": "counter", "cat": "kitchen", "names": ["Тумба «Крем»", "Тумба «Дуб»", "Тумба «Мята»"], "build": _b_counter},
		{"id": "island", "cat": "kitchen", "names": ["Остров «Кухня»", "Остров «Дерево»"], "build": _b_island},
		{"id": "fridge", "cat": "kitchen", "names": ["Холодильник «Ретро»", "Холодильник «Крем»"], "build": _b_fridge},
		{"id": "stove", "cat": "kitchen", "names": ["Плита «Классик»", "Плита «Индукция»"], "build": _b_stove},
		{"id": "table", "cat": "kitchen", "names": ["Стол «Пряник»", "Стол «Овал»"], "build": _b_table},
		{"id": "chair", "cat": "kitchen", "names": ["Стул «Плюш»", "Стул «Венский»", "Стул «Дерево»"], "build": _b_chair},
		{"id": "stool", "cat": "kitchen", "names": ["Табурет «Пышка»", "Табурет «Булочка»"], "build": _b_stool},
		{"id": "barstool", "cat": "kitchen", "names": ["Барный стул «Бархат»", "Барный стул «Сканди»"], "build": _b_barstool},
		{"id": "upper", "cat": "kitchen", "wall": true, "mount": 0.0, "names": ["Шкафчик «Крем»", "Шкафчик «Открытый»"], "build": _b_upper},

		# ------------------------------------------------------------ bath --
		{"id": "tub", "cat": "bath", "names": ["Ванна «Пена»", "Ванна «Овал»"], "build": _b_tub},
		{"id": "shower", "cat": "bath", "names": ["Душевая кабина", "Душ «Уголок»"], "build": _b_shower},
		{"id": "sink", "cat": "bath", "names": ["Раковина «Тумбочка»", "Раковина «Пьедестал»"], "build": _b_sink},
		{"id": "toilet", "cat": "bath", "names": ["Унитаз «Компакт»", "Унитаз «Классик»"], "build": _b_toilet},
		{"id": "washer", "cat": "bath", "names": ["Стиральная машина «Снежок»"], "build": _b_washer},
		{"id": "mirror", "cat": "bath", "wall": true, "mount": 0.0, "names": ["Зеркало «Прямое»", "Зеркало «Круглое»"], "build": _b_mirror},

		# --------------------------------------------------------- children --
		{"id": "crib", "cat": "children", "names": ["Детская колыбель", "Кроватка «Облачко»"], "build": _b_crib},
		{"id": "toybox_c", "cat": "children", "names": ["Ящик с игрушками", "Корзина «Мишка»"], "build": _b_toybox_c},
		{"id": "table_chair_set", "cat": "children", "names": ["Столик «Зайки»", "Детский столик"], "build": _b_table_chair_set},
		{"id": "plush_teddy", "cat": "children", "names": ["Мишка Тедди", "Белый медвежонок"], "build": _b_plush_teddy},
		{"id": "plush_rabbit", "cat": "children", "names": ["Зайчик Пушок"], "build": _b_plush_rabbit},
		{"id": "plush_cat", "cat": "children", "names": ["Котик Мурзик"], "build": _b_plush_cat},
		{"id": "bookshelf_children", "cat": "children", "names": ["Детская полочка", "Стеллаж со сказками"], "build": _b_bookshelf_children},
		{"id": "growthchart", "cat": "children", "wall": true, "mount": 0.0, "names": ["Ростомер «Жирафик»"], "build": _b_growthchart},
		{"id": "nightlight", "cat": "children", "wall": true, "mount": 2.0, "names": ["Ночник «Звёздочка»", "Ночник «Луна»"], "build": _b_nightlight},
		{"id": "carpet_children", "cat": "children", "names": ["Коврик «Облачко»", "Коврик «Лапки»"], "build": _b_carpet_children},

		# ----------------------------------------------------------- decor --
		{"id": "desk_pc", "cat": "decor", "names": ["ПК «Милашка»", "Ноутбук «Сакура»"], "build": _b_desk_pc},
		{"id": "tea_set", "cat": "decor", "names": ["Чайный сет «Клубника»", "Кофейный поднос"], "build": _b_tea_set},
		{"id": "rug", "cat": "decor", "names": ["Ковёр «Ромашка»", "Ковёр «Облачко»", "Ковёр «Мишка»", "Ковёр «Пастель»"], "build": _b_rug},
		{"id": "plant", "cat": "decor", "names": ["Монстера в розовом", "Цветущий кактус", "Фикус в корзине", "Ваза с тюльпанами"], "build": _b_plant},
		{"id": "painting", "cat": "decor", "wall": true, "mount": 2.0, "names": ["Картина «Цветы»", "Картина «Пейзаж»", "Картина «Клубника»"], "build": _b_painting},
		{"id": "poster", "cat": "decor", "wall": true, "mount": 2.0, "names": ["Постер «Радуга»", "Постер «Котик»"], "build": _b_poster},
		{"id": "curtain", "cat": "decor", "wall": true, "mount": 2.0, "names": ["Шторы «Лён»", "Шторы «Пастель»"], "build": _b_curtain},
		{"id": "plush", "cat": "decor", "names": ["Мишка Тедди", "Зайка", "Котик"], "build": _b_plush},
		{"id": "books", "cat": "decor", "names": ["Стопка пастельных книг", "Книжки с закладками"], "build": _b_books},
		{"id": "vase", "cat": "decor", "names": ["Ваза «Капля»", "Ваза «Ребристая»", "Ваза «Мята»"], "build": _b_vase},
		{"id": "clock", "cat": "decor", "wall": true, "mount": 2.0, "names": ["Часы «Мишка»", "Часы «Минимал»"], "build": _b_clock},
		{"id": "shelfw", "cat": "decor", "wall": true, "mount": 2.0, "names": ["Полочка «Уют»", "Парящая полка"], "build": _b_shelfw},
		{"id": "candle", "cat": "decor", "names": ["Свеча «Уютный вечер»", "Аромадиффузор"], "build": _b_candle},
		{"id": "garland", "cat": "decor", "wall": true, "mount": 2.0, "names": ["Гирлянда «Флажки»", "Гирлянда «Звёздочки»"], "build": _b_garland},

		# --------------------------------------------------------- premium --
		{"id": "p_sofa", "cat": "premium", "level": 2, "cost": 45, "names": ["Королевский диван", "Диван «Бархат»"], "build": _b_psofa},
		{"id": "p_armchair", "cat": "premium", "level": 3, "cost": 40, "names": ["Кресло «Трон»", "Кресло «Бархат»"], "build": _b_parmchair},
		{"id": "p_bed", "cat": "premium", "level": 3, "cost": 75, "names": ["Кровать «Балдахин»", "Кровать «Резная»"], "build": _b_pbed},
		{"id": "p_table", "cat": "premium", "level": 3, "cost": 55, "names": ["Стол «Мрамор»", "Стол «Золотко»"], "build": _b_ptable},
		{"id": "p_chandelier", "cat": "premium", "level": 2, "cost": 60, "names": ["Люстра «Хрусталь»"], "build": _b_pchandelier},
		{"id": "p_piano", "cat": "premium", "level": 4, "cost": 95, "names": ["Белый рояль"], "build": _b_ppiano},
		{"id": "p_art", "cat": "premium", "wall": true, "mount": 2.0, "level": 2, "cost": 35, "names": ["Большая картина", "Золотое панно"], "build": _b_part},
		{"id": "p_bookshelf", "cat": "premium", "level": 3, "cost": 70, "names": ["Библиотека", "Витрина"], "build": _b_pbookshelf},
	]

static func _defs() -> Dictionary:
	var out := {}
	for fam in _families():
		var names: Array = fam["names"]
		var base: int = fam.get("level", 0)
		var cost: int = fam.get("cost", 0)
		for i in range(names.size()):
			var id: String = "%s_%d" % [fam["id"], i]
			out[id] = {
				"label": names[i], "cat": fam["cat"],
				"wall": fam.get("wall", false), "mount": fam.get("mount", 0.0),
				"level": base, "cost": cost, "style": i, "family": fam["id"],
				"build": fam["build"],
			}
	return out

static func get_def(id: String) -> Dictionary:
	return _defs().get(id, {})

static func cat_items(cat: String) -> Array:
	var out: Array = []
	var defs := _defs()
	for id in defs:
		var d: Dictionary = defs[id]
		if d.get("cat", "") == cat:
			out.append({"id": id, "label": d.get("label", id), "wall": d.get("wall", false), "level": d.get("level", 0), "cost": d.get("cost", 0)})
	return out

static func build(id: String) -> Node3D:
	var d: Dictionary = _defs().get(id, {})
	if d.is_empty():
		return null
	var cb: Callable = d["build"]
	var node: Node3D = cb.call(int(d.get("style", 0)))
	if node != null:
		node.name = id
	return node

# ============================================================ builders ======

# ----------------------------------------------------------------- LIVING ----
static func _b_sofa(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_SAKURA, C_BUTTER, C_MINT], s)
	var leg := s == 2
	var y := 0.12 if leg else 0.0
	r.add_child(_box(Vector3(1.95, 0.36, 0.88), Vector3(0, y + 0.20, 0), col, "fabric"))
	r.add_child(_box(Vector3(1.95, 0.52, 0.22), Vector3(0, y + 0.60, -0.33), col, "fabric"))
	r.add_child(_box(Vector3(0.20, 0.48, 0.88), Vector3(-0.87, y + 0.48, 0), col, "fabric"))
	r.add_child(_box(Vector3(0.20, 0.48, 0.88), Vector3(0.87, y + 0.48, 0), col, "fabric"))
	# Soft pillowy cushions
	r.add_child(_soft(Vector3(0.84, 0.18, 0.78), Vector3(-0.43, y + 0.44, 0.03), C_CREAM))
	r.add_child(_soft(Vector3(0.84, 0.18, 0.78), Vector3(0.43, y + 0.44, 0.03), C_CREAM))
	r.add_child(_soft(Vector3(0.76, 0.44, 0.18), Vector3(-0.43, y + 0.72, -0.24), C_CREAM))
	r.add_child(_soft(Vector3(0.76, 0.44, 0.18), Vector3(0.43, y + 0.72, -0.24), C_CREAM))
	# Cute decorative pastel throw cushion
	r.add_child(_soft(Vector3(0.32, 0.32, 0.14), Vector3(-0.65, y + 0.58, -0.16), C_SAKURA if s != 0 else C_BUTTER, "fabric", Vector3(0, 0.3, 0.2)))
	r.add_child(_soft(Vector3(0.30, 0.30, 0.12), Vector3(0.65, y + 0.58, -0.16), C_PEACH, "fabric", Vector3(0, -0.3, -0.2)))
	if leg:
		for l in _legs(0.82, 0.32, 0.12, C_WOOD_M):
			r.add_child(l)
	return r

static func _b_sofacorner(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_LILAC if s == 0 else C_MINT
	r.add_child(_box(Vector3(2.1, 0.36, 0.88), Vector3(0, 0.2, -0.2), col, "fabric"))
	r.add_child(_box(Vector3(0.88, 0.36, 0.88), Vector3(0.61, 0.2, 0.82), col, "fabric"))
	r.add_child(_box(Vector3(2.1, 0.52, 0.22), Vector3(0, 0.60, -0.53), col, "fabric"))
	r.add_child(_box(Vector3(0.22, 0.52, 1.55), Vector3(1.05, 0.60, 0.58), col, "fabric"))
	r.add_child(_soft(Vector3(1.8, 0.18, 0.76), Vector3(-0.05, 0.44, -0.18), C_CREAM))
	r.add_child(_soft(Vector3(0.76, 0.18, 0.78), Vector3(0.61, 0.44, 0.82), C_CREAM))
	r.add_child(_soft(Vector3(1.7, 0.44, 0.18), Vector3(-0.05, 0.72, -0.44), C_CREAM))
	# Throw pillow
	r.add_child(_soft(Vector3(0.34, 0.34, 0.14), Vector3(0.85, 0.60, 0.4), C_SAKURA, "fabric", Vector3(0, -0.4, 0)))
	return r

static func _b_armchair(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_SAKURA, C_PEACH, C_CREAM], s)
	var leg := s != 0
	var y := 0.12 if leg else 0.0
	r.add_child(_box(Vector3(0.86, 0.34, 0.84), Vector3(0, y + 0.18, 0), col, "fabric"))
	r.add_child(_box(Vector3(0.86, 0.54, 0.20), Vector3(0, y + 0.58, -0.32), col, "fabric"))
	r.add_child(_box(Vector3(0.18, 0.42, 0.84), Vector3(-0.34, y + 0.42, 0), col, "fabric"))
	r.add_child(_box(Vector3(0.18, 0.42, 0.84), Vector3(0.34, y + 0.42, 0), col, "fabric"))
	r.add_child(_soft(Vector3(0.52, 0.16, 0.60), Vector3(0, y + 0.40, 0.06), C_CREAM))
	if s == 1:
		# Cute bear ears on top of armchair!
		r.add_child(_ball(0.10, Vector3(-0.28, y + 0.88, -0.32), col, "fabric"))
		r.add_child(_ball(0.10, Vector3(0.28, y + 0.88, -0.32), col, "fabric"))
		r.add_child(_ball(0.06, Vector3(-0.28, y + 0.88, -0.30), C_CREAM, "fabric"))
		r.add_child(_ball(0.06, Vector3(0.28, y + 0.88, -0.30), C_CREAM, "fabric"))
	if leg:
		for l in _legs(0.28, 0.28, 0.12, C_WOOD_M):
			r.add_child(l)
	return r

static func _b_pouf(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_BUTTER if s == 0 else C_SAKURA
	r.add_child(_soft(Vector3(0.60, 0.38, 0.60), Vector3(0, 0.20, 0), col))
	r.add_child(_cyl(0.22, 0.22, 0.05, Vector3(0, 0.39, 0), col.lightened(0.1), "fabric", Vector3.ZERO, 20))
	r.add_child(_ball(0.05, Vector3(0, 0.42, 0), C_WHITE, "fabric"))
	return r

static func _b_beanbag(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_MINT if s == 0 else C_LILAC
	r.add_child(_soft(Vector3(0.88, 0.68, 0.88), Vector3(0, 0.34, 0), col))
	r.add_child(_ball(0.06, Vector3(0, 0.69, 0), col.darkened(0.1), "fabric"))
	return r

static func _b_coffee(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Rounded light oak coffee table with cute runner
		r.add_child(_box(Vector3(1.05, 0.05, 0.60), Vector3(0, 0.40, 0), C_WOOD_L, "wood"))
		r.add_child(_box(Vector3(0.38, 0.01, 0.62), Vector3(0, 0.43, 0), C_SAKURA, "fabric"))
		r.add_child(_cyl(0.04, 0.035, 0.09, Vector3(0.25, 0.48, 0.10), C_CREAM, "matte", Vector3.ZERO, 14))
		for l in _legs(0.44, 0.24, 0.38, C_WOOD_M):
			r.add_child(l)
	elif s == 1:
		# Birch stump slice with cute daisy
		r.add_child(_cyl(0.32, 0.36, 0.38, Vector3(0, 0.19, 0), C_WOOD_M, "wood", Vector3.ZERO, 22))
		r.add_child(_cyl(0.36, 0.36, 0.04, Vector3(0, 0.40, 0), C_WOOD_L, "wood", Vector3.ZERO, 22))
		r.add_child(_cyl(0.04, 0.03, 0.10, Vector3(0.05, 0.47, 0.05), C_WHITE, "matte", Vector3.ZERO, 12))
		r.add_child(_ball(0.03, Vector3(0.05, 0.54, 0.05), C_BUTTER))
	else:
		# White marble with gold legs
		r.add_child(_cyl(0.42, 0.42, 0.04, Vector3(0, 0.42, 0), C_WHITE, "marble", Vector3.ZERO, 24))
		r.add_child(_cyl(0.03, 0.03, 0.40, Vector3(0, 0.20, 0), C_GOLD, "metal", Vector3.ZERO, 12))
		r.add_child(_cyl(0.24, 0.24, 0.03, Vector3(0, 0.02, 0), C_GOLD, "metal", Vector3.ZERO, 20))
	return r

static func _b_sideboard(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_CREAM if s == 0 else C_SAKURA
	r.add_child(_box(Vector3(1.30, 0.70, 0.44), Vector3(0, 0.48, 0), col, "matte"))
	r.add_child(_box(Vector3(1.34, 0.04, 0.48), Vector3(0, 0.85, 0), C_WOOD_L, "wood"))
	r.add_child(_door(0.60, 0.60, 0.03, Vector3(-0.62, 0.48, 0.23), 1.0, col, "matte"))
	r.add_child(_door(0.60, 0.60, 0.03, Vector3(0.62, 0.48, 0.23), -1.0, col, "matte"))
	# Decorative items on top
	r.add_child(_cyl(0.05, 0.04, 0.15, Vector3(-0.35, 0.95, 0), C_MINT, "matte", Vector3.ZERO, 14))
	r.add_child(_box(Vector3(0.24, 0.06, 0.18), Vector3(0.30, 0.90, 0), C_PEACH, "matte"))
	for l in _legs(0.55, 0.16, 0.13, C_WOOD_M):
		r.add_child(l)
	return r

static func _b_tv(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_WOOD_L if s == 0 else C_CREAM
	r.add_child(_box(Vector3(1.45, 0.42, 0.40), Vector3(0, 0.30, 0), col, "wood" if s == 0 else "matte"))
	r.add_child(_box(Vector3(1.50, 0.04, 0.44), Vector3(0, 0.53, 0), C_WOOD_M, "wood"))
	for l in _legs(0.64, 0.14, 0.10, C_WOOD_D):
		r.add_child(l)
	if s == 0:
		# TV Screen
		r.add_child(_box(Vector3(0.18, 0.04, 0.16), Vector3(0, 0.57, 0), C_BLACK, "matte"))
		r.add_child(_box(Vector3(1.05, 0.62, 0.04), Vector3(0, 0.92, 0), C_BLACK, "matte"))
		r.add_child(_box(Vector3(0.98, 0.55, 0.01), Vector3(0, 0.92, 0.025), Color(0.85, 0.92, 1.0), "plain"))
	else:
		# Cute Retro pastel TV with bunny antennae!
		r.add_child(_box(Vector3(0.64, 0.46, 0.32), Vector3(0, 0.80, 0), C_SAKURA, "matte"))
		r.add_child(_box(Vector3(0.48, 0.36, 0.02), Vector3(-0.04, 0.80, 0.17), Color(0.92, 0.95, 1.0), "plain"))
		r.add_child(_ball(0.03, Vector3(0.24, 0.85, 0.17), C_CREAM))
		r.add_child(_ball(0.03, Vector3(0.24, 0.75, 0.17), C_CREAM))
		# Antennae
		r.add_child(_cyl(0.008, 0.008, 0.25, Vector3(-0.08, 1.15, 0), C_GOLD, "metal", Vector3(0, 0, 0.35)))
		r.add_child(_cyl(0.008, 0.008, 0.25, Vector3(0.08, 1.15, 0), C_GOLD, "metal", Vector3(0, 0, -0.35)))
		r.add_child(_ball(0.02, Vector3(-0.16, 1.26, 0), C_SAKURA))
		r.add_child(_ball(0.02, Vector3(0.16, 1.26, 0), C_SAKURA))
	return r

static func _b_shelf(s: int) -> Node3D:
	var r := Node3D.new()
	var cols := [C_SAKURA, C_MINT, C_BUTTER, C_LILAC, C_PEACH]
	if s == 0:
		# House-shaped cute bookshelf
		r.add_child(_box(Vector3(0.88, 1.30, 0.34), Vector3(0, 0.65, 0), C_CREAM, "matte"))
		r.add_child(_box(Vector3(0.80, 1.22, 0.30), Vector3(0, 0.65, 0.04), C_WHITE, "matte"))
		# Shelves
		for i in range(3):
			var yy := 0.32 + i * 0.38
			r.add_child(_box(Vector3(0.80, 0.04, 0.32), Vector3(0, yy, 0.04), C_WOOD_L, "wood"))
			for k in range(4):
				r.add_child(_box(Vector3(0.05, 0.26, 0.22), Vector3(-0.25 + k * 0.09, yy + 0.15, 0.05), _pick(cols, i + k), "matte"))
		# House pitched roof top!
		r.add_child(_box(Vector3(0.65, 0.05, 0.36), Vector3(-0.24, 1.48, 0), C_SAKURA, "matte", Vector3(0, 0, 0.6)))
		r.add_child(_box(Vector3(0.65, 0.05, 0.36), Vector3(0.24, 1.48, 0), C_SAKURA, "matte", Vector3(0, 0, -0.6)))
	elif s == 1:
		# Ladder display shelf
		for sx in [-1.0, 1.0]:
			r.add_child(_cyl(0.024, 0.024, 1.5, Vector3(sx * 0.36, 0.75, 0), C_WOOD_M, "wood", Vector3(0.15, 0, 0)))
		for i in range(3):
			var yy := 0.35 + i * 0.40
			var w := 0.72 - i * 0.08
			r.add_child(_box(Vector3(w, 0.04, 0.30), Vector3(0, yy, 0), C_WOOD_L, "wood"))
			r.add_child(_cyl(0.05, 0.04, 0.12, Vector3(-0.18, yy + 0.08, 0), C_MINT, "matte", Vector3.ZERO, 14))
			r.add_child(_ball(0.06, Vector3(-0.18, yy + 0.16, 0), C_SAGE))
	else:
		# Light 3-tier round pastel shelf
		for i in range(3):
			var yy := 0.30 + i * 0.42
			r.add_child(_cyl(0.32, 0.32, 0.04, Vector3(0, yy, 0), C_CREAM, "matte", Vector3.ZERO, 22))
		for sx in [-1.0, 1.0]:
			r.add_child(_cyl(0.018, 0.018, 1.25, Vector3(sx * 0.28, 0.62, 0), C_GOLD, "metal", Vector3.ZERO, 10))
	return r

static func _b_side(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Cute small night/side table with drawer
		r.add_child(_box(Vector3(0.48, 0.44, 0.40), Vector3(0, 0.32, 0), C_CREAM, "matte"))
		r.add_child(_box(Vector3(0.52, 0.04, 0.44), Vector3(0, 0.56, 0), C_WOOD_L, "wood"))
		r.add_child(_ball(0.025, Vector3(0, 0.42, 0.22), C_GOLD, "metal"))
		for l in _legs(0.18, 0.14, 0.10, C_WOOD_M):
			r.add_child(l)
	else:
		# Aesthetic mushroom table
		r.add_child(_cyl(0.06, 0.08, 0.46, Vector3(0, 0.23, 0), C_CREAM, "matte", Vector3.ZERO, 16))
		r.add_child(_soft(Vector3(0.55, 0.18, 0.55), Vector3(0, 0.48, 0), C_SAKURA))
		# White dots on mushroom cap
		for a in [0.0, 1.2, 2.4, 3.6, 4.8]:
			r.add_child(_ball(0.035, Vector3(cos(a) * 0.18, 0.53, sin(a) * 0.18), C_WHITE))
	return r

static func _b_fireplace(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_CREAM if s == 0 else C_WHITE
	r.add_child(_box(Vector3(1.30, 1.10, 0.40), Vector3(0, 0.55, 0), col, "matte" if s == 0 else "marble"))
	r.add_child(_box(Vector3(0.70, 0.60, 0.08), Vector3(0, 0.40, 0.18), C_BLACK, "matte"))
	r.add_child(_box(Vector3(1.48, 0.08, 0.48), Vector3(0, 1.14, 0), C_WOOD_L, "wood"))
	# Glowing logs & candles on mantel
	r.add_child(_box(Vector3(0.40, 0.08, 0.20), Vector3(0, 0.20, 0.20), C_MUSTARD, "matte"))
	r.add_child(_cyl(0.03, 0.03, 0.16, Vector3(-0.45, 1.26, 0), C_CREAM, "matte", Vector3.ZERO, 12))
	r.add_child(_ball(0.025, Vector3(-0.45, 1.36, 0), C_BUTTER))
	r.add_child(_cyl(0.05, 0.04, 0.14, Vector3(0.40, 1.25, 0), C_SAKURA, "matte", Vector3.ZERO, 14))
	return r

# ---------------------------------------------------------------- BEDROOM ----
static func _b_bed(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_SAKURA, C_SKY, C_MINT, C_LILAC], s)
	var wood_col := C_WOOD_L if s != 3 else C_WHITE

	# Bed frame & legs
	r.add_child(_box(Vector3(1.68, 0.26, 2.08), Vector3(0, 0.16, 0), wood_col, "wood"))
	for l in _legs(0.72, 0.92, 0.16, wood_col):
		r.add_child(l)

	# Fluffy white mattress
	r.add_child(_soft(Vector3(1.60, 0.26, 2.00), Vector3(0, 0.36, 0), C_CREAM))

	# Soft folded pastel duvet with ruffled edge!
	r.add_child(_box(Vector3(1.64, 0.14, 1.40), Vector3(0, 0.49, 0.32), col, "fabric"))
	r.add_child(_soft(Vector3(1.64, 0.12, 0.20), Vector3(0, 0.54, -0.36), col.lightened(0.12), "fabric"))

	# Puffy fluffy pillows
	r.add_child(_soft(Vector3(0.66, 0.20, 0.42), Vector3(-0.42, 0.54, -0.72), C_WHITE))
	r.add_child(_soft(Vector3(0.66, 0.20, 0.42), Vector3(0.42, 0.54, -0.72), C_WHITE))

	# Cute decorative heart / star cushion
	if s == 0:
		# Heart cushion
		r.add_child(_soft(Vector3(0.28, 0.26, 0.12), Vector3(-0.25, 0.58, -0.50), C_SAKURA, "fabric", Vector3(0, 0.2, 0)))
		# CUTE TEDDY BEAR SITTING ON THE BED (Just like the reference screenshot!)
		var bear := _soft(Vector3(0.24, 0.28, 0.22), Vector3(0.35, 0.60, -0.48), C_TAN)
		bear.add_child(_ball(0.11, Vector3(0, 0.55, 0), C_TAN)) # Head
		bear.add_child(_ball(0.04, Vector3(-0.35, 0.90, 0), C_TAN)) # Ear
		bear.add_child(_ball(0.04, Vector3(0.35, 0.90, 0), C_TAN))  # Ear
		bear.add_child(_ball(0.05, Vector3(0, 0.50, 0.35), C_CREAM)) # Muzzle
		bear.add_child(_ball(0.02, Vector3(0, 0.54, 0.55), C_BLACK)) # Nose
		bear.add_child(_ball(0.025, Vector3(-0.22, 0.45, 0.30), C_SAKURA)) # Blush
		bear.add_child(_ball(0.025, Vector3(0.22, 0.45, 0.30), C_SAKURA))  # Blush
		r.add_child(bear)
	else:
		r.add_child(_soft(Vector3(0.32, 0.28, 0.14), Vector3(0.0, 0.56, -0.52), C_BUTTER, "fabric"))

	# Headboard
	if s == 1:
		# Cloud shaped headboard
		r.add_child(_box(Vector3(1.72, 0.55, 0.08), Vector3(0, 0.65, -1.06), C_CREAM, "fabric"))
		r.add_child(_soft(Vector3(0.6, 0.35, 0.12), Vector3(-0.45, 0.95, -1.06), C_WHITE))
		r.add_child(_soft(Vector3(0.7, 0.45, 0.12), Vector3(0.0, 1.02, -1.06), C_WHITE))
		r.add_child(_soft(Vector3(0.6, 0.35, 0.12), Vector3(0.45, 0.95, -1.06), C_WHITE))
	else:
		r.add_child(_box(Vector3(1.72, 0.70, 0.08), Vector3(0, 0.72, -1.06), wood_col, "wood"))
		# Rounded decorative top crest
		r.add_child(_cyl(0.04, 0.04, 1.74, Vector3(0, 1.08, -1.06), wood_col, "wood", Vector3(0, 0, PI/2), 12))
	return r

static func _b_wardrobe(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_CREAM, C_WOOD_L, C_SAKURA], s)
	r.add_child(_box(Vector3(1.20, 1.95, 0.58), Vector3(0, 1.0, 0), col, "matte"))
	r.add_child(_box(Vector3(1.26, 0.06, 0.62), Vector3(0, 2.0, 0), col.darkened(0.1), "matte"))
	r.add_child(_box(Vector3(1.22, 0.08, 0.60), Vector3(0, 0.04, 0), C_WOOD_M, "wood"))
	# Opening doors with cute gold handles
	r.add_child(_door(0.56, 1.84, 0.03, Vector3(-0.58, 1.0, 0.30), 1.0, col, "matte"))
	r.add_child(_door(0.56, 1.84, 0.03, Vector3(0.58, 1.0, 0.30), -1.0, col, "matte"))
	if s == 2:
		# Mirror panel on door
		r.add_child(_box(Vector3(0.46, 1.30, 0.01), Vector3(0.28, 1.10, 0.32), Color(0.85, 0.92, 0.98), "plain"))
	return r

static func _b_nightstand(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_WOOD_L, C_CREAM, C_SAKURA, C_LILAC], s)
	var y := 0.12
	r.add_child(_box(Vector3(0.50, 0.44, 0.42), Vector3(0, y + 0.22, 0), col, "matte"))
	r.add_child(_box(Vector3(0.54, 0.04, 0.46), Vector3(0, y + 0.46, 0), C_WOOD_L if s != 0 else C_CREAM, "wood"))
	# Cute drawer with gold ball handle
	r.add_child(_box(Vector3(0.42, 0.16, 0.03), Vector3(0, y + 0.30, 0.22), col.lightened(0.12), "matte"))
	r.add_child(_ball(0.024, Vector3(0, y + 0.30, 0.24), C_GOLD, "metal"))
	# Cute table lamp or flower on top!
	if s == 0 or s == 2:
		# Cute mini mushroom nightstand lamp
		r.add_child(_cyl(0.02, 0.02, 0.16, Vector3(0.10, y + 0.56, -0.05), C_GOLD, "metal", Vector3.ZERO, 10))
		r.add_child(_soft(Vector3(0.18, 0.14, 0.18), Vector3(0.10, y + 0.68, -0.05), C_CREAM, "matte"))
	else:
		# Cute bud vase with flower
		r.add_child(_cyl(0.03, 0.025, 0.12, Vector3(0.12, y + 0.54, 0), C_SAKURA, "matte", Vector3.ZERO, 12))
		r.add_child(_ball(0.04, Vector3(0.12, y + 0.64, 0), C_WHITE))
	for l in _legs(0.18, 0.14, y, C_WOOD_M):
		r.add_child(l)
	return r

static func _b_dresser(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_CREAM, C_WOOD_L, C_SAKURA], s)
	r.add_child(_box(Vector3(1.10, 0.82, 0.48), Vector3(0, 0.52, 0), col, "matte"))
	r.add_child(_box(Vector3(1.14, 0.04, 0.52), Vector3(0, 0.95, 0), C_WOOD_M, "wood"))
	for i in range(3):
		var yy := 0.26 + i * 0.24
		r.add_child(_box(Vector3(0.92, 0.18, 0.03), Vector3(0, yy, 0.245), col.lightened(0.1), "matte"))
		r.add_child(_ball(0.024, Vector3(-0.25, yy, 0.27), C_GOLD, "metal"))
		r.add_child(_ball(0.024, Vector3(0.25, yy, 0.27), C_GOLD, "metal"))
	# Decorative vanity items on top
	r.add_child(_cyl(0.04, 0.03, 0.14, Vector3(-0.35, 1.04, 0), C_SAKURA, "matte", Vector3.ZERO, 12))
	r.add_child(_box(Vector3(0.20, 0.10, 0.14), Vector3(0.30, 1.02, 0), C_CREAM, "matte"))
	for l in _legs(0.48, 0.20, 0.12, C_WOOD_D):
		r.add_child(l)
	return r

static func _b_desk(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_WOOD_L if s == 0 else C_CREAM
	# Desktop
	r.add_child(_box(Vector3(1.25, 0.05, 0.62), Vector3(0, 0.74, 0), col, "wood"))
	# Side drawer unit
	r.add_child(_box(Vector3(0.38, 0.52, 0.56), Vector3(0.40, 0.46, 0), col, "wood" if s == 0 else "matte"))
	r.add_child(_box(Vector3(0.32, 0.18, 0.03), Vector3(0.40, 0.55, 0.29), col.lightened(0.12), "matte"))
	r.add_child(_ball(0.022, Vector3(0.40, 0.55, 0.31), C_GOLD, "metal"))
	r.add_child(_box(Vector3(0.32, 0.18, 0.03), Vector3(0.40, 0.33, 0.29), col.lightened(0.12), "matte"))
	r.add_child(_ball(0.022, Vector3(0.40, 0.33, 0.31), C_GOLD, "metal"))
	# Left legs
	for sz in [-0.24, 0.24]:
		r.add_child(_cyl(0.025, 0.020, 0.72, Vector3(-0.54, 0.36, sz), C_WOOD_M, "wood", Vector3.ZERO, 12))
	# Desk accessories (Pencil holder & pastel notepad)
	r.add_child(_cyl(0.035, 0.035, 0.10, Vector3(-0.45, 0.82, -0.15), C_MINT, "matte", Vector3.ZERO, 14))
	r.add_child(_cyl(0.005, 0.005, 0.14, Vector3(-0.44, 0.87, -0.14), C_SAKURA, "matte", Vector3(0.2, 0, 0.2)))
	r.add_child(_box(Vector3(0.16, 0.02, 0.22), Vector3(-0.25, 0.78, 0.10), C_BUTTER, "matte"))
	return r

static func _b_officechair(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_SAKURA if s == 0 else C_CREAM
	# Soft padded seat
	r.add_child(_soft(Vector3(0.48, 0.14, 0.48), Vector3(0, 0.46, 0), col, "fabric"))
	# Backrest
	r.add_child(_soft(Vector3(0.44, 0.42, 0.12), Vector3(0, 0.74, -0.20), col, "fabric", Vector3(-0.1, 0, 0)))
	if s == 0:
		# Cute ribbon bow on the back!
		r.add_child(_ball(0.05, Vector3(0, 0.82, -0.28), C_PINK))
		r.add_child(_soft(Vector3(0.14, 0.08, 0.05), Vector3(-0.10, 0.82, -0.28), C_PINK))
		r.add_child(_soft(Vector3(0.14, 0.08, 0.05), Vector3(0.10, 0.82, -0.28), C_PINK))
	# Base & stem
	r.add_child(_cyl(0.03, 0.03, 0.32, Vector3(0, 0.26, 0), C_WHITE, "metal", Vector3.ZERO, 12))
	for i in range(5):
		var a := TAU * i / 5.0
		r.add_child(_box(Vector3(0.22, 0.03, 0.05), Vector3(cos(a) * 0.12, 0.08, sin(a) * 0.12), C_WHITE, "matte", Vector3(0, -a, 0)))
		r.add_child(_ball(0.03, Vector3(cos(a) * 0.23, 0.05, sin(a) * 0.23), C_PINK if s == 0 else C_GRAY_D))
	return r

static func _b_lamp(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Aesthetic mushroom lamp with glowing light
		r.add_child(_cyl(0.06, 0.08, 0.22, Vector3(0, 0.11, 0), C_CREAM, "matte", Vector3.ZERO, 16))
		r.add_child(_soft(Vector3(0.36, 0.22, 0.36), Vector3(0, 0.28, 0), C_SAKURA))
		r.add_child(_ball(0.04, Vector3(0, 0.20, 0), Color(1.0, 0.95, 0.8)))
	elif s == 1:
		# Glowing frosted glass orb lamp on wood base
		r.add_child(_cyl(0.10, 0.12, 0.05, Vector3(0, 0.025, 0), C_WOOD_L, "wood", Vector3.ZERO, 16))
		r.add_child(_ball(0.14, Vector3(0, 0.18, 0), Color(1.0, 0.96, 0.88), "plain"))
	else:
		# Tall standing floor lamp with pleated shade
		r.add_child(_cyl(0.16, 0.18, 0.04, Vector3(0, 0.02, 0), C_GOLD, "metal", Vector3.ZERO, 16))
		r.add_child(_cyl(0.02, 0.02, 1.40, Vector3(0, 0.72, 0), C_GOLD, "metal", Vector3.ZERO, 12))
		r.add_child(_cyl(0.14, 0.24, 0.28, Vector3(0, 1.54, 0), C_CREAM, "fabric", Vector3.ZERO, 20))
	return r

static func _b_vanity(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_CREAM if s == 0 else C_WOOD_L
	# Vanity table
	r.add_child(_box(Vector3(0.95, 0.05, 0.48), Vector3(0, 0.74, 0), col, "matte" if s == 0 else "wood"))
	r.add_child(_box(Vector3(0.90, 0.14, 0.44), Vector3(0, 0.65, 0), col.darkened(0.05), "matte"))
	r.add_child(_ball(0.02, Vector3(0, 0.65, 0.23), C_GOLD, "metal"))
	# Large round vanity mirror with gold trim
	r.add_child(_cyl(0.34, 0.34, 0.03, Vector3(0, 1.15, -0.15), C_GOLD, "metal", Vector3(PI/2, 0, 0), 26))
	r.add_child(_cyl(0.30, 0.30, 0.01, Vector3(0, 1.15, -0.13), Color(0.85, 0.92, 0.98), "plain", Vector3(PI/2, 0, 0), 26))
	if s == 0:
		# Cute bow on mirror top
		r.add_child(_ball(0.04, Vector3(0, 1.50, -0.13), C_SAKURA))
		r.add_child(_soft(Vector3(0.12, 0.06, 0.04), Vector3(-0.08, 1.50, -0.13), C_SAKURA))
		r.add_child(_soft(Vector3(0.12, 0.06, 0.04), Vector3(0.08, 1.50, -0.13), C_SAKURA))
	# Perfume bottles on table
	r.add_child(_cyl(0.025, 0.025, 0.08, Vector3(-0.30, 0.81, 0.05), C_SAKURA, "matte", Vector3.ZERO, 10))
	r.add_child(_ball(0.02, Vector3(-0.30, 0.86, 0.05), C_GOLD))
	for l in _legs(0.42, 0.18, 0.72, C_WOOD_M):
		r.add_child(l)
	# Matching vanity stool
	var stool := Node3D.new()
	stool.position = Vector3(0, 0, 0.38)
	stool.add_child(_soft(Vector3(0.36, 0.10, 0.36), Vector3(0, 0.44, 0), C_SAKURA if s == 0 else C_CREAM, "fabric"))
	for l in _legs(0.12, 0.12, 0.42, C_WOOD_M):
		stool.add_child(l)
	r.add_child(stool)
	return r

# ---------------------------------------------------------------- KITCHEN ----
static func _b_counter(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_CREAM, C_WOOD_L, C_MINT], s)
	r.add_child(_box(Vector3(0.90, 0.86, 0.60), Vector3(0, 0.43, 0), col, "matte"))
	r.add_child(_box(Vector3(0.96, 0.05, 0.66), Vector3(0, 0.885, 0), C_WHITE, "marble"))
	r.add_child(_box(Vector3(0.86, 0.08, 0.56), Vector3(0, 0.04, 0), C_GRAY_L, "matte"))
	r.add_child(_door(0.84, 0.72, 0.03, Vector3(-0.43, 0.47, 0.31), 1.0, col, "matte"))
	return r

static func _b_island(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_CREAM if s == 0 else C_WOOD_L
	r.add_child(_box(Vector3(1.10, 0.86, 0.70), Vector3(0, 0.43, 0), col, "matte"))
	r.add_child(_box(Vector3(1.24, 0.06, 0.84), Vector3(0, 0.89, 0), C_WHITE, "marble"))
	r.add_child(_door(0.50, 0.72, 0.03, Vector3(-0.53, 0.47, 0.36), 1.0, col, "matte"))
	r.add_child(_door(0.50, 0.72, 0.03, Vector3(0.53, 0.47, 0.36), -1.0, col, "matte"))
	# Fruit bowl on top
	r.add_child(_soft(Vector3(0.24, 0.10, 0.24), Vector3(0, 0.94, 0), C_CREAM, "matte"))
	r.add_child(_ball(0.04, Vector3(-0.03, 0.99, 0), C_PINK))
	r.add_child(_ball(0.04, Vector3(0.03, 0.99, 0), C_PEACH))
	return r

static func _b_fridge(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_MINT if s == 0 else C_CREAM
	# Rounded cute fridge body
	r.add_child(_box(Vector3(0.70, 1.74, 0.64), Vector3(0, 0.87, 0), col, "matte"))
	r.add_child(_door(0.64, 0.50, 0.04, Vector3(-0.33, 1.60, 0.34), 1.0, col, "matte"))
	r.add_child(_door(0.64, 1.18, 0.04, Vector3(-0.33, 0.74, 0.34), 1.0, col, "matte"))
	# Chrome vintage horizontal handles
	r.add_child(_cyl(0.015, 0.015, 0.18, Vector3(0.22, 1.45, 0.38), C_METAL, "metal", Vector3(0, 0, PI/2), 10))
	r.add_child(_cyl(0.015, 0.015, 0.22, Vector3(0.22, 1.15, 0.38), C_METAL, "metal", Vector3(0, 0, PI/2), 10))
	# Cute pastel fridge magnets!
	r.add_child(_ball(0.02, Vector3(-0.15, 1.62, 0.37), C_SAKURA))
	r.add_child(_ball(0.02, Vector3(-0.05, 1.58, 0.37), C_BUTTER))
	return r

static func _b_stove(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_CREAM if s == 0 else C_WHITE
	r.add_child(_box(Vector3(0.60, 0.85, 0.60), Vector3(0, 0.425, 0), col, "matte"))
	r.add_child(_box(Vector3(0.62, 0.04, 0.62), Vector3(0, 0.87, 0), C_WHITE, "marble"))
	# Burners
	for dx in [-0.15, 0.15]:
		for dz in [-0.15, 0.15]:
			r.add_child(_cyl(0.08, 0.08, 0.02, Vector3(dx, 0.895, dz), C_GRAY_D, "metal", Vector3.ZERO, 16))
	r.add_child(_door(0.54, 0.50, 0.04, Vector3(-0.27, 0.50, 0.31), 1.0, col, "matte", 100.0))
	r.add_child(_box(Vector3(0.30, 0.22, 0.02), Vector3(0, 0.50, 0.335), Color(0.3, 0.35, 0.4), "plain"))
	return r

static func _b_table(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Rounded light oak dining table
		r.add_child(_box(Vector3(1.40, 0.06, 0.90), Vector3(0, 0.74, 0), C_WOOD_L, "wood"))
		# Daisy flower centerpiece
		r.add_child(_cyl(0.04, 0.03, 0.12, Vector3(0, 0.83, 0), C_WHITE, "matte", Vector3.ZERO, 12))
		r.add_child(_ball(0.035, Vector3(0, 0.92, 0), C_BUTTER))
		for l in _legs(0.62, 0.36, 0.72, C_WOOD_M):
			r.add_child(l)
	else:
		# Round tulip dining table
		r.add_child(_cyl(0.60, 0.60, 0.05, Vector3(0, 0.74, 0), C_WHITE, "matte", Vector3.ZERO, 28))
		r.add_child(_cyl(0.07, 0.12, 0.72, Vector3(0, 0.36, 0), C_WHITE, "matte", Vector3.ZERO, 16))
		r.add_child(_cyl(0.32, 0.32, 0.03, Vector3(0, 0.03, 0), C_WHITE, "matte", Vector3.ZERO, 20))
	return r

static func _b_chair(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_SAKURA, C_MINT, C_WOOD_L], s)
	r.add_child(_box(Vector3(0.46, 0.05, 0.46), Vector3(0, 0.45, 0), col, "matte" if s != 2 else "wood"))
	r.add_child(_box(Vector3(0.46, 0.48, 0.05), Vector3(0, 0.71, -0.20), col, "matte" if s != 2 else "wood"))
	if s != 2:
		r.add_child(_soft(Vector3(0.44, 0.08, 0.44), Vector3(0, 0.50, 0), C_CREAM, "fabric"))
	for l in _legs(0.18, 0.18, 0.45, C_WOOD_M):
		r.add_child(l)
	return r

static func _b_stool(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_BUTTER if s == 0 else C_SAKURA
	r.add_child(_cyl(0.20, 0.20, 0.06, Vector3(0, 0.45, 0), col, "matte", Vector3.ZERO, 20))
	r.add_child(_soft(Vector3(0.38, 0.08, 0.38), Vector3(0, 0.49, 0), C_CREAM, "fabric"))
	for l in _legs(0.14, 0.14, 0.45, C_WOOD_M):
		r.add_child(l)
	return r

static func _b_barstool(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_SAKURA if s == 0 else C_CREAM
	r.add_child(_soft(Vector3(0.38, 0.12, 0.38), Vector3(0, 0.66, 0), col, "fabric"))
	r.add_child(_cyl(0.03, 0.03, 0.66, Vector3(0, 0.33, 0), C_GOLD, "metal", Vector3.ZERO, 12))
	r.add_child(_cyl(0.20, 0.20, 0.03, Vector3(0, 0.03, 0), C_GOLD, "metal", Vector3.ZERO, 18))
	r.add_child(_cyl(0.18, 0.18, 0.02, Vector3(0, 0.28, 0), C_GOLD, "metal", Vector3.ZERO, 16))
	return r

static func _b_upper(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		r.add_child(_box(Vector3(0.80, 0.70, 0.35), Vector3(0, 0, 0), C_CREAM, "matte"))
		r.add_child(_door(0.76, 0.64, 0.03, Vector3(-0.40, 0, 0.19), 1.0, C_CREAM, "matte"))
	else:
		r.add_child(_box(Vector3(0.80, 0.04, 0.35), Vector3(0, 0.33, 0), C_WOOD_L, "wood"))
		r.add_child(_box(Vector3(0.80, 0.04, 0.35), Vector3(0, -0.33, 0), C_WOOD_L, "wood"))
		r.add_child(_box(Vector3(0.80, 0.04, 0.35), Vector3(0, 0, 0), C_WOOD_L, "wood"))
		for sx in [-1.0, 1.0]:
			r.add_child(_box(Vector3(0.04, 0.70, 0.35), Vector3(sx * 0.38, 0, 0), C_WOOD_L, "wood"))
		# Cute pastel mugs
		r.add_child(_cyl(0.04, 0.035, 0.09, Vector3(-0.20, 0.08, 0), C_SAKURA, "matte", Vector3.ZERO, 12))
		r.add_child(_cyl(0.04, 0.035, 0.09, Vector3(0.0, 0.08, 0), C_BUTTER, "matte", Vector3.ZERO, 12))
		r.add_child(_cyl(0.04, 0.035, 0.09, Vector3(0.20, 0.08, 0), C_MINT, "matte", Vector3.ZERO, 12))
	return r

# ------------------------------------------------------------------ BATH ----
static func _b_tub(s: int) -> Node3D:
	var r := Node3D.new()
	# Freestanding aesthetic tub
	r.add_child(_soft(Vector3(1.70, 0.65, 0.86), Vector3(0, 0.35, 0), C_WHITE, "marble"))
	# Water & foam bubbles
	r.add_child(_box(Vector3(1.45, 0.04, 0.65), Vector3(0, 0.46, 0), Color(0.70, 0.88, 0.98), "plain"))
	r.add_child(_ball(0.08, Vector3(0.40, 0.52, 0.10), C_WHITE))
	r.add_child(_ball(0.06, Vector3(0.46, 0.53, 0.02), C_WHITE))
	r.add_child(_ball(0.07, Vector3(0.35, 0.51, 0.18), C_WHITE))
	# Cute yellow rubber ducky!
	var duck := _ball(0.035, Vector3(-0.35, 0.51, 0), C_BUTTER)
	duck.add_child(_ball(0.02, Vector3(0.03, 0.02, 0), C_BUTTER)) # Head
	duck.add_child(_box(Vector3(0.015, 0.008, 0.015), Vector3(0.05, 0.02, 0), C_CORAL, "plain")) # Beak
	r.add_child(duck)
	# Gold faucet
	r.add_child(_cyl(0.025, 0.025, 0.32, Vector3(-0.75, 0.76, 0), C_GOLD, "metal", Vector3.ZERO, 12))
	r.add_child(_cyl(0.022, 0.022, 0.18, Vector3(-0.66, 0.76, 0), C_GOLD, "metal", Vector3(0, 0, PI/2), 12))
	return r

static func _b_shower(s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_box(Vector3(0.95, 0.08, 0.95), Vector3(0, 0.04, 0), C_WHITE, "marble"))
	r.add_child(_box(Vector3(0.05, 1.95, 0.95), Vector3(-0.45, 1.02, 0), C_CREAM, "matte"))
	r.add_child(_box(Vector3(0.95, 1.95, 0.05), Vector3(0, 1.02, -0.45), C_CREAM, "matte"))
	r.add_child(_box(Vector3(0.04, 1.90, 0.90), Vector3(0.45, 1.0, 0), Color(0.80, 0.90, 0.96, 0.4), "plain"))
	r.add_child(_cyl(0.02, 0.02, 0.30, Vector3(-0.35, 1.95, 0), C_GOLD, "metal", Vector3(0, 0, 0.6), 10))
	r.add_child(_cyl(0.12, 0.12, 0.04, Vector3(-0.20, 1.90, 0), C_GOLD, "metal", Vector3.ZERO, 16))
	return r

static func _b_sink(s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_box(Vector3(0.70, 0.64, 0.48), Vector3(0, 0.32, 0), C_CREAM, "matte"))
	r.add_child(_box(Vector3(0.74, 0.05, 0.52), Vector3(0, 0.66, 0), C_WHITE, "marble"))
	r.add_child(_door(0.66, 0.50, 0.03, Vector3(-0.35, 0.34, 0.25), 1.0, C_CREAM, "matte"))
	# Basin & gold curved faucet
	r.add_child(_soft(Vector3(0.46, 0.16, 0.36), Vector3(0, 0.68, 0), C_WHITE, "marble"))
	r.add_child(_cyl(0.02, 0.02, 0.22, Vector3(0, 0.86, -0.14), C_GOLD, "metal", Vector3.ZERO, 12))
	r.add_child(_cyl(0.02, 0.02, 0.14, Vector3(0, 0.94, -0.07), C_GOLD, "metal", Vector3(PI/2, 0, 0), 12))
	# Cute pastel soap dispenser
	r.add_child(_cyl(0.03, 0.03, 0.08, Vector3(0.24, 0.74, -0.08), C_SAKURA, "matte", Vector3.ZERO, 12))
	return r

static func _b_toilet(_s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_soft(Vector3(0.42, 0.44, 0.56), Vector3(0, 0.22, 0.06), C_WHITE, "marble"))
	r.add_child(_box(Vector3(0.44, 0.62, 0.22), Vector3(0, 0.63, -0.24), C_WHITE, "marble"))
	r.add_child(_ball(0.025, Vector3(0.15, 0.86, -0.24), C_GOLD, "metal"))
	return r

static func _b_washer(_s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_box(Vector3(0.62, 0.85, 0.62), Vector3(0, 0.425, 0), C_WHITE, "matte"))
	r.add_child(_box(Vector3(0.66, 0.04, 0.66), Vector3(0, 0.87, 0), C_CREAM, "matte"))
	# Round glass window door with pastel rim
	r.add_child(_cyl(0.20, 0.20, 0.03, Vector3(0, 0.45, 0.32), C_SAKURA, "matte", Vector3(PI/2, 0, 0), 22))
	r.add_child(_cyl(0.15, 0.15, 0.02, Vector3(0, 0.45, 0.34), Color(0.55, 0.75, 0.85), "plain", Vector3(PI/2, 0, 0), 22))
	return r

static func _b_mirror(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		r.add_child(_box(Vector3(0.60, 0.88, 0.04), Vector3(0, 0, 0), C_GOLD, "metal"))
		r.add_child(_box(Vector3(0.52, 0.80, 0.02), Vector3(0, 0, 0.025), Color(0.85, 0.92, 0.98), "plain"))
	else:
		# Round mirror with cute bow
		r.add_child(_cyl(0.38, 0.38, 0.04, Vector3(0, 0, 0), C_GOLD, "metal", Vector3(PI/2, 0, 0), 28))
		r.add_child(_cyl(0.32, 0.32, 0.02, Vector3(0, 0, 0.025), Color(0.85, 0.92, 0.98), "plain", Vector3(PI/2, 0, 0), 28))
		r.add_child(_ball(0.04, Vector3(0, 0.40, 0.03), C_SAKURA))
		r.add_child(_soft(Vector3(0.12, 0.06, 0.04), Vector3(-0.08, 0.40, 0.03), C_SAKURA))
		r.add_child(_soft(Vector3(0.12, 0.06, 0.04), Vector3(0.08, 0.40, 0.03), C_SAKURA))
	return r

# -------------------------------------------------------------- CHILDREN ----
static func _b_crib(s: int) -> Node3D:
	var r := Node3D.new()
	var wood_col := C_WOOD_L if s == 0 else C_WHITE
	# Slats & crib base
	r.add_child(_box(Vector3(1.10, 0.10, 0.65), Vector3(0, 0.28, 0), wood_col, "wood"))
	# Mattress & ruffled pastel bedding
	r.add_child(_soft(Vector3(1.02, 0.16, 0.58), Vector3(0, 0.38, 0), C_SAKURA if s == 0 else C_SKY, "fabric"))
	r.add_child(_soft(Vector3(0.35, 0.12, 0.28), Vector3(-0.35, 0.44, 0), C_WHITE)) # Pillow
	# Spindles / railings
	for sx in [-1.0, 1.0]:
		r.add_child(_box(Vector3(0.05, 0.65, 0.65), Vector3(sx * 0.55, 0.55, 0), wood_col, "wood"))
	for sz in [-1.0, 1.0]:
		r.add_child(_box(Vector3(1.10, 0.05, 0.05), Vector3(0, 0.85, sz * 0.32), wood_col, "wood"))
		for k in range(5):
			r.add_child(_cyl(0.012, 0.012, 0.55, Vector3(-0.40 + k * 0.20, 0.55, sz * 0.32), wood_col, "wood", Vector3.ZERO, 8))
	for l in _legs(0.52, 0.30, 0.26, wood_col):
		r.add_child(l)
	# Hanging star mobile above crib!
	r.add_child(_cyl(0.01, 0.01, 0.40, Vector3(-0.50, 1.05, 0), C_GOLD, "metal", Vector3.ZERO, 8))
	r.add_child(_ball(0.04, Vector3(-0.40, 1.15, 0), C_BUTTER))
	r.add_child(_ball(0.035, Vector3(-0.48, 1.05, 0.10), C_SAKURA))
	r.add_child(_ball(0.035, Vector3(-0.48, 1.05, -0.10), C_SKY))
	return r

static func _b_toybox_c(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_SAKURA if s == 0 else C_BUTTER
	r.add_child(_box(Vector3(0.72, 0.44, 0.46), Vector3(0, 0.22, 0), col, "matte"))
	r.add_child(_box(Vector3(0.76, 0.04, 0.50), Vector3(0, 0.45, 0), C_WOOD_L, "wood"))
	# Toys peeking out
	r.add_child(_ball(0.08, Vector3(-0.16, 0.52, 0.02), C_BUTTER))
	r.add_child(_box(Vector3(0.14, 0.14, 0.14), Vector3(0.05, 0.53, -0.05), C_MINT, "matte", Vector3(0, 0.4, 0)))
	r.add_child(_ball(0.07, Vector3(0.20, 0.51, 0.04), C_LILAC))
	return r

static func _b_table_chair_set(s: int) -> Node3D:
	var r := Node3D.new()
	# Mini round play table
	r.add_child(_cyl(0.38, 0.38, 0.04, Vector3(0, 0.46, 0), C_WHITE, "matte", Vector3.ZERO, 22))
	for l in _legs(0.20, 0.20, 0.44, C_WOOD_M):
		r.add_child(l)
	# 2 bunny-eared pastel chairs
	for i in [-1.0, 1.0]:
		var chair := Node3D.new()
		chair.position = Vector3(i * 0.48, 0, 0)
		var ccol := C_SAKURA if i < 0 else C_MINT
		chair.add_child(_soft(Vector3(0.28, 0.06, 0.28), Vector3(0, 0.28, 0), ccol, "fabric"))
		# Bunny backrest with ears!
		chair.add_child(_soft(Vector3(0.24, 0.24, 0.06), Vector3(0, 0.46, -0.12 * i), ccol, "fabric"))
		chair.add_child(_soft(Vector3(0.05, 0.16, 0.04), Vector3(-0.06, 0.62, -0.12 * i), ccol, "fabric", Vector3(0, 0, 0.15)))
		chair.add_child(_soft(Vector3(0.05, 0.16, 0.04), Vector3(0.06, 0.62, -0.12 * i), ccol, "fabric", Vector3(0, 0, -0.15)))
		for l in _legs(0.10, 0.10, 0.26, C_WOOD_M):
			chair.add_child(l)
		r.add_child(chair)
	return r

static func _b_plush_teddy(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_BROWN if s == 0 else C_CREAM
	# Body
	r.add_child(_soft(Vector3(0.42, 0.48, 0.38), Vector3(0, 0.26, 0), col))
	# Head
	r.add_child(_ball(0.20, Vector3(0, 0.60, 0.02), col))
	# Round ears
	r.add_child(_ball(0.08, Vector3(-0.16, 0.76, 0), col))
	r.add_child(_ball(0.08, Vector3(0.16, 0.76, 0), col))
	r.add_child(_ball(0.05, Vector3(-0.16, 0.76, 0.03), C_CREAM))
	r.add_child(_ball(0.05, Vector3(0.16, 0.76, 0.03), C_CREAM))
	# Muzzle & cute features
	r.add_child(_ball(0.09, Vector3(0, 0.57, 0.14), C_CREAM))
	r.add_child(_ball(0.03, Vector3(0, 0.61, 0.22), C_BLACK)) # Nose
	# Eyes & pink blush
	for sx in [-1.0, 1.0]:
		r.add_child(_ball(0.025, Vector3(sx * 0.08, 0.64, 0.18), C_BLACK))
		r.add_child(_ball(0.04, Vector3(sx * 0.14, 0.56, 0.15), C_PINK)) # Blush
	# Cute satin neck bow
	r.add_child(_ball(0.04, Vector3(0, 0.46, 0.18), C_SAKURA))
	r.add_child(_soft(Vector3(0.10, 0.05, 0.03), Vector3(-0.06, 0.46, 0.18), C_SAKURA))
	r.add_child(_soft(Vector3(0.10, 0.05, 0.03), Vector3(0.06, 0.46, 0.18), C_SAKURA))
	return r

static func _b_plush_rabbit(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_WHITE if s == 0 else C_SAKURA
	r.add_child(_soft(Vector3(0.38, 0.46, 0.36), Vector3(0, 0.24, 0), col))
	r.add_child(_ball(0.18, Vector3(0, 0.58, 0.02), col))
	# Long floppy bunny ears!
	r.add_child(_soft(Vector3(0.08, 0.38, 0.06), Vector3(-0.12, 0.84, -0.02), col, "fabric", Vector3(0, 0, 0.2)))
	r.add_child(_soft(Vector3(0.08, 0.38, 0.06), Vector3(0.12, 0.84, -0.02), col, "fabric", Vector3(0, 0, -0.2)))
	r.add_child(_soft(Vector3(0.05, 0.28, 0.03), Vector3(-0.12, 0.84, 0.01), C_PINK, "fabric", Vector3(0, 0, 0.2)))
	r.add_child(_soft(Vector3(0.05, 0.28, 0.03), Vector3(0.12, 0.84, 0.01), C_PINK, "fabric", Vector3(0, 0, -0.2)))
	# Cute pink nose & eyes
	r.add_child(_ball(0.025, Vector3(0, 0.57, 0.19), C_PINK))
	r.add_child(_ball(0.022, Vector3(-0.07, 0.61, 0.17), C_BLACK))
	r.add_child(_ball(0.022, Vector3(0.07, 0.61, 0.17), C_BLACK))
	return r

static func _b_plush_cat(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_GRAY_L if s == 0 else C_PEACH
	r.add_child(_soft(Vector3(0.40, 0.44, 0.38), Vector3(0, 0.24, 0), col))
	r.add_child(_ball(0.18, Vector3(0, 0.56, 0.02), col))
	# Pointy cat ears
	r.add_child(_soft(Vector3(0.10, 0.12, 0.06), Vector3(-0.12, 0.74, 0), col, "fabric", Vector3(0, 0, 0.3)))
	r.add_child(_soft(Vector3(0.10, 0.12, 0.06), Vector3(0.12, 0.74, 0), col, "fabric", Vector3(0, 0, -0.3)))
	r.add_child(_ball(0.022, Vector3(0, 0.55, 0.19), C_PINK)) # Nose
	for sx in [-1.0, 1.0]:
		r.add_child(_ball(0.022, Vector3(sx * 0.07, 0.59, 0.17), C_BLACK)) # Eyes
		r.add_child(_ball(0.03, Vector3(sx * 0.12, 0.53, 0.15), C_SAKURA))  # Cheeks
	return r

static func _b_bookshelf_children(s: int) -> Node3D:
	var r := Node3D.new()
	var cols := [C_SAKURA, C_MINT, C_BUTTER, C_SKY]
	r.add_child(_box(Vector3(0.85, 0.75, 0.35), Vector3(0, 0.38, 0), C_CREAM, "matte"))
	for i in range(2):
		var yy := 0.20 + i * 0.34
		r.add_child(_box(Vector3(0.78, 0.04, 0.32), Vector3(0, yy, 0.02), C_WOOD_L, "wood"))
		for k in range(4):
			r.add_child(_box(Vector3(0.05, 0.24, 0.22), Vector3(-0.24 + k * 0.14, yy + 0.14, 0.04), _pick(cols, i + k), "matte"))
	return r

static func _b_growthchart(_s: int) -> Node3D:
	var r := Node3D.new()
	# Giraffe wall growth chart
	r.add_child(_box(Vector3(0.14, 1.40, 0.02), Vector3(0, 0, 0), C_BUTTER, "matte"))
	# Giraffe head on top!
	r.add_child(_soft(Vector3(0.22, 0.20, 0.04), Vector3(0, 0.75, 0.01), C_BUTTER))
	r.add_child(_ball(0.03, Vector3(-0.06, 0.88, 0.01), C_BROWN))
	r.add_child(_ball(0.03, Vector3(0.06, 0.88, 0.01), C_BROWN))
	# Ruler tick marks
	for i in range(12):
		r.add_child(_box(Vector3(0.06, 0.01, 0.01), Vector3(0.03, -0.60 + i * 0.10, 0.015), C_BROWN, "matte"))
	return r

static func _b_nightlight(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Glowing Star nightlight
		r.add_child(_ball(0.14, Vector3(0, 0, 0), C_BUTTER, "plain"))
		for i in range(5):
			var a := TAU * i / 5.0
			r.add_child(_cyl(0.02, 0.08, 0.14, Vector3(cos(a) * 0.14, sin(a) * 0.14, 0), C_BUTTER, "plain", Vector3(0, 0, a - PI/2), 6))
	else:
		# Glowing Crescent Moon nightlight
		r.add_child(_cyl(0.18, 0.18, 0.04, Vector3(0, 0, 0), C_BUTTER, "plain", Vector3(PI/2, 0, 0), 20))
	return r

static func _b_carpet_children(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Cloud playroom rug
		r.add_child(_soft(Vector3(1.2, 0.03, 0.8), Vector3(0, 0.015, 0), C_WHITE))
		r.add_child(_soft(Vector3(0.7, 0.03, 0.6), Vector3(-0.5, 0.015, -0.1), C_WHITE))
		r.add_child(_soft(Vector3(0.7, 0.03, 0.6), Vector3(0.5, 0.015, 0.1), C_WHITE))
	else:
		# Paw print round rug
		r.add_child(_cyl(0.75, 0.75, 0.02, Vector3(0, 0.01, 0), C_SAKURA, "fabric", Vector3.ZERO, 30))
		r.add_child(_soft(Vector3(0.34, 0.01, 0.28), Vector3(0, 0.025, 0.05), C_WHITE)) # Main pad
		for a in [-0.5, -0.15, 0.15, 0.5]:
			r.add_child(_ball(0.06, Vector3(sin(a) * 0.28, 0.025, -cos(a) * 0.24 + 0.05), C_WHITE))
	return r

# ------------------------------------------------------------------ DECOR ----
static func _b_desk_pc(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Cute pastel PC Setup (As seen in the reference screenshot!)
		# Monitor stand & neck
		r.add_child(_cyl(0.08, 0.08, 0.02, Vector3(0, 0.01, -0.05), C_SAKURA, "matte", Vector3.ZERO, 16))
		r.add_child(_cyl(0.018, 0.018, 0.16, Vector3(0, 0.09, -0.05), C_WHITE, "metal", Vector3.ZERO, 10))
		# Pastel Monitor frame with cute bear ears!
		r.add_child(_box(Vector3(0.54, 0.36, 0.03), Vector3(0, 0.28, -0.05), C_SAKURA, "matte"))
		r.add_child(_ball(0.05, Vector3(-0.20, 0.48, -0.05), C_SAKURA)) # Bear ear
		r.add_child(_ball(0.05, Vector3(0.20, 0.48, -0.05), C_SAKURA))  # Bear ear
		r.add_child(_ball(0.03, Vector3(-0.20, 0.48, -0.03), C_CREAM))
		r.add_child(_ball(0.03, Vector3(0.20, 0.48, -0.03), C_CREAM))
		# Glowing cute screen with wallpaper
		r.add_child(_box(Vector3(0.48, 0.30, 0.01), Vector3(0, 0.28, -0.03), Color(0.95, 0.88, 0.98), "plain"))
		r.add_child(_ball(0.05, Vector3(0, 0.28, -0.02), C_SAKURA)) # Heart on wallpaper
		# Pastel cute keyboard & mouse
		r.add_child(_box(Vector3(0.34, 0.015, 0.12), Vector3(0, 0.01, 0.14), C_CREAM, "matte"))
		r.add_child(_soft(Vector3(0.06, 0.03, 0.09), Vector3(0.24, 0.015, 0.14), C_SAKURA)) # Cute mouse
		# Cute strawberry milk carton beside monitor!
		r.add_child(_box(Vector3(0.06, 0.12, 0.06), Vector3(-0.32, 0.06, 0.02), C_SAKURA, "matte"))
		r.add_child(_cyl(0.005, 0.005, 0.08, Vector3(-0.32, 0.14, 0.02), C_WHITE, "matte", Vector3(0.2, 0, 0.2)))
	else:
		# Cute Slim Pastel Laptop on stand with mug
		r.add_child(_box(Vector3(0.36, 0.015, 0.26), Vector3(0, 0.02, 0.04), C_SAKURA, "metal"))
		r.add_child(_box(Vector3(0.36, 0.25, 0.015), Vector3(0, 0.14, -0.10), C_SAKURA, "metal", Vector3(-0.25, 0, 0)))
		r.add_child(_box(Vector3(0.33, 0.22, 0.01), Vector3(0, 0.14, -0.09), Color(0.92, 0.96, 1.0), "plain", Vector3(-0.25, 0, 0)))
		# Cute ceramic mug with bear face
		r.add_child(_cyl(0.04, 0.035, 0.09, Vector3(0.28, 0.045, 0.04), C_CREAM, "matte", Vector3.ZERO, 14))
		r.add_child(_ball(0.012, Vector3(0.28, 0.06, 0.08), C_BLACK))
	return r

static func _b_tea_set(s: int) -> Node3D:
	var r := Node3D.new()
	# Cute wooden serving tray
	r.add_child(_box(Vector3(0.44, 0.02, 0.32), Vector3(0, 0.01, 0), C_WOOD_L, "wood"))
	# Pastel teapot
	r.add_child(_ball(0.07, Vector3(-0.10, 0.08, 0), C_SAKURA if s == 0 else C_MINT))
	r.add_child(_cyl(0.03, 0.03, 0.03, Vector3(-0.10, 0.16, 0), C_GOLD, "metal", Vector3.ZERO, 12))
	# 2 teacups on saucers
	r.add_child(_cyl(0.04, 0.04, 0.01, Vector3(0.12, 0.02, -0.06), C_CREAM, "matte", Vector3.ZERO, 12))
	r.add_child(_cyl(0.03, 0.02, 0.04, Vector3(0.12, 0.045, -0.06), C_CREAM, "matte", Vector3.ZERO, 12))
	# Cute strawberry cupcake!
	r.add_child(_cyl(0.03, 0.02, 0.03, Vector3(0.12, 0.035, 0.06), C_TAN, "matte", Vector3.ZERO, 12))
	r.add_child(_soft(Vector3(0.07, 0.05, 0.07), Vector3(0.12, 0.07, 0.06), C_SAKURA))
	r.add_child(_ball(0.015, Vector3(0.12, 0.10, 0.06), C_CORAL))
	return r

static func _b_rug(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Daisy flower rug (As in Animal Crossing!)
		r.add_child(_cyl(0.34, 0.34, 0.02, Vector3(0, 0.015, 0), C_BUTTER, "fabric", Vector3.ZERO, 24))
		for i in range(6):
			var a := TAU * i / 6.0
			r.add_child(_soft(Vector3(0.48, 0.02, 0.34), Vector3(cos(a) * 0.44, 0.01, sin(a) * 0.44), C_WHITE, "fabric", Vector3(0, -a, 0)))
	elif s == 1:
		# Fluffy white cloud rug
		r.add_child(_soft(Vector3(1.3, 0.025, 0.85), Vector3(0, 0.01, 0), C_WHITE))
		r.add_child(_soft(Vector3(0.75, 0.025, 0.65), Vector3(-0.50, 0.01, -0.15), C_WHITE))
		r.add_child(_soft(Vector3(0.75, 0.025, 0.65), Vector3(0.50, 0.01, 0.15), C_WHITE))
		r.add_child(_soft(Vector3(0.60, 0.025, 0.50), Vector3(0.0, 0.01, -0.35), C_WHITE))
	elif s == 2:
		# Bear-face shaped round rug
		r.add_child(_cyl(0.72, 0.72, 0.02, Vector3(0, 0.01, 0), C_TAN, "fabric", Vector3.ZERO, 30))
		# Bear ears
		r.add_child(_cyl(0.24, 0.24, 0.02, Vector3(-0.52, 0.01, -0.52), C_TAN, "fabric", Vector3.ZERO, 20))
		r.add_child(_cyl(0.24, 0.24, 0.02, Vector3(0.52, 0.01, -0.52), C_TAN, "fabric", Vector3.ZERO, 20))
		r.add_child(_cyl(0.14, 0.14, 0.025, Vector3(-0.52, 0.015, -0.52), C_CREAM, "fabric", Vector3.ZERO, 16))
		r.add_child(_cyl(0.14, 0.14, 0.025, Vector3(0.52, 0.015, -0.52), C_CREAM, "fabric", Vector3.ZERO, 16))
		# Embroidered face
		r.add_child(_soft(Vector3(0.36, 0.02, 0.28), Vector3(0, 0.015, 0.12), C_CREAM))
		r.add_child(_ball(0.04, Vector3(0, 0.025, 0.06), C_BLACK))
	else:
		# Cozy pastel fringed rug
		r.add_child(_box(Vector3(2.00, 0.02, 1.40), Vector3(0, 0.01, 0), C_CREAM, "fabric"))
		r.add_child(_box(Vector3(1.70, 0.022, 1.10), Vector3(0, 0.015, 0), C_SAKURA, "fabric"))
	return r

static func _b_plant(s: int) -> Node3D:
	var r := Node3D.new()
	var potcol := _pick([C_SAKURA, C_CREAM, C_MINT, C_LILAC], s)
	# Fluted pastel ceramic pot
	r.add_child(_cyl(0.18, 0.14, 0.32, Vector3(0, 0.16, 0), potcol, "matte", Vector3.ZERO, 20))
	r.add_child(_cyl(0.20, 0.20, 0.05, Vector3(0, 0.34, 0), potcol.lightened(0.08), "matte", Vector3.ZERO, 20))
	if s == 0:
		# Monstera plant with lush leaves
		r.add_child(_cyl(0.02, 0.02, 0.40, Vector3(0, 0.50, 0), C_SAGE_D, "matte", Vector3.ZERO, 8))
		r.add_child(_soft(Vector3(0.58, 0.14, 0.44), Vector3(0.10, 0.78, 0.05), C_SAGE))
		r.add_child(_soft(Vector3(0.48, 0.12, 0.38), Vector3(-0.14, 0.68, 0.08), C_SAGE_D))
		r.add_child(_soft(Vector3(0.46, 0.12, 0.34), Vector3(0.08, 0.92, -0.06), C_SAGE))
	elif s == 1:
		# Cute round barrel cactus with a blooming pink flower!
		r.add_child(_soft(Vector3(0.26, 0.42, 0.26), Vector3(0, 0.54, 0), C_SAGE))
		r.add_child(_ball(0.06, Vector3(0, 0.78, 0), C_PINK))
		r.add_child(_ball(0.03, Vector3(0, 0.82, 0), C_BUTTER))
	elif s == 2:
		# Potted ficus in woven basket
		r.add_child(_cyl(0.03, 0.02, 0.60, Vector3(0, 0.62, 0), C_WOOD_D, "wood", Vector3.ZERO, 10))
		r.add_child(_soft(Vector3(0.65, 0.28, 0.65), Vector3(0, 0.88, 0), C_SAGE))
		r.add_child(_soft(Vector3(0.50, 0.24, 0.50), Vector3(0, 1.10, 0), C_SAGE_D))
	else:
		# Fresh tulips & daisies in vase
		for a in [0.0, 1.2, 2.4, 3.6, 4.8]:
			r.add_child(_cyl(0.008, 0.008, 0.35, Vector3(cos(a) * 0.06, 0.48, sin(a) * 0.06), C_SAGE, "matte", Vector3(sin(a)*0.2, 0, cos(a)*0.2)))
			r.add_child(_soft(Vector3(0.09, 0.13, 0.09), Vector3(cos(a) * 0.12, 0.68, sin(a) * 0.12), _pick([C_SAKURA, C_WHITE, C_PEACH], int(a))))
	return r

static func _b_painting(s: int) -> Node3D:
	var r := Node3D.new()
	var frame := C_WOOD_L if s == 0 else C_GOLD
	r.add_child(_box(Vector3(0.68, 0.88, 0.04), Vector3(0, 0, 0), frame, "wood" if s == 0 else "metal"))
	r.add_child(_box(Vector3(0.58, 0.78, 0.02), Vector3(0, 0, 0.025), C_CREAM, "plain"))
	if s == 0:
		# Cute pastel flowers artwork
		r.add_child(_ball(0.10, Vector3(0, 0.05, 0.04), C_SAKURA))
		r.add_child(_ball(0.04, Vector3(0, 0.05, 0.05), C_BUTTER))
		r.add_child(_soft(Vector3(0.08, 0.22, 0.04), Vector3(0, -0.15, 0.04), C_SAGE))
	elif s == 1:
		# Landscape
		r.add_child(_box(Vector3(0.58, 0.35, 0.01), Vector3(0, -0.20, 0.035), C_MINT, "plain"))
		r.add_child(_box(Vector3(0.58, 0.43, 0.01), Vector3(0, 0.18, 0.035), C_SKY, "plain"))
		r.add_child(_ball(0.08, Vector3(0.15, 0.25, 0.04), C_BUTTER)) # Sun
	else:
		# Strawberries still-life
		r.add_child(_ball(0.09, Vector3(-0.08, -0.06, 0.04), C_CORAL))
		r.add_child(_ball(0.08, Vector3(0.10, -0.08, 0.04), C_CORAL))
		r.add_child(_ball(0.03, Vector3(-0.08, 0.04, 0.04), C_SAGE))
	return r

static func _b_poster(s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_box(Vector3(0.52, 0.72, 0.02), Vector3(0, 0, 0), C_CREAM, "plain"))
	if s == 0:
		# Pastel boho rainbow
		var rcols := [C_SAKURA, C_PEACH, C_BUTTER, C_MINT]
		for i in range(4):
			r.add_child(_cyl(0.22 - i * 0.04, 0.22 - i * 0.04, 0.01, Vector3(0, -0.05, 0.015), _pick(rcols, i), "plain", Vector3(PI/2, 0, 0), 20))
		r.add_child(_box(Vector3(0.50, 0.24, 0.02), Vector3(0, -0.18, 0.02), C_CREAM, "plain"))
	else:
		# Cute kawaii cat face
		r.add_child(_ball(0.16, Vector3(0, 0, 0.02), C_WHITE))
		r.add_child(_ball(0.02, Vector3(0, -0.03, 0.03), C_PINK)) # Nose
		r.add_child(_ball(0.025, Vector3(-0.07, 0.02, 0.03), C_BLACK))
		r.add_child(_ball(0.025, Vector3(0.07, 0.02, 0.03), C_BLACK))
		r.add_child(_ball(0.035, Vector3(-0.11, -0.05, 0.03), C_SAKURA)) # Blush
		r.add_child(_ball(0.035, Vector3(0.11, -0.05, 0.03), C_SAKURA))  # Blush
	return r

static func _b_curtain(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_CREAM if s == 0 else C_SAKURA
	# Wooden or gold curtain rod
	r.add_child(_cyl(0.02, 0.02, 1.45, Vector3(0, 0.45, 0), C_GOLD, "metal", Vector3(0, 0, PI/2), 12))
	r.add_child(_ball(0.04, Vector3(-0.74, 0.45, 0), C_GOLD, "metal"))
	r.add_child(_ball(0.04, Vector3(0.74, 0.45, 0), C_GOLD, "metal"))
	# Left & right sheer draped panels with tiebacks
	for sx in [-1.0, 1.0]:
		r.add_child(_box(Vector3(0.44, 1.35, 0.04), Vector3(sx * 0.45, -0.22, 0), col, "fabric"))
		# Tieback ribbon
		r.add_child(_box(Vector3(0.12, 0.04, 0.06), Vector3(sx * 0.45, -0.18, 0), C_GOLD if s == 0 else C_PINK, "fabric"))
	return r

static func _b_plush(s: int) -> Node3D:
	return _b_plush_teddy(s)

static func _b_books(s: int) -> Node3D:
	var r := Node3D.new()
	var cols := [C_SAKURA, C_MINT, C_LILAC, C_BUTTER]
	if s == 0:
		# Stack of pastel books with decorative crystal
		for i in range(4):
			r.add_child(_box(Vector3(0.24, 0.045, 0.18), Vector3(0, 0.025 + i * 0.045, 0), _pick(cols, i), "matte", Vector3(0, i * 0.12, 0)))
		r.add_child(_ball(0.03, Vector3(0, 0.22, 0), Color(0.90, 0.95, 1.0), "plain"))
	else:
		# Row of books between wooden bookends
		for i in range(5):
			r.add_child(_box(Vector3(0.04, 0.24, 0.16), Vector3(-0.12 + i * 0.05, 0.12, 0), _pick(cols, i), "matte"))
		for sx in [-1.0, 1.0]:
			r.add_child(_box(Vector3(0.03, 0.20, 0.16), Vector3(sx * 0.18, 0.10, 0), C_WOOD_L, "wood"))
	return r

static func _b_vase(s: int) -> Node3D:
	var r := Node3D.new()
	var col := _pick([C_SAKURA, C_CREAM, C_MINT], s)
	r.add_child(_soft(Vector3(0.22, 0.34, 0.22), Vector3(0, 0.17, 0), col, "matte"))
	r.add_child(_cyl(0.05, 0.05, 0.08, Vector3(0, 0.36, 0), col, "matte", Vector3.ZERO, 14))
	# Green branch with cute bloom
	r.add_child(_cyl(0.008, 0.008, 0.24, Vector3(0, 0.46, 0), C_SAGE, "matte", Vector3.ZERO, 8))
	r.add_child(_ball(0.04, Vector3(0.02, 0.58, 0), C_WHITE))
	r.add_child(_ball(0.02, Vector3(0.02, 0.58, 0.03), C_BUTTER))
	return r

static func _b_clock(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Bear-eared cute wall clock
		r.add_child(_cyl(0.20, 0.20, 0.04, Vector3(0, 0, 0), C_CREAM, "matte", Vector3(PI/2, 0, 0), 24))
		r.add_child(_ball(0.06, Vector3(-0.15, 0.18, 0), C_SAKURA)) # Bear ear
		r.add_child(_ball(0.06, Vector3(0.15, 0.18, 0), C_SAKURA))  # Bear ear
		# Hands
		r.add_child(_box(Vector3(0.012, 0.10, 0.01), Vector3(0, 0.04, 0.03), C_BLACK, "plain"))
		r.add_child(_box(Vector3(0.08, 0.012, 0.01), Vector3(0.03, 0, 0.03), C_BLACK, "plain"))
	else:
		r.add_child(_cyl(0.20, 0.20, 0.04, Vector3(0, 0, 0), C_WOOD_L, "wood", Vector3(PI/2, 0, 0), 24))
		r.add_child(_box(Vector3(0.012, 0.10, 0.01), Vector3(0, 0.04, 0.03), C_GOLD, "metal"))
	return r

static func _b_shelfw(s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_box(Vector3(0.85, 0.05, 0.24), Vector3(0, 0, 0), C_WOOD_L, "wood"))
	for sx in [-1.0, 1.0]:
		r.add_child(_box(Vector3(0.04, 0.14, 0.22), Vector3(sx * 0.38, -0.09, 0), C_WOOD_M, "wood"))
	# Mini plant & mini book on shelf
	r.add_child(_cyl(0.035, 0.03, 0.08, Vector3(-0.25, 0.06, 0), C_SAKURA, "matte", Vector3.ZERO, 12))
	r.add_child(_ball(0.04, Vector3(-0.25, 0.12, 0), C_SAGE))
	r.add_child(_box(Vector3(0.08, 0.12, 0.14), Vector3(0.22, 0.08, 0), C_LILAC, "matte"))
	return r

static func _b_candle(s: int) -> Node3D:
	var r := Node3D.new()
	if s == 0:
		# Chubby pastel candle with warm flame
		r.add_child(_cyl(0.06, 0.065, 0.16, Vector3(0, 0.08, 0), C_SAKURA, "matte", Vector3.ZERO, 16))
		r.add_child(_ball(0.022, Vector3(0, 0.18, 0), C_BUTTER, "plain"))
	else:
		# Aroma diffuser with reeds
		r.add_child(_cyl(0.05, 0.05, 0.10, Vector3(0, 0.05, 0), C_CREAM, "matte", Vector3.ZERO, 16))
		for a in [-0.2, 0.0, 0.2]:
			r.add_child(_cyl(0.004, 0.004, 0.22, Vector3(a * 0.05, 0.16, 0), C_WOOD_M, "wood", Vector3(0, 0, a)))
	return r

static func _b_garland(s: int) -> Node3D:
	var r := Node3D.new()
	var cols := [C_SAKURA, C_BUTTER, C_MINT, C_SKY, C_LILAC, C_PEACH]
	if s == 0:
		# Pastel bunting flags
		for i in range(8):
			var x := -0.80 + i * 0.22
			var y := -absf(x) * 0.14
			r.add_child(_box(Vector3(0.14, 0.16, 0.01), Vector3(x, y, 0), _pick(cols, i), "plain"))
	else:
		# Fairy light glowing stars
		for i in range(9):
			var x := -0.88 + i * 0.22
			var y := -absf(x) * 0.12
			r.add_child(_ball(0.045, Vector3(x, y, 0), C_BUTTER, "plain"))
	return r

# ----------------------------------------------------------------- PREMIUM ----
static func _b_psofa(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_LILAC if s == 0 else C_SAKURA
	r.add_child(_soft(Vector3(2.2, 0.44, 0.95), Vector3(0, 0.28, 0), col, "fabric"))
	r.add_child(_soft(Vector3(2.1, 0.65, 0.24), Vector3(0, 0.72, -0.38), col, "fabric"))
	# Gold frame details
	r.add_child(_cyl(0.04, 0.04, 0.92, Vector3(-1.08, 0.52, 0), C_GOLD, "metal", Vector3(PI/2, 0, 0), 12))
	r.add_child(_cyl(0.04, 0.04, 0.92, Vector3(1.08, 0.52, 0), C_GOLD, "metal", Vector3(PI/2, 0, 0), 12))
	for l in _legs(0.96, 0.36, 0.12, C_GOLD):
		r.add_child(l)
	return r

static func _b_parmchair(s: int) -> Node3D:
	var r := Node3D.new()
	var col := C_LILAC if s == 0 else C_SAKURA
	r.add_child(_soft(Vector3(0.92, 0.42, 0.88), Vector3(0, 0.28, 0), col, "fabric"))
	r.add_child(_soft(Vector3(0.88, 0.78, 0.22), Vector3(0, 0.78, -0.34), col, "fabric"))
	for l in _legs(0.34, 0.34, 0.12, C_GOLD):
		r.add_child(l)
	return r

static func _b_pbed(s: int) -> Node3D:
	var r := Node3D.new()
	# Princess Canopy Four-Poster Bed
	r.add_child(_box(Vector3(1.80, 0.30, 2.15), Vector3(0, 0.18, 0), C_WHITE, "wood"))
	r.add_child(_soft(Vector3(1.70, 0.28, 2.05), Vector3(0, 0.46, 0), C_CREAM))
	r.add_child(_box(Vector3(1.72, 0.12, 1.45), Vector3(0, 0.60, 0.30), C_LILAC, "fabric"))
	r.add_child(_soft(Vector3(0.68, 0.20, 0.42), Vector3(-0.42, 0.68, -0.74), C_WHITE))
	r.add_child(_soft(Vector3(0.68, 0.20, 0.42), Vector3(0.42, 0.68, -0.74), C_WHITE))
	# 4 Gold Posts & Canopy
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			r.add_child(_cyl(0.03, 0.03, 2.20, Vector3(sx * 0.88, 1.10, sz * 1.05), C_GOLD, "metal", Vector3.ZERO, 12))
			r.add_child(_ball(0.06, Vector3(sx * 0.88, 2.22, sz * 1.05), C_GOLD, "metal"))
	# Draped sheer fabric top
	r.add_child(_box(Vector3(1.80, 0.04, 2.14), Vector3(0, 2.18, 0), Color(1.0, 0.95, 0.98, 0.7), "plain"))
	return r

static func _b_ptable(s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_box(Vector3(1.55, 0.07, 0.95), Vector3(0, 0.74, 0), C_WHITE, "marble"))
	for l in _legs(0.68, 0.38, 0.72, C_GOLD):
		r.add_child(l)
	return r

static func _b_pchandelier(_s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_cyl(0.02, 0.02, 0.45, Vector3(0, 0.22, 0), C_GOLD, "metal", Vector3.ZERO, 10))
	r.add_child(_ball(0.06, Vector3(0, 0, 0), C_GOLD, "metal"))
	for i in range(8):
		var a := TAU * i / 8.0
		r.add_child(_cyl(0.01, 0.01, 0.32, Vector3(cos(a) * 0.18, -0.15, sin(a) * 0.18), C_GOLD, "metal", Vector3(0.4, 0, 0), 8))
		r.add_child(_soft(Vector3(0.09, 0.12, 0.09), Vector3(cos(a) * 0.32, -0.30, sin(a) * 0.32), Color(1.0, 0.96, 0.84), "plain"))
	return r

static func _b_ppiano(_s: int) -> Node3D:
	var r := Node3D.new()
	# White Grand Piano
	r.add_child(_box(Vector3(1.40, 0.95, 0.40), Vector3(0, 0.48, -0.25), C_WHITE, "matte"))
	r.add_child(_box(Vector3(1.40, 0.08, 0.34), Vector3(0, 0.98, -0.25), C_WOOD_L, "wood"))
	r.add_child(_box(Vector3(1.40, 0.15, 0.34), Vector3(0, 0.92, 0.18), C_WHITE, "matte"))
	r.add_child(_box(Vector3(1.30, 0.03, 0.18), Vector3(0, 0.95, 0.20), C_CREAM, "plain")) # Keys
	# Gold curved prop stick
	r.add_child(_cyl(0.015, 0.015, 0.40, Vector3(0.50, 1.15, -0.15), C_GOLD, "metal", Vector3(0.4, 0, 0), 8))
	# Legs
	for sx in [-1.0, 1.0]:
		r.add_child(_cyl(0.045, 0.04, 0.62, Vector3(sx * 0.58, 0.31, 0.26), C_WHITE, "matte", Vector3.ZERO, 12))
		r.add_child(_cyl(0.04, 0.04, 0.62, Vector3(sx * 0.58, 0.31, -0.30), C_WHITE, "matte", Vector3.ZERO, 12))
	# Piano stool with pink velvet cushion
	r.add_child(_box(Vector3(0.50, 0.07, 0.32), Vector3(0, 0.85, 0.52), C_SAKURA, "fabric"))
	return r

static func _b_part(s: int) -> Node3D:
	var r := Node3D.new()
	r.add_child(_box(Vector3(1.30, 1.00, 0.06), Vector3(0, 0, 0), C_GOLD, "metal"))
	r.add_child(_box(Vector3(1.15, 0.85, 0.02), Vector3(0, 0, 0.03), C_CREAM, "plain"))
	r.add_child(_ball(0.18, Vector3(-0.25, 0.10, 0.06), C_SAKURA, "plain"))
	r.add_child(_box(Vector3(0.48, 0.38, 0.02), Vector3(0.20, -0.14, 0.06), C_MINT, "plain"))
	return r

static func _b_pbookshelf(s: int) -> Node3D:
	var r := Node3D.new()
	var frame := C_CREAM if s == 0 else C_WOOD_L
	r.add_child(_box(Vector3(1.30, 2.20, 0.42), Vector3(0, 1.10, 0), frame, "matte"))
	r.add_child(_box(Vector3(1.20, 2.10, 0.38), Vector3(0, 1.10, 0.03), C_WHITE, "matte"))
	var cols := [C_SAKURA, C_MINT, C_BUTTER, C_LILAC, C_PEACH]
	for i in range(4):
		var yy := 0.34 + i * 0.50
		r.add_child(_box(Vector3(1.20, 0.04, 0.40), Vector3(0, yy, 0.04), C_WOOD_L, "wood"))
		for k in range(6):
			r.add_child(_box(Vector3(0.06, 0.32, 0.26), Vector3(-0.48 + k * 0.18, yy + 0.18, 0.05), _pick(cols, i + k), "matte"))
	# Gold ladder rail
	r.add_child(_cyl(0.015, 0.015, 1.25, Vector3(0, 1.45, 0.24), C_GOLD, "metal", Vector3(0, 0, PI/2), 10))
	return r
