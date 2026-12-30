extends SceneTree
## Headless full-flow UI smoke test for Compile Errors: Slipped Rows.
## Run: godot --headless --path . --quit-after 30000 --script tests/smoke_ui.gd

const E = preload("res://scripts/engine.gd")

var main: Control
var fails := 0
var checks := 0


func _ck(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		if fails <= 60:
			print("FAIL ", msg)


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _initialize() -> void:
	_run.call_deferred()


func _reset(sound: bool = false, coach_seen: bool = true) -> void:
	main.progress = {"solved": {}, "ratings": {}, "daily": {}, "seen": {},
		"settings": {"sound": sound}, "current": 0, "coach_seen": coach_seen}
	main._normalize_progress()


func _buttons_ok(label: String) -> void:
	_ck(main.buttons.size() > 0, label + " has registered buttons")
	var w: float = main.size.x
	var h: float = main.size.y
	var ids: Array = main.buttons.keys()
	for id in ids:
		var r: Rect2 = main.buttons[id]
		_ck(r.size.y >= 44.0, "%s button %s height %.1f >= 44" % [label, str(id), r.size.y])
		_ck(r.size.x >= 44.0, "%s button %s width %.1f >= 44" % [label, str(id), r.size.x])
		_ck(r.position.x >= -0.5 and r.position.y >= -0.5 and r.end.x <= w + 0.5 and r.end.y <= h + 0.5,
			"%s button %s inside viewport: %s" % [label, str(id), str(r)])
	for i in range(ids.size()):
		for j in range(i + 1, ids.size()):
			var a: Rect2 = main.buttons[ids[i]]
			var b: Rect2 = main.buttons[ids[j]]
			_ck(not a.grow(-0.5).intersects(b.grow(-0.5)),
				"%s buttons %s and %s do not overlap" % [label, str(ids[i]), str(ids[j])])


func _tap_button(id: String) -> void:
	_ck(main.buttons.has(id), "button exists: " + id)
	if main.buttons.has(id):
		main._pointer_down((main.buttons[id] as Rect2).get_center())


func _tap_row(idx: int) -> void:
	var found := false
	for hit in main.row_hits:
		if int(hit["idx"]) == idx:
			found = true
			var r: Rect2 = hit["rect"]
			_ck(r.size.y >= 44.0, "row %d hit height %.1f" % [idx, r.size.y])
			main._pointer_down(r.get_center())
			return
	_ck(found, "row hit exists: %d" % idx)


func _solve_pointer() -> void:
	var sol: Array = E.solution_offsets(main.level)
	var c: int = E.col_count(main.level)
	for i in range(sol.size()):
		var guard := 0
		while not main.solved and int(main.row_offsets[i]) != int(sol[i]) and guard <= c:
			_tap_row(i)
			guard += 1


func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	main = scene.instantiate()
	get_root().add_child(main)
	await _frames(3)
	main.today_override = "2026-12-30"

	# Data and fonts.
	_ck(main.font_display != null and main.font_bold != null and main.font_body != null and main.font_mono != null, "fonts loaded")
	_ck(main.levels.size() == 90 and main.daily.size() == 366 and main.daily_by_key.size() == 366, "data loaded")
	_ck(main.notes.size() == 8 and main.chapters.size() == 6 and main.note_by_id.size() == 8, "notes and chapters loaded")
	_ck(main.COACH_RULE.length() <= 120, "coach rule <= 120 characters")

	# First-run coach appears automatically and has a >=44 button.
	_reset(false, false)
	main._go_coach()
	await _frames(2)
	_ck(main.screen == "coach", "coach screen shown on first run")
	_ck(main.buttons.has("coach_start"), "coach start button registered")
	_buttons_ok("coach")
	_tap_button("coach_start")
	await _frames(3)
	_ck(main.screen == "game" and not main.is_daily and main.level_index == 0, "coach opens first form in one tap")
	_ck(bool(main.progress["coach_seen"]), "coach seen flag saved")
	_ck(not main.solved and main.turns_used == 0 and main.history.is_empty(), "form 1 starts fresh")
	_ck(main.row_offsets == E.rotations(main.level), "form 1 opening offsets loaded")
	_ck(main.row_hits.size() == 3, "form 1 exposes three row hit zones")
	_ck(main.buttons.has("undo") and main.buttons.has("restart") and main.buttons.has("hint") and main.buttons.has("to_ledger"), "game controls registered")
	_ck(main.buttons.has("manual_game") == false, "no hidden manual button on game")
	_buttons_ok("game form 1")
	_ck(str(main.message).contains("TAP A ROW"), "fresh form prompts a tap")

	# Hint does not move the board and points to the first differing row with exact turns.
	main._on_button("hint")
	_ck(main.hint_idx == 2 and main.turns_used == 0, "hint points to row 3 without turning")
	_ck(main.row_offsets == E.rotations(main.level), "hint leaves offsets unchanged")
	_ck(str(main.message).contains("ROW 3") and str(main.message).contains("1 MORE LEFT TURN"), "hint names row 3 and one turn")

	# Solve form 1 by two total taps from first launch (coach start + this row tap).
	_tap_row(2)
	_ck(main.row_offsets == E.solution_offsets(main.level), "row 3 rotates into the unique answer")
	_ck(main.turns_used == 1 and main.history == [2], "row turn costs one turn and records history")
	_ck(main.solved and not main.failed, "form 1 solves immediately at par 1")
	_ck(main.run_rating == E.RATING_CLEAN and main.stored_rating == E.RATING_CLEAN, "form 1 clean impression")
	_ck(bool(main.progress["solved"].get("0", false)), "form 1 saved solved")
	_ck(str(main.progress["ratings"].get("0", "")) == E.RATING_CLEAN, "form 1 rating saved")
	_ck(bool(main.progress["seen"].get("margin", false)), "form 1 unlocks Note I")
	await _frames(3)
	_ck(main.buttons.has("next") and main.buttons.has("replay") and main.buttons.has("pages"), "solved overlay controls registered")
	_buttons_ok("solved overlay")
	_ck(not main.buttons.has("row:0") and not main.buttons.has("undo"), "solved form removes row and undo controls")
	var locked_turns: int = main.turns_used
	var locked_state: Array = main.row_offsets.duplicate()
	main._toggle_row(1)
	main._undo()
	_ck(main.turns_used == locked_turns and main.row_offsets == locked_state, "solved form ignores toggle and undo")
	var saved = JSON.parse_string(FileAccess.get_file_as_string(main.SAVE_PATH))
	_ck(typeof(saved) == TYPE_DICTIONARY and saved["solved"].has("0"), "save file contains form 1")

	# Next advances to form 2 fresh.
	_tap_button("next")
	await _frames(3)
	_ck(main.level_index == 1 and not main.solved and main.turns_used == 0 and main.history.is_empty(), "next opens form 2 fresh")
	_buttons_ok("game form 2")

	# Reopening form 1 shows the stored solution and rating.
	main._start_level(0)
	await _frames(2)
	_ck(main.solved and main.stored_rating == E.RATING_CLEAN and main.turns_used == 1, "reopened form 1 shows solved view")
	_ck(main.row_offsets == E.solution_offsets(main.level), "reopened form 1 shows stored offsets")
	_ck(main.run_rating == E.RATING_CLEAN, "reopened form 1 shows rating")

	# Failure path: turning an already-correct row consumes budget without solving.
	main._start_level(1, true)
	await _frames(2)
	_buttons_ok("game form 2 fresh")
	var sol2: Array = E.solution_offsets(main.level)
	var init2: Array = E.rotations(main.level)
	var safe_idx := -1
	for i in range(sol2.size()):
		if int(sol2[i]) == int(init2[i]):
			safe_idx = i
			break
	_ck(safe_idx >= 0, "form 2 has an already-correct row for budget test")
	var budget: int = int(main.level.get("budget", 0))
	_ck(budget == int(main.level.get("par", 0)) + 8, "form 2 budget par + 8")
	for k in range(budget):
		if main.failed:
			break
		main._toggle_row(safe_idx)
	await _frames(2)
	_ck(main.failed and not main.solved, "budget exhaustion marks form failed")
	_ck(main.turns_used == budget, "failed at exactly budget turns")
	_ck(str(main.message).contains("PRESS STOPPED"), "failed message names press stopped")
	_ck(main.buttons.has("undo") and main.buttons.has("restart") and not main.buttons.has("row:0"), "failed overlay offers undo and restart only")
	_buttons_ok("failed overlay")
	var before_offsets: Array = main.row_offsets.duplicate()
	main._toggle_row(0)
	_ck(main.row_offsets == before_offsets and main.turns_used == budget, "failed form ignores row taps")
	_tap_button("undo")
	await _frames(2)
	_ck(not main.failed and main.turns_used == budget - 1, "undo clears failed state and refunds one turn")
	_ck(main.buttons.has("row:0") and main.buttons.has("hint"), "undo restores open-form controls")
	await _frames(2)
	_buttons_ok("game after undo")
	_tap_button("restart")
	await _frames(2)
	_ck(not main.failed and main.turns_used == 0 and main.history.is_empty(), "restart clears turn count and history")
	_ck(main.row_offsets == E.rotations(main.level), "restart restores opening offsets")
	_ck(str(main.message).contains("OPENING SLIP RESTORED"), "restart feedback")
	main._undo()
	_ck(main.turns_used == 0 and str(main.message).contains("NOTHING TO UNDO"), "empty undo feedback")

	# Hint + undo on form 3.
	main._start_level(2, true)
	await _frames(2)
	main._hint()
	var h_idx: int = main.hint_idx
	_ck(h_idx >= 0 and h_idx < E.row_count(main.level), "hint returns an in-range row")
	_ck(main.turns_used == 0 and main.row_offsets == E.rotations(main.level), "hint leaves form unchanged")
	main._hint()
	_ck(main.hint_idx == h_idx, "hint is deterministic")
	var before_h: Array = main.row_offsets.duplicate()
	main._toggle_row(h_idx)
	_ck(main.turns_used == 1 and int(main.row_offsets[h_idx]) == (int(before_h[h_idx]) + 1) % E.col_count(main.level), "turn advances hinted row by one")
	_ck(main.hint_idx == -1, "turn clears old hint")
	main._undo()
	_ck(main.turns_used == 0 and main.row_offsets == before_h, "undo reverses one turn")
	main._restart()
	_ck(main.turns_used == 0 and main.history.is_empty(), "restart from zero stays clean")

	# Title navigation and all title buttons.
	main._go_title()
	await _frames(2)
	_ck(main.screen == "title", "go title")
	_ck(main.buttons.has("begin") and main.buttons.has("daily") and main.buttons.has("ledger") and main.buttons.has("codex") and main.buttons.has("manual") and main.buttons.has("settings"), "title registers all main buttons")
	_buttons_ok("title")

	# Manual -> back, and manual -> start.
	_tap_button("manual")
	await _frames(2)
	_ck(main.screen == "manual" and main.buttons.has("manual_back") and main.buttons.has("manual_start"), "manual opens")
	_buttons_ok("manual")
	_tap_button("manual_back")
	await _frames(2)
	_ck(main.screen == "title", "manual back returns title")
	_tap_button("manual")
	await _frames(2)
	_tap_button("manual_start")
	await _frames(3)
	_ck(main.screen == "game" and not main.solved and main.level_index == 1, "manual start opens first unsolved fresh")
	_buttons_ok("game from manual")

	# Manual from game returns to the same form.
	main._go_manual("game")
	await _frames(2)
	_tap_button("manual_back")
	await _frames(2)
	_ck(main.screen == "game" and main.level_index == 1, "manual from game returns to game")

	# Form index: chapter tabs, 15 tiles, prev/next, opening a form.
	main._go_ledger()
	await _frames(2)
	_ck(main.screen == "ledger" and main.chapter_view == 0, "index opens on current chapter")
	for i in range(6):
		_ck(main.buttons.has("ch:%d" % i), "chapter tab %d exists" % i)
	for slot in range(15):
		_ck(main.buttons.has("lvl:%d" % slot), "chapter tile %d exists" % slot)
	_buttons_ok("form index")
	_tap_button("ch:5")
	await _frames(2)
	_ck(main.chapter_view == 5 and main.buttons.has("lvl:75") and main.buttons.has("lvl:89"), "chapter tab 5 shows forms 76..90")
	_buttons_ok("index chapter 6")
	_tap_button("ledger_prev")
	await _frames(2)
	_ck(main.chapter_view == 4, "index prev decrements chapter")
	_tap_button("ledger_next")
	await _frames(2)
	_ck(main.chapter_view == 5, "index next increments chapter")
	main._on_button("ledger_next")
	_ck(main.chapter_view == 5, "index next clamps at last chapter")
	_tap_button("lvl:75")
	await _frames(3)
	_ck(main.screen == "game" and main.level_index == 75 and not main.solved, "open form 76 from index")
	_buttons_ok("game form 76")
	_tap_button("to_ledger")
	await _frames(2)
	_ck(main.screen == "ledger" and main.chapter_view == 5, "game back returns to chapter")
	_tap_button("ledger_back")
	await _frames(2)
	_ck(main.screen == "title", "index back returns title")

	# Notes: locked note refuses, unlocked note opens, page navigation works.
	main._go_codex(0)
	await _frames(2)
	_ck(main.screen == "codex" and main.codex_page == 0, "notes open page 1")
	for i in range(4):
		_ck(main.buttons.has("note:%d" % i), "note tile %d registered" % i)
	_buttons_ok("notes page 1")
	_tap_button("note:1")
	_ck(main.screen == "codex" and str(main.message).contains("SEALED"), "locked note refuses and explains")
	_tap_button("note:0")
	await _frames(2)
	_ck(main.screen == "detail" and main.codex_detail == 0 and str(main.notes[0].get("id", "")) == "margin", "unlocked note opens")
	_ck(main.buttons.has("detail_back") and main.buttons.has("detail_pages"), "detail has both buttons")
	_buttons_ok("note detail")
	_tap_button("detail_back")
	await _frames(2)
	_ck(main.screen == "codex" and main.codex_page == 0, "detail back returns notes")
	_tap_button("codex_next")
	await _frames(2)
	_ck(main.codex_page == 1 and main.buttons.has("note:4") and main.buttons.has("note:7"), "notes page 2 shows notes 5..8")
	_buttons_ok("notes page 2")
	_tap_button("codex_prev")
	await _frames(2)
	_ck(main.codex_page == 0, "notes prev returns page 1")
	_tap_button("codex_back")
	await _frames(2)
	_ck(main.screen == "title", "notes back returns title")

	# Settings: sound toggle, two-tap erase confirm.
	main._go_settings()
	await _frames(2)
	_ck(main.screen == "settings" and main.buttons.has("sound") and main.buttons.has("erase") and main.buttons.has("back_settings"), "settings controls registered")
	_buttons_ok("settings")
	var snd_before: bool = main._sound_on()
	_tap_button("sound")
	await _frames(2)
	_ck(main._sound_on() != snd_before, "sound button toggles state")
	_tap_button("sound")
	await _frames(2)
	_ck(main._sound_on() == snd_before, "sound button toggles back")
	_tap_button("erase")
	await _frames(2)
	_ck(main.screen == "settings" and main.reset_armed_t > 0.0 and bool(main.progress["solved"].get("0", false)), "first erase tap only arms confirmation")
	_buttons_ok("settings armed")
	_tap_button("erase")
	await _frames(3)
	_ck(main.screen == "title" and main.progress["solved"].is_empty() and main.progress["seen"].is_empty(), "second erase tap clears progress")
	_ck(bool(main.progress["coach_seen"]), "erase keeps coach seen")
	var saved_after_erase = JSON.parse_string(FileAccess.get_file_as_string(main.SAVE_PATH))
	_ck(typeof(saved_after_erase) == TYPE_DICTIONARY and saved_after_erase["solved"].is_empty(), "erased save written")

	# Daily slip: deterministic date, pointer solve, repeat, replay, all 366 keys present.
	_reset(false, true)
	main._go_title()
	await _frames(2)
	_tap_button("daily")
	await _frames(3)
	_ck(main.screen == "game" and main.is_daily and main.daily_date == "2026-12-30", "daily starts for local date")
	_ck(main.level.has("rows") and not main.level.has("id"), "daily uses daily shape")
	_ck(str(main.level.get("key", "")) == "12-30", "daily key matches date")
	_ck(not main.solved and main.turns_used == 0, "fresh daily is unsolved")
	_buttons_ok("daily fresh")
	_solve_pointer()
	await _frames(2)
	_ck(main.solved and main.turns_used == int(main.level.get("par", 0)), "daily solved by pointer at par")
	_ck(str(main.progress["daily"].get("2026-12-30", "")) == E.RATING_CLEAN, "daily rating saved")
	_ck(main.buttons.has("next") and main.buttons.has("replay") and not main.buttons.has("pages"), "daily overlay has done and again")
	_buttons_ok("daily solved")
	_tap_button("next")
	await _frames(2)
	_ck(main.screen == "title", "daily done returns title")
	main._start_daily()
	await _frames(2)
	_ck(main.solved and main.stored_rating == E.RATING_CLEAN, "reopened daily shows saved solve")
	_tap_button("replay")
	await _frames(3)
	_ck(not main.solved and main.turns_used == 0 and main.row_offsets == E.rotations(main.level), "daily again resets fresh")
	for dd in main.daily:
		main.today_override = "2028-" + str((dd as Dictionary).get("key", "01-01"))
		main._start_daily(true)
		_ck(str(main.level.get("key", "")) == str((dd as Dictionary).get("key", "")), "daily key lookup " + str((dd as Dictionary).get("key", "")))
	main.today_override = "2026-12-30"

	# Full 90-form campaign sweep using pointer taps only, then verify notes and save.
	_reset(false, true)
	for i in range(main.levels.size()):
		main._start_level(i, true)
		await _frames(2)
		_ck(main.screen == "game" and main.level_index == i and not main.solved, "sweep starts form %d" % i)
		_ck(main.row_hits.size() == E.row_count(main.level), "sweep row count form %d" % i)
		_solve_pointer()
		await _frames(2)
		_ck(main.solved, "sweep solves form %d by pointer" % i)
		_ck(main.turns_used == int(main.level.get("par", 0)), "sweep uses par on form %d" % i)
		_ck(main.run_rating == E.RATING_CLEAN, "sweep clean rating form %d" % i)
		_ck(bool(main.progress["solved"].get(str(i), false)), "sweep saved form %d" % i)
	_ck(E.count_solved(main.levels, main.progress["solved"]) == 90, "all 90 campaign forms solved")
	_ck(E.count_seen_notes(main.notes, main.progress["seen"]) == 8, "full campaign files all eight notes")
	for i in range(main.notes.size()):
		_ck(bool(main.progress["seen"].get(str(main.notes[i].get("id", "")), false)), "note unlocked %d" % i)
	for i in range(main.notes.size()):
		main._go_codex(0 if i < 4 else 1)
		await _frames(1)
		main._go_detail(i)
		await _frames(2)
		_ck(main.screen == "detail" and main.codex_detail == i, "note detail opens %d" % i)
		_buttons_ok("note detail %d" % i)
	main._go_title()
	await _frames(2)
	_ck(main.screen == "title" and main.buttons.has("begin"), "title after full sweep")
	_reset(true, true)
	main._go_title()
	main._write_save()
	await _frames(1)
	if fails == 0:
		print("SMOKE PASS %d checks, 0 fails" % checks)
		quit(0)
	else:
		print("SMOKE FAIL %d checks, %d fails" % [checks, fails])
		quit(1)
