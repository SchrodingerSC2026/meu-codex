# Abertura: as skills abrir e trabalhar


Duas skills do Codex, para não explicar tudo de novo a cada conversa. Ficam em `~/.codex/skills/<nome>/SKILL.md`, no mesmo formato das skills que o próprio Codex traz (cabeçalho com `name` e `description`, depois as instruções). Elas dependem do **mapa de projetos**, um arquivo `mapa_dos_projetos.json` que lista os projetos da pasta `Projetos/`, com a ordem em que aparecem no painel (etapa G).

| Skill | Para que serve |
|---|---|
| `abrir` | Abre a conversa de um projeto: lê as regras, a memória e as pendências, e devolve em poucas linhas o que está aberto, por assunto |
| `trabalhar` | Faz a mesma leitura e já começa a tarefa que vem depois do nome do projeto |

**O que o Codex não tem:** nome de sessão e cor da aba (o Claude tem; o `codex --help` desta versão não traz nenhum dos dois), então o projeto se distingue só pela pasta. Como uma skill é chamada (pelo nome, por `$` ou pelo menu de skills) pode variar com a versão: a etapa manda conferir e dizer o que valeu.

> Peça: **Skill abrir**: abre a conversa de um projeto lendo regras, memoria e pendencias, e devolve o que esta aberto por assunto.

> Peça: **Skill trabalhar**: abre a conversa de um projeto e ja comeca a tarefa que vem depois do nome do projeto.

## Roteiro: Etapa F: as skills abrir e trabalhar

```text
SKILLS DE ABERTURA: abrir E trabalhar

REGRAS DESTE PASSO
- Decisao minha vem com opcoes numeradas, a recomendada primeiro, e o contexto
  dentro da pergunta.
- Edite arquivo SO com a sua ferramenta de edicao ou de escrita. Listar pasta
  no PowerShell SEMPRE com -Force.

PASSO 1. Confira no que a sua documentacao ou a sua lista de skills diz: onde
fica a pasta de skills do usuario (esperado: ~/.codex/skills/<nome>/SKILL.md),
qual o cabecalho que uma skill exige e COMO uma skill e' chamada nesta versao.
Me diga o que achou antes de criar qualquer coisa.

PASSO 2. O MAPA DE PROJETOS. Liste as pastas de Projetos/ (com -Force) e me
mostre a tabela proposta: nome / pasta / ordem. Pergunte se alguma pasta NAO e'
projeto (arquivados, copias de outro lugar): essas entram em "ignorar". So'
depois do meu sim, grave ~/.codex/skills/abrir/mapa_dos_projetos.json assim:
  {"raiz_workspace": "<caminho da minha raiz>",
   "ignorar": ["<pastas que nao sao projeto>"],
   "projetos": {"<nome>": {"pasta": "Projetos/<pasta>", "ordem": 1}}}
A raiz tambem e' um projeto, com a pasta ".". Nome em minusculas, sem acento.

PASSO 3. A SKILL abrir. Crie ~/.codex/skills/abrir/SKILL.md, com o cabecalho
que voce confirmou no PASSO 1 (name: abrir, e uma description curta que diga
"abre a conversa de um projeto"), e estas instrucoes:
  1. Procure o projeto pelo nome que veio depois da skill, no
     mapa_dos_projetos.json. Sem nome, use a pasta em que a sessao esta; se ela
     nao estiver no mapa, pergunte.
  2. PROJETO NOVO: liste Projetos/ (com -Force). Toda pasta que nao esta no mapa
     nem em "ignorar" e' projeto novo: siga a skill novo-projeto (etapa G);
     se ela ainda nao existir, so' avise qual pasta e' nova.
  3. Leia o ~/.codex/AGENTS.md e o AGENTS.md da pasta do projeto. Conflito
     entre duas regras: diga qual achou.
  4. Leia o MEMORIA.md e o PENDENCIAS.md do projeto. Consulte a sua memoria
     nativa sobre o assunto: se ela contradisser o que os arquivos dizem hoje,
     o arquivo vence e voce me avisa.
  5. Rode o scripts\ocultos.py aplicar da raiz, se ele existir (etapa I).
  6. Devolva em ate 10 linhas o que esta aberto, por assunto, com o TIPO de
     cada pendencia, e o que voce NAO vai tocar. Nao comece trabalho nenhum.

PASSO 4. A SKILL trabalhar. Crie ~/.codex/skills/trabalhar/SKILL.md (name:
trabalhar, description curta: "abre a conversa de um projeto e ja comeca a
tarefa") com as mesmas instrucoes 1 a 5 da skill abrir e, no lugar da 6:
  6. Diga em ate 3 linhas o que entendeu da tarefa e o que NAO vai tocar, e
     comece. A tarefa e' o que vem depois do nome do projeto; se vier vazia,
     pergunte qual e'.

PASSO 5. Prove: me mostre o caminho das duas SKILL.md, a lista de skills em que
elas aparecem e como eu chamo cada uma. Me lembre que skill nova so' vale na
sessao seguinte; na sessao seguinte, chamar a skill abrir numa pasta de
projeto tem de devolver o resumo do PASSO 3.6.
```
