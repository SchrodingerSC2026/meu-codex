---
name: montar
description: Monta ou atualiza, numa invocacao, o Codex para trabalhar por projetos (ferramentas, retrato e regras, estrutura, memoria, abertura, painel, fechamento, protecoes e check-up). Usar quando a pessoa pedir para montar ou atualizar o ambiente com a skill montar.
---

# montar

Monta ou atualiza o Codex para trabalhar por projetos, **numa invocação só**: percorre as etapas A a K desta skill, na ordem, e termina com o check-up. Rodar de novo num computador pronto é seguro: o que já está certo fica como está, e o resultado é "nada a fazer". É também o jeito de atualizar quem montou com uma versão anterior.

Os arquivos desta skill moram na pasta dela: `etapas/` (o roteiro de cada etapa), `../../arquivos/`, na pasta do plugin, dois níveis acima desta skill (os arquivos prontos que as etapas instalam ou usam como referência) e `checkup.md` (a tabela de todas as peças).

## Regras da montagem inteira

- **Decisão da pessoa vem com as opções já numeradas**, uma por linha, a recomendada primeiro e marcada "(recomendado)", e sempre uma última "outra, eu escrevo"; o contexto vai dentro da pergunta, em linguagem simples (o que existe hoje, por que pede decisão, o que muda). A pessoa responde só o número. Se esta versão do Codex tiver ferramenta de perguntas com opções clicáveis, use-a com a mesma regra. No máximo 4 perguntas por rodada.
- **Conferir antes de instalar.** O que já existe e passa na prova não se reinstala nem se reescreve. Arquivo que a etapa manda escrever "nas suas palavras" se compara pelo conteúdo (todas as seções e regras presentes), não letra a letra: estando tudo lá, é "igual".
- **Onde uma etapa diz "copie para .bkp"**, vale a regra de cópia com data e hora abaixo.
- **O que é da pessoa nunca se sobrescreve sem ela mandar:** `~/.codex/AGENTS.md`, os `AGENTS.md`, `MEMORIA.md` e `PENDENCIAS.md`, o mapa de projetos, a memória nativa. Nesses, só se acrescenta o que falta, mostrando o que entrou.
- **Arquivo se edita só com a ferramenta de edição ou de escrita.** Nunca `Get-Content | Set-Content` no PowerShell 5.1, que corrompe acento e grava BOM sem erro. Listar pasta no PowerShell sempre com `-Force`.
- **Antes de mexer em `~/.codex/config.toml` ou `~/.codex/hooks.json`, copiar o arquivo para o mesmo nome com `.<AAAAMMDD-HHMMSS>.bkp`** (data e hora: uma cópia nunca sobrescreve outra) e dizer.
- **Arquivo pronto que a etapa manda gravar se copia exatamente**, trocando só os marcadores (abaixo). Arquivo pronto que a etapa chama de REFERÊNCIA se lê e se adapta para o Codex, mostrando o que mudou.
- **Quando esta skill diz algo sobre o Codex que a versão instalada mostra diferente** (formato de hook, chamada de skill, opção de linha de comando), vale o que o Codex mostra: confira na documentação dele (a skill de documentação que acompanha o Codex, quando existir), adapte e diga o que mudou. Nada se inventa.
- **Nada se apaga e nada se abre por conta própria.** Caminhos de arquivo vão em texto.
- **Não parar para reiniciar.** Skill, recurso e hook ligados agora só valem na próxima sessão: a montagem segue até o fim mesmo assim, e o check-up marca essas peças como "instalada, prova na próxima sessão".
- **Comando que falhar:** mostrar a mensagem de erro e não contornar em silêncio.


## Marcadores dos arquivos prontos

Ao copiar um arquivo pronto, troque cada marcador pelo valor da pessoa: `<raiz>` pelo caminho completo da pasta de trabalho (etapa A), `<nome da raiz>` só pelo nome dela, `<seu usuario>` pelo usuário do Windows (o que vem depois de `C:\Users\`).

## Roteiro

1. **Ler todas as etapas** de `etapas/`, na ordem do nome (A a K), antes de começar.
2. **Etapa A primeiro**, até a pasta de trabalho estar confirmada e a sessão aberta nela.
3. **Primeira vez ou atualização?** Olhar se `~/.codex/skills/abrir` existe: se existe, é atualização. Em atualização, ou sempre que já houver um `~/.codex/AGENTS.md` (mesmo de antes desta skill), antes de qualquer outra mudança: criar `<raiz>\_backups_projeto` se faltar e copiar `~/.codex/AGENTS.md`, `~/.codex/config.toml`, `~/.codex/hooks.json` e as pastas `~/.codex/skills/abrir`, `trabalhar`, `encerrar` e `novo-projeto` (as que existirem) para `<raiz>\_backups_projeto\pre_atualizacao_<AAAAMMDD-HHMMSS>\`, contar os arquivos da cópia contra a origem e dizer os dois números.
4. **Percorrer as etapas B a J.** Em cada uma: fazer primeiro o inventário que ela pede; o que já está certo fica registrado como "já estava"; o resto segue o roteiro da etapa. Em atualização, o que a etapa manda ter se compara com o que existe (igual / ausente / diferente); diferente se mostra e se pergunta (manter o da pessoa / trocar pelo desta skill / juntar os dois). Extra opcional só se instala com o sim da pessoa, e o "não" não deixa pendência.
5. **Fechar com a etapa K**, o check-up, que percorre o `checkup.md`.
6. **Relatório final**, curto: o que foi instalado, o que já estava, o que ficou como estava por escolha da pessoa, o que foi adaptado porque o Codex mostrou diferente, onde está a cópia de segurança e as peças que só provam na próxima sessão. Terminar dizendo: "Saia do Codex, abra de novo na pasta de trabalho e peça a skill montar outra vez: num computador pronto ela só confere e sai com nada a fazer."
