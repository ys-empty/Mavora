SELECT

    tp.table_schema AS schema_name,

    tp.table_name,

    COALESCE(t.table_type, 'UNKNOWN') AS object_type,

    tp.grantee AS role_name,

    tp.privilege_type,

    tp.is_grantable

FROM information_schema.table_privileges tp

LEFT JOIN information_schema.tables t

    ON t.table_schema = tp.table_schema

   AND t.table_name = tp.table_name

WHERE tp.table_schema IN ('public', 'storage')

  AND tp.grantee IN (

      'anon',

      'authenticated',

      'service_role',

      'PUBLIC'

  )

ORDER BY

    tp.table_schema,

    tp.table_name,

    tp.grantee,

    tp.privilege_type;