-- Reestrutura para o novo modelo solicitado:
-- - tb_empresaContratante
-- - tb_empresaContratada
-- - tb_usuarioContratante
-- - tb_usuarioContratado

create extension if not exists pgcrypto;

create table if not exists public."tb_empresaContratante" (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  planta varchar(4) not null default '',
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public."tb_empresaContratada" (
  id uuid primary key default gen_random_uuid(),
  nome text not null,
  inforecord varchar(25) not null default '',
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public."tb_usuarioContratante" (
  id uuid primary key references auth.users(id),
  nome text not null,
  login text not null unique,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public."tb_usuarioContratado" (
  id uuid primary key references auth.users(id),
  nome text not null,
  login text not null unique,
  ativo boolean not null default true,
  empresa_contratada_id uuid not null references public."tb_empresaContratada"(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_tb_usuarioContratado_empresa
  on public."tb_usuarioContratado"(empresa_contratada_id);

create or replace function public.fn_touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_touch_tb_empresaContratante on public."tb_empresaContratante";
create trigger trg_touch_tb_empresaContratante
before update on public."tb_empresaContratante"
for each row execute function public.fn_touch_updated_at();

drop trigger if exists trg_touch_tb_empresaContratada on public."tb_empresaContratada";
create trigger trg_touch_tb_empresaContratada
before update on public."tb_empresaContratada"
for each row execute function public.fn_touch_updated_at();

drop trigger if exists trg_touch_tb_usuarioContratante on public."tb_usuarioContratante";
create trigger trg_touch_tb_usuarioContratante
before update on public."tb_usuarioContratante"
for each row execute function public.fn_touch_updated_at();

drop trigger if exists trg_touch_tb_usuarioContratado on public."tb_usuarioContratado";
create trigger trg_touch_tb_usuarioContratado
before update on public."tb_usuarioContratado"
for each row execute function public.fn_touch_updated_at();

-- Regra de seguranca: usuario contratante nao pode excluir outro usuario contratante
create or replace function public.fn_block_delete_usuario_contratante()
returns trigger
language plpgsql
as $$
begin
  raise exception 'Nao e permitido deletar registros de tb_usuarioContratante via app';
end;
$$;

drop trigger if exists trg_block_delete_usuario_contratante on public."tb_usuarioContratante";
create trigger trg_block_delete_usuario_contratante
before delete on public."tb_usuarioContratante"
for each row execute function public.fn_block_delete_usuario_contratante();
