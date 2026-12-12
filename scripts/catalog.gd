extends RefCounted
## Loads the original assets and builds SpriteFrames from the uploaded JSON.
const Manifest = preload("res://scripts/roster_manifest.gd")
const ROOT = "res://assets/characters/"
const ANIM = ROOT + "animations/"
const MAP_ROOT = "res://assets/maps/"
const MAPS = [
	# Registered from an original 1536×1024 canvas; see NEON_WIDE_ART.md.
	{"id":"neon", "name":"Neon Rooftop", "file":"sunset_neon_rooftop_arena.png",
		"floor":Vector3(-96.2637,1376.2637,480.8791),
		"ledges":[Vector3(129.0110,401.5385,302.8571),Vector3(877.3626,1150.9890,302.8571)],
		"world_frame":Rect2(-160,0,1600,720),
		"image_rect":Rect2(-203.9560,-249.8901,1687.9121,1125.2747),
		"play_frame":Rect2(-109.4505,63.2967,1498.9011,626.3736),
		"preview_crop":Rect2(40,227.4000,1456,655.2000),
		"fall_x":Vector2(-230,1510)},
	{"id":"forest", "name":"Forest Ruins", "file":"forest_ruins_arena.png",
		"floor":Vector3(-63.0000,1343.0000,465.0000),
		"ledges":[Vector3(167.0000,439.0000,294.0000),Vector3(843.0000,1115.0000,294.0000)],
		"world_frame":Rect2(-88.0000,32.4000,1456.0000,655.2000),
		"image_rect":Rect2(-128.0000,-150.0000,1536.0000,1024.0000),
		"play_frame":Rect2(-74.0000,70.0000,1428.0000,580.0000),
		"preview_crop":Rect2(40,182.4000,1456,655.2000),
		"fall_x":Vector2(-168.0000,1448.0000)},
	{"id":"bazaar", "name":"Golden Bazaar", "file":"golden_bazaar_sunset_arena.png",
		"floor":Vector3(-116.0440,1400.4396,464.3956),
		"ledges":[Vector3(133.4066,434.5055,329.2308),Vector3(848.7912,1153.1868,329.2308)],
		"world_frame":Rect2(-160,0,1600,720),
		"image_rect":Rect2(-203.9560,-249.8901,1687.9121,1125.2747),
		"play_frame":Rect2(-132.5275,57.8022,1545.0549,615.3846),
		"preview_crop":Rect2(40,227.4000,1456,655.2000),
		"fall_x":Vector2(-221.0440,1505.4396)}
]
# Keep these out of the base protocol catalog. Arena Lab is local play only.
const LAB_MAP_ROOT = "res://extras/arena_lab/art/"
const LAB_MAPS = [
	{"id":"ferry_ghat", "name":"Ferry Ghat at Dusk", "path":LAB_MAP_ROOT + "ferry_ghat_at_dusk.webp",
		"floor":Vector3(-91.1600,1371.1600,479.8800),
		"ledges":[Vector3(119.4400,407.8000,302.7600),Vector3(873.2800,1161.6400,302.7600)],
		"world_frame":Rect2(-146.2400,6.1920,1572.4800,707.6160),
		"image_rect":Rect2(-189.4400,-239.4000,1658.8800,1105.9200),
		"play_frame":Rect2(-107.3600,68.4000,1494.7200,583.2000),
		"preview_crop":Rect2(40,227.4000,1456,655.2000),
		"fall_x":Vector2(-196.1600,1476.1600)},
	{"id":"storm_observatory", "name":"Storm Observatory", "path":LAB_MAP_ROOT + "storm_observatory.webp",
		"floor":Vector3(-72.3200,1352.3200,475.5400),
		"ledges":[Vector3(151.3400,414.2200,299.5800),Vector3(880.6200,1143.5000,299.5800)],
		"world_frame":Rect2(-131.6800,12.7440,1543.3600,694.5120),
		"image_rect":Rect2(-174.0800,-217.7000,1628.1600,1085.4400),
		"play_frame":Rect2(-89.2800,68.5000,1458.5600,583.0000),
		"preview_crop":Rect2(40,217.4000,1456,655.2000),
		"fall_x":Vector2(-177.3200,1457.3200)},
]

const CLIPS = ["idle","run","jump","fall","light_attack","heavy_attack","block","dodge","hit","knockout"]
var roster: Array = []
var metadata: Dictionary = {}
var problems: Array[String] = []
var cache: Dictionary = {}
var sheet_paths: Dictionary = {}
var fighter_visuals: Dictionary = {}
var combat_profiles: Dictionary = {}
const Geometry = preload("res://scripts/combat_geometry.gd")
const LEGACY_DISPLAY_HEIGHT := 172.8
const MAX_ATLAS_SIZE := 4096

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
	fighter_visuals.clear()
	roster = read_json(ROOT + "roster.json").get("characters", [])
	metadata = read_json(ANIM + "animations.json")
	combat_profiles = read_json(ROOT + "combat_profiles.json").get("fighters",{})
	var expected := Manifest.disk_ids()
	if not Manifest.matches(roster,expected) or not Manifest.matches(metadata.get("fighters",[]),expected):
		problems.append("Roster or atlas ID order does not match the manifest")
		return false
	if combat_profiles.size()!=expected.size():
		problems.append("Unexpected combat profile count")
	for fighter in metadata.get("fighters",[]):
		var id: String = str(fighter["id"])
		sheet_paths[id] = ANIM + str(fighter["sheet"])
		fighter_visuals[id] = fighter
	for fighter in roster:
		var id: String = fighter["id"]
		if not combat_profiles.has(id):
			problems.append("Missing combat profile for "+id)
		else:
			fighter["combat"] = combat_profiles[id]
		var portrait: String = ROOT + str(fighter["sprite"])
		if not ResourceLoader.exists(portrait):
			problems.append("Missing " + portrait)
		if not sheet_paths.has(id) or not ResourceLoader.exists(str(sheet_paths.get(id,""))):
			problems.append("Missing atlas for " + id)
			continue
		validate_visual(id)
	for stage in MAPS:
		if not ResourceLoader.exists(MAP_ROOT + str(stage["file"])):
			problems.append("Missing map " + str(stage["file"]))
	return problems.is_empty()

func maps_for_offline_lab(enabled: bool) -> Array:
	if not enabled:
		return MAPS
	# Don't offer a preview of a missing art pack.
	for stage in LAB_MAPS:
		var path := map_texture_path(stage)
		if not ResourceLoader.exists(path, "Texture2D"):
			push_warning("Arena Lab image unavailable: " + path)
			return MAPS
	return MAPS + LAB_MAPS

static func map_texture_path(stage: Dictionary) -> String:
	return str(stage.get("path", MAP_ROOT + str(stage.get("file",""))))

static func map_preview_texture(stage: Dictionary) -> Texture2D:
	var scenery := preload("res://scripts/arena_stage_410.gd").art_path(str(stage.id))
	var art := load(scenery if ResourceLoader.exists(scenery,"Texture2D") else map_texture_path(stage)) as Texture2D
	if not stage.has("preview_crop"):
		return art
	var preview := AtlasTexture.new()
	preview.atlas = art
	preview.region = stage["preview_crop"]
	return preview

func grid_for(id: String) -> Dictionary:
	return fighter_visuals.get(id,{}).get("grid",metadata.get("grid",{}))

func clips_for(id: String) -> Dictionary:
	return fighter_visuals.get(id,{}).get("clips",metadata.get("clips",{}))

func anchor_for(id: String) -> Array:
	return fighter_visuals.get(id,{}).get("anchor_px",metadata.get("anchor_px",[]))

func visual_settings(id: String) -> Dictionary:
	var grid := grid_for(id)
	var cell := Vector2(float(grid["cell_width"]),float(grid["cell_height"]))
	var anchor := anchor_for(id)
	var display_height := float(fighter_visuals.get(id,{}).get("display_cell_height",LEGACY_DISPLAY_HEIGHT))
	return {"offset":cell*0.5-Vector2(float(anchor[0]),float(anchor[1])), "scale":Vector2.ONE*(display_height/cell.y)*Geometry.FIGHTER_SCALE}

func validate_visual(id: String) -> void:
	var grid := grid_for(id)
	var cols := int(grid.get("columns",0))
	var rows := int(grid.get("rows",0))
	var w := int(grid.get("cell_width",0))
	var h := int(grid.get("cell_height",0))
	if cols<=0 or rows<=0 or w<=0 or h<=0 or cols*w>MAX_ATLAS_SIZE or rows*h>MAX_ATLAS_SIZE:
		problems.append("Invalid atlas grid for "+id)
		return
	var anchor := anchor_for(id)
	if anchor.size()!=2 or float(anchor[0])!=w*0.5 or float(anchor[1])<0 or float(anchor[1])>h:
		problems.append("Invalid centered foot anchor for "+id)
	var height := float(fighter_visuals[id].get("display_cell_height",LEGACY_DISPLAY_HEIGHT))
	if height<=0 or height>300:
		problems.append("Invalid display cell height for "+id)
	var clips := clips_for(id)
	if clips.size()!=CLIPS.size():
		problems.append("Unexpected clip count for "+id)
	for name in CLIPS:
		if not clips.has(name):
			problems.append("Missing clip "+name+" for "+id)
			continue
		var clip: Dictionary = clips[name]
		if float(clip.get("fps",0))<=0 or clip.get("frames",[]).is_empty():
			problems.append("Invalid clip "+name+" for "+id)
		for index in clip.get("frames",[]):
			if float(index)!=int(index) or int(index)<0 or int(index)>=cols*rows:
				problems.append("Invalid frame in "+name+" for "+id)


func frames_for(id: String) -> SpriteFrames:
	if cache.has(id):
		return cache[id]
	var frames := SpriteFrames.new()
	var atlas: Texture2D = load(sheet_paths[id])
	var grid := grid_for(id)
	var w := int(grid["cell_width"])
	var h := int(grid["cell_height"])
	var cols := int(grid["columns"])
	var clips := clips_for(id)
	for key in clips:
		var clip: Dictionary = clips[key]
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
