# Check-up das peças

Somente leitura. Para cada peça, rode o comando de "Como conferir" e compare com "Prova".

## Essenciais

| Peça | Para que serve | Como conferir | Prova |
|---|---|---|---|
| Python e ambiente virtual | as skills abrir e encerrar e os scripts da pasta de trabalho dependem dele | `py --version` | py --version imprime Python 3.x; .venv\Scripts\python.exe -m pytest --version sem erro |
| Regras globais de trabalho (~/.codex/AGENTS.md) | como trabalhar com voce em qualquer pasta: numero se recalcula por outro caminho, taxa com os dois numeros, pergunta com opcoes numeradas, nada abre sozinho | `Test-Path ~\.codex\AGENTS.md` | o arquivo tem as secoes Quem eu sou, Como falar comigo, Numero e conta, Escrita e arquivo, Antes de mudar, Windows e Seguranca |
| Estrutura da pasta de trabalho e AGENTS.md da raiz | Mini-projetos por assunto (o recebido, imutavel, junto do tratado), _sistema oculta com cache, estado e log, scripts, lib, secrets, backups de projeto, quarentena da faxina | `Test-Path <raiz>\AGENTS.md` | as pastas existem e o AGENTS.md da raiz traz as convencoes |
| Memoria em tres camadas | AGENTS.md global so de regra, MEMORIA.md e PENDENCIAS.md por projeto, mais a memoria nativa do Codex (memories) | `Test-Path <raiz>\MEMORIA.md; Test-Path <raiz>\PENDENCIAS.md` | diagnostico da etapa D sem memoria fora de indice nem link quebrado |
| Skill abrir | abre a conversa de um projeto lendo regras, memoria e pendencias, e devolve o que esta aberto por assunto | `Test-Path ~\.codex\skills\abrir\SKILL.md` | a skill abrir aparece na lista de skills do Codex e, aberta numa pasta de projeto, devolve o resumo |
| Skill trabalhar | abre a conversa de um projeto e ja comeca a tarefa que vem depois do nome do projeto | `Test-Path ~\.codex\skills\trabalhar\SKILL.md` | a skill trabalhar aparece na lista de skills do Codex e, com uma tarefa, comeca por ler as regras |
| Skill encerrar | fecha a sessao: grava cada fato no destino certo e prova por varredura que o valor antigo sumiu | `Test-Path ~\.codex\skills\encerrar\SKILL.md` | a skill existe e, num teste com um valor inventado, a busca final acha o valor antigo em todo arquivo onde ele aparece |
| Projeto novo reconhecido pela skill abrir | pasta nova em Projetos/ sem AGENTS.md e' reconhecida ao abrir e, com o seu sim, ganha os tres arquivos, entrada no mapa e itens ocultos | `Get-ChildItem <raiz>\Projetos -Force -Directory: toda pasta, fora as da lista ignorar do mapa, tem AGENTS.md` | uma pasta de teste e' reconhecida pela skill abrir, que propoe a integracao; o teste e' desfeito no fim |
| Painel do Codex (atalho essencial) | uma janela com abrir e trabalhar por projeto; cada clique abre uma aba do Windows Terminal com o codex na pasta do projeto; abre sozinho no login | `Test-Path <raiz>\scripts\painel_codex.ps1; atalho 'Codex - painel' na Area de Trabalho e em shell:startup` | painel_codex.ps1 -Prova imprime BOTOES= igual a 2 vezes o numero de projetos do mapa (mais 1 se a versao escrita tiver o botao de sessao livre na raiz) |
| abrir_codex.ps1 (abertura da sessao) | abre o codex na pasta do projeto com a skill abrir ou trabalhar; o Codex nao tem nome de sessao nem cor, entao so a pasta muda | `Test-Path <raiz>\scripts\abrir_codex.ps1` | abrir_codex.ps1 -Simular imprime a pasta e o comando que abriria, sem abrir nada |
| Hook contra Get-Content \| Set-Content | no PowerShell 5.1 esse par corrompe acento e grava BOM sem erro; o hook recusa o comando antes de rodar | `Test-Path ~\.codex\hooks\bloqueia_set_content.ps1` | o script devolve o bloqueio para 'Get-Content a \| Set-Content a' e nada para 'git gc'; a regra tambem esta no AGENTS.md |
| Itens ocultos de proposito | o que so serve ao Codex fica com o atributo Oculto, por uma lista unica aplicada pela skill abrir e pela encerrar; a regra de listar sempre com -Force fica no AGENTS.md | `Test-Path <raiz>\ocultos.txt` | ocultos.py conferir sai 0; listar pasta sem -Force e' contra a regra do AGENTS.md |

## Opcionais

A falta de uma peça opcional não é pendência.

| Peça | Para que serve | Como conferir | Prova |
|---|---|---|---|
| PDF em LaTeX como no Overleaf | codigo a esquerda e PDF a direita no VS Code, Ctrl+S compila, duplo clique leva a linha | `Test-Path na pasta do latex-kit que o roteiro de montagem criou (a primeira secao dele diz onde)` | o guia do latex-kit compila o documento de exemplo sem erro |
