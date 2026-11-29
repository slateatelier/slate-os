-- SLATE OS · COO feedback 07 (29 Nov 2026), release 2.070. Run once in the Supabase SQL editor. Safe to run twice.
-- Proof of work: a private storage bucket "proofs" for screenshots, photos and PDFs attached to completed work and submissions.
-- Anyone active uploads into their own folder (proofs/<their id>/…); everyone active can view them (approvers need to);
-- only the uploader, the Principal or the COO removes one.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('proofs', 'proofs', false, 6291456, array['image/jpeg','image/png','image/webp','image/gif','image/heic','application/pdf'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists proofs_read on storage.objects;
drop policy if exists proofs_write on storage.objects;
drop policy if exists proofs_delete on storage.objects;

create policy proofs_read on storage.objects for select to authenticated
  using (bucket_id = 'proofs' and (select private.is_active()));
create policy proofs_write on storage.objects for insert to authenticated
  with check (bucket_id = 'proofs' and (select private.is_active()) and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy proofs_delete on storage.objects for delete to authenticated
  using (bucket_id = 'proofs' and ((storage.foldername(name))[1] = (select auth.uid())::text or (select private.is_top())));
