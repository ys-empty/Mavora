-- =====================================================

-- MAVORA DATABASE AUDIT

-- TAB 06: STORAGE BUCKET & POLICY AUDIT

-- MODE: READ ONLY

-- =====================================================



-- A. Pemeriksaan konfigurasi Storage Bucket

SELECT

    'BUCKET'::text AS item_type,

    b.name::text AS item_name,



    CASE

        WHEN b.public THEN 'PUBLIC'

        ELSE 'PRIVATE'

    END AS access_status,



    jsonb_build_object(

        'bucket_id', b.id,

        'file_size_limit_bytes', b.file_size_limit,

        'allowed_mime_types', b.allowed_mime_types,

        'versioning_status', b.versioning_status

    )::text AS detail



FROM storage.buckets b



UNION ALL



-- B. Pemeriksaan Storage Policies

SELECT

    'STORAGE_POLICY'::text AS item_type,



    (

        schemaname || '.' ||

        tablename || '.' ||

        policyname

    )::text AS item_name,



    cmd::text AS access_status,



    jsonb_build_object(

    'roles', roles,

    'permissive', permissive,

    'using', qual,

    'with_check', with_check

)::text AS detail



FROM pg_policies



WHERE schemaname = 'storage'



ORDER BY

    item_type,

    item_name;