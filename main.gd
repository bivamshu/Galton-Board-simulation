extends Node

@export var ball: PackedScene

var spawn_count : int = 1000 
var spawned_ball : int = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	spawn_balls()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func spawn_balls():
	while spawned_ball < spawn_count:
		var balls = ball.instantiate()
		balls.position = Vector2(randi_range(328, 350), 100)
		add_child(balls)
		spawned_ball += 1
		await get_tree().create_timer(0.7).timeout
		update()
		
func _input(event):
	if event.is_action_pressed("ui_accept"):  # 'ui_accept' corresponds to the spacebar by default
		disable_bottom_collision()
		print("disabled")

func disable_bottom_collision():
	var collision_shape = $Funnel/Bottom
	 # Adjust if the path differs
	if collision_shape:
		collision_shape.position = Vector2(0, 0) 
		print("here") # Disables the collision shape

func update():
	if $Label/Label:
		$Label/Label.text = "Balls: " + str(spawned_ball)


func _on_area_2d_body_entered(body):
	print("here")
