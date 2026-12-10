extends SceneTree
const Bracket = preload("res://scripts/arcade_bracket.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	var b = Bracket.new()
	check(b.phase() == Bracket.Phase.EMPTY and b.current_pair() == Bracket.NO_PAIR, "new bracket waits for registration")
	check(not b.restart() and b.begin_match() == 0, "empty bracket cannot start or restart")
	check(not b.start(["A", "B", "C"]) and not b.start(["A", "B", " ", "D"]), "four nonblank names required")
	var names: Array[String] = [" Alex ", "Sam", "Sam", "Riley"]
	check(b.start(names) and b.phase() == Bracket.Phase.SEMIFINAL_ONE and b.current_pair() == Vector2i(0, 1), "starts first semifinal")
	names[0] = "external edit"
	check(b.player_name(0) == "Alex" and b.player_name(-1) == "", "bracket owns trimmed names and rejects invalid IDs")
	check(b.player_name(1) == b.player_name(2), "display names do not determine player identity")

	var first: int = b.begin_match()
	check(first > 0 and b.begin_match() == 0, "no second concurrent match")
	check(not b.start(["A"]) and b.report_result(first, 7) == Bracket.Result.REJECTED, "invalid registration and results leave valid match intact")
	check(b.report_result(first, -1) == Bracket.Result.REPLAY and b.current_pair() == Vector2i(0, 1), "semifinal draw reopens same pairing")
	var replacement: int = b.begin_match()
	check(replacement > first and b.report_result(first, 1) == Bracket.Result.REJECTED, "old tied attempt cannot register a result in replay")
	check(b.report_result(replacement, 1) == Bracket.Result.ADVANCED and b.current_pair() == Vector2i(2, 3), "right winner from semifinal one advances")
	var second: int = b.begin_match()
	check(b.leave_match(second) and b.current_pair() == Vector2i(2, 3) and b.champion() == -1, "leaving second semifinal does not advance")
	var resume: int = b.begin_match()
	check(not b.leave_match(second) and b.report_result(second, 1) == Bracket.Result.REJECTED, "abandoned scene cannot mutate resumed match")
	check(b.report_result(resume, 0) == Bracket.Result.ADVANCED and b.current_pair() == Vector2i(1, 2), "final pairs only semifinal winners")

	var final: int = b.begin_match()
	check(b.report_result(final, -1) == Bracket.Result.REPLAY and b.phase() == Bracket.Phase.FINAL and b.champion() == -1, "final draw neither crowns nor reshuffles")
	var replay: int = b.begin_match()
	check(b.report_result(replay, 1) == Bracket.Result.CHAMPION and b.champion() == 2, "right finalist is champion by player ID")
	check(b.phase() == Bracket.Phase.COMPLETE and b.current_pair() == Bracket.NO_PAIR and b.begin_match() == 0, "completed bracket cannot start another match")
	check(b.report_result(replay, 0) == Bracket.Result.REJECTED and b.champion() == 2, "duplicate final callback cannot alter champion")

	check(b.restart() and b.champion() == -1 and b.player_name(0) == "Alex" and b.current_pair() == Vector2i(0, 1), "restart reuses entrants but clears rounds")
	var started: int = b.begin_match()
	b.reset()
	check(b.phase() == Bracket.Phase.EMPTY and b.player_name(0) == "" and b.champion() == -1, "reset clears names and result")
	check(b.start(["One", "Two", "Three", "Four"]), "fresh registration accepted")
	check(b.begin_match() > started and b.report_result(started, 1) == Bracket.Result.REJECTED, "ticket remains unique across reset")

	print("SMASHFRNDS_ARCADE_BRACKET_RESULT checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
