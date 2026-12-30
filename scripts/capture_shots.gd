extends SceneTree
## Deterministic screenshot and pointer-hit driver for Compile Errors: Slipped Rows.
## Run: XZ_SHOT_DIR=shots godot --path . --resolution 360x640 --script scripts/capture_shots.gd

const E = preload("res://scripts/engine.gd")

var main: Control
var out_dir := ""
var tag := ""
var pointer_ok := false


func _initialize() -> void:
	out_dir = OS.get_environment("XZ_SHOT_DIR")
	if out_dir == "":
		out_dir = "res://shots"
	tag = OS.get_environment("XZ_SHOT_TAG")
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _frames(n: int = 2) -> void:
	for i in range(n):
		await process_frame


func _shot(file_name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var img: Image = get_root().get_texture().get_image()
	var path := out_dir.path_join(file_name)
	var err := img.save_png(path)
	print("SHOT ", tag, " ", file_name, " ", img.get_width(), "x", img.get_height(), " err=", err)


func _reset_progress(sound_on: bool = false, coach_seen: bool = true) -> void:
	main.progress = {"solved": {}, "ratings": {}, "daily": {}, "seen": {},
		"settings": {"sound": sound_on}, "current": 0, "coach_seen": coach_seen}
	main._normalize_progress()


func _tap_row_pointer(idx: int) -> void:
	for hit in main.row_hits:
		if int(hit["idx"]) == idx:
			main._pointer_down((hit["rect"] as Rect2).get_center())
			return


func _settle() -> void:
	main.tap_pulse_t = 0.0
	main.tap_pulse_idx = -1
	main.solved_pulse_t = 0.0
	await _frames(2)


func _advance_partial(turns: int) -> void:
	var sol: Array = E.solution_offsets(main.level)
	var remaining := turns
	for i in range(sol.size()):
		while remaining > 0 and not main.solved and int(main.row_offsets[i]) != int(sol[i]):
			main._toggle_row(i)
			remaining -= 1


func _solve_pointer() -> void:
	var sol: Array = E.solution_offsets(main.level)
	var c: int = E.col_count(main.level)
	for i in range(sol.size()):
		var guard := 0
		while not main.solved and int(main.row_offsets[i]) != int(sol[i]) and guard <= c:
			_tap_row_pointer(i)
			guard += 1


func _run() -> void:
	var scene: PackedScene = load("res://scenes/Main.tscn")
	main = scene.instantiate()
	get_root().add_child(main)
	await _frames(3)
	main.today_override = "2026-12-30"

	# 01 Title with believable progress counters.
	_reset_progress(false, true)
	for i in range(37):
		main.progress["solved"][str(i)] = true
		main.progress["ratings"][str(i)] = E.RATING_CLEAN if i % 3 != 1 else E.RATING_STEADY
	for nid in ["margin", "column", "cycle", "sum", "offset"]:
		main.progress["seen"][nid] = true
	main.progress["daily"]["2026-12-30"] = E.RATING_CLEAN
	main._go_title()
	main.clock_t = 0.85
	await _frames(3)
	await _shot("01_title.png")

	# 02 First-run coach.
	_reset_progress(false, false)
	main._go_coach()
	main.clock_t = 0.85
	await _frames(3)
	await _shot("02_coach.png")

	# 03 Form 1 fresh.
	_reset_progress(false, true)
	main._start_level(0, true)
	await _frames(3)
	await _shot("03_page_01_fresh.png")

	# Pointer sanity: one real row tap advances offset; UNDO restores; pointer solve seals form 8.
	main._start_level(7, true)
	await _frames(3)
	var opening: Array = main.row_offsets.duplicate()
	_tap_row_pointer(0)
	var turn_ok: bool = main.turns_used == 1 and int(main.row_offsets[0]) == (int(opening[0]) + 1) % E.col_count(main.level) and not main.solved
	main._pointer_down((main.buttons["undo"] as Rect2).get_center())
	var undo_ok: bool = main.turns_used == 0 and main.row_offsets == opening and main.history.is_empty()
	_solve_pointer()
	var solve_ok: bool = main.solved and main.run_rating == E.RATING_CLEAN and main.turns_used == int(main.level.get("par", 1))
	print("POINTER ", tag, " solve=", solve_ok, " turn=", turn_ok, " undo=", undo_ok)
	pointer_ok = solve_ok and turn_ok and undo_ok

	# 04 Form 8 midway: two of three turns applied.
	_reset_progress(false, true)
	main._start_level(7, true)
	await _frames(3)
	_advance_partial(2)
	await _settle()
	await _shot("04_page_08_mid.png")

	# 05 Form 8 solved clean.
	main._start_level(7, true)
	await _frames(2)
	_solve_pointer()
	await _settle()
	await _shot("05_page_08_solved.png")

	# 06 Chapter II opener, form 16 midway.
	main._start_level(15, true)
	await _frames(3)
	_advance_partial(2)
	await _settle()
	await _shot("06_page_16_chapter2.png")

	# 07 Chapter IV form 46 midway.
	main._start_level(45, true)
	await _frames(3)
	_advance_partial(3)
	await _settle()
	await _shot("07_page_46_exchange.png")

	# 08 Final form 90 midway with four of seven turns.
	main._start_level(89, true)
	await _frames(3)
	_advance_partial(4)
	await _settle()
	await _shot("08_page_90_final.png")

	# 09 Form index on chapter V with mixed ratings.
	_reset_progress(false, true)
	for i in range(0, 67):
		if i % 4 == 3:
			continue
		main.progress["solved"][str(i)] = true
		if i % 7 == 2:
			main.progress["ratings"][str(i)] = E.RATING_LATE
		elif i % 3 == 1:
			main.progress["ratings"][str(i)] = E.RATING_STEADY
		else:
			main.progress["ratings"][str(i)] = E.RATING_CLEAN
	main._go_ledger(4)
	await _frames(3)
	await _shot("09_ledger_index.png")

	# 10 Notes page 1: six of eight filed, first two tiles on page 2 open.
	_reset_progress(false, true)
	for nid in ["margin", "column", "cycle", "sum", "offset", "five"]:
		main.progress["seen"][nid] = true
	main._go_codex(0)
	await _frames(3)
	await _shot("10_notes_p1.png")

	# 11 Note detail: The Longer Form.
	main._go_detail(5)
	await _frames(3)
	await _shot("11_note_detail.png")

	# 12 Manual.
	main._go_manual("title")
	await _frames(3)
	await _shot("12_manual.png")

	# 13 Daily slip midway on 06 Jan (two of four turns).
	_reset_progress(false, true)
	main.today_override = "2026-01-06"
	main._go_title()
	main._start_daily(true)
	await _frames(3)
	_advance_partial(2)
	await _settle()
	await _shot("13_daily.png")
	main.today_override = "2026-12-30"

	# 14 Settings.
	main.progress["settings"]["sound"] = true
	main._go_settings()
	await _frames(3)
	await _shot("14_settings.png")

	# Clean demo save.
	_reset_progress(true, true)
	main._go_title()
	main._write_save()
	await _frames(1)
	print("CAPTURE DONE ", tag, " pointer_ok=", pointer_ok)
	quit(0 if pointer_ok else 2)
