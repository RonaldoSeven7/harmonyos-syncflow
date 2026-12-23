# Changelog

All notable changes to `harmonyos-syncflow` are documented here.

## [0.1.0-alpha] - 2026-12-23 (P3-A Engineering & Build Verification)
- Removed unmounted `entry/src/main/ets/views/MessageView.ets` which imported missing `../services/RecordService`.
- Refactored `models/User.ets`, `services/UserPreferenceService.ets`, `services/AuthService.ets`, `pages/Auth.ets`, and `views/MineView.ets` to an explicit **no-password local demo mode** (`mode: 'demo'`), eliminating all plaintext password storage/comparison and mock auth tokens.
- Added `PermissionUtil.init(this.context)` in `EntryAbility.onCreate()` and fixed 9 strict ArkTS typing errors (`string` -> `Permissions`) in `utils/PermissionUtil.ets`.
- Replaced personal brand placeholder strings with neutral `SyncFlow` demo labels and bumped `AppScope/app.json5` `versionName` to `0.1.0-alpha` (`bundleName: com.example.syncflow`).
- Verified real `hvigorw assembleHap` (debug) build: **BUILD SUCCESSFUL** (0 errors, 24 API 19 deprecation warnings; signing skipped due to no signing profile).
- `LICENSE` intentionally withheld pending author confirmation.
