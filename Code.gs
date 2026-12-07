/**
 * RDO Digital: guarda no Google Drive o PDF, o Excel e o e-mail enviado ao cliente.
 * Este script roda na SUA conta Google (dona das pastas). O servidor do RDO manda os arquivos para ele.
 *
 * Em "Configurações do projeto" > "Propriedades do script", crie três propriedades:
 *   TOKEN         = uma senha longa inventada por você (a mesma vai no segredo DRIVE_SCRIPT_TOKEN do Supabase)
 *   PASTA_DIARIO  = ID da pasta "04. Diário de obra"        (o trecho final do endereço, depois de /folders/)
 *   PASTA_EMAIL   = ID da pasta "01.Enviado Diase"          (idem)
 *
 * Os arquivos vão para <04. Diário de obra>/MM-AAAA/<nome>. A pasta do mês é criada sozinha;
 * se o arquivo já existir (RDO gerado de novo), o antigo vai para a lixeira.
 * O e-mail vai para <01.Enviado Diase> como "NN. <assunto> DD-MM-AA.eml", com NN seguindo a sequência da pasta.
 */
const MAX_BYTES = 30 * 1024 * 1024;

function resposta_(o) {
  return ContentService.createTextOutput(JSON.stringify(o)).setMimeType(ContentService.MimeType.JSON);
}

function doGet() { return resposta_({ ok: true, msg: 'RDO Drive ativo' }); }

function doPost(e) {
  try {
    const p = PropertiesService.getScriptProperties();
    const tok = p.getProperty('TOKEN');
    const b = JSON.parse(e.postData.contents);
    if (!tok || b.token !== tok) return resposta_({ erro: 'não autorizado' });
    const bytes = Utilities.base64Decode(String(b.dados || ''));
    if (!bytes.length || bytes.length > MAX_BYTES) return resposta_({ erro: 'arquivo vazio ou grande demais' });
    const nome = String(b.nome || '').replace(/[\\\/:*?"<>|\r\n]+/g, '_').slice(0, 150);
    if (!nome) return resposta_({ erro: 'nome inválido' });

    if (b.acao === 'arquivo') {
      if (!/^\d{2}-\d{4}$/.test(b.mes || '')) return resposta_({ erro: 'mês inválido' });
      const raiz = DriveApp.getFolderById(p.getProperty('PASTA_DIARIO'));
      const it = raiz.getFoldersByName(b.mes);
      const pasta = it.hasNext() ? it.next() : raiz.createFolder(b.mes);
      const velhos = pasta.getFilesByName(nome);
      while (velhos.hasNext()) velhos.next().setTrashed(true);
      const f = pasta.createFile(Utilities.newBlob(bytes, String(b.mime || 'application/octet-stream'), nome));
      return resposta_({ ok: true, nome, id: f.getId() });
    }
    if (b.acao === 'email') {
      const pasta = DriveApp.getFolderById(p.getProperty('PASTA_EMAIL'));
      let mx = 0;
      const todos = pasta.getFiles();
      while (todos.hasNext()) { const m = /^(\d{1,4})\s*\./.exec(todos.next().getName()); if (m) mx = Math.max(mx, Number(m[1])); }
      const nn = String(mx + 1).padStart(2, '0');
      const final = nn + '. ' + nome + '.eml';
      const f = pasta.createFile(Utilities.newBlob(bytes, 'message/rfc822', final));
      return resposta_({ ok: true, nome: final, id: f.getId() });
    }
    return resposta_({ erro: 'ação inválida' });
  } catch (err) {
    return resposta_({ erro: String(err && err.message || err).slice(0, 200) });
  }
}
