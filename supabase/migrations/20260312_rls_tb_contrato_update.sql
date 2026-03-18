drop policy if exists p_tb_contrato_update_contratante on public."tb_contrato";
create policy p_tb_contrato_update_contratante
on public."tb_contrato"
for update
to authenticated
using (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
)
with check (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
);
