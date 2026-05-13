extends Node
## enums
## consts

const DRAGBOX_MIN_SIZE: int = 12 # Width

## exports
## public vars
## private vars
## onready vars

@onready var ui_dragbox: NinePatchRect = $NinePatchRect

## built-in override methods
func _ready() -> void:
	dragbox_hide()

func _process(_delta: float) -> void:
	pass

## public methods

func select_object_with_collider(collider: Area2D, mouse_pos: Vector2, camera: Node2D) -> bool:
	var collision_circle: CircleShape2D = collider.collision_circle
	return Geometry2D.is_point_in_circle(camera.position + mouse_pos - get_viewport().get_visible_rect().size / 2, collider.global_position, collision_circle.radius)


func dragbox_select_objects(object_list: Array, dragbox_rect: Rect2) -> Array[Node2D]:
	var selection: Array[Node2D] = []
	for object: Node2D in (object_list as Array[Node2D]):
		var screen_position: Vector2 = get_viewport().get_camera_2d().position + object.global_position
		if !object.enemy:
			if dragbox_rect.has_point(screen_position):
				selection.append(object)
		else: deselect_object(object)
	return selection
	

func update_selection_rect(rect: Rect2) -> void:
	ui_dragbox.position = rect.position
	ui_dragbox.size = rect.size
	if rect.size.x > DRAGBOX_MIN_SIZE && rect.size.y > DRAGBOX_MIN_SIZE:
		ui_dragbox.show()

func dragbox_hide() -> void:
	ui_dragbox.hide()

func dragbox_show() -> void:
	ui_dragbox.show()

func select_object(object: Node) -> void: object.selected = true
func deselect_object(object: Node) -> void: object.selected = false
func toggle_select_object(object: Node) -> void: object.selected ^= true

## private methods