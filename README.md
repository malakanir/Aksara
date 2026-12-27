# Aksara Jawa

Konverter Latin ↔ Aksara Jawa yang berjalan di web (Flutter), dengan keyboard aksara dan pilihan aksara murda.

**Coba langsung:** [aksarajawa.malakanir.my.id](https://aksarajawa.malakanir.my.id/)

## Fitur

- **Latin → Aksara Jawa** dan **Aksara Jawa → Latin** secara langsung saat mengetik.
- **Aksara murda** untuk huruf kapital di awal kata (`N`, `K`, `T`, `S`, `P`, `Ny`, `G`, `B`).
- **Keyboard aksara** bawaan: 20 aksara nglegena dan 11 sandhangan/sign.
- Tombol **contoh teks**, **Salin** ke clipboard, dan hitungan karakter.
- Tema terang/gelap mengikuti preferensi perangkat, dengan palet kertas lontar.
- Font **Noto Sans Javanese** dibundel sehingga aksara tampil sama di semua perangkat.

## Pengembangan

```bash
cd app
flutter pub get
flutter test
flutter analyze --no-fatal-infos
flutter run -d chrome
```

Build web untuk domain utama:

```bash
cd app
flutter build web --release --base-href /
```

Commit ke branch `master` otomatis menjalankan tes, build, dan deploy ke GitHub Pages lewat
[`.github/workflows/pages.yml`](.github/workflows/pages.yml).

## Catatan ortografi

Beberapa hal ini adalah keputusan desain konverter, bukan bug:

- `e` biasa dipetakan ke **pepet** (ꦼ), sedangkan `é` dan `è` ke **taling** (ꦺ). Arah sebaliknya
  menuliskan taling sebagai `é`. Contoh: `sega` → ꦱꦼꦒ, `séga` → ꦱꦺꦒ.
- Vokal setelah vokal memakai aksara pembawa `ha` (ꦲ). Contoh: `sinau` → ꦱꦶꦤꦲꦸ, yang terbaca
  balik sebagai `sinahu`.
- Huruf asing disederhanakan: `f → p`, `v → w`, `z → j`, `q → k`, `x → s`.
- Aksara murda hanya tersedia untuk delapan huruf di atas; huruf kapital lain tetap memakai
  aksara nglegena.
- Cluster `r`/`y` setelah konsonan memakai cakra (ꦿ) dan pengkal (ꦾ), termasuk gabungan
  `krya` (ꦏꦿꦾ) dan `krsna` (ꦏꦿ꧀ꦱ꧀ꦤ).
- Angka, tanda baca, dan baris baru diteruskan apa adanya.

## Lisensi

- Kode sumber aplikasi: [MIT License](LICENSE) © 2026 malakanir.
- Font Noto Sans Javanese: SIL Open Font License 1.1
  (lihat [`app/assets/fonts/OFL-NotoSansJavanese.txt`](app/assets/fonts/OFL-NotoSansJavanese.txt)).
