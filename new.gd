extends Node

@export var ball: PackedScene

var spawn_count : int = 250
var spawned_ball : int = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	spawn_balls()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func spawn_balls():
	#var balls = ball.instantiate()
	#balls.position = Vector2(randi_range(702, 713), 290)
	#add_child(balls)
	#while spawned_ball < spawn_count:
		#balls = ball.instantiate()
		#balls.position = Vector2(randi_range(328,330), 281)
		#add_child(balls)
		#spawned_ball += 1
		#await get_tree().create_timer(1).timeout
		#update()
		
	var balls = ball.instantiate()
	balls.position = Vector2(randi_range(702, 713), 290)
	add_child(balls)
	while spawned_ball < spawn_count:
		balls = ball.instantiate()
		balls.position = Vector2(randi_range(707,709), 281)
		add_child(balls)
		spawned_ball += 1
		await get_tree().create_timer(1).timeout
		update()
		
func _input(event):
	if event.is_action_pressed("ui_accept"):  # Spacebar by default
		# Spawn a ball on space press if the count allows it
		spawn_single_ball(Vector2(randi_range(283, 369), 293))
		disable_bottom_collision()
		print("disabled")
		
func spawn_single_ball(position):
	# Creates and positions a single ball
	if ball and spawned_ball < spawn_count:
		var new_ball = ball.instantiate()
		new_ball.position = position
		add_child(new_ball)
		spawned_ball += 1
		update()
		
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
