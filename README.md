# Compile Errors: Slipped Rows

Book 12 of Compile Errors: Volume II. A calm column-sum rotation puzzle for iPhone and iPad, built with Godot 4.8.

## What it is

Each form is a grid of positive whole numbers. Tap a row to rotate it one place left, wrapping the first figure to the right end. The row total never changes, but the column sums do. The form is square when every live column sum equals the heavier printed footer beneath the table. Every stored form has exactly one rotation vector that works, proven by exhaustive enumeration.

- 90 campaign forms across six chapters of 15, from 3 x 4 proofs to a 6 x 6 final imprint.
- 366 seeded daily slips, one per calendar date of the leap-year cycle including 29 February.
- 8 Press Notes, all reachable through campaign progress.
- Par is the sum of the left rotations in the unique answer, so it is the minimum number of left turns; budget is par plus eight.
- Every row tap rotates that row left and costs one turn. UNDO lifts the last turn; RESTART returns the opening slip.
- Seal at par for CLEAN IMPRESSION, within four extra turns for STEADY IMPRESSION, otherwise LATE IMPRESSION.
- HINT outlines the first row whose rotation differs from the unique answer and reports how many left turns it still needs; it never moves the form.
- Offline, English only, no ads, no accounts, no in-app purchases.

## Project layout

- `scripts/engine.gd` - pure rules: rotations, displayed rows, current sums, gaps, answer matching, hints and ratings.
- `scripts/main.gd` - custom-drawn Godot UI, save file, audio synthesis and navigation.
- `scripts/capture_shots.gd` - deterministic pointer-driven screenshot capture.
- `data/levels.json` - 90 campaign forms, 366 daily slips, 8 notes, 6 chapters.
- `tools/gen_levels.py` - deterministic generator with exhaustive rotation-vector uniqueness gate.
- `tools/verify_levels.py` - independent brute-force checker that does not import the generator.
- `tools/make_icon.py` - 1024x1024 RGB opaque icon renderer.
- `tools/make_store_shots.py` - 8 iPhone and 6 iPad App Store frames.
- `tools/make_web_shots.py` - 12 JPEG gallery images for GitHub Pages.
- `tools/make_contact_sheet.py` - contact sheet of the 14 standard captures.
- `tools/check_pages.py` - pages, assets, ASCII guard, uniqueness and export-preset validation.

## Reproduce

```powershell
$PY='C:\Users\xing\AppData\Local\Doubao\User Data\sandbox_runtime\bases\443d029cf52a32ab98529bf54f395ce1\python\python.exe'
& $PY tools/gen_levels.py
& $PY tools/verify_levels.py
& $PY tools/make_icon.py
& $PY tools/make_store_shots.py
& $PY tools/make_web_shots.py
& $PY tools/make_contact_sheet.py
& $PY tools/check_pages.py
```

Godot checks:

```powershell
godot --headless --path . --script tests/test_rules.gd
godot --headless --path . --quit-after 20000 --script tests/smoke_ui.gd
```

Screenshot capture uses `XZ_SHOT_DIR` and `XZ_SHOT_TAG`, at 360x640, 360x780 and 480x640.

## Shipping identity

- App Store name: Compile Errors: Slipped Rows (28 characters)
- Bundle ID: com.lixing.compileerrorsslippedrows
- SKU: slippedrows-ios-001
- Price: USD 2.99
- Primary category: Games / Puzzle
- Pages: https://lm203688.github.io/slippedrows/
- Privacy: https://lm203688.github.io/slippedrows/privacy.html
- Support: https://lm203688.github.io/slippedrows/support.html
- Save file: user://slipped_rows_save.json
- Supply: all territories except China mainland

App Apple ID and submission state are recorded in RELEASE_STATUS.md once assigned.