SELECT

    bucket_id,

    name AS nama_file,

    created_at,

    updated_at,

    metadata



FROM storage.objects



WHERE bucket_id = 'mavora-public'



ORDER BY created_at DESC;