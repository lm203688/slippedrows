#!/usr/bin/env python3
"""Independent verifier for Compile Errors: Slipped Rows.

Does not import gen_levels.py. Recomputes every rotation vector by brute force
and checks the stored solution is unique, par is exact, and the opening grid is
not already balanced.
"""
import itertools
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = json.loads((ROOT / "data" / "levels.json").read_text(encoding="utf-8"))


def rotated(row, k):
    n = len(row)
    k %= n
    return row[k:] + row[:k]


def sums_for(rows, offs):
    n = len(rows[0])
    return tuple(sum(rotated(row, k)[j] for row, k in zip(rows, offs)) for j in range(n))


def verify_puzzle(p, label, want_rows=None, want_cols=None):
    rows = p["rows"]
    r = len(rows)
    c = len(rows[0])
    if want_rows is not None and (r, c) != (want_rows, want_cols):
        raise AssertionError(f"{label}: shape {r}x{c}")
    if any(len(row) != c for row in rows):
        raise AssertionError(f"{label}: ragged rows")
    if any(len(set(row)) != c for row in rows):
        raise AssertionError(f"{label}: repeated value in a row")
    if any((not isinstance(v, int)) or v < 1 for row in rows for v in row):
        raise AssertionError(f"{label}: non-positive or non-integer cell")
    target = tuple(p["target"])
    if len(target) != c:
        raise AssertionError(f"{label}: target length")
    if sum(target) != sum(sum(row) for row in rows):
        raise AssertionError(f"{label}: total mismatch")
    sol = tuple(p["solution"])
    init = tuple(p["init"])
    if len(sol) != r or len(init) != r:
        raise AssertionError(f"{label}: offset length")
    if any(k < 0 or k >= c for k in sol + init):
        raise AssertionError(f"{label}: offset range")
    if sol == init:
        raise AssertionError(f"{label}: opening equals solution")
    if sums_for(rows, init) == target:
        raise AssertionError(f"{label}: opening already balanced")
    if sums_for(rows, sol) != target:
        raise AssertionError(f"{label}: stored solution does not balance")
    par = sum((sol[i] - init[i]) % c for i in range(r))
    if p["par"] != par:
        raise AssertionError(f"{label}: par {p['par']} != {par}")
    if p["budget"] != par + 8:
        raise AssertionError(f"{label}: budget")
    hits = 0
    for offs in itertools.product(range(c), repeat=r):
        if sums_for(rows, offs) == target:
            hits += 1
            if offs != sol:
                raise AssertionError(f"{label}: second solution {offs} != {sol}")
            if hits > 1:
                raise AssertionError(f"{label}: duplicate enumeration")
    if hits != 1:
        raise AssertionError(f"{label}: solutions {hits}")
    return par, (r, c)


def main():
    levels = DATA["levels"]
    daily = DATA["daily"]
    chapters = DATA["chapters"]
    notes = DATA["notes"]
    assert len(levels) == 90 and len(daily) == 366 and len(chapters) == 6 and len(notes) == 8
    assert [lv["id"] for lv in levels] == list(range(90))
    assert [lv["chapter"] for lv in levels] == [i // 15 for i in range(90)]
    pars = Counter()
    shapes = Counter()
    for lv in levels:
        i = lv["id"]
        ch = chapters[lv["chapter"]]
        par, shape = verify_puzzle(lv, f"camp {i}", ch["rows"], ch["cols"])
        pars[par] += 1
        shapes[f"{shape[0]}x{shape[1]}"] += 1
    for lv in daily:
        verify_puzzle(lv, f"daily {lv['key']}")
        if len(lv["rows"]) != 5 or len(lv["rows"][0]) not in (5, 6):
            raise AssertionError("daily shape")
    keys = [d["key"] for d in daily]
    assert len(set(keys)) == 366
    assert "02-29" in keys and "01-01" in keys and "12-31" in keys
    for m in range(1, 13):
        for d in range(1, 32):
            k = f"{m:02d}-{d:02d}"
            if k in keys:
                continue
    assert all(len(d["rows"][0]) in (5, 6) for d in daily)
    print("VERIFY PASS:", len(levels), "campaign +", len(daily), "daily, all unique by exhaustive enumeration")
    print("pars:", dict(sorted(pars.items())))
    print("shapes:", dict(shapes))
    print("daily shapes:", dict(Counter(len(d["rows"][0]) for d in daily)))


if __name__ == "__main__":
    main()
