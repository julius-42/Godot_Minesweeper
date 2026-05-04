extends TileMap

const GRID_WIDTH = 9
const GRID_HEIGHT = 9
const MINES_CT = 10
const TILES = [Vector2i(0,0),Vector2i(1,0),Vector2i(2,0),Vector2i(0,1),Vector2i(1,1),Vector2i(2,1),Vector2i(0,2)]

var mines_cords = []
var nums_cords = []
@export var reset : Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_up_board()


func generate_mines() -> void:
	var x; var y
	for i in range(10):
		while true:
			x = randi_range(0,8); y = randi_range(0,8)
			if not mines_cords.has(Vector2i(x,y)):
				break
		mines_cords.append(Vector2i(x,y))


func generate_nums() -> void:
	for mine in mines_cords:
		for y in [-1,0,1]:
			for x in [-1,0,1]:
				if x == 0 and y == 0:
					continue
				var idx = index_by_x_y(nums_cords, mine.x+x, mine.y+y)
				if idx == -1:
					nums_cords.append(Vector3i(mine.x+x, mine.y+y, 1))
				else:
					nums_cords[idx].z += 1


func index_by_x_y(arr : Array, x : int, y : int) -> int:
	for i in range(arr.size()):
		if arr[i].x == x and arr[i].y == y:
			return i
	return -1


func set_up_board() -> void:
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			set_cell(0,Vector2i(x,y),0,Vector2i(2,3))
	mines_cords.clear()
	nums_cords.clear()
	generate_mines()
	generate_nums()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("reveal"):
		var mouse = local_to_map(get_local_mouse_position())
		if mouse.x >= 0 and mouse.x < GRID_WIDTH and mouse.y >= 0 and mouse.y < GRID_HEIGHT:
			reveal_cell(mouse)


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event.is_action_pressed("reveal"):
		set_up_board()


func reveal_cell(cords: Vector2i) -> void:
	var idx = index_by_x_y(nums_cords, cords.x, cords.y)
	
	if mines_cords.has(cords):
		set_cell(0, cords, 0, Vector2i(2,2))
	elif idx > -1:
		set_cell(0, cords, 0, TILES[nums_cords[idx].z-1])
	else:
		set_cell(0, cords, 0, Vector2i(1,3))
		var fill_arr = flood_fill(cords)
		for tile in fill_arr:
			set_cell(0, tile, 0, Vector2i(1,3))

func flood_fill(start: Vector2i) -> Array:
	var visited = []
	var queue = [start]

	while queue.size() > 0:
		var current = queue.pop_front()
		var idx = index_by_x_y(nums_cords, current.x, current.y)
		
		if current.x < 0 or current.x >= GRID_WIDTH or current.y < 0 or current.y >= GRID_HEIGHT:
			continue

		if visited.has(current):
			continue

		if index_by_x_y(nums_cords, current.x, current.y) != -1:
			set_cell(0, current, 0, TILES[nums_cords[idx].z-1])
			continue

		visited.append(current)

		queue.append(Vector2i(current.x + 1, current.y))
		queue.append(Vector2i(current.x - 1, current.y))
		queue.append(Vector2i(current.x, current.y + 1))
		queue.append(Vector2i(current.x, current.y - 1))

	return visited
