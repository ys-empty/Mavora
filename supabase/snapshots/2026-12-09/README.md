# Mavora-Dev — Snapshot Database Live (9 Desember 2026)

Paket ini disusun dari pemeriksaan katalog PostgreSQL pada project Supabase **Mavora-Dev** (`wyafsalvhoxjaxdrvpbi`) tanggal 9 Desember 2026. Ini adalah snapshot struktur aplikasi yang sedang aktif, bukan salinan dari branch GitHub lama.

## Isi paket

- `sql/00_schema_tables_constraints.sql` — 13 tabel public, komentar tabel/kolom, seluruh constraint dan indeks.
- `sql/01_functions.sql` — 18 fungsi aplikasi pada schema `public` dan `private` beserta komentar dan izin eksekusi.
- `sql/02_views.sql` — dua view beserta opsi `security_invoker`.
- `sql/03_rls_policies_grants.sql` — RLS, 27 policy public, 3 policy Storage, dan izin role authenticated.
- `sql/04_triggers.sql` — trigger tabel public dan trigger custom pada `auth.users`, serta event trigger `ensure_rls`.
- `sql/05_reference_data.sql` — data referensi kategori dan kamus kata terlarang yang diambil dari database saat ekspor.
- `sql/06_storage_realtime_config.sql` — konfigurasi bucket `mavora-public` dan keanggotaan tabel pada publikasi Realtime.
- `metadata/kondisi_project.md` — ringkasan konfigurasi Storage, Realtime, extensions, migrasi, jumlah data, dan batas cakupan.
- `metadata/extensions.md` — inventaris extension beserta versi dan schema pemasangannya.

## Penting: batas cakupan

Paket ini menyimpan struktur schema aplikasi serta data referensi yang aman untuk disimpan sebagai source control. Paket ini **bukan physical/full backup PostgreSQL** dan tidak menyertakan:

- tabel internal yang dikelola Supabase seperti `auth.users`, `storage.objects`, `storage.buckets` beserta metadata internal lain;
- hash password, token, secret, API key, kredensial SMTP, dan konfigurasi Auth provider;
- data akun mahasiswa, profil, toko, produk, pesan/chat, notifikasi, histori stok, atau file biner Storage;
- role Supabase bawaan, konfigurasi project, publikasi Realtime dan extension internal secara otomatis.

Alasan data akun dan operasional tidak disertakan: menghindari penyebaran NIM/email, konten chat, dan metadata pengguna ke GitHub. Metadata konfigurasi Storage dan Realtime dicatat di `metadata/kondisi_project.md`.

## Urutan pemulihan struktur

Jalankan sebagai role database administrator pada project Supabase baru yang sudah memiliki schema bawaan Supabase (`auth`, `storage`, `extensions`) dan role `anon`, `authenticated`, `service_role`.

1. `sql/00_schema_tables_constraints.sql`
2. `sql/01_functions.sql`
3. `sql/02_views.sql`
4. `sql/03_rls_policies_grants.sql`
5. `sql/04_triggers.sql`
6. `sql/05_reference_data.sql`
7. `sql/06_storage_realtime_config.sql`

File-file tersebut adalah snapshot untuk dibaca, direview, dan dipakai sebagai dasar rekonstruksi. Jangan jalankan langsung di project produksi Mavora-Dev yang sudah memiliki objek-objek ini, karena perintah CREATE/ALTER dapat berbenturan dengan objek yang sudah ada.

Untuk backup fisik/logis resmi yang juga mencakup seluruh data operasional, gunakan `supabase db dump --remote` melalui Supabase CLI dengan akses database yang sah, lalu simpan dump data terpisah secara terenkripsi. Jangan commit dump berisi data personal atau secret ke repository publik.

## Status verifikasi

- Tabel public: 13; semuanya mengaktifkan RLS.
- Kolom tabel public: 99.
- View: 2.
- Constraint public: 70.
- Policy public: 24; policy Storage: 3.
- Fungsi custom public/private: 18.
- Trigger tabel public/auth: 15.
- Event trigger custom: `ensure_rls`.
- Data referensi: 13 kategori dan 108 kata terlarang; seluruh 108 tindakan saat ini `tolak`.
- Migrasi tercatat di Supabase: 27, versi terbaru `20261209150301`.

Jumlah di atas adalah hitungan pada waktu snapshot dan dapat berubah setelah database diperbarui.
