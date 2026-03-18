-- RLS policies para o modelo:
-- - tb_empresaContratante
-- - tb_empresaContratada
-- - tb_usuarioContratante
-- - tb_usuarioContratado

alter table public."tb_empresaContratante" enable row level security;
alter table public."tb_empresaContratada" enable row level security;
alter table public."tb_usuarioContratante" enable row level security;
alter table public."tb_usuarioContratado" enable row level security;

-- tb_usuarioContratante: cada usuario enxerga/edita apenas o proprio registro.
drop policy if exists p_tb_usuarioContratante_select_self on public."tb_usuarioContratante";
create policy p_tb_usuarioContratante_select_self
on public."tb_usuarioContratante"
for select
to authenticated
using (id = auth.uid());

drop policy if exists p_tb_usuarioContratante_update_self on public."tb_usuarioContratante";
create policy p_tb_usuarioContratante_update_self
on public."tb_usuarioContratante"
for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

-- tb_empresaContratada:
-- - usuario contratante ativo pode listar/inserir/atualizar
-- - usuario contratado ativo so pode ver sua propria empresa vinculada
drop policy if exists p_tb_empresaContratada_select on public."tb_empresaContratada";
create policy p_tb_empresaContratada_select
on public."tb_empresaContratada"
for select
to authenticated
using (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
  or exists (
    select 1
    from public."tb_usuarioContratado" uu
    where uu.id = auth.uid()
      and uu.ativo = true
      and uu.empresa_contratada_id = id
  )
);

drop policy if exists p_tb_empresaContratada_insert_contratante on public."tb_empresaContratada";
create policy p_tb_empresaContratada_insert_contratante
on public."tb_empresaContratada"
for insert
to authenticated
with check (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
);

drop policy if exists p_tb_empresaContratada_update_contratante on public."tb_empresaContratada";
create policy p_tb_empresaContratada_update_contratante
on public."tb_empresaContratada"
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

-- tb_empresaContratante: somente usuario contratante ativo pode listar/inserir/atualizar
drop policy if exists p_tb_empresaContratante_select_contratante on public."tb_empresaContratante";
create policy p_tb_empresaContratante_select_contratante
on public."tb_empresaContratante"
for select
to authenticated
using (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
);

drop policy if exists p_tb_empresaContratante_insert_contratante on public."tb_empresaContratante";
create policy p_tb_empresaContratante_insert_contratante
on public."tb_empresaContratante"
for insert
to authenticated
with check (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
);

drop policy if exists p_tb_empresaContratante_update_contratante on public."tb_empresaContratante";
create policy p_tb_empresaContratante_update_contratante
on public."tb_empresaContratante"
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

-- tb_usuarioContratado:
-- - usuario contratante ativo pode gerenciar todos
-- - usuario contratado so enxerga seu proprio registro
drop policy if exists p_tb_usuarioContratado_select on public."tb_usuarioContratado";
create policy p_tb_usuarioContratado_select
on public."tb_usuarioContratado"
for select
to authenticated
using (
  id = auth.uid()
  or exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
);

drop policy if exists p_tb_usuarioContratado_insert_contratante on public."tb_usuarioContratado";
create policy p_tb_usuarioContratado_insert_contratante
on public."tb_usuarioContratado"
for insert
to authenticated
with check (
  exists (
    select 1
    from public."tb_usuarioContratante" uc
    where uc.id = auth.uid() and uc.ativo = true
  )
);

drop policy if exists p_tb_usuarioContratado_update_contratante on public."tb_usuarioContratado";
create policy p_tb_usuarioContratado_update_contratante
on public."tb_usuarioContratado"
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
