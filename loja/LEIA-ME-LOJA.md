# Publicar o RDO Digital nas lojas (Google Play e App Store)

Esta pasta (`loja/`) fica **dentro** da pasta do app (a mesma que tem `index.html`). Ela empacota o app em um aplicativo de verdade com o Capacitor.

O app dentro da loja leva uma cópia do site junto, então abre e funciona offline desde a primeira vez. Os dados continuam no seu Supabase. Cada mudança no app passa a exigir uma nova versão na loja. Mudança só no Netlify não chega aos celulares com o app da loja. Quem usa o app pelo navegador continua recebendo a atualização na hora.

O que o app da loja ganha em relação ao navegador:
- Envio das fotos e dos textos pendentes assim que o sinal volta, e uma tentativa de terminar o envio quando o app vai para o segundo plano. No iPhone o sistema limita esse tempo.
- Fotos da câmera salvas na galeria do aparelho, no álbum "RDO", sem perguntar.
- PDF e Excel abrem a folha de compartilhar do sistema (Arquivos, Drive, WhatsApp, e-mail).

---

## 0. Antes de tudo (uma vez só)

1. **Escolha o identificador do app** em `capacitor.config.json` (`appId`, hoje `br.com.rdodigital.app`) e o nome (`appName`). **Depois de publicado não dá para trocar.** Use letras minúsculas e pontos, algo como `br.com.seunome.rdodigital`.
2. **Preencha o `config.js`** (na pasta de cima): chave `anon public` do Supabase, `RESPONSAVEL_NOME`, `CONTATO_EMAIL`, `FORO_CIDADE`. Esses textos aparecem na política de privacidade.
3. **Atualize o Supabase** (sem isso, o botão "Excluir conta" não funciona e as lojas recusam o app):
   - Edge Functions → `elaborar` → cole o `supabase/functions/elaborar/index.ts` novo → Deploy.
   - O `schema.sql` não mudou.
4. **Publique o site no Netlify** (arraste a pasta do app de novo). As páginas
   `https://SEU-SITE.netlify.app/privacidade.html` e `.../termos.html` precisam abrir: as lojas pedem esses endereços.
5. **Crie uma empresa de demonstração** (convite + "Criar conta da minha empresa") com um e-mail e uma senha só para os revisores das lojas. Eles pedem um login de teste. Use dados fictícios.
6. Instale o **Node 22** (nodejs.org). Para Android: **Android Studio**. Para iPhone, veja a seção 3.

## 1. Gerar os projetos (Windows, Mac ou Linux)

Abra o terminal na pasta `loja/` e rode, uma linha por vez:

```
npm install
node preparar.js
npx cap add android
npx cap add ios
node patch-nativo.js
npm run icones
npx cap sync
```

- `preparar.js` copia o app para `www/` e avisa se esquecer de preencher o `config.js`.
- `patch-nativo.js` acrescenta as permissões de câmera e galeria. Pode rodar de novo quando quiser.
- Os ícones vêm de `resources/`. Se tiver a arte final do seu logo, troque `icon-only.png`, `icon-foreground.png` (logo sobre fundo transparente, bem no centro) e `splash.png` e rode `npm run icones` de novo.
- `npx cap add ios` no Windows cria a pasta `ios/`, mas só um Mac (ou o Codemagic) compila.

**Cada vez que mudar o app:** rode `node preparar.js && npx cap sync`, aumente o número da versão (seção 2, passo 3) e gere uma nova versão para a loja.

## 2. Android (Google Play)

1. **Conta de desenvolvedor:** play.google.com/console, taxa única (cerca de US$ 25) e verificação de identidade. Contas pessoais novas têm exigências de teste antes de publicar para todos. Veja a regra atual na central de ajuda da Play Console.
2. Abra o projeto: `npx cap open android` (abre o Android Studio). Espere o Gradle terminar de sincronizar.
3. **Versão:** em `android/app/build.gradle`, ajuste `versionCode` (número inteiro que sobe a cada envio: 1, 2, 3...) e `versionName` (ex.: `1.0.0`).
4. **Gerar o pacote assinado:** menu **Build → Generate Signed App Bundle / APK → Android App Bundle**. Na primeira vez, **Create new...** para criar a chave (keystore).
   - **Guarde o arquivo `.jks` e as senhas em dois lugares seguros.** Sem a chave você não consegue atualizar o app.
   - Termine em **release**. O arquivo `.aab` sai em `android/app/release/`.
5. **Play Console → Criar app.** Preencha com os textos de `FICHA-DAS-LOJAS.md`:
   - Ficha da loja: nome, descrições, ícone 512×512, imagem de destaque 1024×500, capturas de tela.
   - **Política de privacidade:** o endereço do Netlify.
   - **Segurança dos dados** (Data safety): use as respostas de `FICHA-DAS-LOJAS.md`.
   - **Classificação de conteúdo**, **público-alvo** (maiores de 18) e **acesso ao app** (informe o login de teste).
   - **Exclusão de conta:** informe que dá para excluir pelo app (Menu → Minha conta). Se pedirem um endereço da web para isso, use `https://SEU-SITE.netlify.app/privacidade.html`.
6. **Testes:** envie o `.aab` primeiro em **Teste interno** e instale no seu celular pelo link. Depois, **Teste fechado** e, quando a Play liberar, **Produção**.

## 3. iPhone (App Store)

1. **Conta:** developer.apple.com/programs, cerca de US$ 99 por ano. Em conta pessoal o seu nome aparece como vendedor.
2. Em **App Store Connect → Apps → +**, crie o app com o mesmo `appId` (Bundle ID). Anote o "Apple ID" numérico do app.
3. **Compilar sem Mac:** use o Codemagic (codemagic.io, tem plano gratuito mensal).
   - Coloque a pasta do app, com `loja/`, em um repositório privado do GitHub.
   - No Codemagic, adicione o repositório e conecte o App Store Connect (chave de API). O `loja/codemagic.yaml` é um modelo: troque os trechos entre `<...>`.
   - Rode o workflow **iPhone**. O app vai direto para o **TestFlight**.
   - Se tiver um Mac: `npx cap open ios` e use o Xcode, com Product → Archive → Distribute.
4. **TestFlight:** instale no seu iPhone e teste tudo: login, câmera, foto na galeria, PDF, modo avião.
5. **App Store Connect → versão do app:** textos e capturas de `FICHA-DAS-LOJAS.md`, URL da política de privacidade, **Privacidade do app** (respostas no mesmo arquivo), classificação etária, e em **Informações de revisão** o login de teste e a nota para o revisor.
6. Envie para revisão. Costuma levar de 1 a 3 dias. Se a Apple recusar por "funcionalidade mínima", responda explicando o uso offline, a câmera, o envio de fotos e a geração de PDF/Excel, que um site comum não faz.

## 4. Atualizar depois

1. Mude o app (`index.html`...), rode `node preparar.js && npx cap sync`.
2. Suba `versionCode`/`versionName` no Android. No iPhone o Codemagic aumenta o número do build sozinho. Troque a versão pública em `ios/App/App.xcodeproj` quando for lançar algo novo.
3. Gere o novo pacote, envie para a loja e passe pela revisão de novo.

## 5. Cobrança

O app é gratuito nas lojas. Cada empresa só cria a conta com o seu código de convite, que você libera quando ela contratar com você por fora das lojas. Não coloque na loja nem no app botão ou link de pagamento. Para vender dentro das lojas haveria comissão e um sistema de compra no app, que não existe.

## 6. Limites que valem saber

- O envio em segundo plano é o que o sistema permite. No Android costuma funcionar bem. No iPhone o sistema decide, e a foto pode esperar até o encarregado abrir o app de novo.
- Teste em aparelho real antes de publicar: eu testei o código com simulações, mas não em celular.
- O app ainda carrega as fontes pela internet (Google Fonts). Sem sinal usa a fonte do aparelho, e o layout muda um pouco.
- Este roteiro segue as exigências de câmera, galeria, exclusão de conta e política de privacidade, mas as lojas mudam as regras de tempos em tempos. Leia a tela de revisão de cada loja antes de enviar.
