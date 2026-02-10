# AccessibilityManager.gd - NVDA/TTS Screen Reader Support for Buckshot Roulette
# Add this as an AutoLoad singleton named "AccessibilityManager"
extends Node

# Configuration
var enabled: bool = true
var speech_rate: float = 1.0  # Speed multiplier for TTS

# TTS voice ID - will use default voice
var voice_id: String = ""

# Track game state for context-aware announcements
var last_player_health: int = 0
var last_dealer_health: int = 0
var current_turn: String = "player"  # "player" or "dealer"
var shells_announced: bool = false

# Log file for debugging
var log_file_path: String = "user://accessibility_log.txt"

func _ready() -> void:
	# Write to log file to confirm we loaded
	_write_log("=== AccessibilityManager Starting ===")

	# Get available voices
	var voices = DisplayServer.tts_get_voices()
	_write_log("Found %d TTS voices" % voices.size())

	# List voices and find English one
	for v in voices:
		_write_log("Voice: %s" % str(v))
		if voice_id == "" and "en" in str(v.get("language", "")).to_lower():
			voice_id = v.get("id", "")
			_write_log("Selected voice: %s" % voice_id)

	# If no English voice found, use first available
	if voice_id == "" and voices.size() > 0:
		voice_id = voices[0].get("id", "")
		_write_log("Fallback to first voice: %s" % voice_id)

	print("AccessibilityManager: Initialized with %d voices, using: %s" % [voices.size(), voice_id])
	_write_log("Initialization complete")

	# Announce on startup
	call_deferred("_announce_startup")

func _write_log(text: String) -> void:
	var file = FileAccess.open(log_file_path, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(log_file_path, FileAccess.WRITE)
	if file:
		file.seek_end()
		file.store_line("[%s] %s" % [Time.get_datetime_string_from_system(), text])
		file.close()

func _announce_startup() -> void:
	await get_tree().create_timer(1.0).timeout
	announce("Accessibility enabled")

# Track when dealer is speaking to avoid interruption
var _dealer_speaking_until: float = 0.0

# Core announcement function
func announce(text: String, interrupt: bool = true) -> void:
	if not enabled:
		return

	print("[A11Y] " + text)
	_write_log("ANNOUNCE: " + text)
	last_message = text

	# Use Godot's built-in TTS
	if interrupt:
		DisplayServer.tts_stop()

	# Try speaking with voice ID as string (Godot 4 format)
	DisplayServer.tts_speak(text, voice_id)

# Delayed announcement to avoid cutting off dealer dialogue
func announce_delayed(text: String, delay: float = 0.5) -> void:
	if not enabled:
		return
	await get_tree().create_timer(delay).timeout
	announce(text, false)

# Announce without interrupting - for game events that should queue
func announce_queued(text: String) -> void:
	announce(text, false)

# Stop current speech
func stop() -> void:
	DisplayServer.tts_stop()

# === GAME STATE ANNOUNCEMENTS ===

# Called when shells are loaded into the shotgun
func announce_shells_loaded(live_count: int, blank_count: int) -> void:
	var total = live_count + blank_count
	var msg = "Shotgun loaded. %d shells total. %d live, %d blank." % [total, live_count, blank_count]
	# Use queued to avoid cutting off dealer dialogue
	announce(msg, false)
	shells_announced = true

# Called at the start of a new round
func announce_round_start(round_number: int, player_hp: int, dealer_hp: int) -> void:
	last_player_health = player_hp
	last_dealer_health = dealer_hp
	var msg = "Round %d. You have %d health. Dealer has %d health." % [round_number + 1, player_hp, dealer_hp]
	# Queue so it doesn't cut off dealer dialogue
	announce(msg, false)

# Called when it becomes the player's turn
func announce_player_turn() -> void:
	current_turn = "player"
	# Use queued to avoid cutting off dealer dialogue
	announce("Your turn.", false)

# Called when it becomes the dealer's turn
func announce_dealer_turn() -> void:
	current_turn = "dealer"
	# Use queued to avoid cutting off dealer dialogue
	announce("Dealer's turn.", false)

# Called after a shot is fired
func announce_shot_result(target: String, was_live: bool, target_health: int) -> void:
	var shell_type = "Live" if was_live else "Blank"
	var result = ""

	if was_live:
		if target == "player":
			result = "Bang! You took damage. %d health remaining." % target_health
		else:
			result = "Bang! Dealer hit. Dealer has %d health." % target_health

		if target_health <= 0:
			if target == "player":
				result += " You are down!"
			else:
				result += " Dealer is down!"
	else:
		result = "Click. Blank round."
		if target == "player":
			result += " You get another turn."

	# Shot results are important - use interrupt to ensure they're heard
	announce(result, true)

# Called when health changes
func announce_health_change(who: String, new_health: int, old_health: int) -> void:
	if new_health == old_health:
		return

	var damage = old_health - new_health
	if damage > 0:
		if who == "player":
			announce("You took %d damage. %d health remaining." % [damage, new_health])
		else:
			announce("Dealer took %d damage. %d health remaining." % [damage, new_health])
	elif damage < 0:
		# Healing (cigarettes, medicine)
		var healed = -damage
		if who == "player":
			announce("You healed %d. %d health now." % [healed, new_health])
		else:
			announce("Dealer healed %d. %d health now." % [healed, new_health])

# Called when an item is picked up
func announce_item_pickup(item_name: String) -> void:
	announce("Picked up %s." % item_name)

# Called when an item is used
func announce_item_use(item_name: String, result: String = "") -> void:
	var msg = "Used %s." % item_name
	if result != "":
		msg += " " + result
	announce(msg)

# Called when magnifying glass reveals shell type
func announce_shell_peek(is_live: bool) -> void:
	if is_live:
		announce("Magnifying glass shows: Live round in chamber.")
	else:
		announce("Magnifying glass shows: Blank round in chamber.")

# Called when burner phone reveals a shell in sequence
func announce_burner_phone(position: int, is_live: bool) -> void:
	var shell_type = "live" if is_live else "blank"
	announce("Burner phone: Shell %d is %s." % [position, shell_type])

# Called when handsaw is used
func announce_handsaw_used() -> void:
	announce("Handsaw used. Shotgun will deal double damage.")

# Called when handcuffs are used
func announce_handcuffs_used(target: String) -> void:
	if target == "dealer":
		announce("Handcuffs used on dealer. Dealer skips next turn.")
	else:
		announce("You are handcuffed. You will skip your next turn.")

# Called when handcuffs break
func announce_handcuffs_break(who: String) -> void:
	if who == "player":
		announce("Your handcuffs break. You can act again.")
	else:
		announce("Dealer's handcuffs break.")

# Called when cigarettes are used
func announce_cigarettes_used(who: String, healed: int, new_health: int) -> void:
	if who == "player":
		announce("Smoked cigarette. Healed %d. %d health now." % [healed, new_health])
	else:
		announce("Dealer smoked. Dealer at %d health." % new_health)

# Called when beer is used to eject a shell
func announce_beer_used(ejected_shell: String) -> void:
	announce("Beer used. Ejected %s round." % ejected_shell)

# Called when inverter is used
func announce_inverter_used() -> void:
	announce("Inverter used. Current shell type swapped.")

# Called when medicine is used (expired medicine in some versions)
func announce_medicine_used(healed: bool, amount: int, new_health: int) -> void:
	if healed:
		announce("Medicine worked. Healed %d. %d health now." % [amount, new_health])
	else:
		announce("Medicine backfired! Lost %d health. %d remaining." % [amount, new_health])

# Called when adrenaline is used to steal an item
func announce_adrenaline_used(stolen_item: String) -> void:
	announce("Adrenaline used. Stole dealer's %s." % stolen_item)

# Called when game ends
func announce_game_over(player_won: bool) -> void:
	if player_won:
		announce("Victory! You defeated the dealer.")
	else:
		announce("Game over. The dealer wins.")

# Called when entering a new stage/batch
func announce_new_stage(stage_number: int) -> void:
	announce("Stage %d begins." % stage_number)

# Announce remaining shells
func announce_shells_remaining(count: int) -> void:
	if count == 1:
		announce("1 shell remaining.")
	else:
		announce("%d shells remaining." % count)

# Announce current health status on demand
func announce_current_status(player_hp: int, dealer_hp: int, shells_left: int) -> void:
	var msg = "Status: You have %d health. Dealer has %d health. %d shells in chamber." % [player_hp, dealer_hp, shells_left]
	announce(msg)

# === MENU NAVIGATION ===

func announce_menu_item(item_name: String) -> void:
	announce(item_name)

func announce_menu_selection(item_name: String) -> void:
	announce("Selected: " + item_name)

# === UTILITY ===

# Toggle accessibility on/off
func toggle_enabled() -> void:
	enabled = not enabled
	if enabled:
		announce("Accessibility enabled.")
	else:
		DisplayServer.tts_speak("Accessibility disabled.", voice_id, 100, speech_rate, 1.0, 0, false)

# Repeat last announcement
var last_message: String = ""
func repeat_last() -> void:
	if last_message != "":
		announce(last_message, true)

# === KEYBOARD SHORTCUTS ===
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		# F1 - Announce current status
		if event.keycode == KEY_F1:
			_announce_current_status()
		# F2 - Repeat last message
		elif event.keycode == KEY_F2:
			repeat_last()
		# F3 - Toggle accessibility
		elif event.keycode == KEY_F3:
			toggle_enabled()

func _announce_current_status() -> void:
	# Try to get RoundManager for game state
	var rm = _find_round_manager()
	if rm:
		var player_hp = rm.health_player
		var dealer_hp = rm.health_opponent
		var shells_left = rm.shellSpawner.sequenceArray.size() if rm.shellSpawner else 0
		announce_current_status(player_hp, dealer_hp, shells_left)
	else:
		announce("Status not available.")

func _find_round_manager():
	# Search for RoundManager in the scene tree
	var nodes = get_tree().get_nodes_in_group("round_manager")
	if nodes.size() > 0:
		return nodes[0]
	# Fallback: search by class name
	return _find_node_by_class(get_tree().root, "RoundManager")

func _find_node_by_class(node: Node, class_name_str: String):
	if node.get_class() == class_name_str or (node.get_script() and node.get_script().get_global_name() == class_name_str):
		return node
	for child in node.get_children():
		var result = _find_node_by_class(child, class_name_str)
		if result:
			return result
	return null
