SELECT

    m.nama,

    pp.username,



    u.rating,

    u.dibuat_pada,

    u.diperbarui_pada



FROM public.ulasan_aplikasi u



JOIN public.mahasiswa m

    ON m.id = u.id_mahasiswa



LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = m.id



ORDER BY u.dibuat_pada DESC;