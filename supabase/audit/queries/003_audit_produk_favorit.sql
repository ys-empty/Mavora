SELECT

    pengguna.nama AS nama_pengguna,

    pp.username,



    p.nama_produk,



    pemilik.nama AS pemilik_produk,



    f.dibuat_pada



FROM public.favorit f



JOIN public.mahasiswa pengguna

    ON pengguna.id = f.id_mahasiswa



LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = pengguna.id



JOIN public.produk p

    ON p.id_produk = f.id_produk



JOIN public.mahasiswa pemilik

    ON pemilik.id = p.id_mahasiswa



ORDER BY f.dibuat_pada DESC;