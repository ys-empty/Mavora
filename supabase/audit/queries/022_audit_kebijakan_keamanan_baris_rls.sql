SELECT

    c.relname AS table_name,



    CASE

        WHEN c.relrowsecurity THEN 'ENABLED'

        ELSE 'DISABLED'

    END AS rls_enabled,



    CASE

        WHEN c.relforcerowsecurity THEN 'FORCED'

        ELSE 'NOT FORCED'

    END AS rls_forced,



    p.policyname,

    p.permissive,

    p.roles,

    p.cmd AS command,



    p.qual AS using_expression,



    p.with_check AS with_check_expression



FROM pg_class c



JOIN pg_namespace n

    ON n.oid = c.relnamespace



LEFT JOIN pg_policies p

    ON p.schemaname = n.nspname

   AND p.tablename = c.relname



WHERE n.nspname = 'public'

  AND c.relkind IN ('r', 'p')



ORDER BY

    c.relname,

    p.policyname;