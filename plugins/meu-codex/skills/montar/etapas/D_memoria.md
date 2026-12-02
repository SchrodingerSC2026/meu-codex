# Memória: regra global, arquivos de projeto e memória nativa


O Codex tem **memória nativa** (o recurso `memories`, ligado na etapa B), que ele grava e consulta sozinho. Ela convive com os arquivos do modelo, e a pergunta que decide onde cada coisa mora é **"preciso saber isto ANTES de abrir o projeto?"**

> Peça: **Memoria em tres camadas**: AGENTS.md global so de regra, MEMORIA.md e PENDENCIAS.md por projeto, mais a memoria nativa do Codex (memories).

| Camada | O que guarda | Onde fica |
|---|---|---|
| `~/.codex/AGENTS.md` | Regra que vale em qualquer pasta, em uma a três linhas cada | pasta do usuário do Codex |
| `MEMORIA.md` do projeto | O que se aprendeu naquele projeto: decisões e o porquê, lições de erro, onde as coisas ficam | na pasta do projeto |
| `PENDENCIAS.md` do projeto | O que está em aberto, cada item com o TIPO | na pasta do projeto |
| memória nativa (`memories`) | O que o Codex aprende de você e dos projetos ao conversar | gerenciada pelo Codex |

**Estado não entra em nenhuma memória.** Fila, prioridade e "está aberto ou fechado" moram no `PENDENCIAS.md`: estado envelhece em dias, e na memória envelhece sem ninguém ver. Quando a memória nativa contradiz o que os arquivos dizem hoje, **o arquivo vence** e o Codex avisa. Guarda-se a decisão vigente: mudou, reescreve a linha; "antes era X, agora é Y" não entra.

Tipos de pendência: **Execução** (decidido, falta fazer; leva a especificação completa junto), **Decisão** (falta você escolher), **Espera** (depende de alguém de fora), **Projeto** (grande, a desenhar) e **Fonte** (o dado não existe). O passo seguinte de um plano e a rotina que se repete a cada ciclo não são pendência.

## Roteiro: Etapa D: diagnóstico e organização

```text
DIAGNOSTICO E ORGANIZACAO PARA O MODELO DE PROJETOS

Esta pasta e' a minha raiz de trabalho. Quero organizar regras, memoria e
pendencias no modelo abaixo. Nao mova nada antes de eu aprovar a lista.

O MODELO
  - Cada projeto e' uma pasta em Projetos/, com tres arquivos:
      AGENTS.md     regras do projeto (curto; nao e' deposito de memoria)
      MEMORIA.md    o que se aprendeu ali: decisoes e o porque, licoes de erro,
                    onde as coisas ficam
      PENDENCIAS.md o que esta em aberto, cada item com o TIPO (Execucao,
                    Decisao, Espera, Projeto, Fonte)
  - A raiz tem os mesmos tres arquivos, para o que nao e' de projeto.
  - ~/.codex/AGENTS.md guarda so' REGRA que vale em qualquer pasta.
  - A regua de cada item: "preciso saber isto ANTES de abrir o projeto?" Sim e
    vale em todo lugar: ~/.codex/AGENTS.md. So' naquele projeto: MEMORIA.md do
    projeto. E' estado (fila, prioridade, aberto/fechado): PENDENCIAS.md,
    nunca memoria.

PASSO 1. Inventario, so' leitura:
  - as pastas em Projetos/ e se cada uma tem AGENTS.md, MEMORIA.md,
    PENDENCIAS.md
  - o ~/.codex/AGENTS.md e o AGENTS.md da raiz
  - o que a memoria nativa ja guardou, se a sua versao deixar listar
Me diga em ate 8 linhas o que achou, incluindo o que a memoria diz e os
arquivos contradizem (o que esta nos arquivos vence).

PASSO 2. Se houver pasta que parece projeto mas nao esta em Projetos/, ou
projeto sem nome claro, pergunte antes de seguir.

PASSO 3. Para cada pasta de projeto sem os tres arquivos, proponha o conteudo
inicial de cada um e me mostre a lista (nome do arquivo / o que vai dentro).
Crie PENDENCIAS.md com o cabecalho dos tipos e uma secao "Encerrados" no fim:
a skill encerrar da etapa H depende dela.

PASSO 4. So' depois do meu "sim", crie os arquivos que faltam. Nada e'
apagado nem sobrescrito: arquivo que ja existe so' recebe o que falta, e voce
me mostra o que acrescentou.

PASSO 5. Prove: liste de novo as pastas de Projetos/ (com -Force) e me mostre
a tabela projeto / AGENTS.md / MEMORIA.md / PENDENCIAS.md, toda "existe".
Divergiu, pare e me mostre.

PASSO 6. Me diga em 5 linhas o que mudou.
```
