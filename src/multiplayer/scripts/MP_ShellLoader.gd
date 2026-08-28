class_name MP_ShellLoader extends Node

@export var game_state : MP_GameStateManager
@export var shell_instance_array : Array[Node3D]

var spawned_instance_array = []

func SpawnShells():
	var sequence = game_state.MAIN_active_sequence_dict.sequence_visible
	for shell in shell_instance_array:
		shell.visible = false
	for i in range(sequence.size()):
		shell_instance_array[i].visible = true
		var shell_branch : MP_ShellBranch = shell_instance_array[i].get_child(0)
		shell_branch.SetState(sequence[i])
	# ACCESSIBILITY: Announce shell counts
	_announce_mp_shells_loaded(sequence)

# === ACCESSIBILITY ===
func _announce_mp_shells_loaded(sequence : Array):
	var am = get_node_or_null("/root/AccessibilityManager")
	if am == null:
		return
	var live_count = 0
	var blank_count = 0
	for shell in sequence:
		if shell == "live": live_count += 1
		else: blank_count += 1
	var total = live_count + blank_count
	am.announce("Shotgun loaded. " + str(total) + " shells. " + str(live_count) + " live, " + str(blank_count) + " blank.", false)
