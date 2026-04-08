extends Node2D

# Variables to track progress
var hazards_found = 0
var total_hazards = 4 # Change this to match the number of hazards in your scene

func _ready():
	# 1. Hide the WinWindow at the start
	if has_node("WinWindow"):
		$WinWindow.visible = false
	
	# 2. Update the UI to show 0 found
	update_ui()

# Function to update the score label
func update_ui():
	var label = get_node_or_null("ScoreLabel")
	if label:
		label.text = "Hazards Found: " + str(hazards_found) + " / " + str(total_hazards)

# --- THE MAIN MECHANIC ---
func _handle_hazard_click(node_name):
	var hazard_node = get_node_or_null(node_name)
	
	if hazard_node:
		# Visual feedback: Turn the hazard RED to show it was spotted
		hazard_node.self_modulate = Color(1, 0, 0, 1) 
		
		# Disable the button so it can't be clicked twice
		hazard_node.disabled = true
		
		# Increase count and update UI
		hazards_found += 1
		update_ui()
		
		# Check if the player has won
		if hazards_found >= total_hazards:
			show_win_screen()

func show_win_screen():
	# 1. Show the window
	if has_node("WinWindow"):
		$WinWindow.visible = true
	
	# 2. PLAY THE WIN SOUND
	var sound = get_node_or_null("WinSound")
	if sound:
		sound.play()
	else:
		print("Error: Could not find WinSound node!")

# --- SIGNAL CONNECTIONS ---

func _on_hazard_1_pressed():
	_handle_hazard_click("Hazard1")

func _on_hazard_2_pressed():
	_handle_hazard_click("Hazard2")

func _on_hazard_3_pressed():
	_handle_hazard_click("Hazard3")

func _on_hazard_4_pressed():
	_handle_hazard_click("Hazard4")

# --- THE BACK BUTTON LOGIC ---
func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://level_menu.tscn")
	
func _on_next_level_pressed():
	get_tree().change_scene_to_file("res://level_3.tscn")
