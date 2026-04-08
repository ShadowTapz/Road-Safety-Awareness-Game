extends Node2D

var current_selection = ""
var signs_placed = 0
var total_signs = 3

func _ready():
	# 1. Hide the win window
	if has_node("WinWindow"):
		$WinWindow.visible = false
	
	# 2. Make the posts look like "Shadows" safely
	setup_post("PostIntersection")
	setup_post("PostZebraCrossing")
	setup_post("PostNoParking")
	
	if has_node("InstructionLabel"):
		$InstructionLabel.text = "Select a sign from the toolbox!"

# Helper function to prevent crashing
func setup_post(node_name):
	var node = get_node_or_null(node_name)
	if node:
		node.modulate = Color(1, 1, 1, 0.3) 
	else:
		print("Warning: Could not find node: ", node_name)

# --- STEP 1: PICKING THE SIGN ---
func _on_light_btn_pressed():
	current_selection = "LIGHT"
	$InstructionLabel.text = "Traffic Light selected! Click the intersection post."

func _on_zebra_btn_pressed():
	current_selection = "ZEBRA"
	$InstructionLabel.text = "Zebra Sign selected! Click the school crossing post."

func _on_no_parking_btn_pressed():
	current_selection = "PARKING"
	$InstructionLabel.text = "No Parking selected! Click the post on the narrow road."

# --- STEP 2: PLACING THE SIGN ---
func _on_post_intersection_pressed():
	if current_selection == "LIGHT":
		$PostIntersection.modulate = Color(1, 1, 1, 1) 
		$PostIntersection.disabled = true
		if has_node("LightBtn"): $LightBtn.visible = false 
		check_win()
	else:
		$InstructionLabel.text = "Wrong! Traffic lights belong at intersections."

func _on_post_zebra_crossing_pressed():
	if current_selection == "ZEBRA":
		$PostZebraCrossing.modulate = Color(1, 1, 1, 1) 
		$PostZebraCrossing.disabled = true
		if has_node("ZebraBtn"): $ZebraBtn.visible = false
		check_win()
	else:
		$InstructionLabel.text = "Wrong! Zebra signs belong at the crossing."

func _on_post_no_parking_pressed():
	if current_selection == "PARKING":
		$PostNoParking.modulate = Color(1, 1, 1, 1) 
		$PostNoParking.disabled = true
		if has_node("NoParkingBtn"): $NoParkingBtn.visible = false
		check_win()
	else:
		$InstructionLabel.text = "Wrong! No Parking signs keep the road clear."

# --- STEP 3: WIN CHECK ---
func check_win():
	signs_placed += 1
	current_selection = "" 
	if signs_placed >= total_signs:
		# 1. SHOW THE WIN WINDOW
		if has_node("WinWindow"):
			$WinWindow.visible = true
		
		# 2. PLAY THE WIN SOUND
		var sound = get_node_or_null("WinSound")
		if sound:
			sound.play()
		else:
			print("Missing WinSound node!")

# --- THE EXIT / MENU BUTTON ---
func _on_exit_button_pressed():
	get_tree().change_scene_to_file("res://level_menu.tscn")
