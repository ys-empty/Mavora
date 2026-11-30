-- Nama baru: Audit Fungsi Berhak Istimewa dan Hak Eksekusi

-- Audit seluruh fungsi SECURITY DEFINER pada schema public dan private.

-- Termasuk helper keamanan internal yang telah dipindahkan ke schema private.



SELECT

    n.nspname AS nama_schema,

    p.oid::regprocedure AS tanda_tangan_fungsi,

    r.rolname AS pemilik_fungsi,

    l.lanname AS bahasa,

    p.prosecdef AS security_definer,

    CASE p.provolatile

        WHEN 'i' THEN 'IMMUTABLE'

        WHEN 's' THEN 'STABLE'

        WHEN 'v' THEN 'VOLATILE'

    END AS sifat_fungsi,

    p.proconfig AS konfigurasi_fungsi,

    has_function_privilege('anon', p.oid, 'EXECUTE') AS dapat_dijalankan_anon,

    has_function_privilege('authenticated', p.oid, 'EXECUTE') AS dapat_dijalankan_authenticated,

    COALESCE(

        (

            SELECT string_agg(

                CASE

                    WHEN a.grantee = 0 THEN 'PUBLIC'

                    ELSE COALESCE(gr.rolname, a.grantee::text)

                END,

                ', ' ORDER BY a.grantee

            )

            FROM aclexplode(

                COALESCE(p.proacl, acldefault('f', p.proowner))

            ) a

            LEFT JOIN pg_roles gr ON gr.oid = a.grantee

            WHERE a.privilege_type = 'EXECUTE'

        ),

        'TIDAK ADA HAK EXECUTE'

    ) AS daftar_penerima_execute,

    pg_get_functiondef(p.oid) AS definisi_fungsi

FROM pg_proc p

JOIN pg_namespace n ON n.oid = p.pronamespace

JOIN pg_roles r ON r.oid = p.proowner

JOIN pg_language l ON l.oid = p.prolang

WHERE n.nspname IN ('public', 'private')

  AND p.prosecdef = TRUE

ORDER BY n.nspname, p.proname, p.oid;

