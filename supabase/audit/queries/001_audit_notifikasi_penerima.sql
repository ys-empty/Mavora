SELECT

    m.nama AS penerima,

    pp.username,



    n.jenis,

    n.judul,

    n.isi,

    n.data,



    n.dibaca_pada,

    n.dibuat_pada



FROM public.notifikasi n



JOIN public.mahasiswa m

    ON m.id = n.id_mahasiswa



LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = m.id



ORDER BY n.dibuat_pada DESC;