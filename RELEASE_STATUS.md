# Release Status - Compile Errors: Slipped Rows

## Current state

- Book 12 of Compile Errors: Volume II
- Version: 1.0
- Bundle: com.lixing.compileerrorsslippedrows (planned; not yet registered in App Store Connect)
- SKU: slippedrows-ios-001
- App Apple ID: not assigned; App Store Connect App record not yet created
- GitHub repo: planned https://github.com/lm203688/slippedrows (not yet pushed)
- Pages: planned https://lm203688.github.io/slippedrows/ , /privacy.html and /support.html (static pages validated locally; not yet deployed)
- CI: workflow `.github/workflows/ci.yml` written and locally mirrored; remote slippedrows-ci pending first push
- Public App Store page (after release): pending

## Completed locally

- Rules engine and deterministic data: 90 campaign forms + 366 daily slips, all with exactly one rotation vector by exhaustive enumeration.
- Independent verifier without generator import passes all 456 forms; campaign pars {1:1,2:3,3:18,4:12,5:16,6:16,7:14,8:5,9:2,10:3}; shapes 15 each of 3x4, 4x4, 4x5, 5x5, 5x6, 6x6; daily 183 at 5x5 and 183 at 5x6.
- Custom Godot UI: title, first-run coach, manual, form index, game, Press Notes, note detail, settings and daily slip; synthesized runtime tones.
- Rules test: 36,799 checks, 0 fails.
- UI smoke test: 2,859 checks, 0 fails, including pointer-only sealing of all 90 forms at par, all controls >=44 logical px and inside the viewport, and pairwise non-overlap of every button pair on every screen.
- 14 captures at each of 360x640, 360x780 and 480x640 (42 total) with pointer sanity pass; 8 iPhone and 6 iPad App Store frames; 1024x1024 RGB icon; 12 web gallery images; docs contact sheet.
- Static Pages index, privacy and support pages written with ASCII guard and validated locally.
- godot_quality_gate.py: zero FAIL and zero WARN after frame generation; Q9 confirmed with live gameplay first frames on both device classes.
- Review notes draft written under 4,000 characters; review recording pending.

## Next gates

1. Create the public GitHub repository lm203688/slippedrows, push main, enable GitHub Pages from the repository root, and wait for slippedrows-ci and Pages runs to succeed.
2. Verify Pages URLs return HTTP 200: https://lm203688.github.io/slippedrows/ , /privacy.html and /support.html .
3. Register bundle id com.lixing.compileerrorsslippedrows and create the App Store Connect App record: name Compile Errors: Slipped Rows, primary locale en-US, SKU slippedrows-ios-001, full access. Note: on 2026-12-30 the built-in browser ASC session was expired and API POST /v1/apps returned 403, so this step remains web-login gated; do not retry blindly without a fresh login.
4. Fill ASC metadata, categories, age rating, review notes, 14 screenshots, USD 2.99, App Privacy (Data Not Collected) and Availability (all territories except China mainland) using the standard release skill and read back.
5. Archive with Xcode 27 / iOS 27 SDK (Godot 4.8 export, build 1), upload, wait for build 1 VALID, bind build to version 1.0, and attach a COMPLETE review recording before submission.
6. Submit version 1.0 for review, verify WAITING_FOR_REVIEW with submittedDate, then monitor read-only. On READY_FOR_SALE share https://apps.apple.com/app/id<assigned>, create the Windows local backup under the standard Desktop iOS game backup directory (SlippedRows subfolder; zip plus extracted project, excluding .git, .godot, build caches and all keys/tokens/credentials, updating the backup manifest and checksum JSON), and calibrate the postmortem with real ASC data only.

## Constraints

- English only across UI, comments, metadata and pages.
- Zero cost, offline, no ads, no in-app purchases, no accounts.
- Xcode 27 / iOS 27 SDK for new builds; Godot 4.8; iOS 16.0 deployment target.
- Never edit an in-review binary or metadata while WAITING_FOR_REVIEW.
- Every new build is GAMES category only; do not touch utility or calculator apps.