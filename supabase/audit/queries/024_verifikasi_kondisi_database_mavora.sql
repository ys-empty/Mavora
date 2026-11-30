-- MAVORA DATABASE V2.1

-- READ-ONLY DATABASE VALIDATION

-- Menghitung jumlah kategori dan kata terlarang; bukan hanya seed awal.



WITH tabel_public AS (

    SELECT

        c.relname,

        c.relrowsecurity

    FROM pg_class c

    JOIN pg_namespace n

        ON n.oid = c.relnamespace

    WHERE n.nspname = 'public'

      AND c.relkind IN ('r', 'p')

      AND NOT c.relispartition

),

pemeriksaan AS (

    SELECT

        '01 - Total tabel public' AS pemeriksaan,

        COUNT(*)::text AS hasil

    FROM tabel_public



    UNION ALL



    SELECT

        '02 - Tabel dengan RLS aktif',

        COUNT(*) FILTER (WHERE relrowsecurity)::text

    FROM tabel_public



    UNION ALL



    SELECT

        '03 - Tabel tanpa RLS',

        COALESCE(

            string_agg(relname, ', ') FILTER (WHERE NOT relrowsecurity),

            'Tidak ada'

        )

    FROM tabel_public



    UNION ALL



    SELECT

        '04 - Jumlah policy RLS',

        COUNT(*)::text

    FROM pg_policies

    WHERE schemaname = 'public'



    UNION ALL



    SELECT

        '05 - Jumlah foreign key',

        COUNT(*)::text

    FROM pg_constraint c

    JOIN pg_namespace n

        ON n.oid = c.connamespace

    WHERE n.nspname = 'public'

      AND c.contype = 'f'



    UNION ALL



    SELECT

        '06 - Jumlah view',

        COUNT(*)::text

    FROM pg_views

    WHERE schemaname = 'public'



    UNION ALL



    SELECT

        '07 - Jumlah kategori',

        COUNT(*)::text

    FROM public.kategori



    UNION ALL



    SELECT

        '08 - Jumlah kata terlarang',

        COUNT(*)::text

    FROM public.kata_terlarang



    UNION ALL



    SELECT

        '09 - Storage buckets',

        COALESCE(

            string_agg(

                name || ' (' ||

                CASE WHEN public THEN 'public' ELSE 'private' END ||

                ')',

                ', '

            ),

            'Belum tersedia'

        )

    FROM storage.buckets



    UNION ALL



    SELECT

        '10 - Tabel Realtime',

        COALESCE(

    string_agg(tablename, ', ' ORDER BY schemaname, tablename),

    'Belum tersedia'

)

    FROM pg_publication_tables

    WHERE pubname = 'supabase_realtime'

)

SELECT

    pemeriksaan,

    hasil

FROM pemeriksaan

ORDER BY pemeriksaan;

