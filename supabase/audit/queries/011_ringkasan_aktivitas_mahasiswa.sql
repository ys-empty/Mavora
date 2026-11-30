-- Nama baru: Ringkasan Aktivitas Mahasiswa

-- Ringkasan aktivitas setiap mahasiswa pada modul Mavora yang masih aktif.

-- Seluruh hitungan bersumber dari tabel aktif; tidak memakai modul transaksi lama.



SELECT

    m.id,

    m.nama,

    pp.username,

    m.nim,



    (SELECT COUNT(*)

     FROM public.toko t

     WHERE t.id_mahasiswa = m.id) AS jumlah_toko,



    (SELECT COUNT(*)

     FROM public.produk p

     WHERE p.id_mahasiswa = m.id) AS jumlah_produk,



    (SELECT COUNT(*)

     FROM public.gambar_produk g

     JOIN public.produk p ON p.id_produk = g.id_produk

     WHERE p.id_mahasiswa = m.id) AS jumlah_gambar_produk,



    (SELECT COUNT(*)

     FROM public.favorit f

     WHERE f.id_mahasiswa = m.id) AS jumlah_produk_favorit,



    (SELECT COUNT(*)

     FROM public.pesan ps

     WHERE ps.id_pengirim = m.id) AS jumlah_pesan_dikirim,



    (SELECT COUNT(*)

     FROM public.percakapan c

     WHERE c.id_pembeli = m.id OR c.id_penjual = m.id) AS jumlah_percakapan,



    (SELECT COUNT(*)

     FROM public.notifikasi n

     WHERE n.id_mahasiswa = m.id) AS jumlah_notifikasi,



    (SELECT COUNT(*)

     FROM public.laporan_produk l

     WHERE l.id_pelapor = m.id) AS jumlah_laporan_produk,



    (SELECT COUNT(*)

     FROM public.riwayat_stok rs

     WHERE rs.id_mahasiswa = m.id) AS jumlah_perubahan_stok,



    (SELECT COUNT(*)

     FROM public.ulasan_aplikasi u

     WHERE u.id_mahasiswa = m.id) AS jumlah_ulasan_aplikasi



FROM public.mahasiswa m

LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = m.id

ORDER BY m.nama, m.id;

