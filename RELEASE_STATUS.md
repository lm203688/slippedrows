# Release Status - Compile Errors: Slipped Rows

## Current state

- Book 12 of Compile Errors: Volume II
- Version: 1.0
- Bundle: com.lixing.compileerrorsslippedrows (registered in App Store Connect as resource GQ4V834KKT)
- SKU: slippedrows-ios-001
- App Apple ID: not assigned; App Store Connect App record not yet created (web login required; API POST /v1/apps returns 403)
- GitHub repo: https://github.com/lm203688/slippedrows (seed e6046bb72eb4c7936b371b7819930d3d76c317aa; main fc421800040aecd75cd1608894e0804471d5ef9b, 41 files)
- Pages: https://lm203688.github.io/slippedrows/ , /privacy.html and /support.html all verified HTTP 200 after Pages build 52719451021 succeeded
- CI: remote slippedrows-ci run 52719457484 completed success
- iOS archive pipeline: lm203688/followdeck-ios workflow slippedrows-ios-archive.yml added at workflow commit a48f487e1bde265eaaa3d17a94d3c69408171880; Xcode 27 preflight run 52720292606 success with upload=false (Godot 4.8 export, signing profile, archive, Export IPA and Verify IPA all passed; upload step skipped by design)
- App Store page after release: pending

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

1. Refresh App Store Connect web login in the user's browser, then create the App record: name Compile Errors: Slipped Rows, primary locale en-US, SKU slippedrows-ios-001, bundle com.lixing.compileerrorsslippedrows, full access. The built-in browser still lands on /login?authResult=FAILED and API POST /v1/apps is 403.
2. Fill ASC metadata, categories, age rating, review notes, 14 screenshots, USD 2.99, App Privacy (Data Not Collected) and Availability (all territories except China mainland) using the standard release skill and read back.
3. After the App record exists, dispatch slippedrows-ios-archive.yml in lm203688/followdeck-ios with upload=true and build=1; wait for build 1 VALID, bind build to version 1.0, and attach a COMPLETE review recording before submission.
4. Submit version 1.0 for review, verify WAITING_FOR_REVIEW with submittedDate, then monitor read-only. On READY_FOR_SALE share https://apps.apple.com/app/id<assigned>, create the Windows local backup under the standard Desktop iOS game backup directory (SlippedRows subfolder; zip plus extracted project, excluding .git, .godot, build caches and all keys/tokens/credentials, updating the backup manifest and checksum JSON), and calibrate the postmortem with real ASC data only.

## Constraints

- English only across UI, comments, metadata and pages.
- Zero cost, offline, no ads, no in-app purchases, no accounts.
- Xcode 27 / iOS 27 SDK for new builds; Godot 4.8; iOS 16.0 deployment target.
- Never edit an in-review binary or metadata while WAITING_FOR_REVIEW.
- Every new build is GAMES category only; do not touch utility or calculator apps.
