SELECT

    n.nspname AS schema_name,

    c.relname AS table_name,



    CASE

        WHEN c.relrowsecurity THEN 'ENABLED'

        ELSE 'DISABLED'

    END AS rls_status,



    CASE

        WHEN c.relforcerowsecurity THEN 'FORCED'

        ELSE 'NOT FORCED'

    END AS rls_force_status,



    (

        SELECT COUNT(*)

        FROM pg_policies p

        WHERE p.schemaname = n.nspname

          AND p.tablename = c.relname

    ) AS policy_count,



    COALESCE(s.n_live_tup, 0) AS estimated_live_rows,



    pg_size_pretty(

        pg_total_relation_size(c.oid)

    ) AS total_size,



    pg_size_pretty(

        pg_indexes_size(c.oid)

    ) AS index_size



FROM pg_class c



JOIN pg_namespace n

    ON n.oid = c.relnamespace



LEFT JOIN pg_stat_user_tables s

    ON s.schemaname = n.nspname

   AND s.relname = c.relname



WHERE n.nspname = 'public'

  AND c.relkind = 'r'



ORDER BY c.relname;