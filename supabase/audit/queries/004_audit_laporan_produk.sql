SELECT

    l.id_laporan,



    pelapor.nama AS nama_pelapor,

    pp.username,



    p.nama_produk,



    l.alasan,

    l.keterangan,

    l.status,



    moderator.nama AS nama_moderator,



    l.dibuat_pada,

    l.diperbarui_pada



FROM public.laporan_produk l



JOIN public.mahasiswa pelapor

    ON pelapor.id = l.id_pelapor



LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = pelapor.id



JOIN public.produk p

    ON p.id_produk = l.id_produk



LEFT JOIN public.mahasiswa moderator

    ON moderator.id = l.id_moderator



ORDER BY l.dibuat_pada DESC;