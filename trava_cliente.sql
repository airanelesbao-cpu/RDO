-- Cole este arquivo inteiro no SQL Editor do Supabase e clique em Run.
-- Trava no servidor os RDOs enviados ao cliente.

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
