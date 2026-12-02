# Fechamento: a skill encerrar


Cria a skill que fecha a conversa. Ela faz o inventário do que mudou (o que fechou, o que nasceu, o que mudou de valor), grava cada fato no lugar certo, troca as cópias do mesmo fato em outros arquivos por um ponteiro de uma linha e **procura o valor antigo em todos os arquivos** antes de dizer que terminou.

A prova é uma **busca por texto** feita pelo próprio Codex nos arquivos que ele editou e nos `AGENTS.md`, `MEMORIA.md` e `PENDENCIAS.md`. A busca pega o valor antigo escrito igual; não pega o mesmo valor em outra grafia (96,45% contra 96.45), então a skill manda procurar nas duas.

> Peça: **Skill encerrar**: fecha a sessao: grava cada fato no destino certo e prova por varredura que o valor antigo sumiu.

## Roteiro: Etapa H: a skill encerrar

```text
FECHAMENTO DA CONVERSA: A SKILL encerrar

Quero fechar cada conversa chamando a skill encerrar: ela grava o que mudou no
destino certo, troca as copias do mesmo fato por um ponteiro de uma linha e
PROVA que o valor antigo sumiu. Pedir "atualize a memoria" em texto livre deixa
cada conversa decidir o que procurar, e o mesmo fato acaba em dois arquivos com
valores diferentes.

REGRAS DESTE PASSO
- Decisao minha vem com opcoes numeradas, a recomendada primeiro, e o contexto
  dentro da pergunta.
- Edite arquivo SO com a sua ferramenta de edicao ou de escrita.

PASSO 1. Confira que existem a skill abrir e o mapa
~/.codex/skills/abrir/mapa_dos_projetos.json (etapa F). Se faltar, pare e me
diga: rode a etapa F antes.

PASSO 2. Crie ~/.codex/skills/encerrar/SKILL.md (cabecalho: name: encerrar,
description curta: "fecha a conversa gravando o que mudou e provando que o
valor antigo sumiu") com estas instrucoes:
  1. Liste para si o que mudou nesta conversa: o que fechou, o que nasceu, e o
     que mudou de valor (anote o valor ANTIGO e o novo).
  2. Grave cada coisa no lugar certo:
       - regra que vale sempre: ~/.codex/AGENTS.md, em 1 a 3 linhas;
       - o que se aprendeu sobre um projeto: o MEMORIA.md da pasta dele;
       - o que se aprendeu sobre mim: a memoria nativa;
       - o que ficou em aberto: PENDENCIAS.md da pasta do projeto, cada item
         com o TIPO (Execucao = decidido, falta fazer, com a especificacao
         completa junto; Decisao = falta eu escolher; Espera = depende de
         outra pessoa; Projeto = grande, a desenhar; Fonte = o dado nao
         existe). Passo seguinte de um plano e rotina que se repete nao sao
         pendencia.
       - item encerrado vai para a secao "Encerrados" do PENDENCIAS.md.
  3. Guarde sempre a decisao VIGENTE: mudou, reescreve; nada de "antes era X,
     agora e' Y". Nao grave contagem que um script mede em segundos, nem data
     relativa ("ontem" vira DD/MM/AAAA).
  4. Cada fato mora em UM lugar. Onde ele aparecia em outro arquivo, troque a
     copia por um ponteiro de uma linha ("ver MEMORIA.md, secao X").
  5. PROVA. Para cada valor ANTIGO anotado, procure o texto em todos os
     arquivos que voce editou e nos AGENTS.md, MEMORIA.md e PENDENCIAS.md do
     projeto e da raiz, em todas as grafias (96,45% e 96.45; 1.234,56 e
     1234.56). Ele nao pode ter sobrado em lugar nenhum. Se sobrar, corrija
     antes de dizer que terminou. Listar pasta no PowerShell SEMPRE com -Force.
  6. Me mostre uma tabela curta: arquivo / o que mudou / por que, e a frase
     "valor antigo procurado em N arquivos: nenhuma ocorrencia" com o N real.

PASSO 3. PROVE o passo 5 da skill (a busca), a mao, porque a skill so' vale na
proxima sessao. Com um valor inventado, sem tocar nos meus arquivos:
numa pasta de teste em <raiz>\_backups_projeto\teste_encerrar\, crie dois .md
com a mesma frase "o limite e 10", troque o valor para 20 em um deles e,
seguindo o passo 5 da skill, mostre que a busca ACHA o "10" que sobrou no outro e manda corrigir.
Depois apague a pasta de teste e me diga que apagou.

PASSO 4. Acrescente ao ~/.codex/AGENTS.md, em no maximo 3 linhas: "o fim da
conversa e' a skill encerrar, que eu chamo; ela grava e relata sem perguntar
antes, e prova com uma busca que o valor antigo sumiu".

Skill nova so' vale na proxima sessao.
```
