# Audit Database Mavora — Saved SQL Queries

Folder ini berisi 25 query audit read-only untuk project Supabase **Mavora-Dev**. File disimpan sebagai SQL biasa agar setiap query dapat dibaca, ditinjau, dan dijalankan secara terpisah.

## Cara menggunakan

1. Buka Supabase Dashboard untuk project Mavora-Dev.
2. Buka SQL Editor.
3. Pilih satu file query dari folder `queries/`.
4. Baca komentar dan cakupan query, lalu jalankan satu per satu.
5. Simpan atau ekspor hasil pemeriksaan hanya untuk pihak yang memang berwenang.

Semua file dalam folder ini merupakan pemeriksaan `SELECT`/CTE `SELECT` terhadap data atau katalog PostgreSQL. File-file ini bukan migration dan tidak dimaksudkan untuk dijalankan dari aplikasi Flutter.

## Kelompok query

- `001`–`013`: pemeriksaan data aplikasi dan ringkasan aktivitas.
- `014`–`020`: publikasi Realtime, hak akses, constraint, view, Storage, indeks, dan trigger.
- `021`–`025`: fungsi `SECURITY DEFINER`, RLS, inventaris tabel, validasi database, dan struktur kolom.

## Catatan keamanan

- Read-only tidak berarti hasilnya bebas dibagikan. Beberapa query menampilkan NIM, nama, email, nomor WhatsApp, alamat, koordinat toko, isi pesan, notifikasi, metadata Storage, atau definisi fungsi.
- Jangan commit hasil data pribadi, token, password, `service_role` key, atau secret project ke repository.
- Jalankan query dengan role audit yang sesuai. Hasil dari koneksi berhak tinggi tidak membuktikan bahwa akses `anon` atau `authenticated` pada aplikasi sama.
- Jangan menghapus indeks hanya karena `idx_scan = 0`; statistik berlaku sejak waktu reset yang dicatat PostgreSQL.
- Jangan gunakan folder ini sebagai migration. Perubahan schema, fungsi, trigger, RLS, atau grant harus melalui review terpisah.

## Hasil pemeriksaan

Ringkasan hasil validasi database per 30 November 2026 tersedia pada [`AUDIT_RESULTS_2026-11-30.md`](AUDIT_RESULTS_2026-11-30.md).
