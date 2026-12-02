# Painel e projeto novo


Esta é a etapa que mais muda o dia a dia. Em vez de abrir o terminal, entrar na pasta e digitar `codex`, **uma janela fica aberta com dois botões por projeto**: `abrir` e `trabalhar`. Cada clique abre uma aba nova do Windows Terminal, na pasta do projeto, com o Codex dentro. O painel abre sozinho quando você liga o computador.

- **`abrir`** inicia o Codex na pasta do projeto já pedindo a skill `abrir`, que devolve o que está aberto.
- **`trabalhar`** inicia o Codex na pasta do projeto e deixa a conversa pronta: você digita a skill `trabalhar` com a tarefa. O Codex desta versão não tem como deixar um texto escrito sem enviar, então essa parte é manual.
- **Sem nome de aba por sessão nem cor:** o `codex --help` da versão 0.172.0 não traz nenhum dos dois. A aba do Windows Terminal leva o nome do projeto, e é só isso que distingue uma janela da outra.
- **Projeto novo aparece sozinho** no painel: ele relê o mapa quando a janela ganha foco, e a segunda parte desta etapa faz o Codex integrar uma pasta nova em `Projetos/`.

> Peça: **abrir_codex.ps1 (abertura da sessao)**: abre o codex na pasta do projeto com a skill abrir ou trabalhar; o Codex nao tem nome de sessao nem cor, entao so a pasta muda.

> Peça: **Painel do Codex (atalho essencial)**: uma janela com abrir e trabalhar por projeto; cada clique abre uma aba do Windows Terminal com o codex na pasta do projeto; abre sozinho no login.

> Peça: **Projeto novo reconhecido pela skill abrir**: pasta nova em Projetos/ sem AGENTS.md e' reconhecida ao abrir e, com o seu sim, ganha os tres arquivos, entrada no mapa e itens ocultos.

Pré-requisitos: a etapa F pronta (as skills `abrir` e `trabalhar` e o `mapa_dos_projetos.json`) e o Windows Terminal (`wt.exe`, já vem no Windows 11; se faltar, `winget install Microsoft.WindowsTerminal`).

## Parte 1: o painel

Os dois scripts abaixo são os que funcionam **para o Claude Code**, incluídos como **referência**: o Codex lê, adapta para o `codex` e grava a versão dele. O que muda: o comando que abre a sessão, o nome do mapa e o botão de `trabalhar`. O que **não** muda: ler o mapa a cada foco da janela, uma aba do Windows Terminal por clique, o modo `-Simular` (mostra o comando sem abrir nada) e o modo `-Prova` do painel (conta os botões sem mostrar janela).

## Roteiro: Etapa G1: o painel

```text
O PAINEL DO CODEX (atalho de abertura)

Quero uma janela com dois botoes por projeto (abrir e trabalhar). Cada clique
abre uma aba do Windows Terminal na pasta do projeto, com o codex dentro. Ela
abre sozinha quando o computador liga.

REGRAS DESTE PASSO
- Decisao minha vem com opcoes numeradas, a recomendada primeiro, e o contexto
  dentro da pergunta.
- Edite e crie arquivo SO com a sua ferramenta de edicao ou de escrita. Nunca
  com Get-Content | Set-Content (corrompe acento e grava BOM). Os .ps1 sao ASCII
  puro de proposito: o PowerShell 5.1 le .ps1 sem BOM como ANSI.
- Nada se abre por conta propria: no fim, me diga o que clicar.

PASSO 0. Pre-requisitos, so leitura: confira que existem
  ~/.codex/skills/abrir/mapa_dos_projetos.json
  ~/.codex/skills/abrir/SKILL.md  e  ~/.codex/skills/trabalhar/SKILL.md
e que "wt.exe" existe (Get-Command wt.exe). Se faltar algum, pare e me diga qual
etapa falta (a etapa F cria os tres primeiros).

PASSO 1. Os dois scripts abaixo funcionam para o Claude Code. Leia-os como
REFERENCIA e escreva a versao para o Codex em <raiz>\scripts\ (crie a pasta se
faltar). Tres diferencas que a adaptacao TEM de tratar: (1) a referencia so'
mostra projeto que tem skill propria numa pasta de skills (-DirSkills); no Codex
nao ha skill por projeto, entao a lista de projetos vem SO do mapa; (2) a
referencia abre a sessao com --dangerously-skip-permissions e espera a tela
desse modo: nao leve isso ao Codex (la' o equivalente desliga aprovacao e
sandbox), abra o codex normal; (3) a funcao de pausa da referencia espera Enter
até no -Simular: o -Simular da versao do Codex nao pode esperar nada.
  abrir_codex.ps1    parametros -Projeto, -Modo (1 = abrir, 2 = trabalhar) e
                     -Simular. Le o mapa em ~/.codex/skills/abrir/. Modo 1 abre
                     a aba com:  codex -C "<pasta do projeto>" "Use a skill abrir"
                     Modo 2 abre a aba com:  codex -C "<pasta do projeto>"
                     (sem texto: eu digito a skill trabalhar e a tarefa). A aba
                     leva o nome do projeto no titulo. SEM nome de sessao e SEM
                     cor: nao existem no codex. -Simular imprime PASTA, COMANDO e
                     ARGUMENTO e nao abre nada.
  painel_codex.ps1  a mesma janela do painel_claude.ps1, com os botoes "abrir"
                     e "trabalhar" por projeto, lendo o mesmo mapa; relê o mapa
                     quando a janela ganha foco; -Prova imprime BOTOES=n sem
                     mostrar janela.
Antes de codar, CONFIRA na sua documentacao a sintaxe do "codex" (a opcao -C e o
prompt inicial como argumento) e me diga se algo for diferente do que escrevi.
Escreva tambem scripts\testa_abrir_codex.ps1, que prova com o -Simular: modo 1
traz o prompt da skill abrir, modo 2 traz o COMANDO sem prompt, e um projeto
inexistente aborta com mensagem.

ARQUIVO DE REFERÊNCIA: `arquivos/raiz/scripts/abrir_claude.ps1` (na pasta do plugin: `../../arquivos/raiz/scripts/abrir_claude.ps1` a partir da pasta desta skill). Leia-o e escreva a versão adaptada que este passo pede; não o copie como está.

ARQUIVO DE REFERÊNCIA: `arquivos/raiz/scripts/painel_claude.ps1` (na pasta do plugin: `../../arquivos/raiz/scripts/painel_claude.ps1` a partir da pasta desta skill). Leia-o e escreva a versão adaptada que este passo pede; não o copie como está.

PASSO 2. Ordem dos botoes. Cada projeto do mapa tem a chave "ordem": mostre a
tabela projeto / ordem proposta (a raiz em primeiro) e peca o meu sim. Com ele,
edite o mapa.

PASSO 3. PROVE SEM ABRIR JANELA:
  powershell -NoProfile -ExecutionPolicy Bypass -File <raiz>\scripts\abrir_codex.ps1 -Simular -Projeto <um projeto> -Modo 1
    Esperado: PASTA=<a pasta do projeto> e o prompt da skill abrir no COMANDO.
  o mesmo com -Modo 2
    Esperado: COMANDO sem prompt.
  powershell -NoProfile -ExecutionPolicy Bypass -File <raiz>\scripts\painel_codex.ps1 -Prova
    Esperado: BOTOES= igual a 2 vezes o numero de projetos do mapa (mais 1 se
    voce manteve o botao de sessao livre na raiz, que a referencia tem).
  powershell -NoProfile -ExecutionPolicy Bypass -File <raiz>\scripts\testa_abrir_codex.ps1
    Esperado: nenhuma falha.
Se qualquer saida divergir, mostre a saida e NAO diga que funcionou.

PASSO 4. ATALHOS. Crie dois atalhos iguais, "Codex - painel.lnk": um na Area de
Trabalho e outro na pasta de inicializacao do Windows (shell:startup). Use o
objeto COM WScript.Shell; alvo powershell.exe; argumentos
  -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "<raiz>\scripts\painel_codex.ps1"
pasta de trabalho = a raiz; janela minimizada (WindowStyle = 7). Releia cada
atalho criado e me mostre alvo e argumentos.

PASSO 5. Me diga em 3 linhas como usar: duplo clique em "Codex - painel";
"abrir" ja dispara a skill; "trabalhar" abre o codex na pasta e eu digito a
skill com a tarefa; a janela abre sozinha no proximo login. Nao abra o painel
por mim.

```

## Parte 2: projeto novo integrado

Pasta nova em `Projetos/` ganha tudo o que um projeto tem: os três arquivos (`AGENTS.md`, `MEMORIA.md`, `PENDENCIAS.md`), a entrada no mapa e os itens ocultos. O Codex 0.172.0 traz hooks ligados (`~/.codex/hooks.json`), mas o evento de abertura e o que ele devolve ao modelo não foram conferidos nesta skill, então a detecção acontece **quando a skill `abrir` é chamada**, no passo 2 dela. Quando o formato de hook estiver confirmado na documentação, o mesmo teste pode virar hook, e a etapa abaixo pergunta isso.

## Roteiro: Etapa G2: projeto novo

```text
PROJETO NOVO RECONHECIDO PELA SKILL abrir

Quero que pasta nova em Projetos/ vire projeto completo, com o meu sim.

REGRAS DESTE PASSO
- Decisao minha vem com opcoes numeradas, a recomendada primeiro, e o contexto
  dentro da pergunta.
- Edite e crie arquivo SO com a sua ferramenta de edicao ou de escrita.

PASSO 0. Pre-requisitos: a etapa G1 pronta (o painel), o mapa
~/.codex/skills/abrir/mapa_dos_projetos.json com "ordem", e a skill abrir
(etapa F), cujo passo 2 manda seguir a skill novo-projeto.

PASSO 1. Crie ~/.codex/skills/novo-projeto/SKILL.md (cabecalho: name:
novo-projeto, description curta: "integra uma pasta nova de Projetos/ como
projeto") com estas instrucoes:
  1. Para cada pasta nova (nao esta no mapa nem em "ignorar"; ignore pasta
     vazia e nome comecado por _ ou .), pergunte: "e' projeto?" (1 sim /
     2 nao, entra em ignorar / 3 depois).
  2. Sim: crie so o que FALTAR, sem sobrescrever nada, na pasta do projeto:
       AGENTS.md      "# <Projeto>" e uma linha: regras deste projeto
       MEMORIA.md     "# Memoria de <Projeto>" e uma linha: o que se aprendeu
                      aqui; decisao vigente, nunca a trilha
       PENDENCIAS.md  "# Pendencias de <Projeto>", o cabecalho dos tipos
                      (Execucao, Decisao, Espera, Projeto, Fonte) e a secao
                      "Encerrados" no fim
  3. Acrescente ao mapa a entrada do projeto (nome em minusculas, sem acento;
     pasta; ordem = a maior ordem existente + 1). O painel le o mapa quando a
     janela ganha foco: o botao aparece sozinho.
  4. Pergunte se os tres arquivos novos entram no ocultos.txt da raiz (so'
     servem ao Codex) e, com o sim, acrescente as tres linhas.
  5. Diga em 3 linhas o que foi criado. Nao toque em mais nada.

PASSO 2. HOOK DE ABERTURA (opcional, depende do que a sua versao suporta).
Confira na sua documentacao se o Codex desta versao tem hook que roda quando a
sessao abre, qual o formato do ~/.codex/hooks.json e o que o hook pode
devolver ao modelo. Me mostre o que achou e pergunte se eu quero o hook. Sem
hook, a deteccao continua acontecendo na skill abrir.

PASSO 3. PROVE com uma pasta de teste, e DESFACA no fim:
  a) crie Projetos\TesteIntegracao (com -Force ao listar);
  b) faca o passo 2 da skill abrir a mao (a skill so' vale na proxima
     sessao): a pasta nova tem de aparecer como projeto novo;
  c) integre e mostre os tres arquivos, a linha no mapa e as linhas no
     ocultos.txt;
  d) apague a pasta de teste, a entrada do mapa e as linhas do ocultos.txt, e
     me mostre que ficaram como estavam (compare com uma copia feita antes).
Me pergunte ANTES do PASSO 3: ele cria e apaga coisa.
```
