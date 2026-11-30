SELECT

    c.id_percakapan,



    pembeli.nama AS nama_pembeli,

    penjual.nama AS nama_penjual,



    p.nama_produk,



    c.pesan_terakhir,

    c.pesan_terakhir_pada,

    c.dibuat_pada,



    (

        SELECT COUNT(*)

        FROM public.pesan ps

        WHERE ps.id_percakapan = c.id_percakapan

    ) AS jumlah_pesan



FROM public.percakapan c



JOIN public.mahasiswa pembeli

    ON pembeli.id = c.id_pembeli



JOIN public.mahasiswa penjual

    ON penjual.id = c.id_penjual



LEFT JOIN public.produk p

    ON p.id_produk = c.id_produk



ORDER BY c.dibuat_pada DESC;