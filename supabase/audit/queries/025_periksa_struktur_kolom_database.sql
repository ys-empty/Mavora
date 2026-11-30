-- Nama baru: Periksa Struktur Kolom Database

-- Menampilkan struktur kolom dari seluruh 16 tabel aktif pada schema public.



SELECT

    c.table_name AS nama_tabel,

    c.ordinal_position AS urutan_kolom,

    c.column_name AS nama_kolom,

    c.data_type AS tipe_data,

    c.is_nullable AS boleh_kosong,

    c.character_maximum_length AS panjang_maksimum,

    c.column_default AS nilai_default

FROM information_schema.columns c

JOIN information_schema.tables t

    ON t.table_schema = c.table_schema

   AND t.table_name = c.table_name

WHERE c.table_schema = 'public'

  AND t.table_type = 'BASE TABLE'

ORDER BY

    c.table_name,

    c.ordinal_position;

