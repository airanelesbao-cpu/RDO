-- RDO Digital (multiempresa): banco de dados.
-- Cole tudo no SQL Editor do Supabase e clique em Run.
-- Pode rodar de novo quantas vezes quiser: não apaga nada que já existe.
-- Se você já usava a versão de uma empresa só, os dados atuais passam a pertencer
-- a uma empresa criada automaticamente (marcada como "legado").

-- ---------- Empresas ----------
create table if not exists public.empresas (
  id uuid primary key default gen_random_uuid(),
  nome text not null default '',
  legado boolean not null default false,
  criado_em timestamptz not null default now()
);
alter table public.empresas enable row level security;

-- ---------- Perfis das pessoas ----------
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  nome text not null default '',
  role text not null default 'enc',
  pode_gerar boolean not null default false,
  so_dia boolean not null default false
);
alter table public.profiles add column if not exists pode_gerar boolean not null default false;
alter table public.profiles add column if not exists so_dia boolean not null default false;
alter table public.profiles add column if not exists empresa_id uuid references public.empresas on delete cascade;
alter table public.profiles enable row level security;

create or replace function public.minha_empresa() returns uuid
language sql stable security definer set search_path = public as $$
  select empresa_id from public.profiles where id = auth.uid()
$$;
create or replace function public.eh_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin' and empresa_id is not null)
$$;

create or replace function public.novo_usuario() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, nome)
  values (new.id, coalesce(new.raw_user_meta_data->>'nome', split_part(new.email, '@', 1)))
  on conflict do nothing;
  return new;
end $$;
drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario after insert on auth.users
  for each row execute function public.novo_usuario();

insert into public.profiles (id, nome)
select id, split_part(email, '@', 1) from auth.users on conflict do nothing;

-- ---------- Dados do RDO: uma linha por item, separado por empresa ----------
create table if not exists public.kv (
  empresa_id uuid not null default public.minha_empresa() references public.empresas on delete cascade,
  key text not null,
  value jsonb,
  deleted boolean not null default false,
  autor text not null default '',
  updated_at timestamptz not null default clock_timestamp(),
  primary key (empresa_id, key)
);

-- Migração de quem já usava a versão de uma empresa só
alter table public.kv add column if not exists empresa_id uuid references public.empresas on delete cascade;
do $$
declare e uuid; n text;
begin
  select id into e from public.empresas where legado limit 1;
  if e is null and (exists (select 1 from public.profiles where empresa_id is null)
                    or exists (select 1 from public.kv where empresa_id is null)) then
    select coalesce(nullif(trim(value->>'contratada'), ''), 'Minha empresa') into n
      from public.kv where key = 'cfg' limit 1;
    insert into public.empresas (nome, legado) values (coalesce(n, 'Minha empresa'), true) returning id into e;
  end if;
  if e is not null then
    update public.profiles set empresa_id = e where empresa_id is null;
    update public.kv set empresa_id = e where empresa_id is null;
  end if;
end $$;
delete from public.kv where empresa_id is null;
alter table public.kv alter column empresa_id set default public.minha_empresa();
alter table public.kv alter column empresa_id set not null;
do $$
begin
  if not exists (
    select 1 from pg_constraint c join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any (c.conkey)
    where c.conrelid = 'public.kv'::regclass and c.contype = 'p' and a.attname = 'empresa_id') then
    alter table public.kv drop constraint kv_pkey;
    alter table public.kv add primary key (empresa_id, key);
  end if;
end $$;
drop index if exists public.kv_updated_idx;
create index if not exists kv_updated_idx on public.kv (empresa_id, updated_at);

create or replace function public.kv_carimbo() returns trigger
language plpgsql as $$
begin new.updated_at := clock_timestamp(); return new; end $$;
drop trigger if exists kv_carimbo on public.kv;
create trigger kv_carimbo before insert or update on public.kv
  for each row execute function public.kv_carimbo();

-- ---------- RDO enviado ao cliente: travado para sempre ----------
-- Depois que o aprovador marca "enviado ao cliente", o servidor recusa qualquer alteração nas linhas daquele dia
-- (atividades, efetivo, clima, aprovação). O arquivo de fotos (chave dia/ph/...) continua guardando as fotos.
-- Quem usa o painel do Supabase (SQL Editor) ou a chave de serviço não é afetado.
create or replace function public.kv_trava_cliente() returns trigger
language plpgsql security definer set search_path = public as $$
declare dt text; st text;
begin
  if auth.uid() is null or coalesce(auth.role(), '') = 'service_role' then return new; end if;
  dt := split_part(new.key, '/', 1);
  if dt !~ '^\d{4}-\d{2}-\d{2}$' or split_part(new.key, '/', 2) = 'ph' then return new; end if;
  select value->>'st' into st from public.kv
   where empresa_id = new.empresa_id and key = dt || '/apr' and deleted = false;
  if st = 'cliente' then
    raise exception 'RDO enviado ao cliente não pode ser alterado.' using errcode = 'P0001';
  end if;
  return new;
end $$;
drop trigger if exists kv_trava_cliente on public.kv;
create trigger kv_trava_cliente before insert or update on public.kv
  for each row execute function public.kv_trava_cliente();

-- ---------- Perfis: administrador, aprovador, elaborador (enc) e visualizador ----------
do $$
declare c text;
begin
  for c in select conname from pg_constraint
           where conrelid = 'public.profiles'::regclass and contype = 'c' and pg_get_constraintdef(oid) ilike '%role%' loop
    execute format('alter table public.profiles drop constraint %I', c);
  end loop;
  alter table public.profiles add constraint profiles_role_check check (role in ('admin','apr','enc','vis'));
end $$;

-- ---------- Obras: cada obra é um "espaço" (empresas); a pessoa pode ter acesso a várias ----------
create table if not exists public.acessos (
  user_id uuid not null references auth.users on delete cascade,
  empresa_id uuid not null references public.empresas on delete cascade,
  role text not null default 'enc' check (role in ('admin','apr','enc','vis')),
  pode_gerar boolean not null default false,
  so_dia boolean not null default false,
  primary key (user_id, empresa_id)
);
alter table public.acessos enable row level security;
alter table public.empresas add column if not exists grupo_id uuid;
update public.empresas set grupo_id = id where grupo_id is null;
-- quem já existe passa a ter acesso à própria obra
insert into public.acessos (user_id, empresa_id, role, pode_gerar, so_dia)
select id, empresa_id, role, pode_gerar, so_dia from public.profiles where empresa_id is not null
on conflict do nothing;

drop policy if exists "ler meus acessos" on public.acessos;
create policy "ler meus acessos" on public.acessos for select to authenticated using (user_id = auth.uid());
drop policy if exists "ler obras com acesso" on public.empresas;
create policy "ler obras com acesso" on public.empresas for select to authenticated
  using (exists (select 1 from public.acessos a where a.user_id = auth.uid() and a.empresa_id = empresas.id));

-- Troca a obra em que a pessoa está trabalhando agora (só entre as que ela tem acesso)
create or replace function public.trocar_obra(p_empresa uuid) returns void
language plpgsql security definer set search_path = public as $$
declare a public.acessos;
begin
  select * into a from public.acessos where user_id = auth.uid() and empresa_id = p_empresa;
  if not found then raise exception 'sem acesso a esta obra'; end if;
  update public.profiles set empresa_id = a.empresa_id, role = a.role, pode_gerar = a.pode_gerar, so_dia = a.so_dia
   where id = auth.uid();
end $$;
revoke all on function public.trocar_obra(uuid) from public;
grant execute on function public.trocar_obra(uuid) to authenticated;

-- Procura o usuário pelo e-mail (só a função do servidor usa)
create or replace function public.uid_por_email(e text) returns uuid
language sql stable security definer set search_path = public, auth as $$
  select id from auth.users where lower(email) = lower(e) limit 1
$$;
revoke all on function public.uid_por_email(text) from public, anon, authenticated;
grant execute on function public.uid_por_email(text) to service_role;

-- Quem pode alterar dados: todos, menos o visualizador
create or replace function public.pode_editar() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and empresa_id is not null and role <> 'vis')
$$;

-- ---------- Convites para criar empresa nova ----------
create table if not exists public.convites (
  codigo text primary key,
  observacao text not null default '',
  usado_em timestamptz,
  empresa_id uuid references public.empresas on delete set null,
  criado_em timestamptz not null default now()
);
alter table public.convites enable row level security;   -- sem políticas: só o servidor acessa

-- ---------- Regras de acesso (cada empresa só enxerga os próprios dados) ----------
drop policy if exists "ler perfis" on public.profiles;
create policy "ler perfis" on public.profiles for select to authenticated
  using (id = auth.uid() or empresa_id = public.minha_empresa());
drop policy if exists "ler empresa" on public.empresas;
create policy "ler empresa" on public.empresas for select to authenticated
  using (id = public.minha_empresa());

alter table public.kv enable row level security;
drop policy if exists "kv ler" on public.kv;
drop policy if exists "kv inserir" on public.kv;
drop policy if exists "kv atualizar" on public.kv;
create policy "kv ler" on public.kv for select to authenticated
  using (empresa_id = public.minha_empresa());
-- A configuração da obra (chave 'cfg') só o administrador da empresa altera.
create policy "kv inserir" on public.kv for insert to authenticated
  with check (empresa_id = public.minha_empresa() and public.pode_editar() and (key <> 'cfg' or public.eh_admin()));
create policy "kv atualizar" on public.kv for update to authenticated
  using (empresa_id = public.minha_empresa() and public.pode_editar() and (key <> 'cfg' or public.eh_admin()))
  with check (empresa_id = public.minha_empresa() and public.pode_editar() and (key <> 'cfg' or public.eh_admin()));

-- ---------- Fotos (arquivos), em pasta privada, uma subpasta por empresa ----------
insert into storage.buckets (id, name, public) values ('fotos', 'fotos', false)
on conflict (id) do nothing;
drop policy if exists "fotos ler" on storage.objects;
drop policy if exists "fotos enviar" on storage.objects;
drop policy if exists "fotos trocar" on storage.objects;
drop policy if exists "fotos apagar" on storage.objects;
create or replace function public.pasta_da_empresa(nome text) returns boolean
language sql stable security definer set search_path = public as $$
  select (split_part(nome, '/', 1) = public.minha_empresa()::text)
      or (split_part(nome, '/', 1) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
          and exists (select 1 from public.empresas where id = public.minha_empresa() and legado))
$$;
create policy "fotos ler" on storage.objects for select to authenticated
  using (bucket_id = 'fotos' and public.pasta_da_empresa(name));
create policy "fotos enviar" on storage.objects for insert to authenticated
  with check (bucket_id = 'fotos' and public.pasta_da_empresa(name) and public.pode_editar());
create policy "fotos trocar" on storage.objects for update to authenticated
  using (bucket_id = 'fotos' and public.pasta_da_empresa(name) and public.pode_editar());
create policy "fotos apagar" on storage.objects for delete to authenticated
  using (bucket_id = 'fotos' and public.pasta_da_empresa(name) and public.pode_editar());

-- ---------- Para liberar uma empresa nova ----------
-- Crie um código de convite (troque o texto) e passe para o responsável pela empresa:
--   insert into public.convites (codigo, observacao) values ('CODIGO-DA-EMPRESA', 'Nome da empresa');
-- Cada código vale para uma única empresa.
