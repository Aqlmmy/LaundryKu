# LaundryKu

Aplikasi UAS Pemrograman Mobile untuk pemesanan dan monitoring laundry.

## Status proyek
Milestone 01 — fondasi Flutter, tema, routing GetX, splash screen, dan halaman login UI sementara.

## Teknologi
- Flutter & Dart
- GetX
- Google Fonts (Poppins)
- Intl

Firebase Authentication, Cloud Firestore, SQLite, dan Firebase Cloud Messaging akan ditambahkan pada milestone berikutnya.

## Menjalankan project
Pastikan Flutter SDK dan Android SDK sudah terpasang.

```bash
flutter doctor -v
flutter pub get
flutter analyze
flutter run
```

Untuk memilih perangkat:
```bash
flutter devices
flutter run -d <device_id>
```

## Struktur utama
```text
lib/
├── main.dart
├── app/
│   ├── bindings/
│   ├── constants/
│   ├── routes/
│   └── theme/
├── modules/
│   └── auth/views/
├── data/
│   ├── models/
│   └── services/
└── shared/
    ├── helpers/
    ├── utils/
    └── widgets/
```

## Catatan
Folder platform `android/` dan `ios/` dibuat oleh Flutter di komputer pengembang melalui `flutter create` atau dapat dibuat ulang dengan `flutter create .` setelah project diekstrak.
