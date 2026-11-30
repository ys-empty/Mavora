SELECT

    m.id,

    m.nama,

    m.nim,

    m.email,

    m.prodi,

    m.nomor_whatsapp,

    m.status,

    m.email_terverifikasi_pada,

    m.dibuat_pada,

    m.diperbarui_pada,



    pp.username,

    pp.nama_tampilan,

    pp.bio,

    pp.foto_profil_path



FROM public.mahasiswa m

LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = m.id



ORDER BY m.dibuat_pada DESC;