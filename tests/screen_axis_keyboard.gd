extends SceneTree
# La cámara mira desde -Z: la derecha de pantalla es -X mundo. Teclado debe
# seguir la misma convención que pad_inv_x y el joystick táctil.
func _initialize(): call_deferred("run")
func run():
	var host = load("res://scripts/main.gd").new()
	host._register_inputs()
	var left_has_right := false
	var right_has_left := false
	for ev in InputMap.action_get_events("move_left"):
		if ev is InputEventKey and (ev.physical_keycode == KEY_D or ev.physical_keycode == KEY_RIGHT):
			left_has_right = true
	for ev in InputMap.action_get_events("move_right"):
		if ev is InputEventKey and (ev.physical_keycode == KEY_A or ev.physical_keycode == KEY_LEFT):
			right_has_left = true
	assert(left_has_right)
	assert(right_has_left)
	print("PASS keyboard screen axis: right key -> -X, left key -> +X")
	host.free()
	quit()
