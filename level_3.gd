extends Node2D

var car_speed = 400
var screen_width = 1152 
var start_position : Vector2 

func _ready():
	# 1. Save player start pos
	if has_node("Player"):
		start_position = $Player.position
	else:
		start_position = Vector2(576, 50)
	
	# 2. Hide windows at start
	if has_node("WinWindow"):
		$WinWindow.visible = false
	if has_node("RetryUI"): 
		$RetryUI.visible = false
	
	# 3. Background settings
	if has_node("TextureRect"):
		$TextureRect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		$TextureRect.z_index = -1 

func _process(delta):
	# Move Car 1 (Left to Right)
	if has_node("Car1"):
		$Car1.position.x += car_speed * delta
		if $Car1.position.x > screen_width + 150:
			$Car1.position.x = -150

	# Move Car 2 (Right to Left)
	if has_node("Car2"):
		$Car2.position.x -= (car_speed + 100) * delta
		if $Car2.position.x < -150:
			$Car2.position.x = screen_width + 150

# --- UPDATED HIT LOGIC ---
func handle_player_hit(body):
	if body.name == "Player":
		print("Safety Alert: Collision detected!")
		
		# STOP the game so the player can see the menu
		get_tree().paused = true
		
		# SHOW the retry menu instead of teleporting
		if has_node("RetryUI"):
			$RetryUI.visible = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

# --- NEW RETRY BUTTON LOGIC ---
func _on_retry_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

# Signal connections
func _on_car_1_body_entered(body: Node2D):
	handle_player_hit(body)

func _on_car_2_body_entered(body: Node2D):
	handle_player_hit(body)

# --- THE WIN LOGIC ---
func _on_win_zone_body_entered(body):
	if body.name == "Player":
		print("Success: Road Crossed Safely!")
		body.set_physics_process(false) 
		
		# 1. SHOW THE WIN WINDOW
		if has_node("WinWindow"):
			$WinWindow.visible = true
			
		# 2. PLAY THE WIN SOUND
		var sound = get_node_or_null("WinSound")
		if sound:
			sound.play()
			
		set_process(false)

# --- THE EXIT BUTTON ---
func _on_exit_button_pressed():
	get_tree().paused = false # Always unpause when leaving!
	get_tree().change_scene_to_file("res://level_menu.tscn")

func _on_next_level_pressed():
	get_tree().paused = false # Always unpause when leaving!
	get_tree().change_scene_to_file("res://level_4.tscn")
