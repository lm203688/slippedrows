extends RefCounted
## Pure rules for Compile Errors: Slipped Rows.
## Each page is a grid of rows of positive integers. Tapping a row rotates its
## entries one place to the left, cyclically. The page is balanced when every
## column sum equals the printed footer. Every stored page has one solution
## rotation vector, checked by exhaustive enumeration.

const RATING_CLEAN := "CLEAN IMPRESSION"
const RATING_STEADY := "STEADY IMPRESSION"
const RATING_LATE := "LATE IMPRESSION"


static func row_count(level: Dictionary) -> int:
	return level.get("rows", []).size()


static func col_count(level: Dictionary) -> int:
	var rows: Array = level.get("rows", [])
	if rows.is_empty():
		return 0
	return (rows[0] as Array).size()


static func rotations(level: Dictionary) -> Array:
	var out: Array = []
	for v in level.get("init", []):
		out.append(int(v))
	return out


static func solution_offsets(level: Dictionary) -> Array:
	var out: Array = []
	for v in level.get("solution", []):
		out.append(int(v))
	return out


static func normalize_offsets(level: Dictionary, offsets: Array) -> Array:
	var r := row_count(level)
	var c := col_count(level)
	var out: Array = []
	for i in range(r):
		var v := int(offsets[i]) if i < offsets.size() else 0
		out.append(((v % c) + c) % c if c > 0 else 0)
	return out


static func rotate_row(level: Dictionary, offsets: Array, idx: int) -> Array:
	var out := normalize_offsets(level, offsets)
	var c := col_count(level)
	if idx >= 0 and idx < out.size() and c > 0:
		out[idx] = (int(out[idx]) + 1) % c
	return out


static func unrotate_row(level: Dictionary, offsets: Array, idx: int) -> Array:
	var out := normalize_offsets(level, offsets)
	var c := col_count(level)
	if idx >= 0 and idx < out.size() and c > 0:
		out[idx] = (int(out[idx]) - 1 + c) % c
	return out


static func cell_value(level: Dictionary, offsets: Array, row_idx: int, col_idx: int) -> int:
	var rows: Array = level.get("rows", [])
	if row_idx < 0 or row_idx >= rows.size():
		return 0
	var row: Array = rows[row_idx]
	var c := row.size()
	if c == 0:
		return 0
	var off := int(offsets[row_idx]) if row_idx < offsets.size() else 0
	var src := ((col_idx + off) % c + c) % c
	return int(row[src])


static func displayed_row(level: Dictionary, offsets: Array, row_idx: int) -> Array:
	var out: Array = []
	var c := col_count(level)
	for j in range(c):
		out.append(cell_value(level, offsets, row_idx, j))
	return out


static func current_sums(level: Dictionary, offsets: Array) -> Array:
	var c := col_count(level)
	var r := row_count(level)
	var sums: Array = []
	for j in range(c):
		var total := 0
		for i in range(r):
			total += cell_value(level, offsets, i, j)
		sums.append(total)
	return sums


static func target_sums(level: Dictionary) -> Array:
	var out: Array = []
	for v in level.get("target", []):
		out.append(int(v))
	return out


static func gap_sums(level: Dictionary, offsets: Array) -> Array:
	var tgt := target_sums(level)
	var cur := current_sums(level, offsets)
	var out: Array = []
	for j in range(tgt.size()):
		out.append(int(tgt[j]) - int(cur[j]) if j < cur.size() else int(tgt[j]))
	return out


static func is_solved(level: Dictionary, offsets: Array) -> bool:
	if offsets.size() != row_count(level):
		return false
	return current_sums(level, offsets) == target_sums(level)


static func matches_solution(level: Dictionary, offsets: Array) -> bool:
	var sol := solution_offsets(level)
	if offsets.size() != sol.size():
		return false
	for i in range(sol.size()):
		if int(offsets[i]) != int(sol[i]):
			return false
	return true


static func hint_index(level: Dictionary, offsets: Array) -> int:
	var sol := solution_offsets(level)
	for i in range(sol.size()):
		var v := int(offsets[i]) if i < offsets.size() else 0
		if v != int(sol[i]):
			return i
	return -1


static func hint_steps(level: Dictionary, offsets: Array, idx: int) -> int:
	var sol := solution_offsets(level)
	var c := col_count(level)
	if idx < 0 or idx >= sol.size() or c <= 0:
		return 0
	var cur := int(offsets[idx]) if idx < offsets.size() else 0
	return (int(sol[idx]) - cur + c) % c


static func rating_for(turns: int, par: int) -> String:
	if turns <= par:
		return RATING_CLEAN
	if turns <= par + 4:
		return RATING_STEADY
	return RATING_LATE


static func rating_rank(r: String) -> int:
	if r == RATING_CLEAN:
		return 3
	if r == RATING_STEADY:
		return 2
	if r == RATING_LATE:
		return 1
	return 0


static func first_unsolved(levels: Array, solved: Dictionary) -> int:
	for i in range(levels.size()):
		var lv: Dictionary = levels[i]
		if not bool(solved.get(str(int(lv.get("id", i))), false)):
			return i
	return 0


static func first_unsolved_in_chapter(levels: Array, solved: Dictionary, chapter: int) -> int:
	var first_in_ch := -1
	for i in range(levels.size()):
		var lv: Dictionary = levels[i]
		if int(lv.get("chapter", -1)) != chapter:
			continue
		if first_in_ch < 0:
			first_in_ch = i
		if not bool(solved.get(str(int(lv.get("id", i))), false)):
			return i
	return first_in_ch if first_in_ch >= 0 else 0


static func count_solved(levels: Array, solved: Dictionary) -> int:
	var n := 0
	for lv in levels:
		if bool(solved.get(str(int((lv as Dictionary).get("id", -1))), false)):
			n += 1
	return n


static func count_seen_notes(notes: Array, seen: Dictionary) -> int:
	var n := 0
	for note in notes:
		if bool(seen.get(str((note as Dictionary).get("id", "")), false)):
			n += 1
	return n


static func level_by_id(levels: Array, id: int) -> int:
	for i in range(levels.size()):
		if int((levels[i] as Dictionary).get("id", -1)) == id:
			return i
	return -1
