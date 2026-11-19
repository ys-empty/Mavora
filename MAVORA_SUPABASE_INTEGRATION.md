# Integrasi Supabase Mavora — Auth dan Data Marketplace

Dokumen ini menjelaskan integrasi awal untuk project Flutter Mavora dan project Supabase `Mavora-Dev`.

## Yang sudah dihubungkan

- Inisialisasi `supabase_flutter` saat aplikasi dimulai.
- Konfigurasi URL project dan publishable key melalui `lib/core/mavora_supabase.dart`.
- Registrasi mahasiswa melalui Supabase Auth.
- Login menggunakan NIM; aplikasi membentuk email `NIM@student.umrah.ac.id` untuk Supabase Auth.
- Pengiriman metadata `nim` dan `nama` yang dibutuhkan trigger `handle_new_auth_user()`.
- Pembacaan status mahasiswa dari `public.mahasiswa` setelah login.
- Akun hanya dapat masuk ke halaman utama jika status mahasiswa `aktif`.
- Pemulihan password melalui tautan email Supabase dan callback deep link Android.
- Penyimpanan sesi oleh `supabase_flutter` dan pemeriksaan sesi saat splash.
- Logout mengakhiri sesi Supabase.
- Android deep link `mavora://auth-callback` untuk callback verifikasi email.

## Konfigurasi Supabase Dashboard yang harus dilakukan

### 1. Daftarkan redirect URL Android

Buka **Authentication → URL Configuration → Redirect URLs**, lalu tambahkan:

```text
mavora://auth-callback
```

URI yang sama sudah dipasang pada Android Manifest dan digunakan oleh aplikasi. Ini bukan perubahan database.

### 2. Pastikan Email Provider aktif

Buka **Authentication → Providers → Email**. Mavora menggunakan email kampus dengan format:

```text
NIM@student.umrah.ac.id
```

Contoh: NIM `2501020109` menjadi `2501020109@student.umrah.ac.id`.

Untuk alur verifikasi, aktifkan konfirmasi email agar status mahasiswa tidak langsung dianggap aktif sebelum email dikonfirmasi. Trigger database yang sudah ada akan mengubah status mahasiswa ketika email terverifikasi.

### 3. Pemulihan password memakai tautan email bawaan

Mavora menggunakan `resetPasswordForEmail()` dan tautan reset password standar Supabase. Template email tetap memakai tautan bawaan **Reset password** yang mengarah ke `{{ .ConfirmationURL }}`. Aplikasi mengirim `redirectTo: mavora://auth-callback`; setelah Supabase memvalidasi link, `supabase_flutter` mengirim `AuthChangeEvent.passwordRecovery` dan aplikasi membuka formulir password baru.

**SMTP wajib diperhatikan sebelum menguji registrasi mahasiswa:** pada hosted Supabase, SMTP bawaan hanya mengirim email Auth ke alamat anggota organisasi Supabase dan memiliki batas pengiriman rendah (2 email per jam untuk seluruh project). Karena pengguna MAVORA memakai alamat `NIM@student.umrah.ac.id`, konfigurasi SMTP khusus atau Send Email Hook diperlukan agar email konfirmasi dan reset dapat dikirim ke alamat mahasiswa biasa. Jangan mengundang mahasiswa ke organisasi Supabase hanya untuk melewati pembatasan ini. Lihat [panduan resmi custom SMTP Supabase](https://supabase.com/docs/guides/auth/auth-smtp) dan [batas pengiriman email](https://supabase.com/docs/guides/auth/rate-limits).

Jangan mengganti tautan pada template menjadi OTP `{{ .Token }}` untuk versi alur ini.

## Menjalankan aplikasi

Pastikan Flutter/Dart terpasang, lalu dari folder project jalankan:

```bash
flutter pub get
flutter doctor
flutter run
```

Konfigurasi default saat ini menunjuk ke project Mavora-Dev menggunakan **publishable key**. Untuk mengganti konfigurasi tanpa mengubah source code, gunakan compile-time defines:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_YOUR_KEY
```

Untuk APK release:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_YOUR_KEY
```

Gunakan hanya publishable key pada aplikasi Android. Jangan pernah memasukkan `service_role` atau secret key ke APK, source code publik, atau repository.

## Alur registrasi yang diharapkan

1. Mahasiswa mengisi nama, NIM 10 digit, email kampus, dan password.
2. Aplikasi memvalidasi bahwa email sama dengan `NIM@student.umrah.ac.id`.
3. Aplikasi mendaftarkan akun melalui Supabase Auth dan mengirim metadata `nim` serta `nama`.
4. Trigger `on_auth_user_created_mavora` membuat baris pada `public.mahasiswa` dan `public.profil_pengguna`.
5. Mahasiswa membuka email dan mengonfirmasi alamat email.
6. Trigger `on_auth_email_confirmed_mavora` mengubah status mahasiswa menjadi `aktif`.
7. Mahasiswa masuk menggunakan NIM dan password.

Jika email confirmation diaktifkan, registrasi biasanya belum menghasilkan sesi aktif sampai tautan konfirmasi dibuka. Aplikasi menunggu verifikasi dan mendukung callback Android.

## Status integrasi fitur marketplace

Status database terbaru, hasil pemeriksaan Flutter dari komputer pengembang, dan fitur yang belum memiliki UI dicatat pada `MAVORA_SUPABASE_INTEGRATION_STATUS.md`.

Source sekarang memuat integrasi layanan Supabase untuk profil mahasiswa, profil toko, kategori, katalog, produk milik sendiri, gambar produk, favorit, chat teks, notifikasi, laporan produk, penilaian aplikasi, rating penjual, statistik sosial, dan penghitung kunjungan produk. Rincian perubahan serta batas fitur yang belum memiliki layar ada pada `MAVORA_SUPABASE_INTEGRATION_STATUS.md`.

Perubahan hak akses, penyelarasan constraint email, dan trigger/RPC database disiapkan sebagai migration:

```text
supabase/migrations/20261119000100_mavora_client_permissions_and_student_email.sql
```

Migration tersebut sudah dijalankan oleh pemilik project dan diverifikasi langsung pada database Mavora-Dev. File tetap disertakan sebagai catatan perubahan source. Jangan menjalankannya ulang secara manual tanpa meninjau kondisi database terlebih dahulu. Kebijakan RLS tetap dipertahankan; grant hanya diberikan pada kolom yang diperlukan aplikasi.


## Alur lupa password (tautan reset)

1. Pengguna memasukkan email kampus pada halaman Lupa Password.
2. Aplikasi memanggil `resetPasswordForEmail(email, redirectTo: 'mavora://auth-callback')`.
3. Pengguna membuka email reset password bawaan Supabase dan menekan tautannya.
4. Android membuka MAVORA melalui custom scheme `mavora://auth-callback`.
5. Supabase Flutter memproses callback dan mengirim `AuthChangeEvent.passwordRecovery`.
6. MAVORA menampilkan formulir password baru.
7. Setelah `updateUser(UserAttributes(password: ...))` berhasil, aplikasi mengakhiri sesi recovery dan meminta pengguna login kembali.

Tidak diperlukan input OTP enam digit untuk alur ini. Tautan recovery hanya dapat digunakan selama masa berlaku token yang ditetapkan Supabase.
