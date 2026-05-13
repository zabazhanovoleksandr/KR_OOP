extends Node
## enums
## consts

const SPAWNER: Resource = preload("../../objects/buildings/spawner/spawner.tscn")

## exports
## public vars

var attack_timer: float = 0

var build_timer: float = 0

## private vars
## onready vars

@onready var units = $"../Units"
@onready var buildings = $"../Buildings"

## built-in override methods

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	attack_timer += delta
	build_timer += delta
	var rng = RandomNumberGenerator.new()
	var unit_count = 0
	var building_count = 0
	for unit in units.get_children():
		if unit.enemy:
			unit_count += 1
	for building in buildings.get_children():
		if building.enemy:
			building_count += 1
	if attack_timer > 12 && rng.randf_range(0, 10) < building_count * 2:
		attack_timer = 0
		var selected = []
		for unit in units.get_children():
			if unit.enemy:
				if rng.randf_range(0, 1) > 0.5:
					selected.append(unit)
		for building in buildings.get_children():
			if !building.enemy:
				for unit in selected:
					var width = sqrt(selected.size())
					var offset = Vector2(rng.randf_range(-width, width), rng.randf_range(-width, width))
					unit.target = building.position + offset * unit.RADIUS
				break
	if build_timer > 6 && rng.randf_range(5, 8) < unit_count:
		var selected = []
		for unit in units.get_children():
			if selected.size() >= 5:
				break
			if unit.enemy:
				selected.append(unit)
		for building in buildings.get_children():
			if building.enemy:
				var offset = Vector2(rng.randf_range(-128, 128), rng.randf_range(-128, 128))
				var target = building.position + offset
				var spawner = SPAWNER.instantiate()
				spawner.position = target
				spawner.enemy = true
				buildings.add_child(spawner)
				for enemy in selected:
					enemy.queue_free()
				break
			

## public methods
## private methods
