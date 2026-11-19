# Status Integrasi Supabase Mavora

Dokumen ini mencatat kondisi source Flutter dan project Supabase setelah perubahan integrasi demo.

## Kondisi database Supabase

Migration `20261119000100_mavora_client_permissions_and_student_email.sql` **sudah dijalankan oleh pemilik project dan diverifikasi pada database**. Pemeriksaan menunjukkan:

- Constraint email `mahasiswa` memakai format `NIM@student.umrah.ac.id`.
- Grant kolom minimum untuk profil, toko, produk, pesan, notifikasi, dan rating aplikasi sudah tersedia.
- Trigger pesan, moderasi produk, dan perubahan status laporan sudah terpasang.
- RPC `increment_mavora_product_view(uuid)` dan `get_mavora_social_counts()` sudah tersedia.
- Kebijakan RLS yang sudah ada tetap aktif.

## Integrasi pada source Flutter

| Bagian aplikasi | Status source |
|---|---|
| Supabase Auth: daftar, login, sesi, reset password | Terhubung |
| Profil mahasiswa | Membaca dan menyimpan `mahasiswa` serta `profil_pengguna` |
| Profil toko | Membaca dan menyimpan `toko` |
| Foto profil, toko, dan produk | Upload ke Storage `mavora-public`; simpan path pada tabel terkait |
| Kategori | Dibaca dari `kategori` aktif |
| Katalog dan detail produk | Dibaca dari `view_katalog_produk` dan `gambar_produk` |
| Produk milik sendiri | Dibaca, dibuat, dan diperbarui melalui `produk` |
| Favorit | Dibaca, ditambah, dan dihapus melalui `favorit` |
| Chat | Percakapan dan pesan memakai `percakapan`/`pesan`; pesan realtime dan daftar percakapan memantau perubahan Realtime |
| Notifikasi | Dibaca dan ditandai dibaca melalui `notifikasi`; memakai Realtime |
| Laporan produk | Insert ke `laporan_produk` |
| Rating aplikasi | Insert/update `ulasan_aplikasi` |
| Ringkasan rating penjual | Dibaca dari `view_rating_penjual` |
| Jumlah dilihat produk | Ditingkatkan melalui RPC terkontrol |
| Statistik pengikut/mengikuti | Dibaca melalui RPC agregat akun aktif; belum ada alur ikuti/berhenti ikuti pada UI |

Menekan tab Home memuat ulang katalog, produk sendiri, kategori, profil, dan favorit dari Supabase. Ini memberi cara sederhana untuk menyegarkan data marketplace tanpa menambah kontrol baru pada desain.

## Batas fitur demo saat ini

Source yang diperiksa belum memiliki alur UI untuk checkout/keranjang, pembuatan pesanan, riwayat transaksi yang sebenarnya, ulasan transaksi, atau tindakan mengikuti pengguna. Tabel database terkait memang tersedia, tetapi belum digunakan oleh alur aplikasi. Alur pembelian yang ada pada UI produk saat ini berpusat pada tanya penjual/chat dan WhatsApp/COD. Fitur lanjutan tersebut belum boleh dianggap selesai hanya karena tabelnya tersedia.

Belum ada panel moderator di source ini. Trigger notifikasi moderasi menangani perubahan status yang dilakukan oleh peran/backend yang memang mempunyai kewenangan; mahasiswa tidak diberi hak mengubah `status_moderasi`.

## Konfigurasi eksternal yang masih perlu diverifikasi

- Redirect URL `mavora://auth-callback` sudah dikonfigurasi pada Supabase.
- Custom SMTP Gmail sudah diisi pada dashboard menurut screenshot, tetapi penyimpanan dan pengiriman email aktual belum diverifikasi melalui tes email.
- Konfirmasi email harus tetap aktif karena alur Auth mengandalkan trigger untuk mengaktifkan akun setelah email diverifikasi.
- Bucket `mavora-public` ada pada project; batas upload yang diperiksa adalah 5 MB per file.

## Pemeriksaan Supabase Advisor

Pemeriksaan advisor menemukan beberapa peringatan. `public.pengikut` memiliki RLS tanpa policy; ini saat ini memang membuat akses langsung client tertutup karena belum ada UI follow/unfollow. Advisor juga menandai fungsi `SECURITY DEFINER` yang dapat dipanggil role `authenticated`. Fungsi yang diperiksa memiliki pembatasan internal: fungsi statistik hanya menghitung data pengguna yang sedang login, penghitung produk hanya menaikkan view produk lain yang sudah disetujui dan tersedia, sedangkan `moderasi_produk` memeriksa `is_staff()` sebelum mengubah status. Jangan mencabut EXECUTE secara massal karena beberapa helper `SECURITY DEFINER` dipakai oleh policy RLS. Ada rekomendasi indeks foreign key dan optimasi policy yang lebih berpengaruh pada skala besar; belum diperlukan untuk data demo yang masih kosong.

## Pengujian yang sudah dilaporkan dari komputer pengembang

Pada Windows PowerShell 5.1, pemilik project menjalankan:

- `flutter pub get` — berhasil.
- `flutter analyze` — 68 temuan analyzer (6 warning dan 62 info pada output yang dibagikan), tidak ada error analyzer.
- `flutter test` — semua test yang ada lulus.

Build APK release dan pengujian perangkat belum dilakukan. Perubahan Realtime daftar percakapan dan refresh data Home pada paket pembaruan ini belum diuji dengan Flutter SDK; perlu menjalankan ulang `flutter analyze` dan `flutter test` dari komputer pengembang sebelum melanjutkan.
