class_name BurnerPhone extends Node

@export var sh : ShellSpawner
@export var dia : Dialogue

func SendDialogue():
	var sequence  = sh.sequenceArray
	var len = sequence.size()
	var randindex
	var firstpart = ""
	var secondpart = ""
	var fulldia = ""
	if (len != 1):
		randindex = randi_range(1, len - 1)
		if(randindex == 8 or randindex == 7): randindex -= 1
		if (sequence[randindex] == "blank"): secondpart = tr("BLANKROUND") % ""
		else: secondpart = tr("LIVEROUND") % ""
		# ACCESSIBILITY: Announce burner phone reveal
		var am = get_node_or_null("/root/AccessibilityManager")
		if am:
			var is_live = sequence[randindex] == "live"
			am.announce_burner_phone(randindex + 1, is_live)
		match (randindex):
			1:
				firstpart = tr("SEQUENCE2")
			2:
				firstpart = tr("SEQUENCE3")
			3:
				firstpart = tr("SEQUENCE4")
			4:
				firstpart = tr("SEQUENCE5")
			5:
				firstpart = tr("SEQUENCE6")
			6:
				firstpart = tr("SEQUENCE7")
		fulldia = tr(firstpart) + "\n" + "... " + tr(secondpart)
	else:
		fulldia = tr("UNFORTUNATE")
		# ACCESSIBILITY: Announce no info available
		var am = get_node_or_null("/root/AccessibilityManager")
		if am: am.announce("Burner phone: Only one shell remaining. No new information.")
	dia.ShowText_Forever(fulldia)
	await get_tree().create_timer(3, false).timeout
	dia.HideText()

