# Catatan Skripsi (Flutter, offline, SQLite)

## Cara menjalankan
1. `flutter create --org com.skripsi --project-name skripsi_app skripsi_app_tmp`
2. Salin folder `lib/` dan `pubspec.yaml` dari ZIP ini ke `skripsi_app_tmp/` (timpa yang ada).
3. `cd skripsi_app_tmp && flutter pub get && flutter analyze`
4. Jalankan di HP/emulator: `flutter run`
5. Build APK: `flutter build apk --release`
   Hasil: `build/app/outputs/flutter-apk/app-release.apk`

Gunakan Flutter stable terbaru (dropdown memakai `initialValue`).
Android `minSdkVersion` 21+ (default Flutter sudah cukup).

## Struktur
lib/
  core/        constants, database (SQLite helper), utils, theme
  features/
    chapters/ research_data/ research_images/
      domain/        entities, repositories (abstract)
      data/          models (fromMap/toMap), datasources (SQL), repositories_impl
      presentation/  pages
    home/        usecase GetDashboardStats + HomePage
  injection.dart app.dart main.dart
