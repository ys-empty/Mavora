-- Menghapus fitur soft delete pesan oleh pengirim.
-- Chat tetap mendukung pengiriman pesan, penyaringan kata terlarang,
-- dan penandaan pesan masuk sebagai sudah dibaca.

DROP TRIGGER IF EXISTS trg_pesan_validasi_hapus_sendiri ON public.pesan;
DROP TRIGGER IF EXISTS trg_pesan_perbarui_ringkasan_setelah_hapus ON public.pesan;

DROP POLICY IF EXISTS pesan_update_baca_atau_hapus ON public.pesan;

CREATE POLICY pesan_update_tandai_dibaca
ON public.pesan
AS PERMISSIVE
FOR UPDATE
TO authenticated
USING (
  (SELECT private.akun_aktif())
  AND id_pengirim <> (SELECT auth.uid())
  AND dibaca_pada IS NULL
  AND EXISTS (
    SELECT 1
    FROM public.percakapan AS c
    WHERE c.id_percakapan = pesan.id_percakapan
      AND (
        c.id_pembeli = (SELECT auth.uid())
        OR c.id_penjual = (SELECT auth.uid())
      )
  )
)
WITH CHECK (
  (SELECT private.akun_aktif())
  AND id_pengirim <> (SELECT auth.uid())
  AND dibaca_pada IS NOT NULL
  AND EXISTS (
    SELECT 1
    FROM public.percakapan AS c
    WHERE c.id_percakapan = pesan.id_percakapan
      AND (
        c.id_pembeli = (SELECT auth.uid())
        OR c.id_penjual = (SELECT auth.uid())
      )
  )
);

-- Penyaringan kata terlarang tidak lagi bergantung pada kolom soft delete.
CREATE OR REPLACE FUNCTION public.saring_kata_terlarang_pesan()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO ''
AS $fungsi$
BEGIN
  IF auth.uid() IS NULL OR NOT private.akun_aktif() THEN
    RAISE EXCEPTION 'Sesi mahasiswa aktif diperlukan.';
  END IF;

  PERFORM private.tolak_jika_mengandung_kata_terlarang(NEW.isi_pesan);
  RETURN NEW;
END;
$fungsi$;

COMMENT ON FUNCTION public.saring_kata_terlarang_pesan() IS
  'Menyaring kata terlarang dari pesan baru sebelum disimpan dan menolak pesan yang menjadi kosong setelah penyaringan.';

DROP FUNCTION IF EXISTS public.atur_hapus_pesan_sendiri();
DROP FUNCTION IF EXISTS public.perbarui_ringkasan_percakapan_setelah_pesan_dihapus();

-- Isi pesan lama tetap dipertahankan; hanya metadata soft delete yang dihapus.
ALTER TABLE public.pesan
  DROP COLUMN IF EXISTS dihapus_pada;
