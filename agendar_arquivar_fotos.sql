-- Agenda a limpeza das fotos antigas do Supabase: todo dia às 10h (Cuiabá = 14:00 UTC), 3 chamadas (10h00, 10h10, 10h20).
-- Só apaga fotos de RDOs já enviados ao cliente há mais de 60 dias, e só depois de confirmar (ou subir) a cópia no Drive.
-- Usa o mesmo CRON_SECRET da verificação das respostas. Cole no SQL Editor do Supabase e execute.
create extension if not exists pg_cron;
create extension if not exists pg_net;
select cron.unschedule('rdo-arquivar-fotos') where exists (select 1 from cron.job where jobname='rdo-arquivar-fotos');
select cron.schedule('rdo-arquivar-fotos', '0,10,20 14 * * *', $$
  select net.http_post(
    url := 'https://nozzpfozevjynsqvzrgn.supabase.co/functions/v1/elaborar',
    headers := '{"Content-Type":"application/json","Authorization":"Bearer sb_publishable_v-QRJK0jY4BxfyQXB3a_-Q_iE0cxewQ","x-cron-secret":"Q5spSObahB1cMRzO0VPhFdty87q7gQEk"}'::jsonb,
    body := '{"acao":"arquivar-fotos"}'::jsonb,
    timeout_milliseconds := 60000
  );
$$);
-- Para desligar: select cron.unschedule('rdo-arquivar-fotos');
