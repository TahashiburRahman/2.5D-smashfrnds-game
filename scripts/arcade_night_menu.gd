extends RefCounted
## Opt-in desktop UI. Uses the standard local match and consumes its final winner.
const Bracket = preload("res://scripts/arcade_bracket.gd")
const Catalog = preload("res://scripts/catalog.gd")
const ROUND_LABELS := ["SEMIFINAL ONE", "SEMIFINAL TWO", "FINAL"]
var bracket := Bracket.new()
var match_ticket := 0
var active := false
var _game_ref: WeakRef
var _previous_selection: Array = []
var _slots: Array[LineEdit] = []
var _fighters: Array[OptionButton] = []
var _selections: Array[int] = []
var _history: Array[String] = []

func _init(game: Node) -> void:
	_game_ref = weakref(game)

func add_menu_button(shell: Control) -> void:
	_game_ref.get_ref().button_at(shell, "ARCADE NIGHT", Rect2(710, 24, 180, 48), open)

func open() -> void:
	var game = _game_ref.get_ref()
	_previous_selection = game.selection.duplicate()
	active = true
	bracket.reset()
	_history.clear()
	_show_registration()

func exit_to_main() -> void:
	if active:
		_game_ref.get_ref().selection = _previous_selection
	active = false
	match_ticket = 0
	_slots.clear()
	_fighters.clear()
	_history.clear()
	bracket.reset()

func _panel() -> Panel:
	var game = _game_ref.get_ref()
	game.clear_match()
	game.menu = game.screen()
	return game.panel(game.menu, Rect2(170, 65, 940, 590), Color("111923"))

func _show_registration() -> void:
	var game = _game_ref.get_ref()
	var p := _panel()
	_slots.clear()
	_fighters.clear()
	game.text_at(p, "ARCADE NIGHT", Vector2(42, 32), 36)
	game.muted_at(p, "Four entrants • Two semifinals • One final", Vector2(44, 92), 19)
	var names: Array[String] = []
	for entry in game.catalog.roster:
		names.append(str(entry["name"]))
	for i in range(4):
		var y := 153 + i * 74
		game.muted_at(p, "SEED %d" % (i+1), Vector2(46, y+13), 17)
		var field := LineEdit.new()
		field.position = Vector2(150, y)
		field.size = Vector2(330, 46)
		field.max_length = 18
		field.text = "Player %d" % (i+1)
		p.add_child(field)
		_slots.append(field)
		_fighters.append(game.option_at(p, Rect2(505, y, 385, 46), names, i))
	var error_label: Label = game.muted_at(p, "", Vector2(46, 459), 16)
	var start: Button = game.button_at(p, "START MATCH", Rect2(46, 506, 330, 49), register.bind(error_label))
	game.button_at(p, "MAIN MENU", Rect2(616, 506, 274, 49), game.show_menu)
	start.grab_focus()

func register(error_label: Label) -> void:
	var names: Array[String] = []
	var picks: Array[int] = []
	for i in range(_slots.size()):
		names.append(_slots[i].text)
		picks.append(_fighters[i].selected)
	if not bracket.start(names):
		error_label.text = "Enter all four player names first."
		return
	_selections = picks
	_slots.clear()
	_fighters.clear()
	_show_bracket()

func show_result(winner_side: int) -> bool:
	if match_ticket == 0:
		return false
	var pair := bracket.current_pair()
	var phase := bracket.phase()
	var outcome := bracket.report_result(match_ticket, winner_side)
	if outcome == Bracket.Result.REJECTED:
		return false
	match_ticket = 0
	if outcome == Bracket.Result.REPLAY:
		_show_bracket("Draw. Play the same pairing again.")
	else:
		_history.append(ROUND_LABELS[phase-1] + "  /  " + bracket.player_name(pair[winner_side]) + " wins")
		_show_bracket()
	return true

func begin_pair() -> void:
	var game = _game_ref.get_ref()
	if match_ticket != 0 or game.match_loading:
		return
	var pair := bracket.current_pair()
	match_ticket = bracket.begin_match()
	if match_ticket == 0:
		return
	game.selection = [1, _selections[pair.x], _selections[pair.y], (bracket.phase()-1) % Catalog.MAPS.size()]
	game.request_match()

func leave_pair() -> void:
	if bracket.leave_match(match_ticket):
		match_ticket = 0
		_show_bracket("Pairing not scored. Ready to retry.")

func restart_bracket() -> void:
	if bracket.restart():
		_history.clear()
		_show_bracket()

func _show_bracket(note: String = "") -> void:
	var game = _game_ref.get_ref()
	var p := _panel()
	game.text_at(p, "ARCADE NIGHT", Vector2(42, 32), 36)
	game.muted_at(p, "OFFLINE BRACKET", Vector2(44, 89), 17)
	for i in range(_history.size()):
		game.muted_at(p, _history[i], Vector2(46, 150 + i * 37), 20)
	var status: Button
	if bracket.phase() == Bracket.Phase.COMPLETE:
		game.text_at(p, "CHAMPION: " + bracket.player_name(bracket.champion()), Vector2(46, 312), 36)
		status = game.button_at(p, "RESTART BRACKET", Rect2(46, 506, 330, 49), restart_bracket)
	else:
		var pair := bracket.current_pair()
		game.muted_at(p, ROUND_LABELS[bracket.phase()-1], Vector2(46, 291), 20)
		var matchup := bracket.player_name(pair.x) + "  VS  " + bracket.player_name(pair.y)
		game.text_at(p, matchup, Vector2(46, 320), 30)
		game.muted_at(p, note, Vector2(46, 398), 18)
		status = game.button_at(p, "START MATCH", Rect2(46, 506, 330, 49), begin_pair)
	game.button_at(p, "MAIN MENU", Rect2(616, 506, 274, 49), game.show_menu)
	status.grab_focus()
