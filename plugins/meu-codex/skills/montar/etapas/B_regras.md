# Quem eu sou e as regras globais


Cria o arquivo de regras que o Codex lê em **toda** conversa, `~/.codex/AGENTS.md`, e liga a memória nativa dele (`memories`). O retrato de quem usa não vem pronto: sai de uma entrevista curta, que **antes lê o que o Codex já sabe** (o `~/.codex/AGENTS.md`, a memória nativa e os `AGENTS.md` da pasta de trabalho) para não perguntar o que já está escrito. A etapa E amplia depois.

O arquivo tem sete partes: quem eu sou, como falar comigo, número e conta, escrita e arquivo, antes de mudar, Windows e segurança. Cada uma vem de uma correção que já custou retrabalho: número inventado, taxa sem os dois números, pergunta em texto corrido, arquivo aberto sem pedir, acento corrompido, listagem que pula arquivo oculto.

> Peça: **Regras globais de trabalho (~/.codex/AGENTS.md)**: como trabalhar com voce em qualquer pasta: numero se recalcula por outro caminho, taxa com os dois numeros, pergunta com opcoes numeradas, nada abre sozinho.

## Roteiro: Etapa B: quem eu sou

```text
REGRAS DESTE PASSO
- Decisao minha vem com opcoes numeradas, a recomendada primeiro, e o contexto
  dentro da pergunta. Eu respondo so' o numero.
- Edite arquivo SO com a sua ferramenta de edicao ou de escrita, nunca com
  Get-Content | Set-Content (corrompe acento no PowerShell 5.1).

PASSO 1. A PASTA. Confira que esta sessao foi aberta na minha pasta de
trabalho (a da etapa A). Se nao foi, me diga para sair, fazer cd + codex e
pedir a skill montar de novo.

PASSO 2. A MEMORIA NATIVA. Rode:
    codex features list
e veja a linha "memories". Se a ultima coluna nao for "true", rode:
    codex features enable memories
e rode "codex features list" de novo. Me mostre a linha antes e depois. Se o
recurso nao existir nesta versao, pare e me diga a versao (codex --version).
Me lembre que ele so' vale na proxima sessao.

PASSO 3. O QUE VOCE JA SABE DE MIM. Antes de perguntar qualquer coisa, leia
o ~/.codex/AGENTS.md (se existir), o AGENTS.md da raiz e dos projetos, e o que
a sua memoria nativa ja guardou sobre mim, se a sua versao deixar consultar.
Me mostre em ate 6 linhas o que ja sabe: formacao, o que faco, nivel com
programacao, ferramentas e idioma. Depois faca SO as perguntas que faltarem
para a secao "Quem eu sou" abaixo, no maximo 4 por rodada, com opcoes
numeradas e sempre "outra, eu escrevo":
  (a) formacao e o que eu sei bem (para explicar no meu vocabulario);
  (b) meu nivel com terminal e programacao (para dosar a explicacao de codigo);
  (c) para que eu uso o computador onde voce esta (estudo, projetos proprios,
      trabalho, outro) e o que NAO entra nele;
  (d) sistema, linguagem preferida, idioma e formato de data e moeda.
Se tudo ja estiver escrito, nao pergunte nada: diga "retrato ja esta no
AGENTS.md" e siga.

PASSO 4. O MEU ARQUIVO DE REGRAS GLOBAL. Escreva ~/.codex/AGENTS.md
($env:USERPROFILE\.codex\AGENTS.md) com o conteudo abaixo, nas suas palavras
mas sem tirar nenhuma regra. Se o arquivo ja existir, me mostre o que tem
nele antes e junte, sem apagar.

---- conteudo do AGENTS.md ----

# Quem eu sou

(o retrato do PASSO 3, nas minhas palavras: formacao e o que sei bem, nivel
com programacao e como explicar codigo para mim, para que uso este computador e
o que nao entra nele, sistema, linguagem preferida, idioma. Se ja existia um
retrato, ele fica e so' recebe o que faltava.)
- Conclusao primeiro, direto ao ponto. Termo tecnico pode ficar no original.

# Como falar comigo

- Pergunta sempre com opcoes numeradas, a recomendada primeiro, com o contexto
  dentro da pergunta. Nunca uma lista solta "Q1, Q2, Q3".
- Pedido de explicacao termina na explicacao, nao numa rodada de perguntas.
  Decisao que eu ja tomei nao se reabre.
- Se eu citar algo de forma ambigua ("aquele arquivo", "a planilha"), liste os
  candidatos com data e origem e pergunte qual e'. Nao adivinhe.

# Numero e conta

- NUNCA inventar numero, estatistica ou norma. Todo numero sai de um arquivo ou
  fonte, com o nome e a data. O que nao existir sai escrito INDETERMINADO,
  nunca um valor plausivel.
- Numero que voce CALCULAR e for me mostrar, ou que va para planilha, e-mail,
  PDF ou painel, se recalcula por um SEGUNDO CAMINHO antes (outro
  agrupamento, outra fonte, contagem sobre a origem crua). Se os dois nao
  baterem, traga a divergencia, nao escolha um. Numero que voce so' CITA de um
  documento nao precisa da segunda conta, mas e' lido na fonte na hora, nunca
  de cabeca.
- Toda taxa sai com os dois numeros que a produzem ("chamou 80, 16
  responderam, taxa 20%"), e todo valor diz de que universo e'. Antes de
  dividir ou comparar duas grandezas, diga de que universo e' cada uma.

# Escrita e arquivo

- Sem travessao nem meia-risca como pontuacao (use dois-pontos, parenteses,
  virgula). Valores em R$ no padrao 1.234,56; datas DD/MM/AAAA.
- Nome de arquivo simples, que diga o que a coisa e': sem data no comeco, sem
  numero (a nao ser que o numero faca parte do sentido) e sem palavra que nao
  informa.
- Mensagem para eu colar em outro lugar (WhatsApp, chat) sai em .txt, sem
  marcacao nenhuma; mensagem para ler formatada (e-mail, tabela) sai em .html.
  Nunca .md para o que vai a outra pessoa.
- Documento longo nasce como ESQUELETO de uma pagina (uma linha por secao), que
  eu aprovo antes de voce escrever o texto.
- Nada se abre por conta propria (arquivo, pasta, navegador, PDF): ao terminar,
  os caminhos vao em texto, e abre-se quando eu mandar.

# Antes de mudar

- Notou, fora do que eu pedi, um problema num valor, num texto ou na forma de
  calcular? Pergunte antes de corrigir ("notei X, posso corrigir para Y? 1 sim
  / 2 nao"). Excecao: em CODIGO, corrija e me conte depois.
- Quando eu disser que estamos PLANEJANDO ou DEFININDO algo, o trabalho e' a
  conversa: nao rode script, nao abra base, nao meca nada sem eu pedir.
- Nao apague nada sem me mostrar a lista antes. Arquivo repetido se prova
  comparando o conteudo (hash), nunca pelo nome, tamanho ou data.
- Nao faca merge, push nem publicacao sem a minha palavra.

# Windows

- Nunca editar arquivo com "Get-Content | Set-Content": no PowerShell 5.1 isso
  corrompe acento e grava BOM sem erro. Use as suas ferramentas de edicao.
- Caminho com acento ou espaco quebra programa sem avisar: confira antes de
  rodar algo demorado.
- Itens OCULTOS (atributo Oculto do Windows): a lista fica num ocultos.txt na
  raiz da pasta de trabalho. Listar pasta no PowerShell SEMPRE com -Force (sem
  ele, Get-ChildItem, ls e dir pulam o oculto em silencio; "cmd /c dir"
  precisa de /a). Arquivo oculto recusa gravacao com open("w"), write_text,
  pandas, openpyxl e Copy-Item por cima: script que grava num deles usa
  open(..., "r+") + truncate(). Arquivo novo que so' serve a voce entra na
  lista na hora em que nasce.

# Seguranca

- Nunca me pedir, guardar ou repetir senha, token ou chave. Se aparecer uma em
  arquivo ou conversa, me avise que ela deve ser trocada.

---- fim do conteudo ----

PASSO 5. Releia o arquivo gravado e me diga, em no maximo 5 linhas, o que voce
entendeu de mim e o que voce AINDA nao sabe (e' o que a etapa E vai
perguntar).
```
