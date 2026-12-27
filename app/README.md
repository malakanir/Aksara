# Aksara Jawa (aplikasi Flutter)

Kode sumber aplikasi web/Flutter untuk [Aksara Jawa](https://aksarajawa.malakanir.my.id/).
Lihat [README utama](../README.md) untuk gambaran fitur dan catatan ortografi.

## Struktur

- `lib/aksara_converter.dart` — konverter Latin ↔ Aksara Jawa (Dart murni, tanpa Flutter).
- `lib/main.dart` — antarmuka konverter, tema lontar, dan keyboard aksara.
- `test/` — tes konverter dan widget.
- `web/` — metadata, manifest PWA, ikon, dan halaman pemuatan.
- `assets/fonts/` — Noto Sans Javanese beserta lisensi OFL 1.1.

## Perintah

```bash
flutter pub get
flutter test
flutter analyze --no-fatal-infos   # info deprecated_member_use dari Flutter 3.50 masih ditoleransi
flutter build web --release --base-href /
```

Untuk pengembangan lokal: `flutter run -d chrome`.
