# Meu Codex

Plugin do Codex com uma skill só, **`montar`**, que deixa o Codex trabalhando por projetos num computador Windows, numa invocação: ferramentas, retrato e regras globais, estrutura da pasta de trabalho, memória, abertura de conversa por projeto, painel com um botão por projeto, fechamento que prova o que gravou, proteções e check-up. Rodada de novo num computador pronto, só confere e sai com "nada a fazer"; é também como se atualiza uma montagem anterior.

O plugin não traz dado de ninguém: o retrato de quem usa nasce de uma entrevista, que antes lê o que o Codex já sabe (memória nativa e `AGENTS.md`) para não perguntar de novo.

## Instalar

Com o Codex CLI instalado:

```powershell
codex plugin marketplace add SchrodingerSC2026/meu-codex
codex plugin add meu-codex@meu-codex
```

Abra o Codex **dentro da pasta de trabalho** (`cd "<caminho da pasta>"` e depois `codex`) e peça: "use a skill montar". Na lista de skills ela aparece como `meu-codex:montar`.

## O que a montagem faz

| Etapa | O que fica pronto |
|---|---|
| A. Ferramentas | Python e o `.venv` da pasta de trabalho, git |
| B. Retrato e regras | `~/.codex/AGENTS.md` com o retrato (por entrevista) e as regras globais; memória nativa ligada |
| C. Estrutura | a pasta de trabalho com `Mini-projetos/`, `_sistema/`, `scripts/`, `Projetos/` e o `AGENTS.md` da raiz |
| D. Memória | os três arquivos de cada projeto (`AGENTS.md`, `MEMORIA.md`, `PENDENCIAS.md`) |
| E. Entrevista | o Codex conhece quem usa além do retrato inicial |
| F. Abertura | as skills `abrir` e `trabalhar`, com o mapa de projetos |
| G. Painel | uma janela com `abrir` e `trabalhar` por projeto, e projeto novo reconhecido |
| H. Fechamento | a skill `encerrar`, que prova por busca que o valor antigo sumiu |
| I. Proteções | bloqueio de `Get-Content \| Set-Content` e itens ocultos |
| J. Extras | opcional: PDF em LaTeX, como no Overleaf |
| K. Check-up | a tabela de todas as peças, com o comando que confere cada uma |

## Para manter vivo

- **Projeto novo em `Projetos/`** é reconhecido quando a skill `abrir` é chamada: três arquivos, entrada no mapa, itens ocultos. Pasta que não é projeto entra em `ignorar` no mapa.
- **A memória guarda a decisão vigente, nunca a trilha.** Quando a memória nativa contradiz um arquivo, o arquivo vence.
- **Fechar uma decisão é fechar nas duas pontas:** o `PENDENCIAS.md` e o arquivo ou a memória que falava dela. É o que a skill `encerrar` faz e prova.
- **Toda pendência declara o tipo** (Execução, Decisão, Espera, Projeto, Fonte). Passo seguinte de plano e rotina que se repete não são pendência.
- **Correção que vale para sempre se grava na hora, na camada certa:** regra de qualquer pasta no `~/.codex/AGENTS.md`; o que só vale num projeto no `MEMORIA.md` dele; estado no `PENDENCIAS.md`.
- **Arquivo ou pasta nova que só serve ao Codex** entra no `ocultos.txt` na hora em que nasce.

A skill foi escrita a partir do que o Codex CLI 0.172.0 mostrou (`codex --help`, `codex features list`, a pasta `~/.codex`); onde uma versão nova for diferente, ela manda conferir na documentação do Codex e adaptar, dizendo o que mudou. O repositório é gerado: não se edita à mão.
