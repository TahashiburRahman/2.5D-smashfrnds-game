extends RefCounted
## User audio preferences, shared by menu and match. Game state is not affected.
const PATH := "user://smashfrnds-audio.cfg"
const BUSES := [&"Master",&"Music",&"SFX"]
var levels: Dictionary = {&"Master":100,&"Music":100,&"SFX":100}
var menu_music_enabled := false
var preferences_path := PATH

func load_preferences() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(preferences_path) == OK:
		for bus in BUSES:
			var value: Variant = cfg.get_value("volume",String(bus),100)
			levels[bus] = clampi(roundi(float(value)),0,100) if (value is int or value is float) and is_finite(float(value)) else 100
		var enabled: Variant = cfg.get_value("music","menu_enabled",false)
		menu_music_enabled = bool(enabled) if enabled is bool else false
	for bus in BUSES:
		set_level(bus,levels[bus])

func set_level(bus: StringName, percent: int) -> void:
	if bus not in BUSES:
		return
	var level := clampi(percent,0,100)
	levels[bus] = level
	var index := AudioServer.get_bus_index(bus)
	if index < 0:
		AudioServer.add_bus()
		index = AudioServer.get_bus_count()-1
		AudioServer.set_bus_name(index,bus)
		AudioServer.set_bus_send(index,&"Master")
	AudioServer.set_bus_volume_db(index,linear_to_db(maxf(float(level)/100.0,0.0001)))
	AudioServer.set_bus_mute(index,level==0)

func save_preferences() -> Error:
	var cfg := ConfigFile.new()
	for bus in BUSES:
		cfg.set_value("volume",String(bus),levels[bus])
	cfg.set_value("music","menu_enabled",menu_music_enabled)
	return cfg.save(preferences_path)
