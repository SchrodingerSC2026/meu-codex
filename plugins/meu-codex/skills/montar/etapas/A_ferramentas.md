# Ferramentas essenciais


**O que se sabe do Codex:** esta skill foi escrita a partir do que o Codex CLI **0.172.0** mostrou: plugins e hooks ligados por padrão (`codex features list`), a memória nativa (`memories`) desligada até alguém ligar, skills do usuário em `~/.codex/skills/<nome>/SKILL.md` e o arquivo `~/.codex/hooks.json`. Onde a versão instalada for diferente, a etapa manda conferir na documentação do Codex e adaptar, dizendo o que mudou. O que o Codex não tem (nome de sessão e cor da aba) sai da skill com a razão escrita, em vez de ser inventado.

Começa pela pasta de trabalho: o Codex pergunta qual é, ensina a copiar o caminho com `Ctrl+Shift+C`, confere que é mesmo aquela pasta e explica que daqui em diante ele se abre com `cd` + caminho e só depois `codex` (na etapa G isso vira um clique). Depois confere o que já está instalado e **só instala o que falta**: Python com o ambiente `.venv` da raiz e o git.

> Peça: **Python e ambiente virtual**: as skills abrir e encerrar e os scripts da pasta de trabalho dependem dele.

## Roteiro: Etapa A: ferramentas essenciais

```text
FERRAMENTAS ESSENCIAIS

Vamos preparar este computador para trabalhar por projetos. Duas regras que
valem para tudo daqui em diante:

- Toda decisao minha vem com as OPCOES JA NUMERADAS, uma por linha, a
  recomendada primeiro e marcada "(recomendado)", e com o contexto dentro da
  pergunta (o que existe hoje, por que precisa de decisao, o que muda). Eu
  respondo so' o numero. Se a sua versao tiver uma ferramenta de perguntas
  com opcoes clicaveis, use-a no lugar, com a mesma regra.
- Antes de instalar qualquer coisa, CONFIRA se ela ja existe. O que ja existe
  nao se reinstala.

PASSO 0. A PASTA DE TRABALHO. Conduza este passo comigo, uma etapa de cada
vez, considerando que eu NAO entendo nada de terminal nem de pastas. Explique
cada coisa em uma ou duas frases simples e espere eu responder antes de
seguir.

  a) Me explique em duas frases o que e' a "pasta de trabalho": a pasta do
     computador onde ficam os meus projetos e tudo o que voce vai ler e criar
     para mim. Depois me pergunte qual e' ela.
  b) Me ensine a copiar o caminho dela: abra o Explorador de Arquivos (teclas
     Windows + E), clique UMA vez na pasta so' para selecionar, aperte
     Ctrl + Shift + C (copia o endereco ja entre aspas) e cole aqui com
     Ctrl + V.
  c) Confira que e' mesmo aquela pasta: o caminho existe (Test-Path)? Me
     mostre o primeiro nivel do que tem dentro (no maximo 20 nomes) e
     pergunte "e' esta a pasta?" (1 sim / 2 nao, e' outra). Compare com a
     pasta em que esta sessao foi aberta.
  d) Me explique como abrir o Codex do jeito certo daqui em diante: o
     terminal sempre "esta" dentro de alguma pasta, e o Codex so' enxerga e
     lembra das coisas da pasta em que foi aberto. Por isso, ANTES de digitar
     codex, eu digito cd, um espaco, colo o caminho, aperto Enter, e so'
     entao digito codex:
         cd <o caminho que eu colei, com as aspas que ele ja tem>
         codex
     Se esta sessao NAO foi aberta nessa pasta, me diga para sair (Ctrl+C duas
     vezes), fazer o cd + codex acima e pedir a skill montar de novo. So' siga
     para o PASSO 1 quando a sessao estiver na pasta certa.

PASSO 1. Inventario, sem instalar nada ainda:
    codex --version
    codex features list
    Get-ChildItem "$env:USERPROFILE\.codex\skills" -Force   (num computador novo a
      pasta nao existe: a linha da tabela diz "nao existe", sem erro)
    py --version
    git --version
    Test-Path .\.venv\Scripts\python.exe
Me mostre UMA tabela: ferramenta / ja instalada? / versao.

PASSO 2. Instale SO o que faltar, um de cada vez, dizendo em uma linha para
que serve:
  - Python:  winget install Python.Python.3.14
  - git:     winget install Git.Git
  - ambiente virtual da raiz, para os scripts da pasta e os testes das
    skills (rode na pasta raiz):
        py -m venv .venv
        .\.venv\Scripts\python.exe -m pip install pytest
    Se faltar outro pacote numa tarefa futura, me avise antes de instalar.

PASSO 3. Refaca o inventario e me mostre a tabela de novo, com uma coluna "o
que mudou". Comando que falhou: mostre a mensagem de erro, nao contorne.
Programa instalado agora pelo winget ou pelo pip so' entra no PATH de um
terminal NOVO: nesta mesma sessao, chame-o pelo caminho completo (Python:
"$env:LOCALAPPDATA\Programs\Python\Python314\python.exe"; git:
"C:\Program Files\Git\cmd\git.exe").
Se nao achar, diga qual faltou e siga: o check-up da proxima sessao prova.

Recurso ligado agora so' vale na proxima sessao: siga para a etapa B.
```
