# Release Status - Compile Errors: Slipped Rows

## Current state

- Book 12 of Compile Errors: Volume II
- Version: 1.0
- Bundle: com.lixing.compileerrorsslippedrows (registered in App Store Connect as resource GQ4V834KKT)
- SKU: slippedrows-ios-001
- App Apple ID: 6854080825 (ASC record created via web; name Compile Errors: Slipped Rows, primary locale en-US, bundle com.lixing.compileerrorsslippedrows, SKU slippedrows-ios-001)
- GitHub repo: https://github.com/lm203688/slippedrows (seed e6046bb72eb4c7936b371b7819930d3d76c317aa; main fc421800040aecd75cd1608894e0804471d5ef9b, 41 files)
- Pages: https://lm203688.github.io/slippedrows/ , /privacy.html and /support.html all verified HTTP 200 after Pages build 52719451021 succeeded
- CI: remote slippedrows-ci run 52719457484 completed success
- iOS archive pipeline: lm203688/followdeck-ios workflow slippedrows-ios-archive.yml added at workflow commit a48f487e1bde265eaaa3d17a94d3c69408171880; Xcode 27 preflight run 52720292606 success with upload=false (Godot 4.8 export, signing profile, archive, Export IPA and Verify IPA all passed; upload step skipped by design)
- App Store page after release: pending; share https://apps.apple.com/app/id6854080825
- ASC metadata complete and read back: subtitle 26, promo 144, keywords 81, description 1647, review notes 3865 chars ASCII; categories GAMES / GAMES_PUZZLE / GAMES_BOARD; age rating FOUR_PLUS (4+); copyright 2026 Xing Li; USD 2.99 price schedule; 14 screenshots (8 iPhone + 6 iPad) all COMPLETE; App Privacy Data Not Collected; availability 174 countries/regions with China mainland excluded.
- Review recording: review-lab x11-demo run 52727739562 success; silent 720x1280 98.4 s trimmed from real desktop capture (head/tail black removed, MD5 0699afac21fd471c3c45526f2ddf7a1a); includes PRESS STOPPED at turns 11/budget 11, undo recovery, clean solves of forms 1, 2, 8 and daily slip, index, notes, manual, settings; uploaded as ASC attachment b7c59df1-a92d-4af4-aa2a-3e3b158057d0, assetDeliveryState COMPLETE; notes now include section 9 Review recording.
- Build 1: uploaded and VALID via slippedrows-ios-archive.yml run 52734183885 (success after xcode-27 runner queue retries); ASC build id 2c2dd18f-3d48-4843-9fe5-6f1123ae59ad, version 1, minOsVersion 16.0, usesNonExemptEncryption false; bound to version 1.0.
- Submission: reviewSubmission b0af12cd-2f64-40bb-86f6-d6be0acc85cc, item YjBhZjEyY2QtMmY2NC00MGJiLTg2ZjYtZDZiZTBhY2M4NWNjfDZ8ODk5MzI4MDYy; submitted 2026-12-30T10:54:41.548Z; submission and version both WAITING_FOR_REVIEW (appStoreState and appVersionState).

## Next gates

1. Monitor read-only until review outcome. On READY_FOR_SALE share https://apps.apple.com/app/id6854080825 and create the Windows local backup under C:\Users\xing\Desktop\应用\游戏\iOS游戏备份\SlippedRows (zip plus extracted project, excluding .git, .godot, build caches and all keys/tokens/credentials, updating the backup manifest and checksum JSON), and calibrate the postmortem with real ASC data only.
2. On rejection read the review detail/messages read-only, fix only after root cause is known, and never modify the in-review binary or metadata while WAITING_FOR_REVIEW.

## Constraints

- English only across UI, comments, metadata and pages.
- Zero cost, offline, no ads, no in-app purchases, no accounts.
- Xcode 27 / iOS 27 SDK for new builds; Godot 4.8; iOS 16.0 deployment target.
- Never edit an in-review binary or metadata while WAITING_FOR_REVIEW.
- Every new build is GAMES category only; do not touch utility or calculator apps.
