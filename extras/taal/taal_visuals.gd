extends RefCounted
## Holds optional, reviewed visuals in an isolated catalog; never edits the game roster.
const Taal = preload("res://extras/taal/taal.gd")
const Catalog = preload("res://scripts/catalog.gd")
const ART := "res://extras/taal/art/"
const PORTRAIT := ART+"taal.png"
const SHEET := ART+"taal_animations.png"
const APPROVAL := ART+"approved.json"

static func greybox() -> Dictionary:
	var frames := Taal.greybox_frames()
	return {"approved":false,"frames":frames,"portrait":frames.get_frame_texture(&"idle",0),
		"visual":{"offset":Vector2(0,-56),"scale":Vector2.ONE}}

static func load_bundle() -> Dictionary:
	if not FileAccess.file_exists(APPROVAL):
		return greybox()
	var approved = JSON.parse_string(FileAccess.get_file_as_string(APPROVAL))
	if not approved is Dictionary or approved.get("id","")!="taal":
		return greybox()
	# Approval markers pin the raw PNGs inspected by the sprite acceptance gate.
	for item in [[PORTRAIT, "portrait_sha256"],[SHEET,"atlas_sha256"]]:
		if not ResourceLoader.exists(item[0]) or str(approved.get(item[1],"")).length()!=64:
			return greybox()
		# Exported PNGs are remapped to imported textures and no longer raw files.
		if OS.has_feature("editor") and (not FileAccess.file_exists(item[0]) or FileAccess.get_sha256(item[0])!=approved[item[1]]):
			return greybox()
	var portrait := load(PORTRAIT) as Texture2D
	var sheet := load(SHEET) as Texture2D
	if portrait==null or sheet==null or sheet.get_width()!=1024 or sheet.get_height()!=1024:
		return greybox()
	var isolated = Catalog.new()
	isolated.metadata = isolated.read_json(Catalog.ANIM+"animations.json")
	isolated.fighter_visuals["taal"] = {"grid":{"columns":4,"rows":4,"cell_width":256,"cell_height":256},
		"anchor_px":[128,224],"display_cell_height":172.8}
	isolated.sheet_paths["taal"] = SHEET
	isolated.validate_visual("taal")
	if not isolated.problems.is_empty():
		return greybox()
	return {"approved":true,"frames":isolated.frames_for("taal"),"portrait":portrait,
		"visual":isolated.visual_settings("taal")}
