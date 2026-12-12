extends RefCounted
## Stable zero-based slot order for Hero Select and the LAN START packet.
## Append only after onboarding a complete fighter. Taal has a separate loader.
const IDS := ["blaze", "meilin", "aegis", "dune", "titan", "nyx", "volt", "frost", "thorn", "shade", "taal", "rivet", "kheya", "pivvi", "jori", "kiln", "nuri", "orrik", "benu", "ghum"]
# Bump for any incompatible rules, timing, stats or geometry change.
# Device preferences, translations and asset file locations never enter this key.
const RULESET_REVISION := "410-3"
const TAAL_SLOT := 10
const COUNT := len(IDS)

static func disk_ids() -> Array:
	var result := IDS.duplicate()
	result.remove_at(TAAL_SLOT)
	return result

static func matches(entries: Array, expected: Array) -> bool:
	if entries.size() != expected.size() or entries.size() > 256:
		return false
	var seen := {}
	for i in range(entries.size()):
		var id: String = expected[i]
		if id.is_empty() or seen.has(id) or not entries[i] is Dictionary or entries[i].get("id") != id:
			return false
		seen[id] = true
	return true
