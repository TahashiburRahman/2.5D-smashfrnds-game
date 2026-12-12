extends "res://scripts/standard_game.gd"
## Legacy direct scene for the offline lab; normal play now includes this content.
var first_picker := true

func mobile_settings_path() -> String:
	return "user://taal_lab_mobile_controls.cfg"

func enable_optional_modes() -> bool:
	return false

func show_taal_lab_button(shell: Control) -> void:
	var button := button_at(shell,"BACK · STANDARD ROSTER",Rect2(410,22,250,52),func():
		get_tree().change_scene_to_file("res://scenes/main.tscn"))
	button.name = &"TaalLabExit"

func show_menu() -> void:
	super.show_menu()
	if first_picker and catalog.combat_profiles.has("taal"):
		first_picker = false
		# Start on the featured fighter in both compact and desktop pickers.
		var shared := menu.find_child("SharedRoster",true,false)
		shared.fighter_selected.emit(Catalog.Manifest.TAAL_SLOT)
	var badge := text_at(menu,"OFFLINE EXPERIMENT · %d FIGHTERS" % catalog.roster.size(),Vector2(925,35),16)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
