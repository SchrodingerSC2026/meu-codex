# Estrutura da raiz


Uma pasta raiz com tudo dentro: os assuntos tocados direto pela raiz, a máquina que só serve ao Codex, os scripts e os projetos. A regra que sustenta o resto: **o que chega de fora nunca se edita**, e toda transformação vira arquivo novo, para qualquer resultado poder ser refeito rodando os scripts de novo.

> Peça: **Estrutura da pasta de trabalho e AGENTS.md da raiz**: Mini-projetos por assunto (o recebido, imutavel, junto do tratado), _sistema oculta com cache, estado e log, scripts, lib, secrets, backups de projeto, quarentena da faxina.

```texto A raiz como ela é
sua_raiz/
├─ AGENTS.md          convenções da raiz (o Codex lê sozinho)
├─ MEMORIA.md         o que se aprendeu sobre a raiz em si
├─ PENDENCIAS.md      o que está em aberto na raiz, com o TIPO
├─ ocultos.txt        lista do que fica oculto (etapa I)
├─ Mini-projetos/     um ASSUNTO por pasta: o que chegou de fora junto do que se tratou
│   └─ A_encerrados/  assunto encerrado vira um zip, com um LEIA-ME dentro
├─ _sistema/          a máquina, não assunto: cache, estado e log (oculta)
├─ scripts/           scripts reutilizáveis, parametrizados
├─ lib/               ajudantes compartilhados pelos scripts
├─ secrets/           credenciais: nada daqui entra em git
├─ ferramentas/       clones de ferramenta de terceiro e guias
├─ _backups_projeto/  cópias de segurança antes de mexer em algo grande
├─ _quarentena_faxina/  o que saiu na faxina, com manifesto para voltar
├─ .venv/             ambiente Python da raiz
└─ Projetos/
    ├─ projeto_x/     AGENTS.md, MEMORIA.md e PENDENCIAS.md próprios
    └─ A_encerrados/  projetos encerrados (visível)
```

Entregável novo nasce **dentro da pasta do assunto**, em `Mini-projetos/<assunto>/`: não há uma pasta de relatórios solta na raiz. Onde o que chegou de fora e o que se tratou se misturariam, o que chegou ganha subpasta própria, e essa subpasta não se edita. A pasta `Projetos/` só guarda projetos: o que não é projeto (encerrados, repositórios de outro time) entra na lista `ignorar` do mapa, e a skill `abrir` deixa de propor a integração dela.

## O que a etapa faz

- Pergunta quais pastas já existem com outro nome, e **só cria o que falta**.
- Grava o `AGENTS.md` da raiz a partir da semente abaixo, juntando com o que já existir.
- Cria o `ocultos.txt` com o cabeçalho que explica a lista. O mecanismo que aplica o atributo Oculto é da etapa I.

## Roteiro: Etapa C: estrutura da raiz

```text
Esta pasta e' a minha raiz de trabalho. Quero a estrutura abaixo, SO criando o
que faltar. Nao mova nem apague nada.

PASSO 1. Inventario, so leitura: liste o primeiro nivel desta pasta (com
-Force) e me mostre uma tabela: pasta ou arquivo do modelo / existe? Itens do
modelo: AGENTS.md, MEMORIA.md, PENDENCIAS.md, ocultos.txt, Mini-projetos,
_sistema, scripts, lib, secrets, ferramentas, _backups_projeto,
_quarentena_faxina, Projetos. Pasta que ja existe com OUTRO nome para o mesmo
papel (por exemplo dados_brutos e dados_tratados, do modelo antigo): pergunte
se ela fica como esta ou se o modelo se adapta a ela. Mover pasta
de dado quebra script em silencio: nao mova nada nesta etapa.

PASSO 2. Crie so o que faltou, com o papel de cada um:
  MEMORIA.md         "# Memoria da raiz" e uma linha: o que se aprendeu sobre
                     a raiz; decisao vigente, nunca a trilha
  PENDENCIAS.md      "# Pendencias da raiz", os tipos (Execucao, Decisao,
                     Espera, Projeto, Fonte) e uma secao "Encerrados" no fim
  Mini-projetos      um ASSUNTO por pasta (o que chegou de fora e o que se
                     tratou juntos; o que chegou nao se edita)
  Mini-projetos\A_encerrados   assunto encerrado vira um zip aqui
  _sistema           cache, estado e log dos scripts (vai para o ocultos.txt)
  scripts, lib       codigo reutilizavel e parametrizado
  secrets            credenciais; crie um LEIA-ME.md dizendo que NADA daqui entra
                     em git, e ponha a pasta no .gitignore de todo repositorio
                     que a contenha
  ferramentas        clones de ferramenta de terceiro
  _backups_projeto   copias de seguranca antes de mexer em algo grande
  _quarentena_faxina o que sair numa faxina, com manifesto para voltar
  Projetos           um projeto por pasta
  Projetos\A_encerrados  projetos encerrados

PASSO 3. AGENTS.md DA RAIZ. Se ja existir, mostre o que tem e junte sem apagar.
Escreva as convencoes abaixo (cada uma e' regra da raiz, nao
memoria):

---- inicio ----
# AGENTS.md da raiz

## Estrutura
(a arvore de pastas do PASSO 2, uma linha por pasta, com o papel dela)

## Convencoes
- O que chegou de fora e' imutavel. Toda transformacao vira arquivo novo na
  pasta do assunto, em Mini-projetos/<assunto>/, reproduzivel pelos scripts.
  Assunto sem pasta ganha pasta nova, com nome simples.
- Assunto encerrado vira um zip em Mini-projetos/A_encerrados/, com a pasta
  dele e um LEIA-ME.md dentro. Reabrir e' extrair de volta.
- Relatorio recorrente se escreve como script em scripts/, parametrizado
  (data-base, recorte), nao como analise de uso unico.
- Ambiente Python: .venv na raiz. Rodar sem ativar:
  .\.venv\Scripts\python.exe scripts\meu_script.py
- Validar dado antes de analisar: duplicidade de chave, valor negativo ou
  zerado inesperado, data fora de faixa; reportar o que achar.
- Explicar as premissas de qualquer calculo (base de dias, definicao de
  atraso, o que entra na curva).
- Ao mover arquivo de dado, procurar no codigo quem o le: o modo de falha e'
  mudo (o script nao acha o arquivo, trata como vazio e segue).
- Nome de arquivo simples, sem data na frente e sem numero.
- Tudo roda localmente. Credencial fica em secrets/ e nunca vai para a
  conversa, para log ou para nome de arquivo.
- Pasta nova que so serve ao Codex entra no ocultos.txt na hora em que nasce.
---- fim ----

PASSO 4. Se ocultos.txt nao existir, crie-o so com este cabecalho e
a linha _sistema (a etapa I liga o mecanismo):

# O que fica OCULTO na area de trabalho (atributo Hidden do Windows): uma
# linha por caminho, relativo a esta pasta. Linha comecada por # nao vale.
_sistema

PASSO 5. Prove: rode a listagem do primeiro nivel de novo e me mostre a tabela
do PASSO 1 agora toda "existe" (ou "mantida com outro nome, por escolha
minha"). Divergiu, pare e me mostre.
```
