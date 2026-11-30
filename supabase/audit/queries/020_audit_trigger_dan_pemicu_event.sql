-- Audit trigger tabel dan event trigger.

-- Cakupan trigger tabel: public, auth, storage, dan private.

-- Event trigger ditampilkan terpisah sebagai EVENT_TRIGGER.



SELECT

    'TABLE_TRIGGER'::text AS jenis_objek,

    n.nspname::text AS nama_schema,

    c.relname::text AS nama_objek,

    t.tgname::text AS nama_trigger,

    (pn.nspname || '.' || p.proname)::text AS fungsi_penangan,

    CASE t.tgenabled

        WHEN 'O' THEN 'AKTIF'

        WHEN 'D' THEN 'NONAKTIF'

        WHEN 'R' THEN 'REPLICA'

        WHEN 'A' THEN 'ALWAYS'

    END AS status_trigger,

    pg_get_triggerdef(t.oid, TRUE)::text AS definisi

FROM pg_trigger t

JOIN pg_class c

    ON c.oid = t.tgrelid

JOIN pg_namespace n

    ON n.oid = c.relnamespace

JOIN pg_proc p

    ON p.oid = t.tgfoid

JOIN pg_namespace pn

    ON pn.oid = p.pronamespace

WHERE NOT t.tgisinternal

  AND n.nspname IN ('public', 'auth', 'storage', 'private')



UNION ALL



SELECT

    'EVENT_TRIGGER'::text,

    'pg_catalog'::text,

    '-'::text,

    e.evtname::text,

    (pn.nspname || '.' || p.proname)::text,

    CASE e.evtenabled

        WHEN 'O' THEN 'AKTIF'

        WHEN 'D' THEN 'NONAKTIF'

        WHEN 'R' THEN 'REPLICA'

        WHEN 'A' THEN 'ALWAYS'

    END,

    (

        'EVENT: ' || e.evtevent ||

        ' | TAGS: ' || COALESCE(e.evttags::text, 'ALL')

    )::text

FROM pg_event_trigger e

JOIN pg_proc p

    ON p.oid = e.evtfoid

JOIN pg_namespace pn

    ON pn.oid = p.pronamespace

ORDER BY

    nama_schema,

    nama_objek,

    nama_trigger;