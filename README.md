# LaporWarga

**AI-Based App: Pengelolaan Pengaduan Warga dan Lingkungan Perumahan.**

## LaporWarga (UI + Logic)

Semua halaman dan logic Flutter. Backend, AI, dan foto asli **belum** tersambung: datanya tiruan di memori.

## Menjalankan (Flutter 3.35 atau lebih baru)

```bash
flutter create . --platforms=android --project-name laporwarga
flutter pub get
flutter run
```

`flutter create` hanya menambahkan folder Android yang belum ada.

Akun demo (kata sandi `demo123`): `warga@demo.id` dan `admin@demo.id`.

Data kembali ke awal setiap aplikasi ditutup penuh.

## Halaman

- Umum: Splash, Login, Daftar, Profil, Informasi Privasi
- Warga: Beranda, Daftar Laporan, Buat/Edit Draft, Periksa Laporan (Review AI), Terkirim, Detail + Timeline
- Pengurus: Ringkasan, Antrean, Tindak Lanjut, Riwayat

## Struktur

```text
lib/core       tema, widget, animasi
lib/data       model, kontrak repository/service, versi tiruan
lib/state      controller dan AppDependencies
lib/features   halaman
```

## Menyambungkan Backend Nanti

Buat implementasi baru, lalu ganti di `lib/state/app_scope.dart`.

| Kontrak | Versi tiruan | Penggantinya |
|---|---|---|
| AuthRepository | MockAuthRepository | Supabase Auth + tabel profiles |
| ReportRepository | MockReportRepository | Postgres, Storage, RLS |
| AiService | MockAiService | Edge Function analyze-report (Gemini) |
| PhotoService | DemoPhotoService | image_picker + kompresi |

## Sisa Pekerjaan

- [ ] `SupabaseAuthRepository`, termasuk memulihkan sesi saat app dibuka
- [ ] `SupabaseReportRepository`, tabel, trigger timeline, kode laporan dibuat server
- [ ] RLS dan bucket privat, lalu uji akses lintas community
- [ ] Pagination di server (sekarang hanya dibatasi di tampilan)
- [ ] Foto asli: kamera/galeri, kompresi, upload, progress, signed URL
- [ ] Edge Function AI: validasi JSON, rate limit, analisis foto
- [ ] Simpan preferensi (latar bergerak, notifikasi)
- [ ] Bahasa Indonesia untuk dialog bawaan (`flutter_localizations`)
- [ ] Ikon aplikasi, nama paket, signing, build APK
- [ ] Uji di HP asli (`flutter run --profile`), uji T-01 s.d. T-12

Catatan: aturan akses di versi tiruan hanya contoh. Keamanan sebenarnya harus ditegakkan RLS.

## Font

Fraunces (judul) dan Plus Jakarta Sans (isi), lisensi

## Backend Things

1. Install package
Add @supabase/server to your backend.
Details:
npm install @supabase/server
On Edge Functions you can import it directly, no install needed.
Code:
File: Code
```
npm install @supabase/server
```

2. Set environment variables
Copy these into your environment so your handler can verify users and use supabase-js.
Details:
.env
SUPABASE_URL=https://fhwyxxgbfafjagigdvhg.supabase.co
SUPABASE_PUBLISHABLE_KEY=sb_publishable_WXPhVmzr7zDrneanoeU5XQ_kyf_0ArZ

3. Install the Supabase Server skill (optional)
Give AI coding tools instructions for building APIs with @supabase/server.
Code:
File: Code
```
npx skills add supabase/server
```
laporwarga123
