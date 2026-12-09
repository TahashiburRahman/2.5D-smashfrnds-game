extends RefCounted
## Loads the original assets and builds SpriteFrames from the uploaded JSON.
const ROOT = "res://assets/characters/"
const ANIM = ROOT + "animations/"
const MAP_ROOT = "res://assets/maps/"
const MAPS = [
	{"id":"neon", "name":"Neon Rooftop", "file":"sunset_neon_rooftop_arena.png", "floor":Vector3(45,1235,470), "ledges":[Vector3(220,462,294),Vector3(816,1058,294)]},
	{"id":"forest", "name":"Forest Ruins", "file":"forest_ruins_arena.png", "floor":Vector3(38,1242,465), "ledges":[Vector3(113,425,292),Vector3(864,1168,292)]},
	{"id":"bazaar", "name":"Golden Bazaar", "file":"golden_bazaar_sunset_arena.png", "floor":Vector3(48,1232,434), "ledges":[Vector3(139,383,305),Vector3(899,1138,305)]}
]
const CLIPS = ["idle","run","jump","fall","light_attack","heavy_attack","block","dodge","hit","knockout"]
var roster: Array = []
var metadata: Dictionary = {}
var problems: Array[String] = []
var cache: Dictionary = {}
var sheet_paths: Dictionary = {}

func read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		problems.append("Missing " + path)
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary:
		problems.append("Invalid JSON: " + path)
		return {}
	return data

func initialize() -> bool:
	problems.clear()
	cache.clear()
	sheet_paths.clear()
	roster = read_json(ROOT + "roster.json").get("characters", [])
	metadata = read_json(ANIM + "animations.json")
	if roster.size() != 10:
		problems.append("Expected 10 roster entries")
	var grid: Dictionary = metadata.get("grid", {})
	if int(grid.get("columns",0)) != 4 or int(grid.get("rows",0)) != 4 or int(grid.get("cell_width",0)) != 128 or int(grid.get("cell_height",0)) != 128:
		problems.append("Unexpected animation grid")
	for fighter in metadata.get("fighters",[]):
		sheet_paths[str(fighter["id"])] = ANIM + str(fighter["sheet"])
	for fighter in roster:
		var id: String = fighter["id"]
		var portrait: String = ROOT + str(fighter["sprite"])
		if not ResourceLoader.exists(portrait):
			problems.append("Missing " + portrait)
		if not sheet_paths.has(id) or not ResourceLoader.exists(str(sheet_paths.get(id,""))):
			problems.append("Missing atlas for " + id)
	for stage in MAPS:
		if not ResourceLoader.exists(MAP_ROOT + str(stage["file"])):
			problems.append("Missing map " + str(stage["file"]))
	var clips: Dictionary = metadata.get("clips",{})
	for name in CLIPS:
		if not clips.has(name):
			problems.append("Missing clip " + name)
			continue
		var clip: Dictionary = clips[name]
		if float(clip.get("fps",0)) <= 0 or clip.get("frames",[]).is_empty():
			problems.append("Invalid clip " + name)
		for index in clip.get("frames",[]):
			if int(index) < 0 or int(index) >= 16:
				problems.append("Invalid frame in " + name)
	return problems.is_empty()

func frames_for(id: String) -> SpriteFrames:
	if cache.has(id):
		return cache[id]
	var frames := SpriteFrames.new()
	var atlas: Texture2D = load(sheet_paths[id])
	var grid: Dictionary = metadata["grid"]
	var w := int(grid["cell_width"])
	var h := int(grid["cell_height"])
	var cols := int(grid["columns"])
	for key in metadata["clips"]:
		var clip: Dictionary = metadata["clips"][key]
		frames.add_animation(key)
		frames.set_animation_speed(key,float(clip["fps"]))
		frames.set_animation_loop(key,bool(clip["loop"]))
		for index in clip["frames"]:
			var i := int(index)
			var texture := AtlasTexture.new()
			texture.atlas = atlas
			texture.region = Rect2((i % cols)*w, floori(float(i)/cols)*h, w, h)
			texture.filter_clip = true
			frames.add_frame(key,texture)
	frames.remove_animation(&"default")
	cache[id] = frames
	return frames
