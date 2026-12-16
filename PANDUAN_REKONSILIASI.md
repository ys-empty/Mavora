# Panduan menerapkan rekonsiliasi MAVORA melalui Git lokal

Paket ini tidak mengubah repository secara otomatis. Terapkan pada clone lokal repository `ys-empty/Mavora`.

## 1. Persiapkan branch baru dari main

Jalankan dari folder root repository:

```powershell
git status --short
git fetch origin
git switch main
git pull --ff-only origin main
git switch -c chore/mavora-migration-audit-2026-12-16
```

Jika `git status --short` menunjukkan perubahan lokal yang belum disimpan, commit atau stash dahulu sebelum berpindah branch.

## 2. Ekstrak paket

Ekstrak isi ZIP langsung ke **root repository** dengan mempertahankan struktur folder `supabase/`. ZIP ini sudah berisi folder `supabase/` di tingkat teratas.

File yang akan ditambahkan:

- `supabase/archive/legacy_migrations/20261211_product_listing_guard.sql`
- `supabase/archive/legacy_migrations/README.md`
- `supabase/migrations/README.md`
- `supabase/audit/AUDIT_MIGRATION_MAVORA_2026-12-16.md`

## 3. Keluarkan file usang dari direktori migration aktif

Setelah memastikan file arsip sudah ada, jalankan:

```powershell
git rm -- supabase/migrations/20261211_product_listing_guard.sql
```

Perintah ini hanya mengeluarkan file dari direktori migration aktif pada branch kerja. Isi file tetap tersimpan di folder arsip dan histori Git.

## 4. Periksa perubahan

```powershell
git status --short
Get-ChildItem .\supabase\migrations -Filter "*.sql" | Select-Object Name
Get-ChildItem .\supabase\archive\legacy_migrations -Filter "*.sql" | Select-Object Name
```

Hasil yang diharapkan: 8 file SQL aktif (tanggal 15 Desember) dan dua file SQL pada arsip legacy (19 November dan 11 Desember).

Periksa diff sebelum commit:

```powershell
git diff --cached --stat
git diff --cached -- supabase/migrations/20261211_product_listing_guard.sql
```

Pastikan file arsip baru berisi salinan asli yang sama. Jangan jalankan SQL arsip.

## 5. Commit dan push

```powershell
git add supabase/archive/legacy_migrations/README.md supabase/migrations/README.md supabase/audit/AUDIT_MIGRATION_MAVORA_2026-12-16.md supabase/archive/legacy_migrations/20261211_product_listing_guard.sql
git commit -m "docs(db): archive stale migration and document ledger audit"
git push -u origin chore/mavora-migration-audit-2026-12-16
```

Kemudian buat Pull Request dari `chore/mavora-migration-audit-2026-12-16` ke `main`. Jangan merge sebelum memeriksa diff PR.

## Catatan penting

- Jangan jalankan atau menerapkan migration apa pun ke Supabase untuk proses pengarsipan ini.
- Jangan menggabungkan `docs/mavora-database-audit` secara langsung karena branch tersebut tertinggal 10 commit dari `main` saat audit.
- Jangan mengubah file Flutter.
- Jangan mengklaim bahwa seluruh 37 migration historis tersedia. Saat audit, hanya 8 file migration yang cocok dengan ledger live.
