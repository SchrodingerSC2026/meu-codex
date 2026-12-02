# Proteções


Duas proteções contra erros que custam caro e passam sem aviso. Cada uma tem o seu roteiro.

## Proteção 1: acento corrompido

No PowerShell 5.1, ler e regravar um arquivo com `Get-Content ... | Set-Content ...` lê UTF-8 como ANSI e regrava com CRLF: corrompe acento e grava BOM **sem erro nenhum**. Duas camadas: a regra já está no `AGENTS.md` (etapa B), e o hook abaixo **recusa o comando antes de ele rodar**.

**O que não está confirmado:** o script lê um JSON no `stdin` com `tool_input.command` e responde `permissionDecision: deny`. O Codex 0.172.0 tem hooks ligados, mas o contrato exato não foi conferido nesta skill: a etapa manda o Codex conferir o contrato da versão dele e adaptar **só a leitura da entrada e a saída de bloqueio**, mantendo a mesma expressão regular, e provar com dois casos. Se o Codex desta versão não tiver hook que roda antes de comando de shell, a regra do `AGENTS.md` continua valendo e a etapa diz isso.

> Peça: **Hook contra Get-Content | Set-Content**: no PowerShell 5.1 esse par corrompe acento e grava BOM sem erro; o hook recusa o comando antes de rodar.

## Roteiro: Etapa I1: proteção contra acento corrompido

```text
PROTECAO CONTRA ACENTO CORROMPIDO

REGRAS DESTE PASSO
- Decisao minha vem com opcoes numeradas, a recomendada primeiro, e o contexto
  dentro da pergunta.
- Antes de mexer em ~/.codex/hooks.json ou no config.toml, copie o arquivo para
  o mesmo nome com .bkp e me diga.
- Edite arquivo SO com a sua ferramenta de edicao ou de escrita.

PASSO 1. Confira que os hooks estao ligados: codex features list. A linha
"hooks" tem de terminar em "true". Se nao, rode codex features enable hooks e
confira de novo.

PASSO 2. O script abaixo e' a REFERENCIA (escrito para outro agente). A versao
para o Codex vai em ~/.codex/hooks/bloqueia_set_content.ps1 (so' ASCII, de
proposito), escrita no PASSO 3.

ARQUIVO DE REFERÊNCIA: `arquivos/home/.claude/hooks/bloqueia_set_content.ps1` (na pasta do plugin: `../../arquivos/home/.claude/hooks/bloqueia_set_content.ps1` a partir da pasta desta skill). Leia-o e escreva a versão adaptada que este passo pede; não o copie como está.

PASSO 3. O script foi escrito para o contrato de hook do Claude Code. Confira na
sua documentacao o formato de hook desta versao do Codex: onde se registra
(~/.codex/hooks.json ou o config.toml), qual evento roda antes de um comando de
shell, que JSON chega e o que o hook devolve para bloquear. Se o contrato for
diferente, ADAPTE so' a leitura da entrada e a saida de bloqueio, mantendo a
mesma expressao regular, e me mostre o que mudou. Se NAO existir evento antes de
comando de shell, pare aqui e me diga: a regra do AGENTS.md segue valendo. Se
existir, registre o hook nesse evento.

PASSO 4. Prove com dois casos, passando pelo stdin do script o JSON que o
Codex REALMENTE manda (copiado da documentacao ou de um registro do Codex,
nunca o formato do outro agente): um hook que nao acha o comando no JSON passa
calado, e a prova do "git gc" passaria mesmo assim. Casos:
  - o comando "Get-Content a.txt | Set-Content a.txt"
      Esperado: o script devolve o bloqueio.
  - o comando "git gc"
      Esperado: o script nao devolve nada.
Depois, numa sessao nova, peca a voce mesmo para rodar
"Get-Content teste.txt | Set-Content teste.txt" num arquivo de teste criado na
pasta temporaria. Esperado: o comando e' recusado antes de rodar. Se qualquer
prova falhar, me mostre a saida e nao diga que funcionou.
```

## Proteção 2: itens ocultos de propósito

Para deixar a área de trabalho limpa, o que só serve ao Codex (os `AGENTS.md`, `MEMORIA.md` e `PENDENCIAS.md` dos projetos, por exemplo) pode ficar com o **atributo Oculto** do Windows, por uma lista única, o `ocultos.txt` da raiz, que o `ocultos.py` aplica. Duas armadilhas medidas, que o `AGENTS.md` já avisa: **listagem sem `-Force` pula o oculto em silêncio**, e **arquivo oculto recusa gravação por cima** com `open("w")`, pandas, openpyxl e `Copy-Item` (o caminho que funciona é `open(..., "r+")` com `truncate()`).

Quem aplica a lista são as skills `abrir` (passo 5) e `encerrar`; a etapa pergunta se você quer também um hook, se a versão tiver evento depois de editar arquivo.

> Peça: **Itens ocultos de proposito**: o que so serve ao Codex fica com o atributo Oculto, por uma lista unica aplicada pela skill abrir e pela encerrar; a regra de listar sempre com -Force fica no AGENTS.md.

## Roteiro: Etapa I2: itens ocultos

```text
ITENS OCULTOS DE PROPOSITO

REGRAS DESTE PASSO
- Decisao minha vem com opcoes numeradas, a recomendada primeiro, e o contexto
  dentro da pergunta.
- Edite arquivo SO com a sua ferramenta de edicao ou de escrita. Listar pasta no
  PowerShell SEMPRE com -Force.
- Nada aqui se apaga. Ocultar nao muda o conteudo.

PASSO 1. Grave o script abaixo, EXATAMENTE como esta, em <raiz>\scripts\ocultos.py
(os comentarios dele citam o ambiente de origem e arquivos que nao vem nesta
skill: mantenha o texto e ignore essas citacoes).
Ele le a lista <raiz>\ocultos.txt (etapa C) e aplica o atributo Oculto.

ARQUIVO PRONTO: `arquivos/raiz/scripts/ocultos.py` (na pasta do plugin: `../../arquivos/raiz/scripts/ocultos.py` a partir da pasta desta skill). Copie-o EXATAMENTE, byte a byte, para o destino que este passo indica, trocando só os marcadores entre sinais de menor e maior pela tabela de marcadores do SKILL.md.

PASSO 2. Prove, sem ocultar nada meu: crie <raiz>\_backups_projeto\teste_ocultos\
com uma raiz de mentira (use a opcao --raiz do script), um ocultos.txt com uma
linha e um arquivo para ocultar. Rode:
  .\.venv\Scripts\python.exe scripts\ocultos.py aplicar --raiz <a raiz de mentira>
  .\.venv\Scripts\python.exe scripts\ocultos.py conferir --raiz <a raiz de mentira>
    Esperado: o item fica Oculto (Get-Item -Force mostra o atributo) e conferir
    sai 0.
  Depois, tente gravar por cima do arquivo oculto com open("w") e mostre o erro
  de permissao; grave com open("r+") e truncate() e mostre que funciona.
Apague a pasta de teste e me diga que apagou.

PASSO 2b. A SUA FERRAMENTA DE EDICAO E O ARQUIVO OCULTO. Na pasta de teste,
oculte um .md e edite-o com a SUA ferramenta de edicao (a mesma que as skills
abrir e encerrar usam). Se a edicao falhar, AGENTS.md, MEMORIA.md e
PENDENCIAS.md NAO entram no ocultos.txt (o encerrar precisa editar os tres):
diga isso e siga so' com o resto.

PASSO 3. A lista de verdade. Mostre o que SO serve ao Codex na minha raiz (os
AGENTS.md, MEMORIA.md e PENDENCIAS.md dos projetos, o proprio ocultos.txt) e me
pergunte, item a item ou por grupo, o que entra na lista. Com o meu sim,
acrescente os caminhos (um por linha, relativos a raiz) ao ocultos.txt e rode
"scripts\ocultos.py aplicar".

PASSO 4. Confira que as skills abrir (passo 5 dela) e encerrar rodam o
"scripts\ocultos.py aplicar". Se a encerrar ainda nao roda, acrescente o passo
com a ferramenta de edicao e me mostre.

PASSO 5. Hook (opcional): confira na sua documentacao se o Codex desta versao
tem hook que roda depois de editar arquivo ou na abertura da sessao. Me mostre o
que achou e pergunte se eu quero o hook; sem ele, as skills bastam.

PASSO 6. Me lembre da regra: listar pasta no PowerShell SEMPRE com -Force, e
script que grava num arquivo oculto usa open(..., "r+") + truncate().
```
