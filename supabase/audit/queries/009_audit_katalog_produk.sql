SELECT

    p.id_produk,



    m.nama AS nama_penjual,

    pp.username,



    k.nama_kategori,



    p.nama_produk,

    p.deskripsi,

    p.harga,

    p.stok,

    p.kondisi,

    p.lokasi_cod,



    p.status_moderasi,

    p.catatan_moderasi,

    p.status_produk,



    p.jumlah_dilihat,



    p.dibuat_pada,

    p.diperbarui_pada,



    (

        SELECT COUNT(*)

        FROM public.gambar_produk g

        WHERE g.id_produk = p.id_produk

    ) AS jumlah_gambar



FROM public.produk p



JOIN public.mahasiswa m

    ON m.id = p.id_mahasiswa



LEFT JOIN public.profil_pengguna pp

    ON pp.id_mahasiswa = m.id



LEFT JOIN public.kategori k

    ON k.id_kategori = p.id_kategori



ORDER BY p.dibuat_pada DESC;