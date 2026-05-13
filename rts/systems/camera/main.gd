extends Node2D
## enums
## consts

const CAMERA_PAN_MARGIN: float = 5.0 # Distance from screen edge where camera pan is triggered

## exports
## public vars

var camera_movement_velocity: Vector2 = Vector2.ZERO

## private vars
## onready vars

@onready var camera_2d: Camera2D = $Camera2D
@onready var map: Node = $"../../Map"

## built-in override methods

func _ready() -> void:
	_setup_camera()

func _process(_delta: float) -> void:
	_apply_movement_velocity()

## public methods

func camera_pan(delta: float, mouse_pos: Vector2, viewport_size: Vector2) -> void:
	if mouse_pos.x < CAMERA_PAN_MARGIN: camera_movement_velocity.x = -1 * delta
	if mouse_pos.y < CAMERA_PAN_MARGIN: camera_movement_velocity.y = -1 * delta
	if mouse_pos.x > viewport_size.x - CAMERA_PAN_MARGIN: camera_movement_velocity.x = 1 * delta
	if mouse_pos.y > viewport_size.y - CAMERA_PAN_MARGIN: camera_movement_velocity.y = 1 * delta

func camera_move(delta: float, direction: Vector2) -> void:
	camera_movement_velocity = direction * delta

## private methods

func _setup_camera() -> void:
	camera_2d.position.x = 0;
	camera_2d.position.y = 0;

func _apply_movement_velocity() -> void:
	if camera_movement_velocity != Vector2.ZERO:
		position += camera_movement_velocity * 720
		var screen_size: Vector2 = get_viewport().get_visible_rect().size / 2
		position = position.clamp(map.bounding_box.position + screen_size, map.bounding_box.size - screen_size)
		camera_movement_velocity = Vector2.ZERO
