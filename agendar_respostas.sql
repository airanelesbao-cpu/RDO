-- Agenda a verificação automática das respostas dos clientes: todo dia às 9h (Cuiabá = 13:00 UTC).
-- Roda 6 vezes seguidas (13:00 a 13:25 UTC) porque cada chamada guarda poucas respostas, para não estourar o limite do servidor.
-- ANTES: em Edge Functions > Secrets, crie CRON_SECRET com o valor abaixo (o mesmo que está neste arquivo).
-- Cole tudo no SQL Editor do Supabase e execute.
create extension if not exists pg_cron;
create extension if not exists pg_net;
select cron.unschedule('rdo-respostas') where exists (select 1 from cron.job where jobname='rdo-respostas');
select cron.schedule('rdo-respostas', '0,5,10,15,20,25 13 * * *', $$
  select net.http_post(
    url := 'https://nozzpfozevjynsqvzrgn.supabase.co/functions/v1/elaborar',
    headers := '{"Content-Type":"application/json","Authorization":"Bearer sb_publishable_v-QRJK0jY4BxfyQXB3a_-Q_iE0cxewQ","x-cron-secret":"Q5spSObahB1cMRzO0VPhFdty87q7gQEk"}'::jsonb,
    body := '{"acao":"respostas"}'::jsonb,
    timeout_milliseconds := 60000
  );
$$);
-- Para testar agora, sem esperar as 9h:
-- select net.http_post(url := 'https://nozzpfozevjynsqvzrgn.supabase.co/functions/v1/elaborar', headers := '{"Content-Type":"application/json","Authorization":"Bearer sb_publishable_v-QRJK0jY4BxfyQXB3a_-Q_iE0cxewQ","x-cron-secret":"Q5spSObahB1cMRzO0VPhFdty87q7gQEk"}'::jsonb, body := '{"acao":"respostas"}'::jsonb);
-- Para desligar: select cron.unschedule('rdo-respostas');
