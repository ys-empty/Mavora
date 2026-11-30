# Hasil Audit Database Mavora-Dev

**Tanggal pemeriksaan:** 30 November 2026  
**Mode:** read-only  
**Cakupan:** schema `public`, schema internal terkait fungsi, Storage, publikasi Realtime, dan katalog PostgreSQL.

> Dokumen ini merangkum hasil pemeriksaan langsung. Pemeriksaan katalog dan `EXPLAIN` membuktikan objek/query dapat ditemukan dan diparse, tetapi tidak membuktikan seluruh alur aplikasi atau semua skenario otorisasi berjalan benar. Tidak ada perubahan database yang dilakukan selama audit.

## Ringkasan struktur

| Komponen | Hasil |
|---|---:|
| Tabel basis pada `public` | 16 |
| Kolom pada 16 tabel basis | 120 |
| Kolom wajib diisi (`NOT NULL`) | 100 |
| Kolom boleh kosong | 20 |
| Tabel dengan RLS aktif | 16 dari 16 |
| Tabel dengan `FORCE ROW LEVEL SECURITY` | 0 |
| Policy RLS pada `public` | 41 |
| Foreign key | 24 |
| Constraint keseluruhan | 86 |
| View biasa | 2 |

Dari 86 constraint: 36 `CHECK`, 24 `FOREIGN KEY`, 16 `PRIMARY KEY`, dan 10 `UNIQUE`. Semua constraint yang diperiksa berstatus validated.

Dua view (`view_katalog_produk` dan `view_profil_penjual`) telah diperiksa menggunakan `security_invoker = true`.

## Keamanan baris (RLS)

Seluruh 16 tabel mengaktifkan RLS. Tidak ada tabel yang RLS-nya disabled; tidak ada tabel yang menggunakan `FORCE ROW LEVEL SECURITY`. Semua 41 policy `public` yang terinventarisasi menggunakan mode `PERMISSIVE`.

Tabel `pengikut` tidak memiliki policy RLS. Pemeriksaan hak akses menunjukkan `anon` dan `authenticated` tidak memiliki `SELECT` langsung; `service_role` memilikinya. Statistik sosial tersedia melalui fungsi agregat terkontrol. Jangan menambahkan atau mengubah policy tanpa terlebih dahulu meninjau pola akses fungsi dan fitur follow/unfollow.

## Fungsi berhak istimewa

Ditemukan 19 fungsi `SECURITY DEFINER`: 15 pada `public` dan 4 pada `private`.

- Tidak ada yang dapat dieksekusi oleh `anon` menurut pemeriksaan privilege.
- 9 fungsi dapat dieksekusi oleh `authenticated`.
- Semua memiliki konfigurasi `search_path` eksplisit: 18 menggunakan `search_path` kosong dan satu (`public.rls_auto_enable()`) menggunakan `pg_catalog`.
- Helper `private.mahasiswa_aktif(uuid)` memiliki hak `EXECUTE` bagi `authenticated` dan dipakai oleh beberapa policy RLS. Jangan mencabut haknya secara langsung sebelum mengganti dependensi policy secara terencana.

Dua temuan untuk tindak lanjut, bukan perubahan yang sudah diterapkan:

1. Fungsi `mavora_create_product` hanya memvalidasi harga lebih besar dari nol, sedangkan constraint tabel `produk` menetapkan harga minimum 1.000. Selaraskan validasi dan pesan error fungsi dengan aturan tabel.
2. `public.rls_auto_enable()` menangkap `WHEN OTHERS` dan hanya menulis log. Tinjau apakah kegagalan aktivasi RLS perlu menghentikan proses DDL agar tidak luput dari perhatian.

## Trigger dan event trigger

Ditemukan 30 trigger tabel: 17 pada `public`, 2 pada `auth`, dan 11 pada `storage`. Selain itu terdapat 7 event trigger. Seluruh 37 pemicu berstatus aktif pada saat pemeriksaan.

Trigger aplikasi antara lain menangani aktivasi akun, sinkronisasi profil, penyaringan kata terlarang, pesan baru, ringkasan percakapan, stok, dan notifikasi. Status aktif bukan bukti semua fungsi pemicu telah diuji secara fungsional.

## Indeks

Ditemukan 48 indeks pada schema `public`:

- 30 pernah tercatat dipindai.
- 18 memiliki `idx_scan = 0` sejak statistik direset pada `2026-11-13 21:18:31.602932+00`.

Dari 18 indeks tanpa pemindaian, 3 adalah primary key, 5 unique non-primary, dan 10 non-unique. Tidak ada indeks yang direkomendasikan untuk dihapus hanya berdasarkan statistik ini. Tinjau kebutuhan query, foreign key, constraint, dan rencana eksekusi sebelum mengubah indeks.

## Storage dan Realtime

| Komponen | Hasil |
|---|---|
| Bucket | `mavora-public` |
| Akses bucket | Public |
| Batas ukuran file | 5.242.880 byte (5 MiB) |
| MIME type yang diizinkan | JPEG, PNG, WebP |
| Versioning | Disabled |
| Policy Storage | 3: INSERT, UPDATE, DELETE |
| Role policy | `authenticated` |
| Mode policy | Semua `PERMISSIVE` |

Bucket public memungkinkan file diunduh melalui URL publik. Jangan menaruh berkas privat atau sensitif di bucket tersebut. Tiga policy Storage membatasi operasi tulis berdasarkan akun aktif dan kepemilikan path/produk.

Tabel yang terdaftar pada publikasi `supabase_realtime`: `percakapan`, `pesan`, dan `notifikasi`.

## Data referensi dan aktivitas

- `kategori`: 13 baris.
- `kata_terlarang`: 108 baris.
- `mahasiswa`: 0 baris pada saat pemeriksaan.
- Query `011_ringkasan_aktivitas_mahasiswa.sql` berhasil dijalankan tetapi mengembalikan hasil kosong karena tabel `mahasiswa` masih kosong.
- Tabel aktivitas/transaksional seperti produk, toko, favorit, percakapan, pesan, notifikasi, laporan, dan riwayat stok juga belum berisi data; `kategori` dan `kata_terlarang` sudah memiliki data seperti ditunjukkan di atas.

Jumlah pada kolom statistik seperti `n_live_tup` adalah estimasi PostgreSQL, bukan hitungan pasti. Query audit yang menggunakan `COUNT(*)` memberikan hitungan aktual pada saat query dijalankan.

## Serah terima untuk frontend

Folder ini hanya menambahkan dokumentasi dan query audit. Tidak ada file Flutter, konfigurasi UI, migration, fungsi database, policy RLS, trigger, atau data yang diubah.

Frontend dapat melanjutkan pengembangan terhadap integrasi yang sudah ada di repository. Fitur UI seperti checkout/pesanan, riwayat transaksi, ulasan transaksi, follow/unfollow, dan panel moderator tetap perlu ditangani sebagai pekerjaan frontend/backend lanjutan sesuai kebutuhan produk; keberadaan tabel atau fungsi saja tidak berarti alur UI sudah selesai.

## Status

**Audit query dan inventaris selesai; rekomendasi belum diterapkan.** Setiap perubahan berikutnya harus dibuat sebagai migration/perubahan backend terpisah, ditinjau, diuji, dan didokumentasikan.
