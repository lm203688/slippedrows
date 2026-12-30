#!/usr/bin/env python3
"""Deterministic generator for Compile Errors: Slipped Rows (Book 12).

Every puzzle is a grid of rows. Each row may be cyclically rotated left by
taps; the column sums must equal the printed footer. A puzzle is accepted only
when exactly one rotation vector over all rows produces the footer.
"""
import itertools
import json
import random
from pathlib import Path

SEED = 20270101
ROOT = Path(__file__).resolve().parent.parent

CHAPTERS = [
    {"id": 0, "name": "The Proof Table", "roman": "I", "tag": "FIRST SLIPS", "rows": 3, "cols": 4},
    {"id": 1, "name": "The Galley Rack", "roman": "II", "tag": "SHIFTED LINES", "rows": 4, "cols": 4},
    {"id": 2, "name": "The Form Case", "roman": "III", "tag": "FIVE COLUMNS", "rows": 4, "cols": 5},
    {"id": 3, "name": "The Press Floor", "roman": "IV", "tag": "WIDE FORM", "rows": 5, "cols": 5},
    {"id": 4, "name": "The Night Edition", "roman": "V", "tag": "SIX COLUMNS", "rows": 5, "cols": 6},
    {"id": 5, "name": "The Final Imprint", "roman": "VI", "tag": "THE LAST FORM", "rows": 6, "cols": 6},
]

NOTES = [
    {"id": "margin", "kicker": "NOTE I", "title": "The Slip Line", "unlock_page": 0,
     "body": "A composing stick holds one line of type at a time. The printer sets each line against the brass gauge, tightens the screw, and trusts the gauge to keep every slug in its own column.\n\nOn a long night the gauge can slip. The line still reads as a line, every number still has its old ink, but one place has moved to the left. A careful proofreader does not rub out a single figure. The proofreader taps the whole line back into its column and lets the sums tell the truth."},
    {"id": "column", "kicker": "NOTE II", "title": "The Footer Column", "unlock_page": 15,
     "body": "At the foot of every form the press prints the column totals in a heavier face. Those figures are the contract: no matter how the rows are turned, every column must end at its printed total.\n\nWhen a row slips left, the first figure wraps around to the right edge. Nothing is lost. The row sum stays the same, so the footer is the only witness to where each figure belongs."},
    {"id": "cycle", "kicker": "NOTE III", "title": "The Four Steps", "unlock_page": 30,
     "body": "In a four-column form a row returns to itself after four taps. The proofreader counts the taps, not the figures: zero, one, two, three, then home again. Knowing the length of the cycle turns a blur of digits into a clock face.\n\nA row that looks right may still be a full turn away from its opening. The footer does not care how you arrived; it only asks that every column agree at the end."},
    {"id": "sum", "kicker": "NOTE IV", "title": "The Invariant Row", "unlock_page": 45,
     "body": "Nothing in a row is created or destroyed when the row turns. Its total is an invariant, a quiet fact that survives every tap. That means a row's sum can never tell you its position; only the way its figures are divided among the columns can.\n\nSo read down, not across. A column that is too heavy names the rows that must give it up. A column that is too light names the rows that must feed it. The figures themselves decide which turn does both at once."},
    {"id": "offset", "kicker": "NOTE V", "title": "The Second Witness", "unlock_page": 60,
     "body": "Two columns can disagree in opposite directions while the total of all columns remains correct. This is why a single footer sum is never enough. The whole footer is required, every column at once.\n\nWhen two columns are out by the same amount, the culprit is likely one row that carries that difference across the gap. The printer's eye learns to see a pair of errors as one slipped line."},
    {"id": "five", "kicker": "NOTE VI", "title": "The Longer Form", "unlock_page": 75,
     "body": "Five columns make the cycle longer, and a row may have slipped more than once before anyone noticed. The same rule holds: tap left, watch the wrapped figure arrive on the right, and compare the new column totals with the footer.\n\nMost forms give themselves away in one column whose figure is far too large. The proofreader's first job is to find that column, not to guess a row."},
    {"id": "night", "kicker": "NOTE VII", "title": "The Night Edition", "unlock_page": 74,
     "body": "At night the press runs with fewer lamps. The printer reads the footer by memory and counts the taps under the breath. There is no hurry and no penalty for a careful undo.\n\nA wrong tap is only a turn of the wheel. Tap the row again, or pull the handle back, and the page returns to what it was. The form has no lock and no clock."},
    {"id": "imprint", "kicker": "NOTE VIII", "title": "The Final Imprint", "unlock_page": 89,
     "body": "The last form of the edition carries six rows and six columns, every line a small promise to the one beneath it. One correct rotation makes all six footers agree; every other arrangement leaves at least one column out of true.\n\nThat is the whole craft of the shop. Not a single figure is changed. The proofreader only turns what has slipped until the column sums remember the shape of the page."},
]

# par targets by chapter
def par_target(ch, rng):
    ranges = [(2, 4), (3, 5), (3, 6), (4, 7), (5, 8), (6, 10)]
    lo, hi = ranges[ch]
    return rng.randint(lo, hi)


def rot_left(row, k):
    k %= len(row)
    return row[k:] + row[:k]


def col_sums(rows, offsets):
    n = len(rows[0])
    out = [0] * n
    for row, k in zip(rows, offsets):
        r = rot_left(row, k)
        for j in range(n):
            out[j] += r[j]
    return tuple(out)


def count_solutions(rows, target, limit=2):
    r = len(rows)
    c = len(rows[0])
    sols = []
    for offs in itertools.product(range(c), repeat=r):
        if col_sums(rows, offs) == target:
            sols.append(offs)
            if len(sols) >= limit:
                return sols
    return sols


def make_offsets(r, c, par, rng):
    # choose solution offsets and initial offsets whose forward distance sums to par
    while True:
        sol = [rng.randrange(c) for _ in range(r)]
        remaining = par
        init = [0] * r
        order = list(range(r))
        rng.shuffle(order)
        ok = True
        for idx, i in enumerate(order):
            # distance d = (sol[i] - init[i]) mod c, where init can be sol - d
            # pick d for this row, must leave feasible for the rest
            left = len(order) - idx - 1
            max_total = remaining
            ds = [d for d in range(c) if 0 <= remaining - d <= left * (c - 1)]
            if not ds:
                ok = False
                break
            d = rng.choice(ds)
            remaining -= d
            init[i] = (sol[i] - d) % c
        if ok and remaining == 0 and any(init[i] != sol[i] for i in range(r)):
            return init, sol


def gen_puzzle(r, c, par, rng, lo=12, hi=98, tries=5000):
    for _ in range(tries):
        rows = []
        for _ in range(r):
            vals = rng.sample(range(lo, hi + 1), c)
            rows.append(vals)
        init, sol = make_offsets(r, c, par, rng)
        target = col_sums(rows, sol)
        # target must be distinct from opening totals; par > 0 guarantees offsets differ but
        # check actual displayed totals differ in case of accidental equal column sums
        if col_sums(rows, init) == target:
            continue
        sols = count_solutions(rows, target, limit=2)
        if len(sols) == 1 and list(sols[0]) == sol:
            if par != sum((sol[i] - init[i]) % c for i in range(r)):
                raise AssertionError("par mismatch")
            return rows, init, sol, list(target)
    raise RuntimeError(f"could not generate {r}x{c} par {par}")


def make_level(ch, idx, rng, chapter_title_slug):
    meta = CHAPTERS[ch]
    note_id = NOTES[ch]["id"] if idx % 15 == 0 else ""
    if idx == 74:
        note_id = "night"
    elif idx == 89:
        note_id = "imprint"
    if idx == 0:
        par = 1
    elif idx == 1:
        par = 2
    else:
        par = par_target(ch, rng)
    rows, init, sol, target = gen_puzzle(meta["rows"], meta["cols"], par, rng)
    return {
        "id": idx,
        "chapter": ch,
        "slot": idx % 15,
        "name": f"{meta['name']} {idx % 15 + 1:02d}",
        "rows": rows,
        "init": init,
        "solution": sol,
        "target": target,
        "par": par,
        "budget": par + 8,
        "note": note_id,
    }


def daily_date_keys():
    keys = []
    for m in range(1, 13):
        days = 28 if m == 2 else (30 if m in (4, 6, 9, 11) else 31)
        for d in range(1, days + 1):
            keys.append(f"{m:02d}-{d:02d}")
    keys.append("02-29")
    keys.sort()
    assert len(keys) == 366
    return keys


def main():
    rng = random.Random(SEED)
    levels = []
    for ch in range(6):
        for slot in range(15):
            idx = ch * 15 + slot
            lv = make_level(ch, idx, rng, "")
            levels.append(lv)
            print(f"camp {idx+1:3d}: ch{ch} {len(lv['rows'])}x{len(lv['rows'][0])} par={lv['par']}")
    daily = []
    for i, key in enumerate(daily_date_keys()):
        drng = random.Random(f"20270101-{key}")
        r, c = (5, 5) if i % 2 == 0 else (5, 6)
        par = drng.randint(4, 7)
        rows, init, sol, target = gen_puzzle(r, c, par, drng)
        daily.append({
            "key": key,
            "rows": rows,
            "init": init,
            "solution": sol,
            "target": target,
            "par": par,
            "budget": par + 8,
        })
        if (i + 1) % 60 == 0:
            print(f"daily {i+1}/366")
    data = {
        "meta": {
            "title": "Compile Errors: Slipped Rows",
            "book": 12,
            "version": "1.0",
            "seed": SEED,
            "mechanics": "cyclic row rotation to match column totals",
        },
        "chapters": CHAPTERS,
        "notes": NOTES,
        "levels": levels,
        "daily": daily,
    }
    out = ROOT / "data" / "levels.json"
    out.write_text(json.dumps(data, separators=(",", ":")), encoding="utf-8")
    print("wrote", out, out.stat().st_size, "bytes;", len(levels), "campaign;", len(daily), "daily")


if __name__ == "__main__":
    main()
