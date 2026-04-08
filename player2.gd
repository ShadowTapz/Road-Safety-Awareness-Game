extends CharacterBody2D

var speed = 300

func _physics_process(_delta):
	# Movement for Up, Down, Left, Right
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * speed
	move_and_slide()

# Called when a car hits you
func reset_to_start():
	position = Vector2(576, 50) # Moves player back to the top sidewalk
	print("Safety Tip: Watch for cars!")
