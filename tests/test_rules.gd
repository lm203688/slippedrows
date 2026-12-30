extends SceneTree
## Headless rule test for Compile Errors: Slipped Rows.
## Re-verifies every stored puzzle by exhaustive rotation enumeration.
## Run: godot --headless --path . --quit-after 60000 --script tests/test_rules.gd

const E = preload("res://scripts/engine.gd")

var fails := 0
var checks := 0


func _ck(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		if fails <= 60:
			print("FAIL ", msg)


func _init() -> void:
	var raw := FileAccess.get_file_as_string("res://data/levels.json")
	var parsed = JSON.parse_string(raw)
	_ck(typeof(parsed) == TYPE_DICTIONARY, "levels.json parses")
	if typeof(parsed) != TYPE_DICTIONARY:
		_finish()
		return
	var data: Dictionary = parsed
	var levels: Array = data.get("levels", [])
	var daily: Array = data.get("daily", [])
	var chapters: Array = data.get("chapters", [])
	var notes: Array = data.get("notes", [])
	_ck(levels.size() == 90, "90 campaign forms")
	_ck(daily.size() == 366, "366 daily slips")
	_ck(chapters.size() == 6, "6 chapters")
	_ck(notes.size() == 8, "8 notes")
	for i in range(levels.size()):
		var lv: Dictionary = levels[i]
		_ck(int(lv.get("id", -1)) == i, "campaign id %d" % i)
		_ck(int(lv.get("chapter", -1)) == i / 15, "campaign chapter %d" % i)
		var ch: Dictionary = chapters[i / 15]
		_ck(E.row_count(lv) == int(ch.get("rows", 0)), "campaign rows %d" % i)
		_ck(E.col_count(lv) == int(ch.get("cols", 0)), "campaign cols %d" % i)
		_verify_puzzle(lv, "campaign %d" % i)
	for d in daily:
		_verify_puzzle(d as Dictionary, "daily %s" % str((d as Dictionary).get("key", "")))
	var keys := {}
	for d in daily:
		var k := str((d as Dictionary).get("key", ""))
		_ck(not keys.has(k), "unique daily key " + k)
		keys[k] = true
	_ck(keys.has("02-29") and keys.has("01-01") and keys.has("12-31"), "daily keys include leap day and year ends")
	# Rule API branches.
	var lv0: Dictionary = levels[0]
	var r := E.row_count(lv0)
	var c := E.col_count(lv0)
	var init: Array = E.rotations(lv0)
	var sol: Array = E.solution_offsets(lv0)
	_ck(init.size() == r and sol.size() == r, "offset vector lengths")
	_ck(init != sol, "opening differs from solution")
	_ck(not E.is_solved(lv0, init), "opening not solved")
	_ck(E.is_solved(lv0, sol), "solution solves")
	_ck(E.matches_solution(lv0, sol), "matches_solution true at answer")
	_ck(not E.matches_solution(lv0, init), "matches_solution false at opening")
	var cur := E.rotations(lv0)
	for k in range(c):
		var prev := cur.duplicate()
		cur = E.rotate_row(lv0, cur, 0)
		_ck(int(cur[0]) == (int(prev[0]) + 1) % c, "rotate row increments mod c k=%d" % k)
		cur = E.unrotate_row(lv0, cur, 0)
		_ck(cur == prev, "unrotate inverse k=%d" % k)
		cur = E.rotate_row(lv0, cur, 0)
	_ck(cur == init, "full cycle returns opening")
	# Row display wraps.
	var row_vals: Array = E.displayed_row(lv0, sol, 0)
	_ck(row_vals.size() == c, "displayed row length")
	for j in range(c):
		_ck(int(row_vals[j]) == int((lv0["rows"][0] as Array)[(j + int(sol[0])) % c]), "cell wrap row0 col%d" % j)
	# Invariants and gaps.
	var sum_target := 0
	for t in E.target_sums(lv0):
		sum_target += int(t)
	var sum_cur := 0
	for t in E.current_sums(lv0, init):
		sum_cur += int(t)
	_ck(sum_cur == sum_target, "column sum invariant")
	var gaps: Array = E.gap_sums(lv0, init)
	var gap_total := 0
	for g in gaps:
		gap_total += int(g)
	_ck(gap_total == 0, "gap sums to zero")
	# Hint: first differing row and exact remaining turns.
	main_hint_checks(lv0)
	# Rating boundaries.
	_ck(E.rating_for(4, 4) == E.RATING_CLEAN, "rating at par clean")
	_ck(E.rating_for(5, 4) == E.RATING_STEADY, "rating par+1 steady")
	_ck(E.rating_for(8, 4) == E.RATING_STEADY, "rating par+4 steady")
	_ck(E.rating_for(9, 4) == E.RATING_LATE, "rating par+5 late")
	_ck(E.rating_for(12, 4) == E.RATING_LATE, "rating budget late")
	_ck(E.rating_rank(E.RATING_CLEAN) > E.rating_rank(E.RATING_STEADY), "clean above steady")
	_ck(E.rating_rank(E.RATING_STEADY) > E.rating_rank(E.RATING_LATE), "steady above late")
	_ck(E.rating_rank(E.RATING_LATE) > E.rating_rank(""), "late above empty")
	# Progress helpers.
	var solved := {"0": true, "1": true, "15": true}
	_ck(E.count_solved(levels, solved) == 3, "count_solved")
	_ck(E.first_unsolved(levels, solved) == 2, "first_unsolved skips sealed")
	_ck(E.first_unsolved_in_chapter(levels, solved, 0) == 2, "first unsolved in chapter 0")
	_ck(E.first_unsolved_in_chapter(levels, solved, 1) == 16, "first unsolved in chapter 1")
	var all_ch0 := {}
	for i in range(15):
		all_ch0[str(i)] = true
	_ck(E.first_unsolved_in_chapter(levels, all_ch0, 0) == 0, "all solved chapter returns first")
	_ck(E.level_by_id(levels, 89) == 89, "level_by_id found")
	_ck(E.level_by_id(levels, 999) == -1, "level_by_id missing")
	_ck(E.count_seen_notes(notes, {"margin": true, "column": true}) == 2, "count_seen_notes")
	_finish()


func main_hint_checks(lv: Dictionary) -> void:
	var r := E.row_count(lv)
	var c := E.col_count(lv)
	var cur: Array = E.rotations(lv)
	var sol: Array = E.solution_offsets(lv)
	var idx := E.hint_index(lv, cur)
	_ck(idx >= 0 and idx < r, "hint index in range")
	_ck(int(cur[idx]) != int(sol[idx]), "hint points to differing row")
	var expected_steps := (int(sol[idx]) - int(cur[idx]) + c) % c
	_ck(E.hint_steps(lv, cur, idx) == expected_steps, "hint steps exact")
	for i in range(r):
		if int(cur[i]) != int(sol[i]):
			_ck(idx == i, "hint is first differing row")
			break
	# Putting one row at its answer must advance or finish the hint without touching other rows.
	var diff_count := 0
	for i in range(r):
		if int(cur[i]) != int(sol[i]):
			diff_count += 1
	var moved := cur.duplicate()
	moved[idx] = int(sol[idx])
	var idx2 := E.hint_index(lv, moved)
	_ck(idx2 != idx, "hint moves past corrected row")
	_ck(E.is_solved(lv, moved) == (diff_count == 1), "form solved exactly when last differing row is corrected")
	_ck(E.hint_index(lv, sol) == -1, "no hint when solved")
	_ck(E.hint_steps(lv, sol, 0) == 0, "zero hint steps when solved")


func _verify_puzzle(p: Dictionary, label: String) -> void:
	var rows: Array = p.get("rows", [])
	var r := rows.size()
	_ck(r >= 3 and r <= 6, label + " row count")
	if r == 0:
		return
	var c := (rows[0] as Array).size()
	_ck(c >= 4 and c <= 6, label + " col count")
	for row in rows:
		_ck((row as Array).size() == c, label + " row width")
		var seen := {}
		for v in row:
			_ck(int(v) >= 1, label + " positive cell")
			_ck(not seen.has(int(v)), label + " distinct row value")
			seen[int(v)] = true
	var sol_raw: Array = p.get("solution", [])
	var init_raw: Array = p.get("init", [])
	var sol: Array = []
	var init: Array = []
	for v in sol_raw:
		sol.append(int(v))
	for v in init_raw:
		init.append(int(v))
	_ck(sol.size() == r and init.size() == r, label + " offsets length")
	_ck(sol != init, label + " init differs")
	var tgt: Array = []
	for v in p.get("target", []):
		tgt.append(int(v))
	_ck(tgt.size() == c, label + " target length")
	for k in sol:
		_ck(int(k) >= 0 and int(k) < c, label + " solution offset range")
	for k in init:
		_ck(int(k) >= 0 and int(k) < c, label + " init offset range")
	# Stored solution must balance; opening must not.
	_ck(_sums(rows, sol) == tgt, label + " stored solution balances")
	_ck(_sums(rows, init) != tgt, label + " opening unbalanced")
	# Par equals forward distance from opening to solution.
	var par := 0
	for i in range(r):
		par += (int(sol[i]) - int(init[i]) + c) % c
	_ck(int(p.get("par", -1)) == par, label + " par exact")
	_ck(int(p.get("budget", -1)) == par + 8, label + " budget par+8")
	# Exhaustive uniqueness check. Decode each rotation vector as a base-c number.
	var total := 1
	for i in range(r):
		total *= c
	var hits := 0
	var offset: Array = []
	offset.resize(r)
	for code in range(total):
		var n := code
		for i in range(r):
			offset[i] = n % c
			n /= c
		if _sums(rows, offset) == tgt:
			hits += 1
			_ck(offset == sol, label + " only stored solution matches")
			if hits > 1:
				break
	_ck(hits == 1, label + " unique solution count")


func _sums(rows: Array, offsets: Array) -> Array:
	var r := rows.size()
	var c := (rows[0] as Array).size()
	var out: Array = []
	out.resize(c)
	for j in range(c):
		out[j] = 0
	for i in range(r):
		var row: Array = rows[i]
		var off := int(offsets[i])
		for j in range(c):
			out[j] = int(out[j]) + int(row[(j + off) % c])
	return out


func _finish() -> void:
	print("RULES %s checks=%d fails=%d" % ["PASS" if fails == 0 else "FAIL", checks, fails])
	quit(0 if fails == 0 else 2)
