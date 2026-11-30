SELECT

    p.pubname AS publication_name,



    p.puballtables AS all_tables,



    p.pubinsert AS allow_insert,



    p.pubupdate AS allow_update,



    p.pubdelete AS allow_delete,



    p.pubtruncate AS allow_truncate,



    pt.schemaname AS schema_name,



    pt.tablename AS table_name



FROM pg_publication p



LEFT JOIN pg_publication_tables pt

    ON pt.pubname = p.pubname



WHERE p.pubname = 'supabase_realtime'



ORDER BY

    p.pubname,

    pt.schemaname,

    pt.tablename;