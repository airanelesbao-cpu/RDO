// Copia o app (a pasta de cima) para loja/www, que é o que vai dentro do aplicativo.
// Uso: node preparar.js
const fs = require('fs'), path = require('path');
const origem = path.resolve(__dirname, '..'), destino = path.join(__dirname, 'www');
const arquivos = ['index.html', 'config.js', 'native.js', 'privacidade.html', 'termos.html', 'manifest.webmanifest'];
const pastas = ['lib', 'icons'];
fs.rmSync(destino, { recursive: true, force: true });
fs.mkdirSync(destino, { recursive: true });
for (const a of arquivos) {
  const o = path.join(origem, a);
  if (!fs.existsSync(o)) { console.error('FALTA o arquivo ' + a + ' na pasta do app (' + origem + ').'); process.exit(1); }
  fs.copyFileSync(o, path.join(destino, a));
}
for (const p of pastas) fs.cpSync(path.join(origem, p), path.join(destino, p), { recursive: true });
const cfg = fs.readFileSync(path.join(destino, 'config.js'), 'utf8');
const avisos = [];
if (/COLE_AQUI/.test(cfg)) avisos.push('config.js ainda tem COLE_AQUI_A_CHAVE_ANON_PUBLIC: cole a chave "anon public" do Supabase.');
if (/COLOQUE/.test(cfg)) avisos.push('config.js ainda tem os textos "COLOQUE AQUI": preencha seu nome, e-mail e cidade (aparecem na política de privacidade).');
for (const t of cfg.match(/eyJ[\w-]+\.[\w-]+\.[\w-]+/g) || []) {
  try { if (JSON.parse(Buffer.from(t.split('.')[1], 'base64').toString()).role === 'service_role') avisos.push('config.js contém a chave service_role. NUNCA coloque essa chave no app.'); } catch (e) {}
}
console.log('Pasta www pronta (' + fs.readdirSync(destino).length + ' itens).');
avisos.forEach(a => console.log('ATENÇÃO: ' + a));
if (avisos.some(a => /service_role|COLE_AQUI/.test(a))) process.exit(1);
