extends Node2D
## enums
## consts

const RADIUS: int = 32
const SPEED: float = 256
const MAX_HEALTH: int = 10


## exports
## public vars

var health: int = MAX_HEALTH:
	set(value): 
		if value < 0: die()
		else: health = value
	get(): return health

var attack_timer: float = 0

var enemy: bool = false

var selected: bool = false:
	set(value):
		selected = value;
		if selected: selection_indicator.show()
		else: selection_indicator.hide()
	get(): return selected

var target: Vector2 = Vector2.ZERO:
	set(value):
		var size = Vector2(RADIUS, RADIUS)
		target = value.clamp(map.bounding_box.position + size, map.bounding_box.size - size)

## private vars
## onready vars

@onready var selection_indicator: Sprite2D = $CircleSelectionIndicator
@onready var collider: Area2D = $Collider
@onready var map: Node = $"../../Map"
@onready var units := $"../../Units"
@onready var player := $"../../Player"

## built-in override methods

func _ready() -> void:
	startup()
	_draw()
	pass

func _process(delta: float) -> void:
	if (target - position).length() > SPEED * delta:
		position += delta * (target - position).normalized() * SPEED
	if attack_timer < 2:
		attack_timer += delta
	for unit in units.get_children():
		if (unit.enemy && !enemy) || (!unit.enemy && enemy):
			if (unit.position - position).length() <= 20:
				if unit.try_attack():
					health -= 5

## public methods

func startup() -> void:
	selected = false
	target = global_position

func try_attack() -> bool:
	if attack_timer >= 2:
		attack_timer = 0
		return true
	else: return false

func die() -> void:
	player.deselect_all()
	queue_free()

## private methods

func _draw() -> void:
	var color
	if enemy: color = Color.RED
	else: color = Color.BLUE
	draw_circle(Vector2(0, 0), 10, color)
