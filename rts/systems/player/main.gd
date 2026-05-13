extends Node
## enums
## consts

const TYPE_HINT_CAMERA: Script = preload("../camera/main.gd")
const TYPE_HINT_SELECTOR: Script = preload("../selector/main.gd")
const SPAWNER: Resource = preload("../../objects/buildings/spawner/spawner.tscn")
const VICTORY := preload("../../objects/victory.tscn")
const DEFEAT := preload("../../objects/defeat.tscn")

## exports
## public vars

var mouse_dragbox_start_position: Vector2 = Vector2.ZERO
var mouse_dragbox_end_position: Vector2 = Vector2.ZERO
var player_selection: Array[Node2D] = []

## private vars
## onready vars

@onready var camera := $Camera
@onready var selector := $Selector
@onready var units := $"../Units"
@onready var buildings := $"../Buildings"

## built-in override methods
func _ready() -> void:
	startup()

func _process(delta: float) -> void:
	camera_inputs(delta)
	order_move()
	order_build()
	selector_dragbox()
	check_state()

## public methods

func update_player_selection(new_selection: Array[Node2D]) -> void:
	for object in (player_selection):
		selector.deselect_object(object)
	player_selection = new_selection
	for object in (player_selection):
		selector.select_object(object)

func deselect_all() -> void:
	for object in (player_selection):
		selector.deselect_object(object)
	player_selection = []

func camera_inputs(delta: float) -> void:
	camera_pan(delta)
	camera_move(delta)

func camera_pan(delta: float) -> void:
	if Input.get_mouse_mode() != Input.MOUSE_MODE_CONFINED: return
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	camera.camera_pan(delta, mouse_pos, viewport_size)

func camera_move(delta: float) -> void:
	var direction: Vector2 = Vector2.ZERO
	if Input.is_action_pressed(&"input_action_camera_up"): direction.y = -1
	if Input.is_action_pressed(&"input_action_camera_down"): direction.y = 1
	if Input.is_action_pressed(&"input_action_camera_left"): direction.x = -1
	if Input.is_action_pressed(&"input_action_camera_right"): direction.x = 1
	if direction == Vector2.ZERO: return
	camera.camera_move(delta, direction)

func selector_dragbox() -> void:
	if Input.is_action_pressed(&"input_action_lmb"):
		var viewport = get_viewport()
		if mouse_dragbox_start_position == Vector2.ZERO:
			mouse_dragbox_start_position = viewport.get_mouse_position() + camera.position - viewport.get_visible_rect().size / 2
			mouse_dragbox_end_position = mouse_dragbox_start_position
		mouse_dragbox_end_position = viewport.get_mouse_position() + camera.position - viewport.get_visible_rect().size / 2
		selector.update_selection_rect(Rect2(mouse_dragbox_start_position, mouse_dragbox_end_position - mouse_dragbox_start_position).abs())
	if Input.is_action_just_released(&"input_action_lmb"):
		var dragbox_rect = Rect2(mouse_dragbox_start_position, mouse_dragbox_end_position - mouse_dragbox_start_position).abs()
		if(dragbox_rect.size.x > selector.DRAGBOX_MIN_SIZE && dragbox_rect.size.y > selector.DRAGBOX_MIN_SIZE):
			# Multiple selection
			update_player_selection(selector.dragbox_select_objects(units.get_children(), dragbox_rect))
		else:
			# Single selection
			update_player_selection([])
			for object: Node2D in units.get_children():
				if !object.enemy:
					if selector.select_object_with_collider(object.collider, get_viewport().get_mouse_position(), camera):
						update_player_selection([object])
						break
		mouse_dragbox_end_position = Vector2.ZERO
		mouse_dragbox_start_position = Vector2.ZERO
		selector.dragbox_hide()

func order_move() -> void:
	if Input.is_action_just_released(&"input_action_rmb"):
		for unit in player_selection:
			var target = get_viewport().get_mouse_position() + camera.position - get_viewport().get_visible_rect().size / 2
			var rng = RandomNumberGenerator.new()
			var width = sqrt(player_selection.size())
			var offset = Vector2(rng.randf_range(-width, width), rng.randf_range(-width, width))
			unit.target = target + offset * unit.RADIUS

func order_build() -> void:
	if Input.is_action_just_released(&"input_action_build"):
		if player_selection.size() >= 5:
			var target = get_viewport().get_mouse_position() + camera.position - get_viewport().get_visible_rect().size / 2
			var count = 0
			for unit in player_selection:
				unit.queue_free()
				count += 1
				if count >= 5: break
				if count < 5: pass
			update_player_selection([])
			var spawner = SPAWNER.instantiate()
			spawner.position = target
			buildings.add_child(spawner)
			
func check_state() -> void:
	var friendly = 0
	var enemy = 0
	for building in buildings.get_children():
		if building.enemy: enemy += 1
		else: friendly += 1
	if friendly == 0: defeat()
	if(enemy == 0): victory()

func defeat() -> void:
	get_tree().change_scene_to_file("objects/defeat.tscn")

func victory() -> void:
	get_tree().change_scene_to_file("objects/victory.tscn")

func startup() -> void:
	var rng = RandomNumberGenerator.new()
	var target = Vector2(rng.randf_range(-400, 400), rng.randf_range(-300, 300))
	var spawner1 = SPAWNER.instantiate()
	spawner1.position = target
	buildings.add_child(spawner1)
	target = Vector2(rng.randf_range(-400, 400), rng.randf_range(-300, 300))
	var spawner2 = SPAWNER.instantiate()
	spawner2.position = target
	spawner2.enemy = true
	buildings.add_child(spawner2)

## private methods
