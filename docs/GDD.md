# Compile Errors: Slipped Rows - Game Design Document

## 1. Position

Book 12 of Compile Errors: Volume II. A calm, deterministic column-sum rotation puzzle for iPhone and iPad. Premium at USD 2.99, English only, fully offline, no ads, no in-app purchases, no accounts. Supply excludes China mainland. Bundle `com.lixing.compileerrorsslippedrows`, SKU `slippedrows-ios-001`, minimum iOS 16.0, portrait only, Godot 4.8 with Xcode 27 / iOS 27 SDK release builds.

The player is a proofreader in a small composing room after dark. Every form is a grid of positive whole numbers whose rows have slipped left out of their columns. Tapping a row rotates it one place to the left, wrapping its first figure to the right end. The form is square when every column sum equals the heavier printed footer beneath the table. Every stored form has exactly one rotation vector that squares it.

## 2. Core rules

- A form is an R x C grid of positive integers, R in {3,4,5,6}, C in {4,5,6}.
- Row i has a stored cyclic rotation offset o_i in Z_C. Displayed cell (i, j) is row[(j + o_i) mod C], which is the row rotated left by o_i.
- Tapping row i performs o_i <- (o_i + 1) mod C and costs one turn. A full cycle is C taps and returns the row to the same arrangement.
- Row sums are invariant. Column sums change with the offsets. The form is square when for every column j, sum_i displayed(i, j) equals the printed footer target T_j.
- Every stored form has a unique solution vector s = (s_0, ..., s_{R-1}) proven by exhaustive enumeration of all C^R rotation vectors.
- `par` is the minimum number of left turns from the opening offsets: sum_i ((s_i - init_i) mod C).
- `budget = par + 8`.
- CLEAN IMPRESSION: sealed with turns <= par.
- STEADY IMPRESSION: sealed with turns <= par + 4.
- LATE IMPRESSION: sealed elsewhere inside the budget.
- If turns reach the budget before the form is square, the form enters PRESS STOPPED and accepts UNDO or RESTART. A tap that squares the form on the last available turn still seals it.
- UNDO applies o_i <- (o_i - 1 + C) mod C to the most recent row and lowers the turn count by one. RESTART restores the opening offsets and resets turns to zero.
- HINT finds the first row whose current offset differs from s, outlines it with an amber dot, and reports how many more left turns it needs; it never changes the form and costs no turn.
- The sealed overlay blocks the board and offers NEXT, AGAIN and INDEX. Replaying a sealed form can improve its stored rating.
- Hints are diagnostic only: they name a row and a count, never the full remaining vector.

## 3. Why the core verb is new

Books 01-11 used seven-segment stroke toggles, date zero padding, odd-coin search, token repair, rotor cipher, petri diffusion, mirror paths, skyscrapers, tents and trees, Shikaku and missing-zero subset sums. Slipped Rows introduces a group-action family: each move is a cyclic left rotation of an entire row, and the stopping condition is a vector of column marginal sums. No cell is filled, no path is drawn and no subset is selected. The solver reasons about moving mass between adjacent columns around a cycle, using the invariance of row totals and the column deficits together. It is a new manipulation family for the series and a distinct mental model from Book 11's magnitude toggle.

## 4. Content structure

Six chapters, 15 forms each, 90 campaign forms total.

| Chapter | Name | Shape | Generated par | Forms |
| --- | --- | --- | --- | --- |
| I | The Proof Table | 3 x 4 | 1-4 | 1-15 |
| II | The Galley Rack | 4 x 4 | 3-5 | 16-30 |
| III | The Form Case | 4 x 5 | 3-6 | 31-45 |
| IV | The Press Floor | 5 x 5 | 4-7 | 46-60 |
| V | The Night Edition | 5 x 6 | 5-8 | 61-75 |
| VI | The Final Imprint | 6 x 6 | 6-10 | 76-90 |

Chapter tags: FIRST SLIPS, SHIFTED LINES, FIVE COLUMNS, WIDE FORM, SIX COLUMNS, THE LAST FORM.

Eight Press Notes are original short essays about the composing room and are unlocked by play:

| Note | Title | Unlock |
| --- | --- | --- |
| I | The Slip Line | seal form 1 |
| II | The Footer Column | seal form 16 |
| III | The Four Steps | seal form 31 |
| IV | The Invariant Row | seal form 46 |
| V | The Second Witness | seal form 61 |
| VI | The Longer Form | seal form 76 |
| VII | The Night Edition | seal form 75 |
| VIII | The Final Imprint | seal form 90 |

All eight are reachable inside the campaign. Forms without a note id carry an empty note field.

## 5. Data and generation

Data file `data/levels.json`, pure ASCII, indent 2. Top-level keys: `meta`, `chapters`, `notes`, `levels`, `daily`.

- Meta: title Compile Errors: Slipped Rows, book 12, version 1.0, seed 20270101.
- Each campaign form: `id`, `chapter`, `slot`, `name`, `rows`, `init`, `solution`, `target`, `par`, `budget`, `note`.
- Each daily slip: `key` as MM-DD, `rows`, `init`, `solution`, `target`, `par`, `budget`, `note`. All 366 leap-year dates including 02-29 are present, 183 at 5 x 5 and 183 at 5 x 6.
- Generator `tools/gen_levels.py`: for each form, a random positive grid and a random opening offset vector are drawn; a random target offset vector is chosen so par falls in the chapter band, with form 1 pinned to par 1 (row 3 needs one left turn) and form 2 pinned to par 2 for a gentle opening. All C^R offset vectors are enumerated to accept only grids whose target column sums are reached by exactly one vector. Every row has distinct positive entries and every target is the true sum of the solved grid.
- Daily slips alternate 5 x 5 and 5 x 6 shapes and use the same exhaustive uniqueness gate under the same deterministic seed stream.
- Independent verifier `tools/verify_levels.py` does not import the generator. It re-enumerates every one of the C^R rotation vectors for every form, checks row uniqueness and positivity, row-sum invariance, target equality at the stored solution, uniqueness of the solution, par equal to the minimal forward-turn sum, budget equal to par plus 8, chapter shapes, 15 forms per chapter, and full 366-date coverage.

Verified result on final data: `VERIFY PASS: 90 campaign + 366 daily, all unique by exhaustive enumeration`.

- Campaign par histogram: {1:1, 2:3, 3:18, 4:12, 5:16, 6:16, 7:14, 8:5, 9:2, 10:3}.
- Shapes: 15 each of 3x4, 4x4, 4x5, 5x5, 5x6 and 6x6.
- Daily shapes: 183 at 5x5 and 183 at 5x6.

## 6. Architecture

- `scripts/engine.gd`: pure static rules API. `row_count`, `col_count`, `rotations`, `solution_offsets`, `normalize_offsets`, `rotate_row`, `unrotate_row`, `cell_value`, `displayed_row`, `current_sums`, `target_sums`, `gap_sums`, `is_solved`, `matches_solution`, `hint_index`, `hint_steps`, `rating_for`, `rating_rank`, `first_unsolved`, `first_unsolved_in_chapter`, `count_solved`, `count_seen_notes`, `level_by_id`.
- `scripts/main.gd`: custom-drawn Godot 2D UI. Screens: coach, title, manual, form index, game (campaign or daily), Press Notes index, note detail, settings. Handles pointer hit testing with per-row rects, undo history, rating persistence, chapter tabs, daily slip, settings, save and erase confirmation, and runtime synthesized tones.
- `scenes/Main.tscn`: single root scene bound to `scripts/main.gd`, uid `u1slippedrows0main0`.
- `scripts/capture_shots.gd`: deterministic pointer-driven capture of 14 screens at three resolutions, with an internal pointer sanity check (tap row 0 once, UNDO via button, solve form 8 by pointer). Daily capture pins `today_override = 2026-01-06` for one image and restores 2026-12-30; no gameplay logic depends on the override.
- `tests/test_rules.gd`: exhaustive rules test over all 456 forms, comparing every offset vector against the pure engine, plus rating boundaries, hint behavior, undo/unrotate, save-state and rating-ranking checks. Result: `RULES PASS checks=36799 fails=0`.
- `tests/smoke_ui.gd`: full interface test by synthetic pointer events: title, first-run coach, pointer rotation, hint, undo, restart, PRESS STOPPED exhaustion and recovery, all 90 forms sealed at par using only pointer events, form index, notes, note detail, manual, daily slip, settings, erase confirmation, control size and viewport bounds, and pairwise non-overlap of every pair of buttons on each screen. Result: `SMOKE PASS 2859 checks, 0 fails`.

## 7. Interface and visual language

The visual language is deliberately different from Book 11's deep green ledger and from Book 10's walnut workshop: a deep navy composing room with brass accents and warm cream proof paper.

- Room: deep navy (`BG #091823`, `BG2 #102635`, panels `#123041`, highlights `#1b4257`, lines `#2d586d`), amber and brass accents (`AMBER #e7a23c`, `AMBER_HI #ffd78a`, `BRASS #b27a3c`).
- Paper: warm cream form card (`PAPER #f2e8d2`, highlight `#fbf4e2`, dark footer `#d4c19b`, border `#a99a7c`), dark ink figures (`INK #132431`, soft `#36536a`).
- A rotated row prints its wrapped figure in red ink (`RED_INK #983127`) and carries a small rotation tick at the left edge, so row state never relies on colour alone.
- Footer: LIVE SUMS sits directly above PRINTED FOOTER in a darker band. Matching live sums are dark ink; mismatched live sums are red and underlined, while the printed target stays dark. The message line names the first mismatched column and its shortfall or overshoot.
- Title screen shows a brass-framed form emblem with a highlighted slipped row, counters `FORMS %d / 90` and `NOTES %d / 8`, and buttons BEGIN THE EDITION, DAILY SLIP, FORM INDEX, PRESS NOTES, HOW TO PLAY, SETTINGS.
- All drawing is custom Godot canvas code. No third-party images. Fonts are open-source Lato (Black, Bold, Regular, Semibold) and ShareTechMono, copied from the shared project font set with OFL-Lato.txt.

## 8. Accessibility and touch

- Every interactive `_button` call site in `scripts/main.gd` with a literal Rect2 is audited by the quality gate: 23 buttons, 0 below 44, range 46.0-50.0 logical px on the 360-wide base canvas. The UI smoke test additionally checks every registered button on every screen for width and height at least 44, viewport containment, and pairwise non-overlap.
- Semantic contrast ratios from `godot_quality_gate.py`: INK/PAPER_HI 14.45:1, INK_SOFT/PAPER_HI 7.36:1, RED_INK/PAPER_HI 6.83:1, TEXT/BG 15.42:1, MUTED/BG 9.91:1, DIM/BG 6.41:1. All exceed 4.5:1.
- State is encoded by text, shape and position as well as colour: red wrapped figure plus rotation tick, red underlined mismatched live sums versus dark matching sums, an explicit shortfall or overshoot message, an amber outline plus dot for HINT, and the red proof seal on completion.
- Layout reflows at 360x640, 360x780 and 480x640 with no control outside the viewport and no overlapping buttons in the UI smoke test. All 42 captures were visually inspected.
- Sound is optional and synthesized at runtime; SETTINGS can turn it off.
- First-run coach appears automatically on first launch. It shows the rule in one short sentence (`Tap a row to rotate it left. Make every column sum equal the printed footer.`) with a worked two-row example, and one button OPEN THE FIRST FORM that opens form 1. On form 1, ROW 3 is the only row out of place and a single tap on it seals the form at par.

## 9. Save data and privacy

Single local JSON at `user://slipped_rows_save.json`. Top-level `progress` with `solved`, `ratings`, `daily`, `seen`, `settings.sound`, `current`, and `coach_seen`. Erase requires a second confirming tap within a short window. No network, no analytics, no third-party SDK, no account, no ads, no in-app purchase. App Store privacy label: Data Not Collected.

## 10. Fictional framing

All chapters, forms, figures, Press Notes and rules are original puzzle fiction. The composing-room setting is a fictional backdrop. No real print shop, newspaper, publisher, company, person, event or document is represented, and nothing in the game is a record of real typesetting work.

## 11. Quality gates (Y8-derived) and verification

`godot_quality_gate.py` was run on the project after all captures and frames were produced. Final results:

| Gate | Result | Evidence |
| --- | --- | --- |
| Q1 first frame | PASS | standard 360x640 luma 57.6, wide 480x640 luma 50.2, black ratio 0.000 |
| Q2 tap targets | PASS | 23 button call sites, 0 below 44, range 46.0-50.0 on base canvas |
| Q3 contrast screen | PASS | no semantic text/background pair below 4.5:1 |
| Q4 asset uniqueness | PASS | 14/14 store frames, 14/14 captures in each of three sizes, 12/12 web shots hash-unique |
| Q5 guidance | PASS | auto first-run coach plus manual; first meaningful move is one row tap after opening form 1 |
| Q6 rescue tools | PASS | unlimited UNDO and HINT; RESTART also present |
| Q8 hooks | PASS | FORMS x / 90 and NOTES x / 8 counters, Daily Slip, Press Notes |
| Q9 store frames | PASS after manual review | 8 iPhone and 6 iPad frames; iphone-01 and ipad-01 are live gameplay/HUD captures, not title posters |
| Q10 cleanliness | PASS | zero TODO/placeholder and zero non-ASCII in runtime, pages and docs |

Summary from the tool: `SUMMARY fails=0 warns=0`.

Screenshot and frame production: 14 captures at each of 360x640, 360x780 and 480x640 (42 captures). Every capture run ends `CAPTURE DONE <tag> pointer_ok=true`. The 14 App Store frames are composed at 1320x2868 for iPhone 6.9-inch and 2064x2752 for iPad 13-inch. Web gallery has 12 JPEG images at 360x640. Icon is 1024x1024 RGB opaque: deep navy ground, brass rounded frame, cream paper card with three rows of four figures, the second row highlighted in amber with its wrapped last figure in red, and printed footer 86 151 217 195.

Visual review caught and fixed two issues before finalization: the title emblem's bottom row was crossed by the footer rule (row baselines, rule and footer baselines were repositioned inside the paper card); and the first draft of the web equation showed the row in raw order rather than its opening display order (corrected to 45 74 91 26 -> 74 91 26 45, so 45 is the figure that wraps on the first tap).

## 12. Postmortem and Book 13 gates

### Verified strengths

- Deterministic generator and independent exhaustive verifier agree on all 456 forms: every form has exactly one rotation vector, par equals the minimum left-turn count, and budget equals par plus eight.
- The rule is explainable in one sentence and the first form is a one-tap proof: only one row is out of place and a single tap seals it at par.
- The verb is mechanically distinct from every earlier book: group rotation of whole rows against column marginal sums, not cell placement, subset selection or path tracing.
- Visual identity deliberately departs from Book 11: deep navy composing room and amber/brass accents instead of deep green and brass-bookkeeping, with the same warm paper readability for numbers.
- Book 11 postmortem gates were carried into this project: capture pins its date override explicitly and restores it; UI smoke now asserts pairwise non-overlap for every pair of buttons on every screen; transient messages are cleared on entering manual, index and settings; all 42 captures were inspected visually.
- Tests are quantitative and repeatable: 36,799 rules assertions and 2,859 UI checks, including pointer-only sealing of all 90 forms at par and 42 visual captures.

### Gaps and risks found during development

- The title emblem was clipped by its own footer rule; pure logic tests cannot see this. The visual review of all 14 captures at three sizes caught it after the first capture pass. Book 13 gate: keep the full three-size visual pass as a release blocker, and inspect any decorative emblem with oversized glyphs at the same three sizes.
- Web copy initially described the opening row in raw order instead of displayed order. The screenshot and the engine disagree with prose unless prose is derived from displayed_row. Book 13 gate: when a web page states a concrete puzzle state, compute the displayed sequence from the same engine function or verify it against a screenshot.
- The capture script uses internal helpers from main.gd to set up mid-game states and a fixed date override for the daily frame. This is deterministic and capture-only, but it couples capture to implementation details. Book 13 gate: keep every override explicit, restore it, and keep the pointer sanity check in every capture run.
- Difficulty distribution is front-loaded with gentle par values (chapter I 1-4, three forms at par 2) and reaches par 10 only in the final chapter. Without real player data it is unknown whether early forms are too easy or whether 6x6 forms take too long on a phone. Treat difficulty pacing as a hypothesis.
- Premium conversion depends heavily on the first three store frames and the icon. Current frames are clear and show live gameplay first, but no App Store impressions or conversion data exists yet. Do not claim ASO effectiveness until calibrated.
- No real user data exists yet because version 1.0 has not been released at the time of writing. Nothing in this document fabricates retention, conversion or rating numbers.

### Book 13 iteration checklist and acceptance gates

1. Choose a puzzle family and core verb not used in Books 01-12 and not a reskin of row rotation or subset-sum zero toggling; document the distinct verb in GDD section 3 before building UI.
2. Build deterministic data with a stored solution; write an independent verifier that does not import the generator; require 100 percent unique-solution agreement and print par and shape histograms for every chapter.
3. Rules test must exceed 30,000 assertions and cover failure path, recovery path, boundary ratings and inverse operations for the new cost model.
4. UI smoke test must solve every campaign form by pointer events, verify every button is at least 44 logical px and inside the viewport, and assert pairwise non-overlap for every pair of buttons on every screen; clear transient messages on screen entry and assert that.
5. Capture at 360x640, 360x780 and 480x640 after pinning every date or random dependency; inspect all 42 captures visually; compose 8 iPhone and 6 iPad frames with real gameplay as the first frame on both device classes.
6. Derive every concrete puzzle example printed in web pages, metadata or docs from engine.displayed_row or a test fixture, not from memory or raw data.
7. Run `godot_quality_gate.py` with zero FAIL and zero WARN before any archive; record all gate results in GDD and release notes.
8. Review notes must stay under 4,000 characters and answer all Guideline 2.1 topics; attach a COMPLETE demonstration recording before submission.
9. Respect the published-binary freeze: never edit an in-review binary or metadata while WAITING_FOR_REVIEW. If App Store Connect App creation is blocked by a stale web login, keep the project release-ready and resume at the web-only steps instead of rewriting shipped assets.
10. After release, calibrate the postmortem with real App Store Connect data only: impressions, product page views, conversion rate, downloads, active devices and retention, sessions per device, crashes, ratings and reviews, refunds. Mark each conclusion as verified fact or remaining hypothesis.

### Real-data calibration ledger (pending release)

| Source | Metric | Status | How it will be used |
| --- | --- | --- | --- |
| App Store Connect Analytics | Impressions, product page views, conversion rate | Pending; app not submitted | Judge whether first frames and icon attract taps |
| App Store Connect Analytics | First-time downloads, redownloads | Pending | Baseline demand for premium price point |
| App Store Connect Analytics | Active devices, sessions, crashes | Pending | Verify offline stability and session length |
| App Store Connect | Ratings and reviews | Pending | Identify rule clarity complaints and difficulty spikes |
| App Store Connect | Refunds / sales reports | Pending | Check price sensitivity |
| Local test logs | Rules 36,799 checks, UI 2,859 checks, 456/456 unique forms | Verified local fact | Regression baseline for Book 13 |

## 13. Cross-platform quality audit

The Y8-derived quality gates were applied to this project from the start rather than after submission. Final audit: zero FAIL and zero WARN. Q9 was manually confirmed with iphone-01 (form 8 midway with live sums, printed footer, wrapped red figures and UNDO/RESTART/HINT controls) and ipad-01 (form 16 midway with four rows and live sums). Title, coach, manual, notes and settings frames appear later in the sequences. No waiver is required.