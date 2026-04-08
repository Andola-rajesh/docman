# DocMan

DocMan is an Android-first Flutter application for storing and retrieving personal home documents fully offline.

## Implemented scope

- Offline encrypted metadata storage with Hive CE
- Local image capture and gallery import with crop flow
- Multi-page document records with custom categories
- Local search, filters, dashboard, and document viewer
- PIN lock with optional biometric unlock
- Local zip export and restore

## Local setup

This repo was scaffolded manually because the current environment did not include the Flutter SDK. To run it locally:

1. Install Flutter stable and Android Studio / Android SDK.
2. From the repo root, run `flutter pub get`.
3. If platform folders need regeneration, run `flutter create . --platforms=android`.
4. Run `flutter run`.

## Notes

- The app uses app-private storage for images and encrypted Hive boxes for metadata.
- Backup export creates a zip with JSON manifests plus original image files.
- Reminder notifications, OCR, PDF generation, and cloud sync are intentionally out of scope for v1.

