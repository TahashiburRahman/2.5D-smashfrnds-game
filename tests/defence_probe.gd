extends SceneTree
const Manifest = preload("res://scripts/roster_manifest.gd")
const Match = preload("res://scripts/standard_game.gd")
const Defence = preload("res://scripts/defence.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool,label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)

func run() -> void:
	var game = Match.new()
	root.add_child(game)
	await process_frame
	check(Defence.normalize(94)==97 and Defence.normalize(106)==103,"clamp both ends")
	check(Defence.normalize(100.6)==101 and Defence.normalize(99.4)==99,"integer rounding")
	check(Defence.rating("unknown")==100 and Defence.normalize(NAN)==100,"neutral defaults")
	check(Defence.RATINGS.size()==Manifest.COUNT,"all roster ratings")
	for index in range(Manifest.COUNT):
		game.show_menu()
		game.mode.select(0)
		game.pick1.select((index+1)%Manifest.COUNT)
		game.pick2.select(index)
		game.pickmap.select(0)
		game.start_selected()
		var target = game.fighters[1]
		var id: String = target.fighter_id
		var rating: int = target.profile.defence
		var factor := (200.0-rating)/100.0
		check(Defence.RATINGS.has(id) and rating==Defence.RATINGS[id] and rating>=97 and rating<=103,id+" rating")
		check(is_equal_approx(target.profile.damage_taken,factor),id+" single multiplier")
		check(not game.catalog.roster[index].combat.has("defence"),id+" no shared catalog write")
		for cpu in [true,false]:
			target.cpu = cpu
			for amount in [8.0,15.0,40.0,60.0]:
				target.invuln = 0.0
				target.damage = 0.0
				target.finisher_charge = 0.0
				target.guard = false
				var fixed: bool = amount>=40.0
				var expected: float = amount if fixed else amount*factor
				check(target.receive_hit(amount,1,true,1.0,fixed),id+" accepts hit")
				check(is_equal_approx(target.damage,expected) and is_equal_approx(target.finisher_charge,expected),id+" actual loss and charge")
			target.invuln = 0.0
			target.damage = 0.0
			target.guard = true
			target.facing = -1
			target.receive_hit(12.0,1,false)
			check(is_equal_approx(target.damage,12.0*target.profile.guard),id+" unchanged guard")
			target.damage = 0.0
			target.fall_out()
			check(target.health()==75.0,id+" unchanged fall")
		# Probe two deliberately non-neutral ratings even if all production
		# slots are neutral. Only this disposable target profile is changed.
		for fixture_rating in [97,103]:
			target.profile.defence = fixture_rating
			target.profile.damage_taken = Defence.multiplier(fixture_rating)
			var normal_loss := 10.3 if fixture_rating==97 else 9.7
			for cpu in [true,false]:
				target.cpu = cpu
				for amount in [10.0,40.0,60.0]:
					target.invuln = 0.0
					target.damage = 0.0
					target.finisher_charge = 0.0
					target.guard = false
					var expected: float = normal_loss if amount==10.0 else amount
					check(target.receive_hit(amount,1,false,1.0,amount>=40.0),id+" fixture accepts hit")
					check(is_equal_approx(target.damage,expected) and is_equal_approx(target.finisher_charge,expected),id+" fixture strike and charge")
				target.invuln = 0.0
				target.damage = 0.0
				target.facing = -1
				target.guard = true
				target.receive_hit(10.0,1,false)
				check(is_equal_approx(target.damage,10.0*target.profile.guard),id+" fixture guard")
				target.damage = 0.0
				target.fall_out()
				check(target.health()==75.0,id+" fixture fall")
	game.queue_free()
	await process_frame
	print("DEFENCE_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
