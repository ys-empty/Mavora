-- Audit statistik indeks pada schema public.

-- Jumlah pemindaian adalah statistik sejak waktu reset pada database.

-- Indeks dengan jumlah pemindaian 0 tidak otomatis berarti aman untuk dihapus.



SELECT

    s.schemaname AS nama_schema,

    s.relname AS nama_tabel,

    s.indexrelname AS nama_indeks,

    s.idx_scan AS jumlah_pemindaian,

    s.idx_tup_read AS jumlah_tuple_dibaca,

    s.idx_tup_fetch AS jumlah_tuple_diambil,

    pg_size_pretty(pg_relation_size(s.indexrelid)) AS ukuran_indeks,

    i.indisprimary AS indeks_primary,

    i.indisunique AS indeks_unik,

    pg_get_indexdef(s.indexrelid) AS definisi_indeks,

    d.stats_reset AS statistik_direset_pada

FROM pg_stat_user_indexes s

JOIN pg_index i

    ON i.indexrelid = s.indexrelid

LEFT JOIN pg_stat_database d

    ON d.datname = current_database()

WHERE s.schemaname = 'public'

ORDER BY

    s.idx_scan ASC,

    s.relname,

    s.indexrelname;