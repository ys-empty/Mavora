-- Audit keamanan view pada schema public.

-- Pada PostgreSQL, view secara default menggunakan hak akses pemilik view.

-- Jika security_invoker=true, pemeriksaan hak akses dilakukan sebagai pemanggil.



SELECT

    c.relname AS nama_view,

    pg_get_userbyid(c.relowner) AS pemilik_view,

    CASE

        WHEN COALESCE(c.reloptions, ARRAY[]::text[])

             @> ARRAY['security_invoker=true']

        THEN 'SECURITY INVOKER (hak akses pemanggil)'

        ELSE 'DEFAULT (hak akses pemilik view)'

    END AS mode_keamanan,

    c.reloptions AS opsi_view,

    pg_get_viewdef(c.oid, TRUE) AS definisi_view

FROM pg_class c

JOIN pg_namespace n

    ON n.oid = c.relnamespace

WHERE n.nspname = 'public'

  AND c.relkind = 'v'

ORDER BY c.relname;

