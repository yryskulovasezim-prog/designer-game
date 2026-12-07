class_name IconRenderer
extends Node3D

## Renders a small picture of any catalog item into a SubViewport and returns
## it as a texture, so the catalog shows real thumbnails instead of text.

const Cat := preload("res://scripts/catalog.gd")

var _vp: SubViewport
var _cam: Camera3D
var _holder: Node3D
var _cache: Dictionary = {}
var _busy := false

func _ready() -> void:
	_vp = SubViewport.new()
	_vp.size = Vector2i(128, 128)
	_vp.transparent_bg = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_2X
	add_child(_vp)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-45, -40, 0)
	key.light_energy = 1.05
	key.shadow_enabled = false
	_vp.add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-15, 150, 0)
	fill.light_energy = 0.5
	fill.light_color = Color(0.95, 0.96, 1.0)
	fill.shadow_enabled = false
	_vp.add_child(fill)

	var back := DirectionalLight3D.new()
	back.rotation_degrees = Vector3(25, 20, 0)
	back.light_energy = 0.35
	back.shadow_enabled = false
	_vp.add_child(back)

	_holder = Node3D.new()
	_vp.add_child(_holder)

	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.current = true
	_vp.add_child(_cam)
	_cam.position = Vector3(2.8, 2.2, 3.6)
	_cam.look_at(Vector3(0, 0, 0), Vector3.UP)

func icon(id: String) -> Texture2D:
	if _cache.has(id):
		return _cache[id]
	# one render at a time, otherwise concurrent requests overlap in the viewport
	while _busy:
		await get_tree().process_frame
	_busy = true
	var node: Node3D = Cat.build(id)
	if node == null:
		_busy = false
		return null
	_holder.add_child(node)
	var aabb: AABB = Cat.compute_aabb(node)
	node.position = -aabb.get_center()
	var span := maxf(maxf(aabb.size.x, aabb.size.y), aabb.size.z)
	_cam.size = maxf(span * 1.55, 0.8)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := _vp.get_texture().get_image()
	var tex := ImageTexture.create_from_image(img)
	_cache[id] = tex
	_holder.remove_child(node)
	node.queue_free()
	_busy = false
	return tex