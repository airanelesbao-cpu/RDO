# RDO Digital: app para várias empresas

Um único app, instalado uma vez, atende **várias empresas**. Cada empresa tem os próprios dados, usuários, logos e obra, e **uma não enxerga a outra**. Nada de nenhuma empresa vem de fábrica no app: cada administrador preenche o cadastro da empresa **uma única vez**, na primeira vez que entra.

O que o app faz:

- Cada pessoa entra com **e-mail e senha próprios** (iPhone ou Android).
- Os encarregados da mesma empresa trabalham no **mesmo RDO do dia**: o que um lança, os outros veem na hora. Cada atividade mostra quem lançou.
- Fluxo da atividade: **Local → Disciplina → Andamento → Atividade → descrição técnica pelo Claude → fotos da atividade**.
- Fotos tiradas pela câmera do app saem com **logo da empresa, data/hora e nome da obra**. A data usa o **idioma do celular** de quem tirou a foto (ou um idioma fixo, se o administrador preferir). Fonte, tamanho, cor, posição e tamanho da logo são configuráveis em **Configurações > Foto: carimbo**, com prévia.
- Tudo que configura a empresa fica na **engrenagem** no canto superior esquerdo (menu lateral): Empresa e obra, Logos, Equipe, Funções e equipamentos, Locais e atividades, Usuários e Foto: carimbo. Só o administrador vê essas opções.
- Depois de tirar uma foto, o app oferece **Salvar na galeria** (Fotos da Apple / Google Fotos): abre o menu de compartilhar do celular e basta escolher "Salvar imagem" ou o app de fotos. Um site instalado não consegue gravar na galeria sozinho, sem esse toque; na versão de loja (aplicativo nativo) isso pode ser automático.
- O **PDF e o Excel** saem no modelo do RDO, com o nome e as logos da empresa.
- Permissões por usuário: **Administrador** (tudo), **Gera PDF e Excel** e **Só aba Dia**. O administrador cria e gerencia os usuários dentro do próprio app, em **Configurações (engrenagem) > Usuários**.
- Sem sinal na obra? Dá para lançar normalmente; o app envia quando a internet voltar.

Contas necessárias (todas suas, como dono do app): **Supabase** (banco), **Netlify** (endereço) e **Anthropic Console** (Claude escrevendo as descrições; pago por uso).

---

## A) Se você já usava a versão de uma empresa só (atualização)

Faça **nesta ordem**. Os dados atuais são mantidos: passam a pertencer a uma empresa criada automaticamente (a que já usa o app hoje) e você continua administrador dela, sem passar pela tela de primeira configuração.

1. **Banco (obrigatório de novo, há perfis e obras novos):** no Supabase, **SQL Editor** > **New query**, cole **todo** o `supabase/schema.sql` e clique em **Run** ("Success").
2. **Servidor:** em **Edge Functions** > **elaborar** > **Code**, apague o conteúdo, cole o novo `supabase/functions/elaborar/index.ts` e clique em **Deploy**. (A chave `ANTHROPIC_API_KEY` que já está em Secrets continua valendo.)
3. **App:** troque o `index.html` da pasta do app pelo novo, e mantenha `manifest.webmanifest` (o novo tem o nome genérico "RDO Digital"). Arraste a pasta inteira no Netlify (**Deploys**).
4. Nos celulares, feche e abra o app. Se ainda aparecer o antigo, feche e abra de novo.

Pronto. Os usuários que você já tinha continuam entrando com o mesmo e-mail e senha.

## B) Instalação do zero

1. **Supabase:** crie o projeto, abra **SQL Editor**, cole todo o `supabase/schema.sql` e **Run**.
2. **config.js:** em **Project Settings** > **API**, copie **Project URL** e a chave **anon public** e cole nos dois campos de `config.js`.
3. **Login:** em **Authentication** > **Sign In / Providers**, mantenha **Email** ligado e **desligue** "Allow new users to sign up" (as contas são criadas pelo app, não por cadastro aberto).
4. **Claude:** em https://console.anthropic.com crie uma chave de API (defina um limite mensal). No Supabase: **Edge Functions** > **Deploy a new function** > **Via Editor**, nome **elaborar**, cole `supabase/functions/elaborar/index.ts` e **Deploy**. Em **Secrets** adicione `ANTHROPIC_API_KEY`.
5. **Netlify:** arraste a pasta do app em https://app.netlify.com/drop.
6. **Celulares:** iPhone, no **Safari**: Compartilhar > **Adicionar à Tela de Início**. Android, no Chrome: **⋮** > **Instalar app**.

## Como liberar uma empresa nova

1. No Supabase, **SQL Editor**, crie um código de convite (um por empresa; troque o texto):

```sql
insert into public.convites (codigo, observacao) values ('CODIGO-DA-EMPRESA', 'Nome da empresa');
```

2. Passe para o responsável da empresa o endereço do app e esse código.
3. Ele abre o app, toca em **Criar conta da minha empresa** e informa: código, nome da empresa, o nome dele, e-mail e senha. Ele vira o **administrador** da empresa.
4. Na primeira entrada, aparece a **configuração inicial** (empresa, cliente, obra, início, prazo, logos). Ele preenche uma vez e conclui.
5. Depois, em **Configurações (engrenagem) > Usuários**, ele cria o login de cada encarregado (nome, e-mail, senha inicial) e define as permissões. Em **Configurações (engrenagem)**, cadastra equipe, funções, equipamentos e locais.

Cada código vale para **uma** empresa e só pode ser usado uma vez. Sem código, ninguém cria empresa.

## Menu lateral

Não há mais as abas Dia e Gerar. **Novo RDO** abre direto a página do dia (no celular, o botão fica no topo do menu). Os botões **PDF** e **Excel** ficam no cartão de situação do RDO, no canto direito. No computador o arquivo é baixado na hora; no celular aparece o botão para salvar ou compartilhar.

No computador o menu fica fixo à esquerda; no celular abre pelo botão de três traços no topo.

- **RDOs:** tabela de todos os RDOs (RDO, data, atividades, efetivo, fotos, status, versão) com filtros de período, palavra-chave e situação. Marque os RDOs que quiser e exporte a seleção em CSV, XLSX ou PDF. Situações: em preenchimento, enviado para aprovação, aprovado, **enviado ao cliente** ou reprovado. Depois de aprovado, o aprovador marca "Marcar como enviado ao cliente" na barra do dia.
- **Excluir RDO:** na tabela de RDOs, os três pontinhos no fim da linha abrem "Excluir RDO" (com confirmação). O administrador exclui qualquer RDO; os demais só os que estão em preenchimento ou reprovados. As fotos do dia continuam guardadas em Fotografias.
- **Dashboard:** indicadores do período (7 dias, 30 dias, mês ou tudo): RDOs, prazo, efetivo por dia, disciplinas, equipamentos, funções e situação dos RDOs.
- **Histórico:** linha do tempo de envios, aprovações, reprovações e envios ao cliente, com filtros e busca.
- **Atividades:** todas as atividades de todos os dias, com busca por palavra-chave, período e disciplina, e exportação em CSV, XLSX ou PDF.
- **Recursos:** botão **Copiar** no quadro de efetivo (texto pronto para colar no WhatsApp); lista dos equipamentos com a quantidade do dia (botões − e +) e, embaixo, a mão de obra presente por função (indireta e direta, sem funções zeradas). Cada quadro tem um botão no canto que leva ao cadastro em Configurações.
- **Fotografias:** guarda, dentro do app, todas as fotos inseridas nos RDOs, em uma pasta por data. Se uma foto for apagada da atividade, ela continua na pasta (marcada como "Removida da atividade") e o arquivo não é apagado do servidor. Dá para baixar uma foto ou a pasta inteira (ZIP). A opção "Oferecer salvar as fotos da câmera na galeria" só vale para o celular.
- **Busca no topo:** digite e tecle Enter. Data ou dia da semana leva aos RDOs; qualquer outro texto leva às Atividades.
- **Configurações:** tudo o que precisa ser preenchido, em abas: Obra e logos (obras, empresa, cidade, prazo, logos); Equipe e recursos (cadastro de pessoas e **marcação de presença do dia**, funções e equipamentos em tabelas (função, tipo direta/indireta, pessoas, dias de uso, se está ativa nos últimos 30 dias) com exportação, locais; quem não é administrador vê só a presença); Carimbo das fotos; Minha conta (assinatura).
- **Usuários:** criar usuários e definir o perfil de cada um (Administrador, Aprovador, Elaborador ou Visualizador).

Mão de obra direta/indireta agora é definida só na função (antes havia também uma opção por pessoa).

Quem não é administrador vê RDOs, Dashboard, Histórico, Atividades, Recursos, Fotografias e Configurações (minha conta e troca de obra).

## RDO enviado ao cliente: travado para sempre

Depois de aprovado e marcado como "enviado ao cliente", o RDO não pode mais ser alterado, reaberto nem excluído por ninguém, nem pelo administrador. O PDF e o Excel continuam podendo ser gerados. Para o servidor também recusar qualquer alteração (e não só o app), rode uma vez o arquivo `supabase/trava_cliente.sql` no SQL Editor do Supabase. O `schema.sql` completo já inclui esse trecho.

## Perfis de usuário (Configurações > Usuários)

- **Administrador:** tudo, incluindo usuários, configurações da obra, criar novas obras e reabrir RDO aprovado.
- **Aprovador:** confere os RDOs, pode editar e remover fotos enquanto confere, aprova ou reprova (com motivo). Não altera configurações nem usuários.
- **Elaborador:** preenche o RDO e envia para aprovação. Depois de enviado, fica bloqueado; se for reprovado, volta a editar. Dias passados ficam bloqueados. Opções: "Gera PDF e Excel" e "Só aba Dia".
- **Visualizador:** só acompanha (dias, fotos, equipe, PDF/Excel). Não edita nada.

## Fluxo de aprovação

Elaborador toca **Enviar para aprovação** > Aprovador vê o aviso no topo do dia > **Aprovar** (confirma em 2 toques) ou **Reprovar** com motivo > ao aprovar, o RDO gera um **código de validação** (hash SHA-256 do conteúdo) e fica travado. Se alguém reabrir, vira **Versão 2**, com histórico de tudo (quem, quando, motivo). Em **RDOs** (menu) há a lista com a etiqueta de cada dia e busca.

## Várias obras (administrador de terceiros)

Cada obra é uma empresa/workspace separada. Em **Configurações > Obras**, o administrador vê as obras a que tem acesso, troca entre elas e cria **Nova obra** (copia contratada, logo, categorias de efetivo/equipamentos). Para dar acesso a alguém em outra obra, crie o usuário nela com o mesmo e-mail: ele passa a ter as duas e escolhe em Obras.

## Limites desta versão

- O bloqueio de edição é feito no aplicativo (o banco só impede o Visualizador de gravar). Para bloqueio total no servidor seria preciso um passo adicional.
- Logos e fotos do RDO aprovado ficam registrados no momento da aprovação.
- Dashboard, Histórico e Atividades leem todos os dias da obra de uma vez (até 40 mil registros) e guardam o resultado por 1 minuto.
- As exportações de listas (CSV, XLSX, PDF) são independentes do RDO: o PDF e o Excel do RDO continuam no modelo e não mudaram.

## Onde salvar o PDF e o Excel

Ao gerar, cada pessoa escolhe onde guardar o arquivo, sem precisar de conta Google:

- **Computador/notebook (Chrome ou Edge):** o botão **Salvar em… (escolher a pasta)** abre a janela para escolher pasta e nome. No Firefox e no Safari do computador, o arquivo vai para a pasta de downloads do navegador (nas opções do navegador dá para ativar "perguntar onde salvar").
- **iPhone e Android:** o botão **Salvar ou compartilhar** abre o menu do celular. Dali dá para salvar em **Arquivos** (iPhone), na pasta do aparelho, no Google Drive, no iCloud, mandar por WhatsApp, e-mail e outros.
- Em qualquer aparelho, o botão **Baixar direto** salva sem perguntar.

## Segurança e isolamento

- Os dados de cada empresa ficam separados no banco por regras do próprio Supabase: um usuário só lê e grava o que é da sua empresa, inclusive as fotos.
- A chave da Anthropic e a chave de serviço do Supabase ficam só no servidor (função **elaborar**), nunca no app nem no celular. Não cole essas chaves em lugar nenhum.
- A criação de usuários e de empresas passa pela função **elaborar**, que confere quem está pedindo.
- Ao entrar com outra empresa no mesmo aparelho, o app apaga os dados guardados da anterior.

## Custos e limites

- Supabase gratuito: 500 MB de banco e 1 GB de arquivos, **divididos entre todas as empresas**. Com várias empresas, o plano Pro (US$ 25/mês) é recomendado. O plano gratuito pausa o projeto após 7 dias sem uso (use **Restore** no painel).
- Anthropic: cada descrição custa uma fração de centavo, na sua conta. Defina um limite mensal no Console.
- A previsão do tempo usa o serviço gratuito Open-Meteo, que é para uso não comercial; para uso comercial intenso, contrate o plano deles.

## Arquivos do pacote

| Arquivo | Para que serve |
|---|---|
| `index.html` | O app inteiro |
| `config.js` | Endereço e chave pública do seu Supabase (você preenche) |
| `manifest.webmanifest`, `sw.js`, `icons/` | Deixam o app instalável |
| `lib/` | Bibliotecas de PDF e Excel |
| `supabase/schema.sql` | Banco, permissões por empresa e pasta de fotos |
| `supabase/functions/elaborar/` | Servidor: Claude, criação de empresas e de usuários |

## Funcionamento sem internet
- Abra o app **uma vez com internet** depois de instalar ou atualizar. Daí em diante ele abre e funciona sem sinal.
- Sem sinal: dá para preencher o dia, tirar fotos, gerar PDF e Excel. Tudo fica guardado no aparelho e sobe sozinho quando o sinal volta.
- A descrição técnica do Claude precisa de internet. Sem sinal, o app guarda o pedido e elabora sozinho quando a internet voltar.
- Quando sair versão nova, aparece "Nova versão: atualizar" no topo.
- Em iPhone, use o app instalado na tela inicial (não a aba do Safari), para o iOS não apagar os dados guardados.

## Lojas de aplicativos (Google Play e App Store)
A pasta `loja/` empacota este mesmo app para as lojas. Comece por `loja/LEIA-ME-LOJA.md`. Os textos e respostas para os formulários das lojas estão em `loja/FICHA-DAS-LOJAS.md`, e as capturas de tela em `loja/capturas/`.
Antes: preencha no `config.js` os campos `RESPONSAVEL_NOME`, `CONTATO_EMAIL` e `FORO_CIDADE` (aparecem na política de privacidade e nos termos), e publique de novo a função `elaborar` (ganhou a exclusão de conta).

## Escolher onde salvar o PDF / Excel
No computador (Chrome, Edge, Opera) ao clicar em **PDF** ou **Excel** abre a janela "Salvar como" para escolher a pasta e o nome; o arquivo é gerado e gravado ali. Se cancelar a janela, nada é gerado. Em Firefox/Safari o arquivo vai para a pasta Downloads; no celular aparece o botão "Salvar ou compartilhar".
Fotos (botões "Salvar fotos…" e ZIP da página Fotografias) e exportações das listas (CSV/Excel/PDF) também abrem a escolha de pasta/nome no computador.

## Recursos (ordem atual)
Efetivo (resumo) → Cadastro da equipe e presença → Resumo de equipamentos e veículos → Equipamentos e veículos (quantidades). Em Configurações ficam só Obra, Quadros e locais, Carimbo e Conta. Fotos de outros usuários são baixadas automaticamente (com novas tentativas se a rede falhar).

## Envio do RDO por e-mail (PDF ao cliente, Excel ao coordenador)
Na página do dia, no cartão de situação: **✉ Enviar PDF ao cliente** (aparece quando o RDO está aprovado) e **✉ Enviar Excel ao coordenador** (a qualquer momento). O app mostra para quem vai e pede confirmação; o servidor gera o e-mail com o arquivo anexado. Quem enviou recebe as respostas.

**Configurar uma vez (administrador):**
1. Crie uma conta em https://resend.com, adicione o domínio da empresa (ex.: potenciaengenharia.com.br) e coloque no DNS os registros que ele mostrar até ficar "Verified". Crie uma chave de API (API Keys).
2. No Supabase: **Edge Functions > Secrets** (ou Project Settings > Edge Functions), crie dois segredos: `RESEND_API_KEY` (a chave do Resend) e `MAIL_FROM` (ex.: `RDO Potência <rdo@potenciaengenharia.com.br>`). Não cole a chave em chat, no app nem no config.js.
3. Em **Edge Functions > elaborar > Code**, cole o novo `supabase/functions/elaborar/index.ts` e clique em **Deploy**.
4. No app: **Configurações > Obra e logos > Envio por e-mail**: e-mails do cliente e do coordenador (vários, separados por vírgula), assunto e texto. Variáveis: {obra} {obraCurta} {contratada} {contratante} {data} {rdo} {usuario}.
Os destinatários vêm sempre dessa configuração (só o administrador altera). O arquivo é enviado ao servidor só para anexar e apagado em seguida.

**Atualização do envio:** os botões **Enviar PDF** e **Enviar Excel** aparecem só para administrador e aprovador, depois que o RDO é aprovado. Quando os dois e-mails forem enviados, o RDO é travado sozinho (status "Enviado ao cliente"). No texto do e-mail escreva `{rdo}` onde vai o número do RDO (ex.: "diário de obra n° {rdo} da {contratada}"): o app troca pelo número do dia a cada envio, então o texto não precisa ser mudado todo dia.

### Envio por SMTP (Outlook/Microsoft 365 ou Gmail) em vez do Resend
No Supabase, em **Edge Functions > Secrets**, crie: `SMTP_HOST` (Outlook/Microsoft 365: `smtp.office365.com`; Gmail: `smtp.gmail.com`), `SMTP_PORT` (`587`), `SMTP_USER` (o e-mail completo da conta que envia) e `SMTP_PASS` (a senha, ou senha de app no Gmail). `MAIL_FROM` é opcional e, se usado, precisa ter o mesmo endereço do `SMTP_USER`. Depois publique de novo a função elaborar. Atenção: a Microsoft está desligando a senha comum no SMTP do Microsoft 365 (padrão desligado a partir de dez/2026); se der erro "550 5.7.30", o administrador do Microsoft 365 precisa liberar "SMTP autenticado" para a caixa, ou use uma conta Gmail só para o sistema (senha de app).

## Visualizar antes de aprovar/enviar
Na página do dia, no cartão de situação, **👁 Visualizar PDF** e **👁 Visualizar Excel** abrem o relatório na tela (sem baixar nada), para o aprovador conferir. No computador o PDF abre no leitor do navegador; no celular e no Excel o app desenha as páginas do relatório (as mesmas que vão no arquivo).

Segredo opcional `MAIL_REPLY_TO`: endereço para onde vão as respostas dos e-mails (ex.: `airan@potenciaeng.com.br`). Sem ele, as respostas vão para o e-mail de quem enviou pelo app.
Para o remetente ser um endereço do domínio da empresa, o ideal é usar o SMTP do próprio domínio (`SMTP_HOST` = servidor de e-mail da empresa, `SMTP_USER` = a caixa, ex.: `rdo@potenciaeng.com.br`, `SMTP_PASS` = a senha dela), criada pela TI.

**Cópia oculta (Cco):** em Configurações > Obra e logos > Envio por e-mail, o campo "E-mail(s) em cópia oculta" recebe uma cópia de todo envio (PDF e Excel) sem aparecer para o cliente nem para o coordenador. Precisa publicar a função elaborar atualizada.

**Com cópia (Cc):** há um campo Cc para o PDF e outro para o Excel (pessoas diferentes em cada envio), além do Cco.

## Novidades (DDS, domingo, envio único, destravar, Google Drive)
- **DDS:** a 1ª atividade de todo dia é fixa (DDS): só tem o tema do dia e as fotos. No relatório sai "DDS geral <contratante>: tema;".
- **Domingo:** o app pergunta "Houve atividades de campo hoje?". Sim libera as atividades; Não zera o efetivo e o relatório mostra "1. Sem efetivo.".
- **Enviar PDF e Excel:** um botão só (PDF ao cliente, Excel ao coordenador, com os Cc de cada um). Quando os dois saem, o RDO é travado.
- **Destravar:** no RDO travado, administrador/aprovador usa "Destravar com senha". A senha é conferida no servidor (padrão `potctr`; para trocar, crie o segredo `DESTRAVA_SENHA`). O RDO volta para preenchimento em nova versão e o histórico registra.
- **Google Drive (opcional):** ao enviar, o servidor grava o PDF/Excel em `04. Diário de obra/MM-AAAA` e o e-mail enviado ao cliente (.eml) em `00. E-mail Diase/01.Enviado Diase` (numerado `NN. RES_Diário de obra DD-MM-AA.eml`). Se o Drive falhar, o e-mail já enviado não é afetado e o app avisa.
  Configuração única: (1) console.cloud.google.com: crie um projeto, ative a **Google Drive API**, crie credenciais **ID do cliente OAuth** (tipo aplicativo da Web) e publique a tela de consentimento ("Em produção"); (2) com o OAuth Playground (developers.google.com/oauthplayground, usando seu próprio ID/segredo, escopo `https://www.googleapis.com/auth/drive`) gere o **refresh token**; (3) no Supabase > Edge Functions > Secrets crie `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REFRESH_TOKEN`, `DRIVE_PASTA_DIARIO` (id da pasta "04. Diário de obra", no link da pasta depois de /folders/), `DRIVE_PASTA_EMAIL` (id da pasta "01.Enviado Diase") e, opcionalmente, `DRIVE_EMPRESA_ID`. Nunca cole esses valores no app nem no chat.


## Respostas do cliente no e-mail (Microsoft 365) → pasta "Respondidos Diase"

Ao enviar o RDO (botão "Enviar PDF e Excel"), o app pede ao servidor que confira a caixa de entrada: qualquer e-mail recebido nos últimos 60 dias de um endereço (ou domínio) do cliente cadastrado em Configurações, que cite o número do RDO no assunto ou no começo do texto, é salvo como `.msg` na pasta "Respondidos Diase" do Drive, com o **mesmo nome do e-mail enviado** daquele RDO (ex.: `93. RES_Diário de obra 01-11-26.msg`; se houver mais de uma resposta, acrescenta `(2)`, `(3)`). Cada mensagem é guardada uma vez só.

Segredos novos no Supabase (Edge Functions > Secrets):

| Segredo | O que é |
|---|---|
| `MS_TENANT_ID` | ID do diretório (locatário) do Microsoft 365 |
| `MS_CLIENT_ID` | ID do aplicativo registrado no Azure |
| `MS_CLIENT_SECRET` | segredo do aplicativo (valor, não o ID do segredo) |
| `MS_MAILBOX` | caixa que recebe as respostas (se faltar, usa `MAIL_FROM`/`SMTP_USER`) |
| `DRIVE_PASTA_RESPONDIDOS` | ID da pasta "Respondidos Diase" no Drive (o trecho final do endereço da pasta) |

Como criar o aplicativo no Azure (uma vez; precisa de um administrador do Microsoft 365):
1. portal.azure.com > Microsoft Entra ID > Registros de aplicativos > Novo registro (nome: "RDO Digital", só este diretório).
2. Em "Permissões de API" > Adicionar > Microsoft Graph > **Permissões de aplicativo** > `Mail.Read` > Conceder consentimento do administrador.
3. Em "Certificados e segredos" > Novo segredo do cliente; copie o **Valor**.
4. Copie "ID do aplicativo (cliente)" e "ID do diretório (locatário)" da tela Visão geral.
5. (Recomendado) Restrinja o aplicativo só à caixa do RDO com uma política de acesso do Exchange (ApplicationAccessPolicy), para ele não ler as demais caixas.

Se algum segredo faltar, o app simplesmente não confere as respostas e o envio funciona normalmente. Publique de novo o `index_elaborar_email.ts` na função `elaborar`.

## Fotos do dia no Google Drive ("07. Fotos da obra")

Ao **enviar o RDO para aprovação**, o app guarda no Drive todas as fotos do dia que aparecem em **Fotografias**, em
`07. Fotos da obra / MM-AAAA / DD-MM-AAAA` (uma pasta nova para cada dia, dentro da pasta do mês, como já era feito).
Os arquivos se chamam `Foto 01 - <atividade>.jpg`, `Foto 02 - ...`. Se o RDO for reenviado, só sobem as fotos que ainda não estão lá.

- Usa o mesmo acesso do Google já configurado (OAuth: GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, GOOGLE_REFRESH_TOKEN). O Apps Script sozinho não serve para isso.
- A pasta "07. Fotos da obra" já está embutida na função (ID 14FDs4bnzXM0SHrt3O_qpyJi-d_lSIsRh). Para usar outra, crie o segredo `DRIVE_PASTA_FOTOS` com o ID da pasta.
- Publique de novo a função `elaborar` com o arquivo `index_elaborar_email.ts` (ação nova: `fotos-drive`).
- Se o Drive não estiver configurado, o app simplesmente não mostra nada; se der erro, mostra o motivo no cartão de aprovação.


## Respostas do cliente lidas por IMAP (e-mail airan@potenciaeng.com.br)
O e-mail da Potência fica em servidor próprio (mail.potenciaeng.com.br), não no Microsoft 365. Por isso a leitura das respostas agora usa IMAP.
1. Publique o novo `index_elaborar_email.ts` (Supabase > Edge Functions > elaborar > Code > Deploy).
2. Em Edge Functions > Secrets confirme `DRIVE_PASTA_RESPONDIDOS` = `1hDehx0CHKkzFMEQj61ZQkRdSKIWba5ql`.
3. Se `SMTP_HOST`, `SMTP_USER` e `SMTP_PASS` já são da caixa airan@potenciaeng.com.br, nada mais é preciso. Caso contrário crie `IMAP_HOST` (mail.potenciaeng.com.br), `IMAP_USER` (airan@potenciaeng.com.br) e `IMAP_PASS` (senha do e-mail).
4. No app: Configurações > Envio por e-mail > "Verificar respostas agora" mostra o resultado (e-mails conferidos / respostas guardadas / erro).
Os segredos `MS_*` (Azure) não são mais necessários.


## Esqueci minha senha
Na tela de entrada há o link "Esqueci minha senha": digite o e-mail no campo e toque no link. O usuário recebe um e-mail do Supabase; ao abrir o link no aparelho, o app mostra a tela para criar a nova senha.
Requisito: o endereço do app (ex.: https://airanelesbao-cpu.github.io/RDO/) deve estar em Supabase > Authentication > URL Configuration > Redirect URLs.


## Envio pela conta de cada pessoa (segredo CONTAS_EMAIL)
Cada usuário pode enviar o RDO pela própria caixa de e-mail: o e-mail sai no nome dele, uma cópia fica na pasta "Enviados" dele, e a resposta do cliente volta para a caixa dele.
1. Em Supabase > Edge Functions > Secrets crie `CONTAS_EMAIL` com um JSON, uma linha por pessoa. A chave é o e-mail de login no app; o valor é a senha da caixa de e-mail:
   {"airan@potenciaeng.com.br":"SENHA","eliezer@potenciaeng.com.br":"SENHA"}
   (se a caixa tiver outro endereço que o login: {"login@x":{"user":"caixa@x","pass":"SENHA"}})
2. Quem não estiver na lista continua enviando pela conta geral (SMTP_USER/SMTP_PASS).
3. A leitura das respostas ("Verificar respostas agora") percorre todas as caixas da lista e guarda cada resposta uma única vez no Drive.
4. `SMTP_HOST` (e `IMAP_HOST`, se for diferente) continuam sendo usados para todas as contas.
5. Se mudar a senha de e-mail de alguém, atualize o JSON.
