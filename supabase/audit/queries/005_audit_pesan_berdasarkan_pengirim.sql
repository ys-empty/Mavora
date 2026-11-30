SELECT

    ps.id_pesan,



    pengirim.nama AS nama_pengirim,



    pp.username,



    pembeli.nama AS pembeli,

    penjual.nama AS penjual,



    p.nama_produk,



    ps.isi_pesan,

    ps.dibuat_pada,

    ps.dibaca_pada



FROM public.pesan ps



JOIN public.mahasiswa pengirim

    ON pengirim.id = ps.id_pengirim



LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = pengirim.id



JOIN public.percakapan c

    ON c.id_percakapan = ps.id_percakapan



JOIN public.mahasiswa pembeli

    ON pembeli.id = c.id_pembeli



JOIN public.mahasiswa penjual

    ON penjual.id = c.id_penjual



LEFT JOIN public.produk p

    ON p.id_produk = c.id_produk



ORDER BY ps.dibuat_pada DESC;