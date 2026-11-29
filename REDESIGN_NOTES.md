# PassKeeper — Redesign & Modernization Notes

This file summarizes what changed in the redesign, why, and what still needs a
manual check on a device. Database schema, data formats, encryption format
(`iv:cipher`, AES with a SHA-256 key) and the Excel import format are **unchanged**.

## 1. Design system (`lib/core/theme`, `lib/core/widgets`)

| File | Purpose |
|---|---|
| `app_colors.dart` | Raw palette, derived from the original brand indigo `#2D2D82` and cyan `#41CFD7`, plus semantic and avatar colours |
| `app_tokens.dart` | Spacing (4pt grid), radii, durations/curves, breakpoints |
| `app_palette.dart` | `ThemeExtension` for success/warning/danger, text emphasis, card shadow, brand gradient (`context.palette`) |
| `app_text_styles.dart` | Typography scale using the platform font, so it works offline |
| `app_themes.dart` | Light and dark `ThemeData` with every Material component themed |
| `app_icons.dart` | One consistent icon language (Iconsax **linear**, with bold only for selected states) |

Reusable components: `AppButton` (primary/tonal/outline/ghost/danger + loading),
`AppCard`, `SectionHeader`/`CountBadge`, `showAppConfirmDialog`/`showAppInfoDialog`/
`showAppProgressDialog`, `AppSnackbar`, `showAppBottomSheet`/`SheetHeader`,
`showOptionPicker` (selection sheet), `AppSearchField`, `ServiceAvatar`/`IconBadge`,
`CopyIconButton`, `AppLoadingView`/`AppErrorView`, `BuildEmptyWidget` (with action),
`ResponsiveCenter`, `FormScreenScaffold`, `BrandMark`.

## 2. Screens

* **Navigation:** a new home shell with **Vault / Generator / Settings** tabs. Phones get a bottom bar, wide screens (≥ 840 dp) a navigation rail. Back on a secondary tab returns to the Vault; on the Vault it asks before exiting (as before).
* **Vault:** inline search; a **Vault health** dashboard (security score, number of accounts, categories, weak and reused passwords; tap Weak or Reused to filter); category chips with counts, still swipeable left/right; service cards with avatars. A service with one account shows it inline; a service with several is collapsible with the reorder action. Accounts have reveal/copy quick actions, an overflow menu, swipe to edit/delete (kept), and long-press to copy the password. A **Lock now** button is added. Long-pressing the wordmark still opens the Secret Vault.
* **Account details:** a bottom sheet where every field can be copied, the password can be revealed with a strength meter, and Edit/Delete are in the footer.
* **Account form:** sectioned (Service, Credentials, Recovery & contact (collapsible), Notes, Custom fields) with a sticky Save button and saving state. A newly created category is selected automatically; the category filtered on the home screen is preselected.
* **Generator** (new tab, and also used inside the form): live preview, 4-segment strength meter, length slider, character-class switches.
* **Auth (splash, onboarding, sign in, sign up, lock):** one shared branded layout, autofill hints, keyboard submit actions, localized errors.
* **Settings:** profile header, grouped cards, picker sheets instead of dropdowns, a Danger zone section.
* **Manage categories, Reorder, Change password, Delete account, Create decoy, Secret Vault, About:** all rebuilt on the design system.

## 3. Bugs fixed

1. **Secret Vault items could no longer be read after changing the master password.** They were not re-encrypted. Accounts, secret items and the new password hash are now written in **one database transaction**.
2. **Creating a decoy wiped the real session's encryption key.** The seeder re-initialized, then cleared, the shared `EncryptionService`. It now uses its own encrypter.
3. **Decoy sessions saved new accounts and categories under the real user id.** They now use the open vault (`SessionManager.currentVaultUserId`). `verifyMasterPassword` also checks against the open vault.
4. **Auto-lock** did not run after creating a decoy (its state check missed `AuthMirrorSuccess`), and it could miss the timeout when Android suspended timers. The elapsed time is now also checked on resume.
5. **Excel export headers** had the Notes and Custom fields columns swapped. The data columns were already correct, so old backups still import.
6. **Home screen:** the search controller and the chip `GlobalKey` were rebuilt on every build, which lost the category selection. Search also dropped the active category filter.
7. Deleting a category/account and **reloading the list ran concurrently**, so the list could show stale data. The reload now waits for the delete.
8. `Account` equality ignored `customFields`, so edits to custom fields alone could fail to refresh.
9. **Secret Vault:** a wrong PIN showed no error (the PIN screen was rebuilt during loading); the list flickered on every save; data loaded from inside `build`; "Update PIN" left the user stuck on the PIN screen.
10. Removed custom-field controllers were leaked. The change-password and delete-account screens recreated their controllers on rebuild.
11. Hard-coded English strings (biometrics dialog, vault menu, copy toast, auth errors) are now localized (EN + AR).

## 4. Behaviour changes you should know about

* **Auto-lock now *locks* (lock screen) instead of *logging out*.** This matches the README ("automatically locks the vault"). The session and biometric unlock are kept, exactly as after a cold start. To restore the old behaviour, call `authCubit.logout()` in `app_lifecycle_observer.dart`.
* **Copied passwords are cleared from the clipboard after 30 s**, but only if the clipboard still holds the copied value.
* **The password generator** now guarantees at least one character of every selected class.
* **Fonts:** `google_fonts` was removed. Release builds have no INTERNET permission, so Poppins never loaded there anyway. The app uses the platform font. To use a brand font, bundle it and set `AppTextStyles.fontFamily`.

## 5. Dependencies

* Removed (unused or replaced): `google_fonts`, `animated_text_kit`, `permission_handler`.
* Moved to `dev_dependencies`: `change_app_package_name` (a CLI tool).
* Pinned: `pinput: ^5.0.1` (was unconstrained).
* Added (dev only): `sqflite_common_ffi` for database tests.
* **Android build toolchain:** Flutter 3.47 refuses to build with the old versions, so these were bumped: Gradle 8.12 → **8.14.3**, Android Gradle Plugin 8.7.3 → **8.11.1**, Kotlin 2.1.0 → **2.2.20**. Java/JVM target 11 → **17** (`kotlin { compilerOptions }` replaces `kotlinOptions`, which Kotlin 2.2 rejects). This stays on AGP 8.x on purpose. Flutter warns that AGP 9 / Kotlin 2.3.20 will be required later.
* No runtime package versions were upgraded. Major upgrades (`local_auth` 3, `share_plus` 10+, `file_picker` 10) change their APIs and should be done separately.

## 6. Quality checks

* `flutter analyze`: **0 issues** (was 75).
* `flutter test`: **42 tests** in `test/unit`, `test/integration` (real SQLite through FFI: sign-up/login, insights, search with category filter, cascade delete, decoy isolation, lock/unlock, master-password change re-encrypting secret items) and `test/widget` (components, vault interactions, every auth/generator screen in EN/AR × light/dark, small-phone overflow, tab shell/rail).

* `flutter build apk --debug`: **builds successfully**.

## 7. Not verified on a device

No Android emulator or phone was available, so the APK has not been run. Please check manually: the biometric prompt, the share sheet and file picker for Excel export/import, secure-storage persistence, haptics, and the real auto-lock timing.
