# Textos e respostas para as lojas

Revise tudo antes de colar. Troque **NOME** pelo nome que você escolher para o app, caso não seja "RDO Digital".

## Informações básicas
| Campo | Texto |
|---|---|
| Nome (máx. 30) | RDO Digital |
| Subtítulo Apple (máx. 30) | Diário de obra no celular |
| Descrição curta Google (máx. 80) | Diário de obra (RDO) com fotos, equipe e relatório em PDF e Excel. |
| Categoria | Negócios (ou Produtividade) |
| Classificação etária | 4+ / Livre. Sem conteúdo sensível, sem compras no app, sem anúncios. |
| Público-alvo (Google) | Maiores de 18 anos |
| Preço | Grátis |
| Idioma principal | Português (Brasil) |
| Palavras-chave (Apple, máx. 100) | diário de obra,RDO,obra,construção,relatório,fotos,engenharia,encarregado,efetivo,canteiro |
| URL de suporte | endereço do seu site, ou `mailto:` com o seu e-mail |
| URL da política de privacidade | `https://SEU-SITE.netlify.app/privacidade.html` |
| E-mail de contato | o mesmo do `config.js` |

## Descrição completa
**RDO Digital: o diário de obra feito no celular, mesmo sem internet.**

Registre o dia da obra no canteiro e gere o Relatório Diário de Obra (RDO) em PDF e Excel, no mesmo modelo da sua empresa.

**O que você faz no app**
- Registra as atividades do dia por local, disciplina e andamento (iniciando, continuando ou finalizando), e o app escreve a descrição técnica com ajuda de inteligência artificial.
- Fotografa direto no app. Cada foto sai com a logo da empresa, data, hora e a identificação da obra, e fica na atividade certa.
- Marca a equipe do dia (presente, falta, férias, folga, ASO...) separada em mão de obra direta e indireta, em ordem alfabética.
- Anota equipamentos e veículos e as condições do tempo, com a previsão já preenchida.
- Gera o PDF e o Excel prontos para entregar ao cliente e escolhe onde salvar ou enviar.

**Feito para a obra**
- Funciona sem internet. Tudo fica no aparelho e é enviado sozinho quando o sinal volta.
- Vários encarregados no mesmo relatório, cada um com suas atividades, atualizando entre os aparelhos.
- Cada empresa tem seus dados separados: logos, obra, locais, equipe e usuários.
- O administrador libera quem pode só preencher o dia e quem pode gerar o relatório.

**Para empresas**
O acesso é liberado pela sua empresa. Se você ainda não tem login, peça ao administrador ou fale com o fornecedor do app.

## O que informar na Play Console: Segurança dos dados
- O app coleta dados? **Sim.** Compartilha com terceiros? **Não** (os serviços usados, como Supabase, só processam para o app funcionar).
- Os dados são criptografados em trânsito? **Sim.**
- Os usuários podem pedir exclusão dos dados? **Sim** (Menu → Minha conta).

| Tipo de dado | Coletado | Finalidade | Opcional? |
|---|---|---|---|
| Nome | Sim | Funcionalidade do app, gerenciamento de conta | Não |
| Endereço de e-mail | Sim | Gerenciamento de conta | Não |
| Fotos | Sim | Funcionalidade do app | Sim |
| Outro conteúdo do usuário (atividades, observações, equipe, relatórios) | Sim | Funcionalidade do app | Não |
| Localização, contatos, dados financeiros, saúde | Não | n/a | n/a |

Observação: o app guarda "exame ocupacional (ASO)" apenas como um status do dia da pessoa na equipe, sem dados de saúde. Se a Google perguntar, declare como "Outro conteúdo do usuário".

## O que informar na App Store: Privacidade do app
- Dados vinculados ao usuário, **sem uso para rastreamento**:
  - **Informações de contato:** nome e e-mail, para funcionalidade do app.
  - **Conteúdo do usuário:** fotos e outros conteúdos, para funcionalidade do app.
  - **Identificadores:** ID de usuário (conta), para funcionalidade do app.
- Rastreamento: **não**. Anúncios: **não**.
- Criptografia de exportação: use apenas o HTTPS padrão do sistema, ou seja, "isento".

## Notas para o revisor (App Review / Acesso ao app)
```
Este é um aplicativo de diário de obra para empresas de construção. O acesso é por conta criada pela
empresa contratante, por isso não há cadastro aberto na tela de entrada.

Login de teste (empresa de demonstração):
  e-mail:  <COLOQUE O E-MAIL DE TESTE>
  senha:   <COLOQUE A SENHA DE TESTE>

Como testar: toque no ícone de engrenagem (canto superior esquerdo) para ver o menu. Na aba "Dia",
escolha um local, uma disciplina e uma atividade; toque em "Tirar foto" (usa a câmera); em "Gerar",
crie o PDF e escolha onde salvar. A exclusão da conta está em Menu > Minha conta.
O aplicativo guarda tudo no aparelho quando está sem internet e sincroniza quando o sinal volta.
A cobrança, quando existe, é feita diretamente entre o fornecedor e a empresa, fora do aplicativo.
```

## Imagens
- Ícone: `resources/icon-only.png` (1024×1024). O Google pede 512×512, e o `npm run icones` e o próprio Play aceitam o mesmo arquivo reduzido.
- Capturas de tela: pasta `capturas/` (iPhone 1290×2796 e Android 1080×2160), geradas com uma empresa fictícia. Tire as suas capturas reais, com os dados da sua demonstração, se preferir.
- Imagem de destaque do Google (1024×500): `capturas/destaque-1024x500.png`.
