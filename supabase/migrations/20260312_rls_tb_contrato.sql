alter table public."tb_contrato" enable row level security;

drop policy if exists p_tb_contrato_select_contratante on public."tb_contrato";
create policy p_tb_contrato_select_contratante
on public."tb_contrato"
for select
to authenticated
using (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
);

drop policy if exists p_tb_contrato_insert_contratante on public."tb_contrato";
create policy p_tb_contrato_insert_contratante
on public."tb_contrato"
for insert
to authenticated
with check (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
  and usuario_contratante_registro_id = auth.uid()
);
