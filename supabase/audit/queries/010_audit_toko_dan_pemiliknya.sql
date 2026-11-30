SELECT

    m.nama AS pemilik_toko,

    pp.username,



    t.nama_toko,

    t.bio,

    t.nomor_whatsapp,

    t.alamat,

    t.latitude,

    t.longitude,

    t.foto_toko_path,

    t.status,

    t.dibuat_pada,

    t.diperbarui_pada



FROM public.toko t



JOIN public.mahasiswa m

    ON m.id = t.id_mahasiswa



LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = m.id



ORDER BY t.dibuat_pada DESC;