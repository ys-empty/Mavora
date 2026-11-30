SELECT

    n.nspname AS schema_name,



    tbl.relname AS table_name,



    con.conname AS constraint_name,



    CASE con.contype

        WHEN 'p' THEN 'PRIMARY KEY'

        WHEN 'f' THEN 'FOREIGN KEY'

        WHEN 'u' THEN 'UNIQUE'

        WHEN 'c' THEN 'CHECK'

        WHEN 'x' THEN 'EXCLUSION'

        ELSE con.contype::text

    END AS constraint_type,



    pg_get_constraintdef(con.oid)

        AS constraint_definition,



    con.convalidated AS is_validated,



    con.condeferrable AS is_deferrable,



    con.condeferred AS initially_deferred



FROM pg_constraint con



JOIN pg_class tbl

    ON tbl.oid = con.conrelid



JOIN pg_namespace n

    ON n.oid = tbl.relnamespace



WHERE n.nspname = 'public'



ORDER BY

    tbl.relname,

    con.contype,

    con.conname;

