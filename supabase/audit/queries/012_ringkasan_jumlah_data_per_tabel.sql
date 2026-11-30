-- Nama baru: Ringkasan Jumlah Data per Tabel

-- Menghitung jumlah baris pada seluruh 16 tabel aktif di schema public.



SELECT 'favorit' AS nama_tabel, COUNT(*) AS jumlah_baris FROM public.favorit

UNION ALL SELECT 'gambar_produk', COUNT(*) FROM public.gambar_produk

UNION ALL SELECT 'kategori', COUNT(*) FROM public.kategori

UNION ALL SELECT 'kata_terlarang', COUNT(*) FROM public.kata_terlarang

UNION ALL SELECT 'laporan_produk', COUNT(*) FROM public.laporan_produk

UNION ALL SELECT 'mahasiswa', COUNT(*) FROM public.mahasiswa

UNION ALL SELECT 'notifikasi', COUNT(*) FROM public.notifikasi

UNION ALL SELECT 'pengikut', COUNT(*) FROM public.pengikut

UNION ALL SELECT 'pesan', COUNT(*) FROM public.pesan

UNION ALL SELECT 'peran_pengguna', COUNT(*) FROM public.peran_pengguna

UNION ALL SELECT 'percakapan', COUNT(*) FROM public.percakapan

UNION ALL SELECT 'produk', COUNT(*) FROM public.produk

UNION ALL SELECT 'profil_pengguna', COUNT(*) FROM public.profil_pengguna

UNION ALL SELECT 'riwayat_stok', COUNT(*) FROM public.riwayat_stok

UNION ALL SELECT 'toko', COUNT(*) FROM public.toko

UNION ALL SELECT 'ulasan_aplikasi', COUNT(*) FROM public.ulasan_aplikasi

ORDER BY nama_tabel;

