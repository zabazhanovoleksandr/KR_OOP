extends Node2D
## enums
## consts

const SOLDIER: Resource = preload("../../units/soldier/main.tscn")
const MAX_HEALTH: int = 50

## exports
## public vars

var spawn_timer: float = 0

var enemy: bool = false

var health: int = MAX_HEALTH:
	set(value): 
		if value < 0: die()
		else: health = value
	get(): return health

## private vars
## onready vars

@onready var units = $"../../Units"

## built-in override methods

func _ready() -> void:
	_draw()

func _process(delta: float) -> void:
	for unit in units.get_children():
		if (unit.enemy && !enemy) || (!unit.enemy && enemy):
			if (unit.position - position).length() <= 40:
				if unit.try_attack():
					health -= 5
	if spawn_timer > 5:
		spawn_timer = 0
		var rng = RandomNumberGenerator.new()
		var target = position + Vector2(rng.randf_range(-64, 64), rng.randf_range(-64, 64))
		var soldier = SOLDIER.instantiate()
		soldier.position = target
		soldier.enemy = enemy
		units.add_child(soldier)
	spawn_timer += delta

## public methods

func die() -> void:
	queue_free()

## private methods

func _draw() -> void:
	var color
	if enemy: color = Color(1, 0.5, 0.5)
	else: color = Color(0.5, 0.5, 1)
	draw_circle(Vector2(0, 0), 30, color)
