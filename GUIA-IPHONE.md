# Aetheria 3D no iPhone — guia passo a passo (sem Mac, sem conta paga)

Paulo, este é o caminho para testar o Aetheria no seu iPhone usando só o
notebook Windows. Resumo da ideia:

```
Projeto Godot no GitHub
        │  (você aperta "Run workflow")
        ▼
GitHub Actions num Mac emprestado (runner macOS)
  Godot 4.4.1 exporta → Xcode compila SEM assinatura → Aetheria-unsigned.ipa
        │  (você baixa o artifact)
        ▼
Notebook Windows + AltStore ou SideStore
  assina o IPA com o SEU Apple ID gratuito e instala no iPhone
        ▼
Aetheria rodando no iPhone (assinatura dura 7 dias, renova no app)
```

Você **não** precisa de Mac nem de conta paga da Apple para testar.
Precisa de: iPhone, notebook Windows, cabo USB (Lightning ou USB-C,
o que o seu iPhone usa), uma conta gratuita no GitHub e o seu Apple ID
(o mesmo da App Store serve).

> **Segurança — leia antes de começar**
> - **Nunca mande sua senha do Apple ID (nem código de verificação) no chat**,
>   nem para mim, nem para ninguém. Senha só é digitada dentro dos apps
>   oficiais: AltServer/AltStore, SideStore e nos sites oficiais da Apple.
> - Baixe as ferramentas só dos sites oficiais: `altstore.io`,
>   `sidestore.io` / `docs.sidestore.io`, `apple.com`, `github.com`.
>   Não baixe "AltStore" de site de terceiros nem de anúncio.
> - O IPA que o workflow gera sai **sem assinatura** de propósito. Ele não
>   abre direto no iPhone — quem assina é o AltStore/SideStore com a sua
>   conta. Isso é o comportamento esperado, não é erro.

---

## Antes de tudo: os limites do Apple ID gratuito

Isso vale para AltStore e SideStore, porque o limite é da Apple:

| Limite | Como funciona na prática |
|---|---|
| **7 dias de assinatura** | Depois de 7 dias o app para de abrir até você renovar (Refresh). Renovar **não apaga o save**. Não apague o app para "consertar" — só renove. |
| **3 apps ativos** | No máximo 3 apps instalados desse jeito ao mesmo tempo, **contando o próprio AltStore/SideStore**. Ou seja: sobram 2 vagas — o Aetheria usa 1. |
| **10 App IDs por semana** | Cada app novo (bundle ID novo) consome 1 dos 10 por 7 dias. Instalar versão nova do Aetheria por cima, com o mesmo bundle ID, não consome outro. Evite ficar trocando o bundle ID. |
| **Só nos seus aparelhos** | Não dá para mandar esse IPA assinado para amigos. Cada pessoa teria que assinar com a conta dela. Para distribuir teste para outras pessoas, o caminho é o TestFlight (parte final deste guia). |

**AltStore ou SideStore — qual escolher?**

- **AltStore (recomendado para o primeiro teste):** instalação mais simples.
  Para renovar os 7 dias, o notebook precisa estar ligado, com o AltServer
  aberto e na mesma rede Wi-Fi do iPhone (ele tenta renovar sozinho em
  segundo plano nessas condições).
- **SideStore:** depois da configuração inicial (que é mais chata, envolve
  um "pairing file" e um app de VPN local), renova direto no iPhone, sem
  precisar do notebook. Bom se o notebook fica desligado por dias.

Escolha **um** dos dois. Instalar os dois gasta 2 das suas 3 vagas.

---

## Parte 1 — Colocar o projeto no GitHub

### 1.1 Criar a conta (se ainda não tiver)

1. Acesse `github.com` e clique em **Sign up**.
2. Crie a conta com seu e-mail e ative a verificação em duas etapas
   (Settings → Password and authentication) quando puder. Guarde a senha
   num gerenciador de senhas, não no chat.

### 1.2 Criar o repositório

1. No GitHub, clique em **+** (canto superior direito) → **New repository**.
2. Nome sugerido: `aetheria` (ou o que preferir).
3. **Private ou Public?** Pense antes:
   - **Private:** só você vê o código. Porém minutos de macOS no GitHub
     Actions contam com multiplicador alto (historicamente **10x**) contra
     a cota gratuita mensal da conta gratuita. Cada build leva alguns
     minutos de Mac, então dá para buildar algumas vezes por mês de graça,
     mas não é infinito. Confira seu uso em **Settings → Billing and plans**
     no GitHub. O workflow deste guia só roda manualmente, justamente para
     não gastar minuto à toa.
   - **Public:** Actions em runner padrão é gratuito sem esse limite, mas
     **qualquer pessoa pode ver e baixar seu código e os assets do jogo**.
   - Na dúvida, comece **Private**. Dá para mudar depois.
4. Não marque "Add a README" se você já vai subir o projeto pronto
   (evita conflito no primeiro envio). Clique em **Create repository**.

### 1.3 Como o repositório precisa ficar

O workflow aceita o projeto Godot em **dois lugares**: na raiz do
repositório **ou** dentro de uma pasta `projeto/`. Ele detecta sozinho.

Opção A — projeto na raiz:

```
aetheria/                  ← raiz do repositório
├── project.godot
├── export_presets.cfg     ← se existir; se não existir, o workflow cria o preset iOS
├── icon.svg               ← ícone do projeto (importante, ver abaixo)
├── cenas/  scripts/  assets/  ...
└── .github/
    └── workflows/
        └── build-ios.yml  ← o workflow deste guia
```

Opção B — projeto em `projeto/`:

```
aetheria/                  ← raiz do repositório
├── projeto/
│   ├── project.godot
│   └── ... (resto do jogo)
└── .github/
    └── workflows/
        └── build-ios.yml  ← continua na RAIZ, não dentro de projeto/
```

O ponto que mais confunde: **a pasta `.github` vai sempre na raiz do
repositório**, mesmo se o jogo estiver em `projeto/`. É assim que o GitHub
encontra o workflow. Neste pacote, o arquivo já está no caminho certo:
`ios/.github/workflows/build-ios.yml` — copie a pasta `.github` inteira
para a raiz do repo.

Sobre o ícone: o export para iOS **falha sem ícone válido**. Se o projeto
já tem `icon.svg`/PNG configurado em Project Settings → Application →
Config → Icon, ótimo. Se não tiver, o workflow gera um PNG provisório
1024×1024 só para o build passar — troque pelo ícone de verdade depois.

### 1.4 Subir os arquivos pelo notebook Windows

Jeito mais fácil, sem terminal: **GitHub Desktop**.

1. Baixe em `desktop.github.com`, instale e faça login com sua conta GitHub.
2. **File → Clone repository** → escolha o repositório que você criou →
   escolha uma pasta no notebook → **Clone**.
3. Copie para dentro dessa pasta: os arquivos do jogo (raiz ou `projeto/`,
   conforme acima) **e** a pasta `.github` com o workflow.
4. De volta ao GitHub Desktop, ele mostra tudo que mudou. Embaixo à
   esquerda, escreva um resumo (ex.: `Aetheria + workflow iOS`) e clique
   em **Commit to main**.
5. Clique em **Push origin** (topo). Pronto, subiu.

Dicas para não subir lixo junto — crie um arquivo `.gitignore` na raiz
do repo com este conteúdo:

```gitignore
.godot/
build/
*.ipa
*.xcarchive
DerivedData/
```

A pasta `.godot/` é cache local do editor; o workflow importa tudo de novo
no Mac. Não suba export templates nem o executável do Godot — o workflow
baixa os oficiais (Godot 4.4.1) sozinho.

> Subir pela página do GitHub (botão **Add file → Upload files**) também
> funciona para poucos arquivos, mas tem limite de tamanho por arquivo e
> é fácil esquecer arquivo escondido. Para o projeto inteiro, use o
> GitHub Desktop. Se você já usa Git pelo terminal, o fluxo normal
> (`git add`, `git commit`, `git push`) serve igual.

---

## Parte 2 — Rodar o workflow e baixar o IPA

1. Abra o repositório no GitHub → aba **Actions**.
2. Se aparecer um aviso para habilitar workflows, clique em
   **I understand my workflows, go ahead and enable them**.
3. Na lista da esquerda, clique em **Aetheria iOS (IPA unsigned)**.
4. Clique em **Run workflow** (botão à direita). Vão aparecer 3 campos:
   - **Bundle ID:** deixe **vazio** (usa o do preset ou `com.aetheria.game`).
     Só preencha se quiser outro identificador — e depois **mantenha o
     mesmo** nas próximas versões, para instalar por cima sem perder save
     e sem gastar App ID novo.
   - **Team ID:** deixe **vazio**. Sem conta paga, o workflow usa um
     placeholder e o AltStore/SideStore reassina com seu Apple ID.
   - **Release/Debug:** deixe **Release**. Use Debug só se o jogo fechar
     sozinho e formos investigar.
5. Clique no botão verde **Run workflow** e espere. O build baixa o Godot
   e os templates (~1 GB no total), importa o projeto, exporta e compila
   no Xcode. Costuma levar alguns minutos — acompanhe clicando na execução
   que aparece na lista; cada etapa mostra o log ao vivo.
6. Quando terminar com **✓ verde**, abra a página da execução e role até
   **Artifacts**. Baixe **Aetheria-iOS-unsigned-ipa**.
   - Ele baixa como um `.zip`. Extraia: dentro está o
     **`Aetheria-unsigned.ipa`**. É esse arquivo que vai para o iPhone.
   - O artifact fica guardado por **14 dias** e depois expira. Se expirar,
     é só rodar o workflow de novo.

### Se o workflow ficar vermelho (falhar)

Clique na execução → clique na etapa que falhou → leia as últimas linhas
do log. Erros mais prováveis:

| Mensagem / etapa | Causa provável e o que fazer |
|---|---|
| "Não achei project.godot na raiz nem em projeto/" | O jogo subiu numa pasta com outro nome, ou subiu uma pasta dentro da outra. Confira a estrutura da Parte 1.3 no GitHub. |
| Falha no download do Godot/templates | Instabilidade de rede do runner. Rode de novo (**Re-run jobs**). |
| Erro de ícone no export | Projeto sem ícone válido. O workflow tenta gerar um provisório; se mesmo assim falhar, configure um ícone PNG/SVG no projeto e suba de novo. |
| Erro de script/cena no import ou export | Erro do próprio projeto (script quebrado, recurso faltando). O log mostra arquivo e linha — corrija, faça commit/push e rode de novo. |
| Falha no `xcodebuild` | Baixe o artifact **Aetheria-iOS-xcodebuild-log** (só aparece quando falha) e me mande o log para eu analisar. Não mande senha nenhuma junto. |

Detalhe honesto: este workflow foi montado e validado (YAML e lógica de
detecção/preset), mas **a primeira execução real é o teste de verdade** —
se o projeto usa algum plugin nativo de iOS ou C# (.NET), o fluxo muda.
O Aetheria em GDScript puro segue exatamente este caminho.

---

## Parte 3 — Preparar o notebook Windows e o iPhone (vale para os dois apps)

1. **iTunes e iCloud da Apple, não da Microsoft Store.** Este é o erro
   número 1 no Windows: o AltServer não enxerga as versões da Microsoft
   Store.
   - Se você tem iTunes/iCloud instalados pela Microsoft Store,
     **desinstale** os dois.
   - Instale o **iTunes** pelo site da Apple (`apple.com/itunes/download`
     — versão 64-bit) e o **iCloud para Windows** também pelo site da
     Apple (a página do AltStore/SideStore indica o instalador compatível;
     siga o link de lá se o da Apple só oferecer a versão da Store).
   - Reinicie o notebook se os instaladores pedirem. Não precisa fazer
     login no iCloud para isso funcionar — os programas só precisam estar
     instalados (são eles que trazem os drivers/serviços do iPhone).
2. **Conecte o iPhone no cabo**, desbloqueie a tela e toque em **Confiar**
   (Trust) se ele perguntar "Confiar neste computador?", digitando o
   código do iPhone.
3. Abra o **iTunes**, clique no ícone do iPhone, marque
   **Sincronizar com este iPhone via Wi-Fi** e clique em **Aplicar**.
   Isso ajuda o AltStore a renovar sem cabo depois.
4. Mantenha iPhone e notebook na **mesma rede Wi-Fi** daqui para frente.

---

## Parte 4A — Instalar com AltStore (recomendado primeiro)

### Instalar o AltStore no iPhone

1. No notebook, acesse **`altstore.io`**, baixe o **AltServer para Windows**
   (AltStore Classic), extraia o zip e rode o instalador (`setup.exe`).
2. Abra o AltServer (menu Iniciar). Ele **não abre janela**: fica na
   bandeja do sistema, perto do relógio — clique na setinha `^` para ver
   o ícone de diamante. Se o Firewall do Windows perguntar, permita o
   acesso (rede privada).
3. Com o iPhone no cabo e desbloqueado, clique no ícone do **AltServer**
   → **Install AltStore** → clique no **nome do seu iPhone**.
4. Digite seu **Apple ID e senha na janela do AltServer** (só ali — é ele
   que autentica com a Apple; se pedir código de verificação de dois
   fatores, digite o código que chegou no seu aparelho). Aguarde a
   confirmação. O app **AltStore** aparece na tela do iPhone.
5. **Confiar no certificado:** no iPhone, vá em **Ajustes → Geral → VPN e
   Gerenciamento de Dispositivo**, toque no seu Apple ID em "App de
   Desenvolvedor" e toque em **Confiar**.
6. **Modo de Desenvolvedor (iOS 16 ou mais novo):** abra o AltStore uma
   vez. Se o iPhone pedir para ativar o Modo de Desenvolvedor, vá em
   **Ajustes → Privacidade e Segurança → Modo de Desenvolvedor**, ligue a
   chave, toque em **Reiniciar**, e depois que o iPhone religar confirme
   em **Ativar** e digite o código do aparelho. (Essa opção só aparece
   depois que um app desse tipo é instalado — se não estiver lá antes,
   é normal.) No iOS 15 ou anterior, esse passo não existe.

### Instalar o Aetheria

Com o arquivo `Aetheria-unsigned.ipa` já baixado e extraído no notebook:

- **Pelo notebook (mais direto):** segure **Shift** e clique no ícone do
  **AltServer** na bandeja → **Sideload .ipa** → seu iPhone → escolha o
  `Aetheria-unsigned.ipa`. Se pedir Apple ID, digite na janela do
  AltServer. Espere terminar — o Aetheria aparece na tela inicial.
- **Pelo iPhone:** transfira o `.ipa` para o app **Arquivos** do iPhone
  (por exemplo, baixe o artifact direto pelo Safari logado no GitHub e
  extraia o zip em Arquivos → Downloads, ou mande o arquivo para você
  mesmo pelo iCloud Drive). Com o AltServer aberto no notebook e os dois
  na mesma Wi-Fi, abra o **AltStore → My Apps → +** (canto superior) e
  escolha o `.ipa`. Se o iOS perguntar sobre **Rede Local**, toque em
  **Permitir**.

Abra o Aetheria e jogue. Se ele pedir para confiar no desenvolvedor de
novo, é o mesmo caminho do passo 5 acima.

### Renovar os 7 dias (AltStore)

- Deixe o **AltServer aberto** no notebook e o iPhone na **mesma Wi-Fi**:
  o AltStore tenta renovar sozinho em segundo plano.
- Para renovar na mão: abra o **AltStore → My Apps → Refresh All**.
  Ele mostra quantos dias faltam para cada app.
- Se passar dos 7 dias, o Aetheria para de abrir, mas **não apague o app**:
  abra o AltStore, renove, e o jogo volta com o save intacto.

---

## Parte 4B — Instalar com SideStore (renova sem notebook)

A configuração inicial é mais longa e os nomes das ferramentas mudam de
tempos em tempos, então **siga a documentação oficial em
`docs.sidestore.io` junto com este resumo** — se algo divergir, vale a
documentação deles.

1. Faça a Parte 3 inteira (iTunes/iCloud da Apple, cabo, Confiar).
2. Baixe o **AltServer para Windows** em `altstore.io` e instale (o
   SideStore no Windows é instalado *através* do AltServer, uma única vez).
3. Baixe o **SideStore.ipa** em **`sidestore.io`**.
4. Com o iPhone no cabo, segure **Shift** e clique no ícone do
   **AltServer** na bandeja → **Sideload .ipa** → escolha o
   `SideStore.ipa` → digite seu Apple ID **na janela do AltServer**.
5. No iPhone: **Ajustes → Geral → VPN e Gerenciamento de Dispositivo** →
   seu Apple ID → **Confiar**. Ative o **Modo de Desenvolvedor** se o
   iPhone pedir (Ajustes → Privacidade e Segurança → Modo de
   Desenvolvedor → reiniciar → Ativar), como na Parte 4A.
6. Instale pela App Store o app de VPN local que a documentação do
   SideStore indicar (hoje é o **StosVPN**). Abra, permita adicionar a
   configuração de VPN e ligue a VPN quando for usar o SideStore.
   Essa VPN **não manda seu tráfego para servidor nenhum** — ela só deixa
   o SideStore conversar com o próprio iPhone.
7. **Pairing file:** o SideStore precisa de um arquivo de pareamento
   gerado com o iPhone no cabo. A documentação atual usa a ferramenta
   **idevice_pair** (versões antigas do guia citam o *jitterbugpair* —
   use o que `docs.sidestore.io` mandar hoje). Resumo: baixe a ferramenta
   indicada, com o iPhone conectado e desbloqueado gere o arquivo
   `.mobiledevicepairing`, transfira para o iPhone (Arquivos, via iCloud
   Drive ou e-mail para você mesmo) e, ao abrir o SideStore, selecione
   esse arquivo quando ele pedir.
   - Se você atualizar/restaurar o iOS, o pairing file expira e precisa
     gerar outro. Guarde a ferramenta no notebook.
8. Abra o **SideStore**, ligue a VPN do passo 6 e faça login com seu
   Apple ID **dentro do SideStore**.
9. Transfira o `Aetheria-unsigned.ipa` para o app **Arquivos** do iPhone
   (Safari → GitHub → artifact, ou iCloud Drive). No SideStore:
   **My Apps → +** → escolha o `.ipa` → aguarde instalar.
10. **Renovar:** antes de completar 7 dias, ligue a VPN, abra o SideStore
    → **My Apps → Refresh All**. Sem notebook. Ele mostra os dias
    restantes de cada app. Se expirar, não apague o Aetheria — só renove.

---

## Atualizar o jogo depois

1. Mude o código, faça **commit + push** (GitHub Desktop).
2. Rode o workflow de novo (Parte 2) e baixe o novo IPA.
3. Instale **por cima** do Aetheria que já está no iPhone (mesmo processo
   da Parte 4A/4B), **sem apagar o app antes**. Com o mesmo bundle ID,
   o save e as configurações ficam.

## Problemas comuns

| Problema | O que tentar |
|---|---|
| AltServer não vê o iPhone | Cabo/troca de porta USB; iPhone desbloqueado; tocar em **Confiar**; confirmar que iTunes/iCloud são as versões do site da Apple (Parte 3); fechar e reabrir o AltServer como administrador. |
| "Não foi possível verificar a integridade" / app não abre | Falta confiar no certificado (Ajustes → Geral → VPN e Gerenciamento de Dispositivo) ou ativar o Modo de Desenvolvedor. |
| Modo de Desenvolvedor não aparece nos Ajustes | Ele só aparece depois de instalar um app via AltStore/SideStore e tentar abrir. Instale primeiro, tente abrir, depois procure em Ajustes → Privacidade e Segurança. |
| Refresh falha no AltStore | AltServer aberto no notebook? Mesma Wi-Fi? Firewall liberado para rede privada? Tente com o cabo conectado uma vez. |
| Refresh falha no SideStore | VPN (StosVPN) ligada? Wi-Fi ligado? Pairing file válido (expira ao atualizar o iOS — gere outro)? |
| "Maximum number of apps" / limite de apps | Você já tem 3 apps ativos desse tipo. No AltStore/SideStore dá para **desativar** um app em My Apps para liberar a vaga sem apagar os dados dele. |
| Erro de App ID / "10 App IDs" | Esperar alguns dias (a janela é de 7 dias) e parar de trocar bundle ID. Reinstalar o mesmo app não consome App ID novo. |
| O IPA não abre ao tocar nele em Arquivos | Normal: IPA unsigned não instala sozinho. Instale pelo AltStore/SideStore (My Apps → +). |
| Jogo abre mas fecha na hora / tela preta | Rode o workflow em **Debug**, reinstale e me conte o que acontece (modelo do iPhone e versão do iOS ajudam: Ajustes → Geral → Sobre). Pode ser desempenho/renderização para ajustar no projeto. |
| Artifact sumiu do GitHub | Expirou (14 dias). Rode o workflow de novo. |

---

## Alternativa: TestFlight (conta paga da Apple)

Se um dia você quiser mandar o jogo para amigos testarem sem esse
ritual de 7 dias, o caminho oficial é o **TestFlight**, que exige o
**Apple Developer Program: US$ 99/ano** (o preço final em reais aparece
na hora da inscrição e pode variar; confira em
`developer.apple.com/programs`).

O que muda com a conta paga:

- Build de teste vale por **90 dias** no TestFlight, sem limite de
  3 apps nem renovação semanal.
- Dá para convidar testadores: até 100 internos (equipe) e até 10.000
  externos por e-mail/link (o primeiro build externo passa por revisão
  da Apple).
- É o caminho para publicar na App Store depois.

O que seria preciso fazer (não é só pagar):

1. Inscrever-se no Apple Developer Program com seu Apple ID.
2. Criar o app no **App Store Connect** com o mesmo bundle ID
   (ex.: `com.aetheria.game`) e pegar o **Team ID** real da conta.
3. Gerar **certificado de distribuição + provisioning profile** e uma
   chave de API do App Store Connect.
4. Criar um **workflow de build assinado** (diferente deste): o runner
   macOS compila assinando com seu certificado e envia o build para o
   TestFlight. Os segredos (certificado, senha dele, chave de API) vão
   nos **Secrets do GitHub** (Settings → Secrets and variables →
   Actions) — **nunca** commitados no repositório e nunca no chat.
   Alternativa: um Mac de verdade com Xcode faz esse envio manualmente.
5. Convidar os testadores pelo App Store Connect; eles instalam pelo
   app TestFlight.

Ou seja: o IPA **unsigned** deste guia não serve para o TestFlight.
Quando/se você decidir pagar, me avise que eu monto o workflow assinado
separado — você só vai precisar colar os segredos nas telas oficiais do
GitHub/Apple, sem me passar senha nenhuma.

---

## Checklist rápido

- [ ] Conta no GitHub criada; repositório criado (Private ou Public, ciente do custo)
- [ ] Jogo na raiz **ou** em `projeto/`; pasta `.github` na raiz do repo
- [ ] Push feito (GitHub Desktop)
- [ ] Actions → **Aetheria iOS (IPA unsigned)** → Run workflow (campos vazios, Release)
- [ ] Artifact baixado e `Aetheria-unsigned.ipa` extraído
- [ ] iTunes + iCloud do site da Apple (não da Microsoft Store); iPhone confiou no notebook
- [ ] AltStore **ou** SideStore instalado; certificado confiável; Modo de Desenvolvedor ativo
- [ ] Aetheria instalado pelo My Apps → + (ou Sideload .ipa) e abrindo
- [ ] Lembrete mental: **renovar antes de 7 dias**, sem apagar o app

## Fontes oficiais para conferir

- Godot — exportação iOS: `docs.godotengine.org/en/4.4/tutorials/export/exporting_for_ios.html`
- Godot — downloads/arquivo de versões: `godotengine.org/download/archive/`
- AltStore: `altstore.io`
- SideStore: `sidestore.io` e `docs.sidestore.io`
- GitHub Actions: `docs.github.com/actions`
- Apple Developer Program / TestFlight: `developer.apple.com/programs`
  e `developer.apple.com/testflight`
