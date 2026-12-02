# LaTeX local no Windows, como no Overleaf: guia de montagem

**Gerado em 15/10/2026 a partir do kit em uso.**

Este guia monta, num Windows que não tem nada instalado, um ambiente de escrita em LaTeX parecido com o Overleaf: o código à esquerda e o PDF à direita dentro do VS Code, o PDF refeito a cada Ctrl+S, duplo clique no PDF levando à linha certa do código, e um atalho ao lado de cada PDF que reabre a edição dele com um clique.

## Como usar este guia

1. Copie este arquivo para uma pasta de trabalho (por exemplo `Documents\montagem`), abra o PowerShell nela e rode `codex`.
2. Escreva: **"Leia o arquivo como_montar_o_latex_kit.md desta pasta, siga o guia e monte o ambiente. Me pergunte onde criar a pasta do kit antes de começar."**
3. O Codex instala e testa tudo. Instalação, registro do Windows e configuração do VS Code ficam fora da pasta da sessão: quando ele pedir para rodar um comando fora dela, confira o comando e aprove. Se o Windows pedir, autorize as instalações.
4. No fim, siga **"Como usar no dia a dia"** com um documento seu.

## O que você terá no fim

| Funcionalidade | Como funciona |
|---|---|
| Compilar ao salvar | Ctrl+S no VS Code compila e atualiza o PDF ao lado |
| Do PDF para o código | duplo clique numa linha do PDF leva ao arquivo e à linha certos, inclusive dentro de tabela |
| Do código para o PDF | Ctrl+Alt+J marca no PDF o trecho da linha do cursor |
| Um arquivo por seção | o `main.tex` só lista as seções; cada uma é um `NN-assunto.tex`, e salvar em qualquer uma compila o documento inteiro |
| Barra lateral enxuta | só aparecem `figuras/`, o `main.tex` e as seções |
| PDF no projeto | com um `destino.txt` no documento, cada compilação sem erro copia o PDF para a pasta do projeto |
| Atalho de edição | ao lado do PDF no projeto fica um `<nome>.texkit`: duplo clique abre o código e o PDF lado a lado |
| Aviso de PDF velho | ao fechar o documento, o VS Code avisa se o PDF do projeto não é o da última edição |
| Quatro modelos | apresentação, memo com capa opcional, relatório curto e relatório técnico com capítulos e bibliografia |
| Documento novo | `novo_documento.bat`: escolhe o modelo, digita o nome, abre no VS Code |
| Sem VS Code | `compilar.bat` recompila a cada salvamento e mostra no SumatraPDF |
| Seu logo | copie um `logo.png` para `estilo/` e ele passa a sair no topo das páginas; sem o arquivo, sai sem logo |

---

## Instruções para o Codex

> Esta seção é para o Codex que for montar o ambiente. Não há nada a inventar: todo arquivo do kit está no **Anexo**, e um extrator recria a pasta inteira a partir deste próprio guia.

**Regras desta tarefa:**
- Execute os comandos você mesmo. Pergunte ao usuário **apenas** onde criar a pasta `latex-kit` (sugira `C:\Users\<SeuUsuario>\Documents\latex-kit`).
- ⛔ **Não grave nada disto como regra ou preferência** no `AGENTS.md` nem na memória nativa (`memories`) do usuário.
- Comando fora da pasta da sessão (winget, registro do Windows, `%APPDATA%`, `%LOCALAPPDATA%`): peça a aprovação ao usuário, mostrando o comando; nunca contorne o sandbox por outro caminho. Medido no modo `workspace-write`: gravar no `%APPDATA%` dá "acesso negado".
- ⚠️ Não abra a sessão nem aponte a pasta de trabalho pelo caminho curto do Windows (`C:\Users\ABCDEF~1\...`, que aparece quando o usuário tem acento no nome): medido, o sandbox nega gravação até dentro da própria pasta da sessão. Use o caminho longo.
- ⛔ **Não sobrescreva configuração existente.** No `settings.json` do VS Code e no arquivo do SumatraPDF, **mescle** as chaves, preserve as que já existem e faça backup antes.
- ⛔ **Não digite arquivo do kit à mão.** O único arquivo que você escreve é o extrator do Passo 2; ele grava cada arquivo com a codificação e o fim de linha certos (UTF-8 sem BOM, `.bat` em CRLF, `.ps1` em ASCII).
- Edite arquivo com a sua ferramenta de edição (aplicar patch), nunca com `Get-Content | Set-Content` do PowerShell 5.1 (corrompe acento e grava BOM). O `settings.json` do VS Code e o `SumatraPDF-settings.txt` ficam fora da pasta da sessão: mescle as chaves com um script Node (o Node vem no Passo 1) que leia e grave em UTF-8 sem BOM, depois do backup.
- Cada passo tem um teste. **Rode o teste e só avance se ele passar**; se falhar, investigue a causa e conte ao usuário, sem contornar em silêncio.
- ⛔ **Para conferir a tela, capture só a janela do VS Code** (`PrintWindow` no handle da janela), **nunca a tela inteira**: a tela do usuário pode ter dado pessoal aberto em outro programa.
- Troque `<SeuUsuario>` e `<kit>` pelo usuário real e pela pasta escolhida em todo caminho abaixo.

### Passo 1: instalar os programas

```powershell
$ids = 'MiKTeX.MiKTeX','StrawberryPerl.StrawberryPerl','SumatraPDF.SumatraPDF','oschwartz10612.Poppler','OpenJS.NodeJS.LTS'
foreach ($i in $ids) { winget install --id $i -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity }
```

- O VS Code já precisa estar instalado. Instale a extensão LaTeX Workshop com o `code.cmd` (e não o `Code.exe`, que é o executável gráfico e não espera nem devolve código de saída): `& "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd" --install-extension James-Yu.latex-workshop --force`.
- O Strawberry Perl é obrigatório (o `latexmk` do MiKTeX roda em Perl). O Node serve só para os testes da extensão.
- ⚠️ O PATH novo não chega ao shell já aberto. Antes de cada teste: `$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine')+';'+[Environment]::GetEnvironmentVariable('Path','User')`.
- Ligue a instalação automática de pacotes e atualize o MiKTeX: `initexmf --set-config-value "[MPM]AutoInstall=1"`, `miktex packages update-package-database` e `miktex packages update`.

**Teste:** `xelatex`, `latexmk`, `biber`, `perl`, `synctex`, `pdftotext` e `node` respondem pelo nome, e `initexmf --show-config-value "[MPM]AutoInstall"` devolve `1`.

### Passo 2: recriar o kit a partir deste guia

1. Grave este guia em disco, se ele ainda não estiver (por exemplo `<kit>\..\guia_latex_kit.md`).
2. Grave o bloco abaixo, exatamente como está, em `extrair_kit.ps1` numa pasta temporária. É o único arquivo escrito à mão.
3. Rode: `powershell -NoProfile -ExecutionPolicy Bypass -File extrair_kit.ps1 -Guia <guia.md> -Destino <kit>`. A pasta `<kit>` tem de estar vazia ou não existir.

<!-- EXTRATOR:inicio -->
```powershell
# extrair_kit.ps1 : recria o latex-kit a partir do guia de montagem
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File extrair_kit.ps1 -Guia <guia.md> -Destino <pasta vazia>
# Cada arquivo do anexo e um titulo "#### `caminho`" seguido de um bloco
# cercado por cinco crases. Grava UTF-8 sem BOM; "crlf" e
# "sem-quebra-final" na abertura do bloco dizem o fim de linha; "base64"
# e arquivo binario. As linhas "<!-- KIT:PASTA ... -->" criam pastas
# vazias e "<!-- KIT:COPIA origem -> templates/*/ -->" copiam para cada
# template. ASCII de proposito (o PowerShell 5.1 le .ps1 como ANSI).
param([Parameter(Mandatory = $true)][string]$Guia, [Parameter(Mandatory = $true)][string]$Destino)
$ErrorActionPreference = 'Stop'
if ((Test-Path -LiteralPath $Destino) -and (Get-ChildItem -LiteralPath $Destino -Force | Select-Object -First 1)) { throw "a pasta de destino nao esta vazia: $Destino" }
New-Item -ItemType Directory -Force $Destino | Out-Null
$Destino = (Resolve-Path -LiteralPath $Destino).Path
$linhas = ([IO.File]::ReadAllText($Guia, [Text.Encoding]::UTF8) -replace "`r`n", "`n") -split "`n"
$utf8 = New-Object Text.UTF8Encoding $false
$cerca = '`' * 5
$copias = @(); $pastas = @(); $n = 0; $i = 0
while ($i -lt $linhas.Count) {
  $l = $linhas[$i]
  if ($l -match '^<!-- KIT:PASTA (.+) -->$') { $pastas += $matches[1].Trim() }
  if ($l -match '^<!-- KIT:COPIA (.+) -> (.+) -->$') { $copias += , @($matches[1].Trim(), $matches[2].Trim()) }
  if ($l -match '^#### `([^`]+)`$' -and ($i + 1) -lt $linhas.Count -and $linhas[$i + 1].StartsWith($cerca)) {
    $rel = $matches[1]; $info = $linhas[$i + 1].Substring(5).Trim() -split ' '
    $j = $i + 2; $corpo = New-Object System.Collections.Generic.List[string]
    while ($linhas[$j] -ne $cerca) { $corpo.Add($linhas[$j]); $j++ }
    $alvo = Join-Path $Destino ($rel -replace '/', '\')
    New-Item -ItemType Directory -Force (Split-Path -Parent $alvo) | Out-Null
    if ($info -contains 'base64') { [IO.File]::WriteAllBytes($alvo, [Convert]::FromBase64String(($corpo -join ''))) }
    else {
      $sep = "`n"; if ($info -contains 'crlf') { $sep = "`r`n" }
      $txt = $corpo -join $sep
      if (-not ($info -contains 'sem-quebra-final')) { $txt += $sep }
      [IO.File]::WriteAllText($alvo, $txt, $utf8)
    }
    $n++; $i = $j + 1; continue
  }
  $i++
}
foreach ($p in $pastas) { New-Item -ItemType Directory -Force (Join-Path $Destino ($p -replace '/', '\')) | Out-Null }
$templates = Get-ChildItem -LiteralPath (Join-Path $Destino 'templates') -Directory -Force
foreach ($c in $copias) {
  $origem = Join-Path $Destino ($c[0] -replace '/', '\')
  foreach ($t in $templates) {
    $dest = Join-Path $t.FullName (Split-Path -Leaf $origem)
    if ($dest -eq $origem) { continue }
    Copy-Item -LiteralPath $origem -Destination $dest -Recurse -Force
  }
}
Write-Host "extrair: $n arquivos, $($pastas.Count) pastas vazias, $($copias.Count) copias para $($templates.Count) templates em $Destino"
```
<!-- EXTRATOR:fim -->

A pasta fica assim:

```
.
abrir
abrir/extensao
abrir/testes
documentos
estilo
templates/apresentacao-interna
templates/apresentacao-interna/.vscode
templates/apresentacao-interna/figuras
templates/memo
templates/relatorio-simples
templates/relatorio-tecnico
```

**Teste:** o extrator termina com `extrair: 48 arquivos`. Compile os quatro templates, entrando em cada `<kit>\templates\<modelo>` e rodando `latexmk -interaction=nonstopmode main.tex`: os quatro saem com código 0 e geram `build\main.pdf` (na primeira compilação o MiKTeX baixa pacotes e pode levar minutos; o `relatorio-tecnico` roda o `biber` sozinho). Rode também `<kit>\abrir\testes\testar_publicar.ps1` e `testar_abrir.ps1` (com `powershell -NoProfile -ExecutionPolicy Bypass -File`): os dois terminam com `todos passaram`. Depois apague as pastas `build\` dos templates: modelo sai limpo.

### Passo 3: configurar o VS Code

Mescle estas chaves no `%APPDATA%\Code\User\settings.json`, com backup antes. Troque `<SeuUsuario>` pelo usuário real. As cores valem só em arquivo LaTeX e funcionam por cima de qualquer tema escuro; se o usuário usar tema claro, pergunte antes de aplicar as cores.

```json
{
    "latex-workshop.latex.tools": [
        { "name": "latexmk-xelatex", "command": "latexmk",
          "args": ["-xelatex", "-synctex=1", "-interaction=nonstopmode", "-file-line-error", "-outdir=%OUTDIR%", "%DOC%"], "env": {} }
    ],
    "latex-workshop.latex.recipes": [ { "name": "latexmk (XeLaTeX)", "tools": ["latexmk-xelatex"] } ],
    "latex-workshop.latex.recipe.default": "first",
    "latex-workshop.latex.outDir": "%DIR%/build",
    "latex-workshop.latex.autoBuild.run": "onSave",
    "latex-workshop.latex.autoClean.run": "never",
    "latex-workshop.view.pdf.viewer": "tab",
    "latex-workshop.view.pdf.invertMode.enabled": "auto",
    "latex-workshop.view.pdf.invert": 0.88,
    "latex-workshop.view.pdf.invertMode.hueRotate": 180,
    "latex-workshop.view.pdf.internal.synctex.keybinding": "double-click",
    "latex-workshop.view.pdf.external.viewer.command": "C:\\Users\\<SeuUsuario>\\AppData\\Local\\SumatraPDF\\SumatraPDF.exe",
    "latex-workshop.view.pdf.external.viewer.args": ["-reuse-instance", "%PDF%"],
    "latex-workshop.view.pdf.external.synctex.command": "C:\\Users\\<SeuUsuario>\\AppData\\Local\\SumatraPDF\\SumatraPDF.exe",
    "latex-workshop.view.pdf.external.synctex.args": ["-reuse-instance", "%PDF%", "-forward-search", "%TEX%", "%LINE%"],
    "latex-workshop.message.warning.show": false,
    "[latex]": { "editor.wordWrap": "on", "editor.formatOnSave": false },
    "workbench.editorAssociations": { "*.pdf": "latex-workshop-pdf-hook" },
    "editor.tokenColorCustomizations": {
        "textMateRules": [
            { "name": "LaTeX: texto comum", "scope": "text.tex.latex", "settings": { "foreground": "#D8D8D8" } },
            { "name": "LaTeX: estrutura", "scope": ["support.function.section.latex", "entity.name.section.latex"], "settings": { "foreground": "#FFA928", "fontStyle": "bold" } },
            { "name": "LaTeX: formatacao", "scope": ["support.function.textbf.latex", "support.function.emph.latex", "support.function.textit.latex", "keyword.other.item.latex"], "settings": { "foreground": "#5CC8FF" } },
            { "name": "LaTeX: negrito", "scope": "markup.bold.textbf.latex", "settings": { "fontStyle": "bold" } },
            { "name": "LaTeX: italico", "scope": ["markup.italic.emph.latex", "markup.italic.textit.latex"], "settings": { "fontStyle": "italic" } },
            { "name": "LaTeX: matematica", "scope": ["meta.math.block.tex", "meta.math.block.latex", "support.class.math.block.environment.latex", "support.class.math.block.tex", "constant.character.math.tex", "constant.other.math.tex", "constant.numeric.math.tex", "constant.other.general.math.tex", "punctuation.definition.constant.math.tex", "punctuation.section.embedded.begin.math.tex", "punctuation.section.embedded.end.math.tex", "punctuation.math.operator.tex"], "settings": { "foreground": "#7EE787" } },
            { "name": "LaTeX: comentario", "scope": ["comment.line.percentage.tex", "comment.line.percentage.latex", "punctuation.definition.comment.tex", "punctuation.definition.comment.latex"], "settings": { "foreground": "#6A6A6A", "fontStyle": "italic" } }
        ]
    }
}
```

- ⚠️ `workbench.editorAssociations` é necessária: sem ela, abrir um `.pdf` para num aviso de "multiple default editors" e o PDF não aparece.
- A barra lateral enxuta **não** entra aqui: ela vem no `.vscode\settings.json` de cada documento, que o kit já traz. Na configuração do usuário ela esconderia `build/` em todos os projetos dele.

**Teste:** numa cópia de um template, rode o comando exato da receita, `latexmk -xelatex -synctex=1 -interaction=nonstopmode -file-line-error -outdir=build main.tex`, e confira que `build\main.pdf` e `build\main.synctex.gz` existem e que `synctex edit -o 1:200:250:build/main.pdf` devolve uma linha `Input:` de um `.tex` do documento.

### Passo 4: o atalho de edição e a extensão do VS Code

Rode `powershell -NoProfile -ExecutionPolicy Bypass -File <kit>\abrir\instalar_texkit.ps1`. Ele faz três coisas, sem administrador:
1. registra a extensão `.texkit` no Windows do usuário (HKCU), apontando para o `abrir\*.vbs`;
2. grava `abrir\extensao\kit.json` com a pasta real dos documentos (é por ele que a extensão acha o kit);
3. empacota e instala a extensão local `latexkit.latex-lado-a-lado` no VS Code.

A extensão põe o PDF à direita ao abrir um `.tex` de um documento, avisa ao fechar se o PDF do projeto ficou para trás, e **troca o leitor do duplo clique** do LaTeX Workshop pelo `synctex.exe` (ver Armadilhas). A troca é feita num arquivo do próprio LaTeX Workshop, que guarda o original ao lado como `.original`; na primeira vez aparece "Duplo clique no PDF corrigido. Recarregue a janela" e é preciso recarregar a janela uma vez.

**Teste:**
1. `& "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd" --list-extensions` lista `latexkit.latex-lado-a-lado`. ⚠️ O `cmd /c assoc .texkit` diz que não acha a associação: ele só lê as associações da máquina (HKLM), e a nossa é do usuário; confira em `HKCU:\Software\Classes\.texkit`.
2. Crie um documento de teste copiando `templates\apresentacao-interna` para `documentos\teste_atalho`, grave nele um `destino.txt` (UTF-8, uma linha) apontando para `C:\Users\<SeuUsuario>\AppData\Local\Temp\teste_atalho\teste.pdf` (crie essa pasta) e rode `latexmk -interaction=nonstopmode main.tex` dentro dele. Ao lado do `teste.pdf` tem de surgir o `teste.texkit`.
3. Abra o atalho com `Invoke-Item` e espere uns 40 segundos (a primeira ativação da extensão é lenta). Capture **só a janela** do VS Code cujo título tem `teste_atalho`: o `main.tex` à esquerda, o PDF à direita, e a barra lateral só com `figuras`, as seções e o `main.tex` (a pasta `build` pode aparecer recolhida: é o VS Code mostrando o PDF aberto). Se a janela vier minimizada, restaure antes de capturar.
4. `node <kit>\abrir\testes\testar_estado_pdf.js` e `node <kit>\abrir\testes\testar_patch_synctex.js` terminam com código 0.
5. Feche a janela de teste e apague `documentos\teste_atalho` e a pasta temporária.

### Passo 5: configurar o SumatraPDF (para o `compilar.bat`)

1. Abra o SumatraPDF uma vez e feche, para ele criar `%LOCALAPPDATA%\SumatraPDF\SumatraPDF-settings.txt`.
2. Nesse arquivo, troque `Theme = Light` por `Theme = Dark`, `EnableTeXEnhancements = false` por `true`, e acrescente `InverseSearchCmdLine = "C:\Users\<SeuUsuario>\AppData\Local\Programs\Microsoft VS Code\Code.exe" -g "%f:%l"`.
3. Registre o Sumatra para ser achado pelo nome (o `.latexmkrc` o chama sem caminho, porque o Perl lê errado usuário com acento):
   ```powershell
   $k='HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths\SumatraPDF.exe'; $exe="$env:LOCALAPPDATA\SumatraPDF\SumatraPDF.exe"
   New-Item $k -Force | Out-Null; Set-ItemProperty $k -Name '(default)' -Value $exe; Set-ItemProperty $k -Name 'Path' -Value (Split-Path $exe)
   ```

**Teste:** abra e feche o Sumatra de novo e confira que as três chaves continuam **acima** da linha `# Settings below are not recognized`. Numa cópia de um template, `latexmk -pv main.tex` abre o SumatraPDF com o PDF.

### Passo 6: a cópia para o projeto e o `novo_documento.bat`

Numa cópia de um template, com um `destino.txt` apontando para uma pasta de teste, confira os quatro casos:

| Caso | Esperado |
|---|---|
| compilação sem erro | PDF e atalho `.texkit` na pasta de destino, mensagem `publicar: PDF copiado` |
| erro no `.tex` (comando inexistente) | `latexmk` sai com código diferente de 0 e o destino **não** muda |
| sem `destino.txt` | nada é copiado |
| pasta de destino inexistente | aviso, e nenhuma pasta criada |

Rode o `novo_documento.bat` com a entrada vinda de arquivo (`cmd /c "novo_documento.bat" < entrada.txt`, com a opção `4`, o nome e uma linha qualquer; por pipe não funciona, o primeiro `set /p` engole tudo), numa cópia do kit sem a linha que abre o VS Code: ele cria `documentos\<nome>` e recusa nome repetido. Apague tudo o que foi criado para teste e entregue ao usuário um resumo com o resultado de cada teste.

---

## Como usar no dia a dia

1. **Documento novo:** duplo clique em `<kit>\novo_documento.bat`, escolha o modelo e digite o nome da pasta, sem espaço. O VS Code abre no `main.tex`.
2. **Escrever:** cada seção é um arquivo `NN-assunto.tex` ao lado do `main.tex`, sem acento no nome (`01-introducao.tex`); o `main.tex` só tem a lista de `\input` na ordem. **Seção nova:** crie o arquivo com `% !TEX root = main.tex` na primeira linha e acrescente `\input{NN-assunto}` no `main.tex`. No `.tex`, cada parágrafo fica numa linha só: o VS Code quebra na tela.
3. **Salvar:** Ctrl+S em qualquer seção compila o documento inteiro e atualiza o PDF à direita (se o PDF não abrir, Ctrl+Alt+V).
4. **Navegar:** duplo clique no PDF leva ao arquivo e à linha; Ctrl+Alt+J faz o caminho inverso.
5. **Mandar o PDF para um projeto:** crie `destino.txt` no documento com o caminho completo do PDF no projeto. A partir daí cada Ctrl+S sem erro atualiza o PDF lá e deixa ao lado o `<nome>.texkit`: duplo clique nele reabre a edição. Depois de enviar o PDF a alguém, mude o nome no `destino.txt` para não sobrescrever o que foi enviado.
6. **Comandos do modelo `apresentacao-interna`:** `\section{...}`, `\textbf{...}`, `\codigo{...}` (texto literal com fundo cinza), `\figura{figuras/arquivo}` (gráfico na largura toda), `\clearpage`. Tabela: `\begin{tabela}{L N N}`, em que `L` é texto e ocupa o que sobra, `N` é número à direita, `\cab` fecha o cabeçalho e `\lin` cada linha.
7. **Sem VS Code:** duplo clique no `compilar.bat` do documento; para parar, feche a janela preta.
8. **Se não compilar:** ícone TeX na barra da esquerda, "View Log messages", e veja a linha do erro. "latexmk não é reconhecido": feche o VS Code por inteiro e abra de novo.
9. **Logo:** copie um `logo.png` para o `estilo\` do documento (ou do kit, para os próximos documentos). Sem o arquivo, o documento sai sem logo.

## Armadilhas já medidas (para o Codex não repetir)

| Sintoma | Causa | Solução no kit |
|---|---|---|
| duplo clique no PDF cai no parágrafo vizinho ou em outro arquivo | o leitor interno do LaTeX Workshop escolhe o bloco pelo centro mais próximo, e a caixa de cabeçalho vazia de cada página (registrada onde a página fechou, muitas vezes já no arquivo seguinte) rouba o clique; medido: 62 de 114 linhas certas | a extensão troca o leitor pelo `synctex.exe` (114 de 114); o LaTeX Workshop se atualiza sozinho e desfaz a troca, e a extensão a refaz na abertura seguinte e pede um recarregar |
| duplo clique numa linha de tabela vai para o `\end{tabela}` | o `tabularx` lê a tabela inteira antes de montar | o ambiente `tabela` monta linha a linha num `tabular`, com a largura da coluna `L` guardada no `.aux` (o `latexmk` recompila sozinho quando ela muda); o PDF sai idêntico pixel a pixel |
| o `synctex.exe` parece gabarito e não é | ele também erra dentro de tabela | para medir, o gabarito é onde o **texto** está escrito no fonte: `abrir\testes\medir_synctex_reverso.py <documento>` |
| extensão não acha o documento em outro computador | caminho da pasta gravado no código | o instalador grava `kit.json`; rode o instalador de novo se mover o kit |
| `Code.exe --install-extension` "falha" sem motivo | é o executável gráfico: não espera nem devolve código de saída | usar `bin\code.cmd` |
| `assoc` diz que o atalho não existe | ele só lê HKLM | conferir em `HKCU:\Software\Classes` |
| SumatraPDF nunca abre pelo `latexmk` | o Perl lê errado usuário com acento, e `start` duplicado | `SumatraPDF` pelo nome, em App Paths, sem `start` |
| cópia para o projeto falha com caminho acentuado | o Perl do `latexmk` | a cópia é feita pelo `publicar_pdf.ps1`, chamado pelo `$success_cmd` |
| `set /p` do `.bat` lê vazio | `chcp 65001` | não usar `chcp` no `novo_documento.bat` |
| VS Code não acha o `latexmk` | processo aberto antes da instalação | fechar e abrir o VS Code |
| PDF não abre no VS Code | dois visualizadores de PDF registrados | `workbench.editorAssociations` |
| a pasta `build` aparece na barra lateral | o VS Code revela o PDF aberto no editor; `explorer.autoRevealExclude` não resolveu | limitação conhecida, a pasta vem recolhida |
| teste de caminho com acento reprova sozinho | o `%TEMP%` vem no formato curto 8.3 (`ABCDEF~1`) e o script grava o longo | nos testes, usar `[Environment]::GetFolderPath('LocalApplicationData')` + `\Temp` |
| log limpo com visual errado | nenhum validador vê alinhamento | renderizar e olhar; `abrir\testes\comparar_pdf.py` compara dois PDFs em imagem |

---

## Anexo: os arquivos do kit

Cada arquivo é um título `####` com o caminho dentro de `<kit>` e um bloco cercado por cinco crases. As linhas `KIT:` dizem ao extrator que pastas vazias criar e o que copiar para dentro de cada template (o `estilo/` e os arquivos de compilação vão uma vez só e são copiados para os quatro).

<!-- KIT:PASTA templates/apresentacao-interna/figuras -->
<!-- KIT:PASTA documentos -->
<!-- KIT:COPIA estilo -> templates/*/ -->
<!-- KIT:COPIA .latexmkrc -> templates/*/ -->
<!-- KIT:COPIA publicar_pdf.ps1 -> templates/*/ -->
<!-- KIT:COPIA compilar.bat -> templates/*/ -->
<!-- KIT:COPIA templates/apresentacao-interna/.vscode -> templates/*/ -->

#### `.latexmkrc`
`````texto
# =====================================================================
# .latexmkrc : configuracao do latexmk (copiada em cada template)
# ---------------------------------------------------------------------
#   latexmk          compila uma vez
#   latexmk -pvc     modo watch: recompila a cada salvamento e abre o
#                    SumatraPDF, que recarrega o PDF sozinho
#   latexmk -c       apaga os auxiliares (mantem o PDF)
# O PDF e os auxiliares ficam em build/, para a pasta do documento
# ficar limpa. O PDF final e build/main.pdf.
# =====================================================================

$pdf_mode = 5;                    # 5 = XeLaTeX (necessario para Verdana)
$xelatex  = 'xelatex -synctex=1 -interaction=nonstopmode -file-line-error %O %S';
$out_dir  = 'build';
$bibtex_use = 2;                  # roda biber/bibtex quando houver .bib

# --- visualizador: SumatraPDF, reaproveitando a mesma janela ---------
# Chamado pelo NOME, sem caminho: o Perl le o acento do usuario do Windows (ex.: "JoséSilva")
# errado e o caminho completo nunca abre. O Windows acha o Sumatra pelo
# registro "App Paths" do usuario. Sem "start" na frente: no Windows o
# latexmk ja acrescenta o dele.
$pdf_previewer    = 'SumatraPDF -reuse-instance %O %S';
$pdf_update_method = 0;           # o Sumatra detecta a mudanca sozinho

# --- modo watch ------------------------------------------------------
$sleep_time = 1;                  # checa mudancas a cada 1 s

# --- copia do PDF para a pasta do projeto -----------------------------
# Se existir destino.txt nesta pasta, o PDF pronto e copiado para o
# caminho que ele diz, a cada compilacao SEM ERRO (ver publicar_pdf.ps1).
# O $success_cmd roda nos dois modos (compilacao unica do VS Code e modo
# watch) e NUNCA quando ha erro: testado em 25/09/2026 nos quatro casos.
$success_cmd = 'powershell -NoProfile -ExecutionPolicy Bypass -File publicar_pdf.ps1';
`````

#### `abrir/abrir_texkit.ps1`
`````texto
# =====================================================================
# abrir_texkit.ps1 : abre no VS Code o documento de um atalho .texkit
# ---------------------------------------------------------------------
# Chamado pelo abrir_texkit.vbs no duplo clique. Le a linha documento=,
# confere que o main.tex existe e abre a pasta do documento com ele.
# Quem poe o PDF ao lado e a extensao local (latex-kit\abrir\extensao).
# Com TEXKIT_TESTE=1 so imprime o que faria (usado pelos testes).
# Este arquivo e ASCII de proposito (o PowerShell 5.1 le .ps1 como ANSI).
# =====================================================================
param([Parameter(Mandatory = $true)][string]$Texkit)

function Falha([string]$msg) {
  if ($env:TEXKIT_TESTE) { Write-Output "FALHA|$msg"; exit 1 }
  Add-Type -AssemblyName System.Windows.Forms
  [System.Windows.Forms.MessageBox]::Show($msg, 'Atalho de edicao LaTeX', 'OK', 'Warning') | Out-Null
  exit 1
}

if (-not (Test-Path -LiteralPath $Texkit)) { Falha "Atalho nao encontrado:`n$Texkit" }
$linha = [IO.File]::ReadAllLines($Texkit, [Text.Encoding]::UTF8) |
         ForEach-Object { $_.TrimStart([char]0xFEFF) } |
         Where-Object { $_ -like 'documento=*' } | Select-Object -First 1
if (-not $linha) { Falha "O atalho nao tem a linha documento=:`n$Texkit" }
$tex = $linha.Substring('documento='.Length).Trim()
if (-not (Test-Path -LiteralPath $tex)) {
  Falha "O documento deste atalho nao existe mais:`n$tex`n`nSe a pasta do documento mudou de lugar, abra o main.tex pelo VS Code e salve uma vez: o atalho e regravado."
}
$code = Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\Code.exe'
if (-not (Test-Path -LiteralPath $code)) { Falha "VS Code nao encontrado em:`n$code" }
$pasta = Split-Path -Parent $tex

if ($env:TEXKIT_TESTE) { Write-Output "ABRIR|$code|$pasta|$tex"; exit 0 }
# sem -r: nao troca a pasta da janela que ja esta aberta em outro projeto;
# se esta pasta ja estiver aberta, o VS Code so foca a janela dela.
Start-Process -FilePath $code -ArgumentList @("`"$pasta`"", "`"$tex`"")
exit 0
`````

#### `abrir/abrir_texkit.vbs`
`````texto
' abrir_texkit.vbs : o Windows chama este arquivo no duplo clique em .texkit.
' Roda o abrir_texkit.ps1 da mesma pasta sem abrir janela preta.
' ASCII de proposito.
Dim fso, ps1, cmd
Set fso = CreateObject("Scripting.FileSystemObject")
ps1 = fso.GetParentFolderName(WScript.ScriptFullName) & "\abrir_texkit.ps1"
cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & ps1 & """ -Texkit """ & WScript.Arguments(0) & """"
CreateObject("WScript.Shell").Run cmd, 0, False
`````

#### `abrir/extensao/estado_pdf.js`
`````texto
// estado_pdf.js : o PDF que esta no projeto e o da ultima edicao?
// Funcao pura, testada em testes/testar_estado_pdf.js. Datas em ms;
// null quando o arquivo nao existe.
const TOLERANCIA_MS = 2000;

function diagnostico({ fonteMaisNova, pdfProjeto }) {
  if (pdfProjeto == null) return { motivo: 'sem_pdf_no_projeto' };
  if (fonteMaisNova == null) return null;
  if (fonteMaisNova > pdfProjeto + TOLERANCIA_MS) return { motivo: 'desatualizado' };
  return null;
}

// qualquer .tex da raiz de um documento (main.tex e as secoes) dispara a
// extensao; devolve a pasta do documento, ou null. A comparacao ignora
// maiusculas (Windows) e exige a barra depois da raiz.
function pastaDoDocumento(arquivo, raiz) {
  const p = require('path').win32;
  if (p.extname(arquivo).toLowerCase() !== '.tex') return null;
  const base = p.normalize(raiz).replace(/\\+$/, '') + '\\';
  const arq = p.normalize(arquivo);
  if (!arq.toLowerCase().startsWith(base.toLowerCase())) return null;
  const partes = arq.slice(base.length).split('\\');
  if (partes.length !== 2 || !partes[0]) return null;
  return arq.slice(0, base.length + partes[0].length);
}

// texto do kit.json (gravado pelo instalador) -> pasta dos documentos, ou null
function raizDoKit(texto) {
  try {
    const v = JSON.parse(String(texto || '').replace(/^﻿/, '')).documentos;
    return typeof v === 'string' && v ? v : null;
  } catch { return null; }
}

module.exports = { diagnostico, pastaDoDocumento, raizDoKit, TOLERANCIA_MS };
`````

#### `abrir/extensao/extension.js`
`````texto
// extension.js : "abrir como Overleaf" para os documentos do latex-kit.
// Ao abrir um .tex de um documento de latex-kit\documentos (o main.tex ou
// uma secao), poe o PDF ao lado (uma vez por documento). Ao fechar a ultima
// aba do documento, e ao abrir de novo, confere se o PDF que esta no
// projeto (destino.txt) e o da ultima edicao.
const vscode = require('vscode');
const fs = require('fs');
const path = require('path');
const estado = require('./estado_pdf');
const patch = require('./patch_synctex');
const { diagnostico } = estado;

// pasta dos documentos do kit: vem do kit.json que o instalador grava ao
// lado desta extensao. Sem ela, a extensao nao reage a documento nenhum.
const RAIZ = (() => {
  try { return estado.raizDoKit(fs.readFileSync(path.join(__dirname, 'kit.json'), 'utf8')); } catch { return null; }
})();
const EXT_FONTE = /\.(tex|png|jpe?g|pdf|svg)$/i;
const jaAbertos = new Set();

// pasta do documento do kit a que o arquivo pertence (main.tex ou secao), ou null
function documentoDe(uri) {
  if (!RAIZ || !uri || uri.scheme !== 'file') return null;
  return estado.pastaDoDocumento(uri.fsPath, RAIZ);
}

// ainda ha aba aberta de algum .tex deste documento?
function documentoAindaAberto(pasta) {
  const alvo = pasta.toLowerCase();
  return vscode.window.tabGroups.all.some((g) => g.tabs.some((t) =>
    t.input instanceof vscode.TabInputText && (documentoDe(t.input.uri) || '').toLowerCase() === alvo));
}

function mtime(arq) {
  try { return fs.statSync(arq).mtimeMs; } catch { return null; }
}

// arquivo de fonte mais recente da pasta do documento, fora de build\
function fonteMaisNova(pasta) {
  let max = null;
  const andar = (dir) => {
    for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
      const arq = path.join(dir, e.name);
      if (e.isDirectory()) { if (e.name.toLowerCase() !== 'build') andar(arq); continue; }
      if (!EXT_FONTE.test(e.name)) continue;
      const t = mtime(arq);
      if (t != null && (max == null || t > max)) max = t;
    }
  };
  andar(pasta);
  return max;
}

function lerDestino(pasta) {
  try {
    const txt = fs.readFileSync(path.join(pasta, 'destino.txt'), 'utf8').replace(/^﻿/, '').trim();
    return txt || null;
  } catch { return null; }
}

function dataHora(ms) {
  const d = new Date(ms);
  const p = (n) => String(n).padStart(2, '0');
  return `${p(d.getDate())}/${p(d.getMonth() + 1)}/${d.getFullYear()} ${p(d.getHours())}:${p(d.getMinutes())}`;
}

function conferir(pasta, quando) {
  const destino = lerDestino(pasta);
  if (!destino) return; // documento sem destino.txt nao publica: nada a conferir
  const fonte = fonteMaisNova(pasta);
  const pdf = mtime(destino);
  const d = diagnostico({ fonteMaisNova: fonte, pdfProjeto: pdf });
  if (!d) return;
  const nome = path.basename(destino);
  const msg = d.motivo === 'sem_pdf_no_projeto'
    ? `${nome} ainda não existe no projeto: salve o documento sem erro de compilação para publicar.`
    : `${nome} no projeto está DESATUALIZADO (${quando}): o PDF lá é de ${dataHora(pdf)} e a última edição é de ${dataHora(fonte)}. Causa provável: erro de compilação na última gravação, ou o PDF aberto em outro programa travando a cópia.`;
  vscode.window.showWarningMessage(msg);
}

async function abrirLadoALado(editor) {
  const pasta = editor ? documentoDe(editor.document.uri) : null;
  if (!pasta) return;
  const chave = pasta.toLowerCase();
  if (jaAbertos.has(chave)) return;
  jaAbertos.add(chave);
  const pdfBuild = path.join(pasta, 'build', 'main.pdf');
  if (mtime(pdfBuild) == null) {
    await vscode.commands.executeCommand('latex-workshop.build');
    const inicio = Date.now();
    while (mtime(pdfBuild) == null && Date.now() - inicio < 120000) {
      await new Promise((r) => setTimeout(r, 1000));
    }
    if (mtime(pdfBuild) == null) {
      vscode.window.showWarningMessage('O PDF não foi gerado: veja o erro de compilação no painel do LaTeX Workshop.');
      return;
    }
  }
  await vscode.commands.executeCommand('latex-workshop.view');
  conferir(pasta, 'desde a última sessão');
}

// o duplo clique no PDF (PDF -> codigo) passa a usar o synctex.exe: ver
// patch_synctex.js. Roda a cada ativacao, porque o LaTeX Workshop se
// atualiza sozinho e a atualizacao desfaz a troca.
async function garantirLeitorSynctex() {
  const lwExt = vscode.extensions.getExtension('James-Yu.latex-workshop');
  if (!lwExt) return;
  const arq = path.join(lwExt.extensionPath, 'out', 'src', 'locate', 'synctex', 'worker.js');
  let codigo;
  try { codigo = fs.readFileSync(arq, 'utf8'); } catch { return; }
  const r = patch.aplicarPatch(codigo);
  if (r.estado === 'ja_aplicado') return;
  if (r.estado === 'nao_reconhecido') {
    vscode.window.showWarningMessage('O LaTeX Workshop mudou de versão e o duplo clique no PDF voltou ao leitor interno, menos preciso. A troca em latex-kit\\abrir precisa ser ajustada.');
    return;
  }
  try {
    const original = arq + '.original';
    if (!fs.existsSync(original)) fs.writeFileSync(original, codigo);
    fs.writeFileSync(arq, r.codigo);
  } catch (e) {
    vscode.window.showWarningMessage('Não consegui corrigir o duplo clique no PDF: ' + e.message);
    return;
  }
  const escolha = await vscode.window.showInformationMessage('Duplo clique no PDF corrigido. Recarregue a janela para valer.', 'Recarregar');
  if (escolha === 'Recarregar') vscode.commands.executeCommand('workbench.action.reloadWindow');
}

function activate(context) {
  garantirLeitorSynctex();
  context.subscriptions.push(vscode.window.onDidChangeActiveTextEditor(abrirLadoALado));
  // o aviso sai quando fecha a ULTIMA aba de .tex do documento, uma vez so
  context.subscriptions.push(vscode.window.tabGroups.onDidChangeTabs((e) => {
    const fechados = new Set();
    for (const tab of e.closed) {
      if (!(tab.input instanceof vscode.TabInputText)) continue;
      const pasta = documentoDe(tab.input.uri);
      if (pasta) fechados.add(pasta);
    }
    for (const pasta of fechados) {
      if (documentoAindaAberto(pasta)) continue;
      jaAbertos.delete(pasta.toLowerCase());
      conferir(pasta, 'ao fechar');
    }
  }));
  abrirLadoALado(vscode.window.activeTextEditor);
}

function deactivate() {}

module.exports = { activate, deactivate };
`````

#### `abrir/extensao/package.json`
`````texto
{
  "name": "latex-lado-a-lado",
  "displayName": "LaTeX lado a lado",
  "description": "Abre o PDF ao lado do main.tex do latex-kit e avisa se o PDF do projeto ficou para trás.",
  "publisher": "latexkit",
  "version": "0.4.0",
  "engines": { "vscode": "^1.80.0" },
  "main": "./extension.js",
  "activationEvents": ["onLanguage:latex"],
  "extensionDependencies": ["James-Yu.latex-workshop"]
}
`````

#### `abrir/extensao/patch_synctex.js`
`````texto
// patch_synctex.js : faz o duplo clique no PDF (PDF -> codigo) do LaTeX
// Workshop usar o synctex.exe em vez do leitor interno dele.
// Medido em 25/09/2026 num documento de 11 paginas (114 linhas com gabarito pelo texto): o
// leitor interno acerta o ARQUIVO em 105 e a LINHA em 62; o synctex.exe
// acerta o arquivo em 114 e a linha em 94. O leitor interno escolhe o
// bloco pelo centro mais proximo, e a caixa de cabecalho vazia de cada
// pagina (registrada onde a pagina fechou) rouba o clique.
// O LaTeX Workshop nao tem opcao para isso, entao a troca e feita no
// arquivo dele (out/src/locate/synctex/worker.js): o leitor interno
// continua la e vira reserva se o synctex.exe falhar.
const MARCA = 'LATEXKIT-SYNCTEX-BIN';
const ANCORA = 'async function syncTeXToTeX(page, x, y, pdfUri) {';

// saida do "synctex edit" -> { input, line, column } ou null
function lerSaidaSynctex(saida) {
  const inp = /^Input:(.+)$/m.exec(saida || '');
  const lin = /^Line:(\d+)/m.exec(saida || '');
  if (!inp || !lin) return null;
  return { input: inp[1].trim(), line: Number(lin[1]), column: 0 };
}

// pergunta ao synctex.exe que arquivo e linha geraram o ponto do PDF
function syncTeXBinario(page, x, y, pdfPath, comando) {
  const cp = require('child_process');
  const p = require('path');
  return new Promise((ok) => {
    cp.execFile(comando || 'synctex', ['edit', '-o', page + ':' + x + ':' + y + ':' + pdfPath],
      { cwd: p.dirname(pdfPath), windowsHide: true, timeout: 10000 },
      (err, stdout) => ok(err ? null : lerSaidaSynctex(String(stdout))));
  });
}

function aplicarPatch(codigo) {
  // a troca de QUALQUER versao do kit conta: duas trocas no mesmo arquivo
  // declarariam a mesma funcao duas vezes e o LaTeX Workshop nao carregaria
  if (codigo.includes(MARCA) || codigo.includes('-SYNCTEX-BIN */')) return { estado: 'ja_aplicado', codigo };
  if (codigo.split(ANCORA).length !== 2) return { estado: 'nao_reconhecido', codigo };
  const chamada = ANCORA + '\n' +
    '    /* ' + MARCA + ' */ try { const scR = await scSynctex(page, x, y, pdfUri.fsPath, vscode.workspace.getConfiguration(\'latex-workshop\').get(\'synctex.path\') || \'synctex\'); if (scR) { return scR; } } catch (scE) { logger.log(\'synctex.exe falhou, usando o leitor interno: \' + scE); }';
  const ajudante = '\n/* ' + MARCA + ': inserido pela extensao latexkit.latex-lado-a-lado (latex-kit\\abrir) */\n' +
    'const scSynctex = (function () {\n' + lerSaidaSynctex.toString() + '\n' + syncTeXBinario.toString() + '\nreturn syncTeXBinario;\n})();\n';
  return { estado: 'aplicado', codigo: codigo.replace(ANCORA, chamada) + ajudante };
}

module.exports = { aplicarPatch, lerSaidaSynctex, syncTeXBinario, MARCA, ANCORA };
`````

#### `abrir/instalar_texkit.ps1`
`````texto
# =====================================================================
# instalar_texkit.ps1 : instala o "abrir como Overleaf" nesta maquina
# ---------------------------------------------------------------------
# 1) registra a extensao .texkit no usuario (HKCU, sem administrador)
# 2) empacota e instala a extensao local do VS Code
# Pode rodar de novo quantas vezes quiser: so regrava.
# Este arquivo e ASCII de proposito.
# =====================================================================
$ErrorActionPreference = 'Stop'
$aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$vbs  = Join-Path $aqui 'abrir_texkit.vbs'
$code = Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\Code.exe'
if (-not (Test-Path -LiteralPath $vbs))  { throw "falta $vbs" }
if (-not (Test-Path -LiteralPath $code)) { throw "VS Code nao encontrado em $code" }

# --- 1) associacao do .texkit -----------------------------------------
$cls = 'HKCU:\Software\Classes'
New-Item -Path "$cls\.texkit" -Force | Out-Null
Set-ItemProperty -Path "$cls\.texkit" -Name '(default)' -Value 'LatexKit.texkit'
New-Item -Path "$cls\LatexKit.texkit\DefaultIcon" -Force | Out-Null
New-Item -Path "$cls\LatexKit.texkit\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path "$cls\LatexKit.texkit" -Name '(default)' -Value 'Atalho de edicao LaTeX (LaTeX)'
Set-ItemProperty -Path "$cls\LatexKit.texkit\DefaultIcon" -Name '(default)' -Value "`"$code`",0"
$wscript = Join-Path $env:SystemRoot 'System32\wscript.exe'
Set-ItemProperty -Path "$cls\LatexKit.texkit\shell\open\command" -Name '(default)' -Value "`"$wscript`" `"$vbs`" `"%1`""

# avisa o Explorer para trocar o icone sem reiniciar
Add-Type -Namespace LatexKit -Name Shell -MemberDefinition '[DllImport("shell32.dll")] public static extern void SHChangeNotify(int e, int f, IntPtr a, IntPtr b);'
[LatexKit.Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)
Write-Host 'instalar: .texkit registrado'

# --- 2) extensao local do VS Code ------------------------------------
# Empacota o .vsix a mao (sem npm e sem baixar nada) e instala. Os nomes
# internos do zip usam "/", que e o que o VS Code exige.
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$ext = Join-Path $aqui 'extensao'
# a extensao descobre a pasta dos documentos por este arquivo: o kit pode
# morar em qualquer pasta, em qualquer computador
$kitJson = @{ documentos = (Join-Path (Split-Path -Parent $aqui) 'documentos') } | ConvertTo-Json -Compress
[IO.File]::WriteAllText((Join-Path $ext 'kit.json'), $kitJson, (New-Object Text.UTF8Encoding $false))
$pj = [IO.File]::ReadAllText((Join-Path $ext 'package.json'), [Text.Encoding]::UTF8) | ConvertFrom-Json
$vsix = Join-Path $env:TEMP "$($pj.publisher).$($pj.name)-$($pj.version).vsix"
if (Test-Path -LiteralPath $vsix) { Remove-Item -LiteralPath $vsix -Force }
$manifesto = @"
<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id="$($pj.name)" Version="$($pj.version)" Publisher="$($pj.publisher)" />
    <DisplayName>$($pj.displayName)</DisplayName>
    <Description xml:space="preserve">latex-kit</Description>
    <Properties>
      <Property Id="Microsoft.VisualStudio.Code.Engine" Value="$($pj.engines.vscode)" />
      <Property Id="Microsoft.VisualStudio.Code.ExtensionDependencies" Value="James-Yu.latex-workshop" />
    </Properties>
  </Metadata>
  <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code" /></Installation>
  <Dependencies />
  <Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true" /></Assets>
</PackageManifest>
"@
$tipos = '<?xml version="1.0" encoding="utf-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json" /><Default Extension=".js" ContentType="application/javascript" /><Default Extension=".vsixmanifest" ContentType="text/xml" /></Types>'
$zip = [IO.Compression.ZipFile]::Open($vsix, 'Create')
try {
  $utf8 = New-Object Text.UTF8Encoding $false
  foreach ($par in @(@('extension.vsixmanifest', $manifesto), @('[Content_Types].xml', $tipos))) {
    $w = New-Object IO.StreamWriter(($zip.CreateEntry($par[0])).Open(), $utf8); $w.Write($par[1]); $w.Close()
  }
  foreach ($arq in 'package.json', 'extension.js', 'estado_pdf.js', 'patch_synctex.js', 'kit.json') {
    [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $ext $arq), "extension/$arq")
  }
} finally { $zip.Dispose() }
# code.cmd, e nao Code.exe: o executavel grafico nao espera nem devolve exit code
& (Join-Path (Split-Path -Parent $code) 'bin\code.cmd') --install-extension $vsix --force
$rc = $LASTEXITCODE
Remove-Item -LiteralPath $vsix -Force
if ($rc -ne 0) { throw "instalar: o VS Code recusou a extensao (exit $rc)" }
Write-Host 'instalar: extensao do VS Code instalada (recarregue as janelas abertas do VS Code)'
`````

#### `abrir/testes/comparar_pdf.py`
`````texto
"""Compara dois PDFs pagina a pagina, em imagem e em texto.

Uso: python comparar_pdf.py <a.pdf> <b.pdf> [dpi]
Renderiza cada pagina (pdftoppm, cinza) e conta pixels diferentes; compara
tambem o texto extraido (pdftotext -layout). Sai 0 so se o numero de
paginas, o texto e todos os pixels forem iguais.
"""
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

a, b = Path(sys.argv[1]), Path(sys.argv[2])
dpi = sys.argv[3] if len(sys.argv) > 3 else '100'

def paginas(pdf, pasta):
    subprocess.run(['pdftoppm', '-r', dpi, '-gray', '-png', str(pdf), str(pasta / 'p')], check=True)
    return sorted(pasta.glob('p*.png'))

def texto(pdf):
    return subprocess.run(['pdftotext', '-layout', '-enc', 'UTF-8', str(pdf), '-'], capture_output=True, check=True).stdout

with tempfile.TemporaryDirectory() as ta, tempfile.TemporaryDirectory() as tb:
    pa, pb = paginas(a, Path(ta)), paginas(b, Path(tb))
    print(f'paginas: {len(pa)} x {len(pb)}')
    ok = len(pa) == len(pb) and len(pa) > 0
    for i, (x, y) in enumerate(zip(pa, pb), start=1):
        ia, ib = np.asarray(Image.open(x)), np.asarray(Image.open(y))
        if ia.shape != ib.shape:
            print(f'  pagina {i}: tamanhos diferentes {ia.shape} x {ib.shape}')
            ok = False
            continue
        dif = int((ia != ib).sum())
        if dif:
            ok = False
            lin = np.where((ia != ib).any(axis=1))[0]
            print(f'  pagina {i}: {dif} pixels diferentes de {ia.size}, nas linhas {lin.min()} a {lin.max()} da imagem')
    t_igual = texto(a) == texto(b)
    print('texto identico:', t_igual)
    ok = ok and t_igual
print('IGUAIS' if ok else 'DIFERENTES')
sys.exit(0 if ok else 1)
`````

#### `abrir/testes/medir_synctex_reverso.py`
`````texto
"""Mede o duplo clique PDF -> codigo de um documento do latex-kit.

Para cada linha de texto do PDF (pdftotext -bbox-layout), pergunta ao
synctex.exe (a referencia, que acerta) e ao leitor do LaTeX Workshop
(synctex_vscode.js, o que o VS Code usa) qual arquivo e linha geraram
aquele ponto, e conta onde os dois concordam.

Uso: python medir_synctex_reverso.py <pasta_do_documento> [--detalhe]
Sai com codigo 1 se algum ponto do leitor do VS Code cair em ARQUIVO
diferente do synctex.exe.
"""
import json
import re
import subprocess
import sys
import tempfile
from collections import Counter
from pathlib import Path

doc = Path(sys.argv[1]).resolve()
detalhe = '--detalhe' in sys.argv
pdf = doc / 'build' / 'main.pdf'
sync = doc / 'build' / 'main.synctex.gz'
aqui = Path(__file__).resolve().parent

# um ponto no meio de cada linha de texto do PDF, com o texto dela
html = subprocess.run(['pdftotext', '-bbox-layout', str(pdf), '-'], capture_output=True).stdout.decode('utf-8')
pontos, textos = [], []
for n, pagina in enumerate(re.split(r'<page ', html)[1:], start=1):
    for bloco_linha in re.findall(r'<line [^>]*>(.*?)</line>', pagina, re.S):
        palavras = re.findall(r'<word xMin="([\d.]+)" yMin="([\d.]+)" xMax="([\d.]+)" yMax="([\d.]+)">([^<]*)</word>', bloco_linha)
        if not palavras:
            continue
        x0, y0, x1, y1, _ = palavras[len(palavras) // 2]
        pontos.append([n, (float(x0) + float(x1)) / 2, (float(y0) + float(y1)) / 2])
        textos.append(' '.join(p[4] for p in palavras)[:60])
assert len(pontos) > 20, f'poucos pontos extraidos: {len(pontos)}'

# referencia: synctex.exe
ref = []
for pag, x, y in pontos:
    r = subprocess.run(['synctex', 'edit', '-o', f'{pag}:{x:.2f}:{y:.2f}:build/main.pdf', '-d', 'build'],
                       cwd=doc, capture_output=True).stdout.decode('utf-8', 'replace')
    m_in = re.search(r'^Input:(.*)$', r, re.M)
    m_li = re.search(r'^Line:(\d+)', r, re.M)
    ref.append([Path(m_in.group(1).strip()).name if m_in else '', int(m_li.group(1)) if m_li else 0])

# o que o VS Code faz
with tempfile.NamedTemporaryFile('w', suffix='.json', delete=False, encoding='utf-8') as f:
    json.dump(pontos, f)
vs = json.loads(subprocess.run(['node', str(aqui / 'synctex_vscode.js'), str(sync), f.name],
                               capture_output=True, check=True).stdout.decode('utf-8'))
# o que o VS Code faz DEPOIS da troca (a funcao injetada no LaTeX Workshop)
corr = json.loads(subprocess.run(['node', str(aqui / 'synctex_corrigido.js'), str(pdf), f.name],
                                 capture_output=True, check=True).stdout.decode('utf-8'))
Path(f.name).unlink()

# gabarito independente: onde o TEXTO da linha do PDF esta escrito nos .tex.
# Normaliza o fonte (tira comandos e escapes) e procura uma sequencia de 3
# palavras do meio da linha; so vale quando o achado e UNICO.
def normaliza(s):
    s = re.sub(r'\\(textbf|emph|codigo|section|subsection|titulodoc)\*?\{', ' ', s)
    s = s.replace('\\%', '%').replace('\\$', '$').replace('\\&', '&').replace('\\_', '_')
    s = re.sub(r'\\[a-zA-Z]+', ' ', s)
    s = re.sub(r'[{}&]', ' ', s)
    return re.sub(r'\s+', ' ', s).strip()

fontes = {}
for tex in sorted(doc.glob('*.tex')):
    for n, linha in enumerate(tex.read_text(encoding='utf-8').split('\n'), start=1):
        if not linha.lstrip().startswith('%'):
            fontes[(tex.name, n)] = normaliza(linha)

def gabarito(texto):
    pal = texto.replace('\u2019', "'").split()
    if len(pal) < 3:
        return None
    meio = len(pal) // 2
    trecho = ' '.join(pal[max(0, meio - 1):max(0, meio - 1) + 3])
    achados = [k for k, v in fontes.items() if trecho in v]
    return list(achados[0]) if len(achados) == 1 else None

textos_inteiros = []
for pagina in re.split(r'<page ', html)[1:]:
    for bloco_linha in re.findall(r'<line [^>]*>(.*?)</line>', pagina, re.S):
        palavras = re.findall(r'<word [^>]*>([^<]*)</word>', bloco_linha)
        if palavras:
            textos_inteiros.append(' '.join(palavras))
gab = [gabarito(t) for t in textos_inteiros]

total = len(pontos)
com_gab = [i for i in range(total) if gab[i]]
print(f'{total} linhas de texto no PDF; {len(com_gab)} com gabarito unico pelo texto')
for nome, resp in (('VS Code hoje', vs), ('VS Code c/ troca', corr), ('synctex.exe', ref)):
    arq_ok = sum(1 for i in com_gab if resp[i][0] == gab[i][0])
    lin_ok = sum(1 for i in com_gab if resp[i] == gab[i])
    print(f'{nome:17s} mesmo ARQUIVO: {arq_ok} de {len(com_gab)} ({arq_ok / len(com_gab):.1%}) | '
          f'mesmo arquivo E LINHA: {lin_ok} de {len(com_gab)} ({lin_ok / len(com_gab):.1%})')
diverge = sum(1 for i in range(total) if corr[i] != ref[i])
print(f'a funcao injetada diverge do synctex.exe em {diverge} de {total} pontos')
erros = Counter(f'{corr[i][0]}:{corr[i][1]}' for i in com_gab if corr[i] != gab[i])
if erros:
    print('destinos errados mais comuns do VS Code c/ troca:', ', '.join(f'{k} ({v}x)' for k, v in erros.most_common(5)))
if detalhe:
    for i in com_gab:
        if corr[i] != gab[i]:
            print(f'  pag {pontos[i][0]} "{textos[i]}": c/ troca {corr[i]} / texto {gab[i]} / hoje {vs[i]}')
corr_arq_ok = sum(1 for i in com_gab if corr[i][0] == gab[i][0])
sys.exit(1 if corr_arq_ok < len(com_gab) or diverge else 0)
`````

#### `abrir/testes/synctex_corrigido.js`
`````texto
// synctex_corrigido.js : responde "PDF -> arquivo e linha" com a MESMA
// funcao que a troca injeta no LaTeX Workshop (patch_synctex.js), chamada
// com o caminho completo do PDF, como o VS Code chama.
// Uso: node synctex_corrigido.js <main.pdf> <pontos.json>
const fs = require('fs');
const path = require('path');
const { syncTeXBinario } = require('../extensao/patch_synctex');

(async () => {
  const [, , pdf, arqPontos] = process.argv;
  const pontos = JSON.parse(fs.readFileSync(arqPontos, 'utf8'));
  const saida = [];
  for (const [page, x, y] of pontos) {
    const r = await syncTeXBinario(page, x, y, path.resolve(pdf), 'synctex');
    saida.push(r ? [path.win32.basename(r.input), r.line] : ['', 0]);
  }
  process.stdout.write(JSON.stringify(saida));
})();
`````

#### `abrir/testes/synctex_vscode.js`
`````texto
// synctex_vscode.js : responde "PDF -> arquivo e linha" do jeito que o
// LaTeX Workshop responde no duplo clique, usando o PROPRIO parser dele
// (out/src/locate/synctex/synctexjs.js) e a mesma escolha de bloco do
// worker.js (syncTeXToTeX), copiada da versao 10.19.0.
// Uso: node synctex_vscode.js <main.synctex.gz> <pontos.json>
//   pontos.json = [[pagina, x, y], ...]; imprime JSON [[arquivo, linha], ...]
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const exts = path.join(process.env.USERPROFILE, '.vscode', 'extensions');
const lw = fs.readdirSync(exts).filter((n) => n.startsWith('james-yu.latex-workshop-')).sort().pop();
if (!lw) { console.error('LaTeX Workshop nao encontrado'); process.exit(2); }
const { parseSyncTex } = require(path.join(exts, lw, 'out', 'src', 'locate', 'synctex', 'synctexjs.js'));

class Rect {
  constructor(top, bottom, left, right) { Object.assign(this, { top, bottom, left, right }); }
  include(r) { return this.left <= r.left && this.right >= r.right && this.bottom >= r.bottom && this.top <= r.top; }
  centro(x, y) { return Math.hypot((this.left + this.right) / 2 - x, (this.bottom + this.top) / 2 - y); }
}
function toRect(b) {
  return new Rect(b.bottom - b.height, b.bottom, b.left, b.width ? b.left + b.width : b.left);
}

const [, , arqSync, arqPontos] = process.argv;
const obj = parseSyncTex(zlib.gunzipSync(fs.readFileSync(arqSync)).toString('binary'));
const pontos = JSON.parse(fs.readFileSync(arqPontos, 'utf8'));
const saida = [];
for (const [page, x, y] of pontos) {
  const x0 = x - obj.offset.x, y0 = y - obj.offset.y;
  let rec = { input: '', line: 0, dist: 2e16, rect: new Rect(0, 2e16, 0, 2e16) };
  for (const fileName of Object.keys(obj.blockNumberLine)) {
    const linePageBlocks = obj.blockNumberLine[fileName];
    for (const lineNum in linePageBlocks) {
      const blocks = linePageBlocks[Number(lineNum)][page];
      if (!blocks) continue;
      for (const block of blocks) {
        if (block.elements !== undefined || block.type === 'k' || block.type === 'r') continue;
        const r = toRect(block);
        const d = r.centro(x0, y0);
        if (rec.rect.include(r) || (d < rec.dist && !r.include(rec.rect))) {
          rec = { input: fileName, line: Number(lineNum), dist: d, rect: r };
        }
      }
    }
  }
  const nome = rec.input ? path.win32.basename(Buffer.from(rec.input, 'binary').toString('utf8')) : '';
  saida.push([nome, rec.line]);
}
process.stdout.write(JSON.stringify(saida));
`````

#### `abrir/testes/testar_abrir.ps1`
`````texto
# testar_abrir.ps1 : testes do abrir_texkit.ps1 (ASCII de proposito)
$ErrorActionPreference = 'Stop'
$abrir = Join-Path (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) 'abrir_texkit.ps1'
$falhas = 0
function Confere($cond, $nome) { if ($cond) { Write-Host "OK    $nome" } else { Write-Host "FALHA $nome"; $script:falhas++ } }
$utf8 = New-Object Text.UTF8Encoding $false
# TEMP pelo caminho LONGO (usuario do Windows, se tiver acento), mais uma pasta com acento
$acento = 'teste_acentua' + [char]0x00E7 + [char]0x00E3 + 'o'
$base = Join-Path ([Environment]::GetFolderPath('LocalApplicationData') + '\Temp') $acento
if (Test-Path -LiteralPath $base) { Remove-Item -LiteralPath $base -Recurse -Force }
$doc = Join-Path $base 'doc'; New-Item -ItemType Directory -Force $doc | Out-Null
$tex = Join-Path $doc 'main.tex'; [IO.File]::WriteAllText($tex, '% teste', $utf8)
function Roda($arq) {
  $env:TEXKIT_TESTE = '1'
  try { & powershell -NoProfile -ExecutionPolicy Bypass -File $abrir -Texkit $arq } finally { Remove-Item Env:\TEXKIT_TESTE }
}

# caso 1: .texkit valido, caminho com acento
$ok = Join-Path $base 'ok.texkit'
[IO.File]::WriteAllText($ok, "# comentario`r`ndocumento=$tex`r`n", $utf8)
$saida = "$(Roda $ok)"
Confere ($saida -like 'ABRIR|*') 'texkit valido pede para abrir'
Confere ($saida -like "*|$doc|$tex") 'abre a pasta e o main.tex certos, com acento'

# caso 2: documento nao existe mais
$orfao = Join-Path $base 'orfao.texkit'
[IO.File]::WriteAllText($orfao, "documento=$base\sumiu\main.tex`r`n", $utf8)
$saida = "$(Roda $orfao)"
Confere ($saida -like 'FALHA|*nao existe mais*') 'documento sumido da mensagem clara'

# caso 3: sem linha documento=
$ruim = Join-Path $base 'ruim.texkit'
[IO.File]::WriteAllText($ruim, "qualquer coisa`r`n", $utf8)
$saida = "$(Roda $ruim)"
Confere ($saida -like 'FALHA|*documento=*') 'texkit sem a linha documento= da mensagem clara'

# caso 4: .texkit com BOM (alguem editou no Bloco de Notas)
$bom = Join-Path $base 'bom.texkit'
[IO.File]::WriteAllText($bom, "documento=$tex`r`n", (New-Object Text.UTF8Encoding $true))
$saida = "$(Roda $bom)"
Confere ($saida -like 'ABRIR|*') 'texkit com BOM ainda abre'

Remove-Item -LiteralPath $base -Recurse -Force
if ($falhas) { Write-Host "$falhas falha(s)"; exit 1 } else { Write-Host 'todos passaram'; exit 0 }
`````

#### `abrir/testes/testar_estado_pdf.js`
`````texto
// testar_estado_pdf.js : node latex-kit\abrir\testes\testar_estado_pdf.js
const assert = require('assert');
const estado = require('../extensao/estado_pdf');
const { diagnostico, TOLERANCIA_MS } = estado;
const T = 1_000_000_000_000;
const casos = [
  ['PDF do projeto mais novo que a fonte: em dia', { fonteMaisNova: T, pdfProjeto: T + 5000 }, null],
  ['diferenca dentro da tolerancia: em dia', { fonteMaisNova: T + TOLERANCIA_MS, pdfProjeto: T }, null],
  ['fonte mais nova que o PDF do projeto: desatualizado', { fonteMaisNova: T + 60000, pdfProjeto: T }, { motivo: 'desatualizado' }],
  ['PDF ainda nao publicado', { fonteMaisNova: T, pdfProjeto: null }, { motivo: 'sem_pdf_no_projeto' }],
  ['pasta sem fonte nenhuma: em dia', { fonteMaisNova: null, pdfProjeto: T }, null],
];
let falhas = 0;
for (const [nome, entrada, esperado] of casos) {
  try { assert.deepStrictEqual(diagnostico(entrada), esperado); console.log('OK    ' + nome); }
  catch (e) { console.log('FALHA ' + nome); falhas++; }
}
// trava contra teste vazio: os 5 casos tem de ter rodado
assert.strictEqual(casos.length, 5);

// o filtro: qualquer .tex da raiz de um documento de latex-kit\documentos
// dispara (main.tex e as secoes); o que devolve e a pasta do documento
const { pastaDoDocumento } = require('../extensao/estado_pdf');
const RAIZ = 'C:\\Users\\Usu\u00e1rio\\Documents\\latex-kit\\documentos';
const DOC = RAIZ + '\\relatorio';
const filtro = [
  ['main.tex do kit dispara', DOC + '\\main.tex', DOC],
  ['secao do kit dispara', DOC + '\\01-introducao.tex', DOC],
  ['maiusculas diferentes ainda disparam', RAIZ.toUpperCase() + '\\RELATORIO\\MAIN.TEX', RAIZ.toUpperCase() + '\\RELATORIO'],
  ['tex dentro de estilo nao dispara', DOC + '\\estilo\\cores-e-fontes.tex', null],
  ['arquivo que nao e .tex nao dispara', DOC + '\\destino.txt', null],
  ['main.tex fora do kit nao dispara', 'C:\\Temp\\texkit_fora\\main.tex', null],
  ['pasta vizinha com o mesmo prefixo nao dispara', RAIZ + '_velhos\\x\\main.tex', null],
  ['template nao dispara', 'C:\\Users\\Usu\u00e1rio\\Documents\\latex-kit\\templates\\memo\\main.tex', null],
];
for (const [nome, arq, esperado] of filtro) {
  try { assert.strictEqual(pastaDoDocumento(arq, RAIZ), esperado); console.log('OK    ' + nome); }
  catch (e) { console.log('FALHA ' + nome); falhas++; }
}
assert.strictEqual(filtro.length, 8);

// a pasta dos documentos vem do kit.json gravado pelo instalador
const { raizDoKit } = require('../extensao/estado_pdf');
const kitjson = [
  ['kit.json valido devolve a pasta', '{"documentos": "C:\\\\kit\\\\documentos"}', 'C:\\kit\\documentos'],
  ['kit.json com BOM ainda vale', '\ufeff{"documentos": "C:\\\\kit\\\\documentos"}', 'C:\\kit\\documentos'],
  ['kit.json sem a chave devolve null', '{"outra": 1}', null],
  ['kit.json invalido devolve null', 'nao e json', null],
  ['kit.json vazio devolve null', '', null],
];
for (const [nome, txt, esperado] of kitjson) {
  try { assert.strictEqual(raizDoKit(txt), esperado); console.log('OK    ' + nome); }
  catch (e) { console.log('FALHA ' + nome); falhas++; }
}
assert.strictEqual(kitjson.length, 5);
process.exit(falhas ? 1 : 0);
`````

#### `abrir/testes/testar_patch_synctex.js`
`````texto
// testar_patch_synctex.js : node latex-kit\abrir\testes\testar_patch_synctex.js
// Testa a troca do leitor do duplo clique (PDF -> codigo) no LaTeX Workshop.
const assert = require('assert');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');
const { aplicarPatch, lerSaidaSynctex, MARCA } = require('../extensao/patch_synctex');

let falhas = 0, rodados = 0;
function caso(nome, fn) {
  rodados++;
  try { fn(); console.log('OK    ' + nome); } catch (e) { console.log('FALHA ' + nome + ' (' + e.message + ')'); falhas++; }
}

const exts = path.join(process.env.USERPROFILE, '.vscode', 'extensions');
const lw = fs.readdirSync(exts).filter((n) => n.startsWith('james-yu.latex-workshop-')).sort().pop();
// depois da primeira ativacao da extensao o worker.js instalado ja esta
// trocado: o teste parte do original guardado ao lado (.sc-original)
// (o original e o worker.js* que nao tem troca nenhuma, de qualquer versao do kit)
const arqWorker = path.join(exts, lw, 'out', 'src', 'locate', 'synctex', 'worker.js');
const pastaWorker = path.dirname(arqWorker);
const original = fs.readdirSync(pastaWorker).filter((n) => n.startsWith('worker.js'))
  .map((n) => fs.readFileSync(path.join(pastaWorker, n), 'utf8')).find((t) => !t.includes('-SYNCTEX-BIN'));
if (!original) { console.log('FALHA nao achei o worker.js original do LaTeX Workshop'); process.exit(1); }

caso('o worker.js de partida ainda nao tem a troca', () => assert.ok(!original.includes(MARCA)));

const r1 = aplicarPatch(original);
caso('aplicar no worker.js real devolve "aplicado"', () => assert.strictEqual(r1.estado, 'aplicado'));
caso('o codigo trocado leva a marca', () => assert.ok(r1.codigo.includes(MARCA)));
caso('o codigo trocado continua JavaScript valido', () => {
  const tmp = path.join(os.tmpdir(), 'sc_worker_teste.js');
  fs.writeFileSync(tmp, r1.codigo);
  try { execFileSync(process.execPath, ['--check', tmp]); } finally { fs.unlinkSync(tmp); }
});
caso('o leitor interno continua la, como reserva', () => assert.ok(r1.codigo.includes('pdfSyncObject.blockNumberLine')));
caso('aplicar de novo devolve "ja_aplicado" sem mudar nada', () => {
  const r2 = aplicarPatch(r1.codigo);
  assert.strictEqual(r2.estado, 'ja_aplicado');
  assert.strictEqual(r2.codigo, r1.codigo);
});
caso('codigo ja trocado por OUTRA versao do kit devolve "ja_aplicado" sem mudar nada', () => {
  const outra = r1.codigo.split(MARCA).join('OUTRA-SYNCTEX-BIN');
  const r4 = aplicarPatch(outra);
  assert.strictEqual(r4.estado, 'ja_aplicado');
  assert.strictEqual(r4.codigo, outra);
});
caso('codigo de outra versao devolve "nao_reconhecido" sem mudar nada', () => {
  const outro = original.replace('async function syncTeXToTeX(page, x, y, pdfUri) {', 'async function syncTeXToTeX(pg, x, y, uri) {');
  const r3 = aplicarPatch(outro);
  assert.strictEqual(r3.estado, 'nao_reconhecido');
  assert.strictEqual(r3.codigo, outro);
});

const saidaReal = [
  'This is SyncTeX command line utility, version 1.5',
  'SyncTeX result begin',
  'Output:C:\\Users\\Usu\u00e1rio\\doc\\build\\main.pdf',
  'Input:C:\\Users\\Usu\u00e1rio\\doc\\04-da-carteira.tex',
  'Line:19',
  'Column:-1',
  'Offset:0',
  'Context:',
  'SyncTeX result end',
].join('\r\n');
caso('le arquivo e linha da saida do synctex.exe, com acento', () => {
  assert.deepStrictEqual(lerSaidaSynctex(saidaReal), { input: 'C:\\Users\\Usu\u00e1rio\\doc\\04-da-carteira.tex', line: 19, column: 0 });
});
caso('saida sem resultado devolve null', () => assert.strictEqual(lerSaidaSynctex('SyncTeX result begin\r\nSyncTeX result end'), null));
caso('saida vazia devolve null', () => assert.strictEqual(lerSaidaSynctex(''), null));

assert.strictEqual(rodados, 11);
process.exit(falhas ? 1 : 0);
`````

#### `abrir/testes/testar_publicar.ps1`
`````texto
# testar_publicar.ps1 : testes do publicar_pdf.ps1 (ASCII de proposito)
$ErrorActionPreference = 'Stop'
$kit = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path))
$script = Join-Path $kit 'publicar_pdf.ps1'
$falhas = 0
function Confere($cond, $nome) { if ($cond) { Write-Host "OK    $nome" } else { Write-Host "FALHA $nome"; $script:falhas++ } }

# pasta de teste com acento, montada em tempo de execucao (o arquivo fica ASCII)
$acento = 'teste_acentua' + [char]0x00E7 + [char]0x00E3 + 'o'
# TEMP pelo caminho LONGO (usuario do Windows, se tiver acento), nao o 8.3 do %TEMP%:
# o publicador grava o caminho longo, e o acento real entra no teste
$base = Join-Path ([Environment]::GetFolderPath('LocalApplicationData') + '\Temp') $acento
if (Test-Path -LiteralPath $base) { Remove-Item -LiteralPath $base -Recurse -Force }
$doc = Join-Path $base 'doc'; $proj = Join-Path $base 'projeto'
New-Item -ItemType Directory -Force (Join-Path $doc 'build'), $proj | Out-Null
Copy-Item -LiteralPath $script -Destination $doc
[IO.File]::WriteAllBytes((Join-Path $doc 'build\main.pdf'), [byte[]](37,80,68,70))
$pdfDest = Join-Path $proj 'relatorio.pdf'
$texkit = Join-Path $proj 'relatorio.texkit'
$utf8 = New-Object Text.UTF8Encoding $false
function Publica { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $doc 'publicar_pdf.ps1') | Out-Null }

# caso 1: sem destino.txt, nada acontece
Publica
Confere (-not (Test-Path -LiteralPath $texkit)) 'sem destino.txt nao grava .texkit'

# caso 2: destino valido grava PDF e .texkit
[IO.File]::WriteAllText((Join-Path $doc 'destino.txt'), $pdfDest, $utf8)
Publica
Confere (Test-Path -LiteralPath $pdfDest) 'destino valido copia o PDF'
Confere (Test-Path -LiteralPath $texkit) 'destino valido grava o .texkit'
$linhas = @()
if (Test-Path -LiteralPath $texkit) { $linhas = [IO.File]::ReadAllLines($texkit, [Text.Encoding]::UTF8) }
Confere ($linhas.Count -eq 2) '.texkit tem 2 linhas'
Confere ($linhas.Count -eq 2 -and $linhas[1] -eq ('documento=' + (Join-Path $doc 'main.tex'))) '.texkit aponta para o main.tex, com acento intacto'
$bytes = [byte[]]@()
if (Test-Path -LiteralPath $texkit) { $bytes = [IO.File]::ReadAllBytes($texkit) }
Confere ($bytes.Count -gt 3 -and -not ($bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB)) '.texkit sem BOM'

# caso 3: PDF do projeto travado: copia falha, .texkit continua gravado
if (Test-Path -LiteralPath $texkit) { Remove-Item -LiteralPath $texkit }
$trava = [IO.File]::Open($pdfDest, 'Open', 'Read', 'None')
try { Publica } finally { $trava.Close() }
Confere (Test-Path -LiteralPath $texkit) 'PDF travado ainda grava o .texkit'

# caso 4: pasta de destino inexistente: nada gravado
[IO.File]::WriteAllText((Join-Path $doc 'destino.txt'), (Join-Path $base 'nao_existe\x.pdf'), $utf8)
Publica
Confere (-not (Test-Path -LiteralPath (Join-Path $base 'nao_existe'))) 'pasta inexistente nao e criada'

Remove-Item -LiteralPath $base -Recurse -Force
if ($falhas) { Write-Host "$falhas falha(s)"; exit 1 } else { Write-Host 'todos passaram'; exit 0 }
`````

#### `compilar.bat`
`````texto crlf
@echo off
rem =====================================================================
rem compilar.bat : modo watch do documento desta pasta
rem Duplo clique: compila, abre o SumatraPDF e recompila a cada Ctrl+S.
rem Usa main.tex; se nao houver, usa o primeiro .tex da pasta.
rem Para encerrar: feche esta janela (ou Ctrl+C).
rem =====================================================================
chcp 65001 >nul
cd /d "%~dp0"

set "ARQ="
if exist "main.tex" set "ARQ=main.tex"
if not defined ARQ for %%f in (*.tex) do if not defined ARQ set "ARQ=%%f"
if not defined ARQ (
  echo Nenhum arquivo .tex nesta pasta.
  pause
  exit /b 1
)

echo Modo watch em "%ARQ%". O PDF fica em build\. Feche a janela para parar.
latexmk -pvc "%ARQ%"
pause
`````

#### `estilo/cabecalho-rodape.tex`
`````texto
% =====================================================================
% cabecalho-rodape.tex : logo no topo de toda pagina, numeracao no pe
% ---------------------------------------------------------------------
% Defina no main.tex, antes do \input:
%   \newcommand{\titulocurto}{Nome curto do documento}
% Para tirar o logo:  \newcommand{\semlogo}{}
% =====================================================================

\usepackage{graphicx}
\usepackage{fancyhdr}
\usepackage{lastpage}

\providecommand{\titulocurto}{}
\providecommand{\arquivologo}{estilo/logo}
% sem estilo/logo.png o documento sai sem logo; para ter um, copie o arquivo
\IfFileExists{\arquivologo.png}{}{\providecommand{\semlogo}{}}

\pagestyle{fancy}
\fancyhf{}
\ifdefined\semlogo
  \fancyhead[L]{}
\else
  \fancyhead[L]{\includegraphics[height=0.9cm]{\arquivologo}}
\fi
\fancyhead[R]{\small\color{sccinza}\titulocurto}
\fancyfoot[R]{\small\color{sccinza}Página \thepage\ de \pageref*{LastPage}}
\renewcommand{\headrule}{{\color{sccinzaclaro}\hrule height 0.4pt}}
\renewcommand{\footrulewidth}{0pt}

% paginas de abertura de capitulo (\chapter) usam o mesmo estilo
\fancypagestyle{plain}{%
  \fancyhf{}%
  \ifdefined\semlogo\else\fancyhead[L]{\includegraphics[height=0.9cm]{\arquivologo}}\fi
  \fancyhead[R]{\small\color{sccinza}\titulocurto}%
  \fancyfoot[R]{\small\color{sccinza}Página \thepage\ de \pageref*{LastPage}}%
}
`````

#### `estilo/capa-padrao.tex`
`````texto
% =====================================================================
% capa-padrao.tex : \fazcapa{titulo}{autor}{data}
% ---------------------------------------------------------------------
% Uso:   \fazcapa{Relatório de Recuperação}{Seu Nome}{25/09/2026}
% Subtitulo opcional, definido antes da chamada:
%   \subtitulocapa{Carteira X, data-base 31/08/2026}
% A capa nao tem cabecalho nem numero de pagina.
% =====================================================================

\def\osubtitulo{}
\newcommand{\subtitulocapa}[1]{\def\osubtitulo{#1}}

\newcommand{\fazcapa}[3]{%
  \begin{titlepage}
    \thispagestyle{empty}
    \ifdefined\semlogo\else
      \includegraphics[height=1.6cm]{\arquivologo}\par
    \fi
    \vspace*{0.30\textheight}
    {\color{scdestaque}\rule{0.18\textwidth}{3pt}}\par\vspace{0.8em}
    {\Huge\bfseries\color{scpreto}#1\par}
    \ifx\osubtitulo\empty\else
      \vspace{0.6em}{\Large\color{sccinza}\osubtitulo\par}
    \fi
    \vfill
    {\color{sccinzaclaro}\rule{\textwidth}{0.4pt}}\par\vspace{0.4em}
    {\large\color{sccinzaescuro}#2\hfill#3\par}
  \end{titlepage}
  \setcounter{page}{1}%
}
`````

#### `estilo/cores-e-fontes.tex`
`````texto
% =====================================================================
% cores-e-fontes.tex : paleta e tipografia do kit
% ---------------------------------------------------------------------
% Texto em preto e cinza, Verdana, corpo justificado. O azul-escuro
% e a cor de destaque: use
% em grafico, tabela e fio de titulo, nunca em paragrafo inteiro.
% Exige XeLaTeX ou LuaLaTeX (fontspec). O .latexmkrc ja usa XeLaTeX.
% =====================================================================

\usepackage[table]{xcolor}

% --- paleta (ajuste aqui o tom do destaque) -----
\definecolor{scpreto}{HTML}{000000}
\definecolor{sccinzaescuro}{HTML}{2D2D2D}
\definecolor{sccinza}{HTML}{3D3D3D}
\definecolor{sccinzaclaro}{HTML}{AAAAAA}
\definecolor{scfundo}{HTML}{F0F0F0}
\definecolor{scdestaque}{HTML}{1F4E79}
\definecolor{scdestaqueclaro}{HTML}{D6E4F0}

% --- fonte: Verdana, com queda para Tahoma e Arial --------------------
\usepackage{fontspec}
\IfFontExistsTF{Verdana}{%
  \setmainfont{Verdana}[Scale=0.92]%
  \setsansfont{Verdana}[Scale=0.92]%
}{%
  \IfFontExistsTF{Tahoma}{\setmainfont{Tahoma}}{\setmainfont{Arial}}%
}
\setmonofont{Consolas}[Scale=0.9]

\linespread{1.25}
\setlength{\parskip}{0.5em}
\setlength{\parindent}{0pt}
\color{sccinzaescuro}

% --- titulos das secoes -----------------------------------------------
\usepackage{titlesec}
\titleformat{\section}
  {\Large\bfseries\color{scpreto}}
  {\thesection}{0.7em}{}[{\color{scdestaque}\titlerule[1.2pt]}]
\titleformat{\subsection}
  {\large\bfseries\color{sccinzaescuro}}
  {\thesubsection}{0.6em}{}
\titleformat{\subsubsection}
  {\normalsize\bfseries\color{sccinza}}
  {\thesubsubsection}{0.5em}{}
\titlespacing*{\section}{0pt}{1.4em}{0.8em}
\titlespacing*{\subsection}{0pt}{1.1em}{0.5em}

% --- links ------------------------------------------------------------
\usepackage[hidelinks]{hyperref}
`````

#### `estilo/margens-padrao.tex`
`````texto
% =====================================================================
% margens-padrao.tex : margens e tamanho de pagina
% ---------------------------------------------------------------------
% Para mudar num documento so, defina ANTES do \input deste arquivo:
%   \newcommand{\margemsuperior}{3cm}
% O que nao for definido cai no padrao abaixo (\providecommand).
% =====================================================================

\providecommand{\margemsuperior}{2.8cm}   % reserva espaco para o logo do cabecalho
\providecommand{\margeminferior}{2.2cm}
\providecommand{\margemesquerda}{2.2cm}
\providecommand{\margemdireita}{2.2cm}

\usepackage[
  a4paper,
  top=\margemsuperior,
  bottom=\margeminferior,
  left=\margemesquerda,
  right=\margemdireita,
  headheight=1.4cm,
  headsep=0.6cm,
  footskip=1.0cm
]{geometry}
`````

#### `estilo/padrao-pdf.tex`
`````texto
% =====================================================================
% padrao-pdf.tex : o visual padrao do kit
% ---------------------------------------------------------------------
% As medidas do visual:
%   A4; margens laterais 62 pt; conteudo a partir de 82 pt do topo;
%   55 pt embaixo; logo de 50 pt de altura a 10 pt do topo; fio cinza
%   de 0,6 pt a 62 pt do topo; sem rodape e sem numero de pagina.
%   Verdana 9,5 pt com entrelinha 1,7; texto #1a1a1a; negrito preto;
%   titulos sem numeracao; tabela 8,5 pt com filete duplo no cabecalho.
% Uso: \input{estilo/padrao-pdf} no preambulo, SOZINHO
% (nao combinar com cores-e-fontes, cabecalho-rodape nem margens-padrao,
% que sao o visual dos outros templates). Compila com XeLaTeX.
% =====================================================================

\usepackage[a4paper, left=62pt, right=62pt, top=82pt, bottom=55pt,
            headheight=0pt, headsep=0pt, footskip=0pt]{geometry}
\pagestyle{empty}

% --- cores do visual --------------------------------------------
\usepackage[table]{xcolor}
\definecolor{texkitto}{HTML}{1A1A1A}
\definecolor{sch3}{HTML}{2D2D2D}
\definecolor{sch4}{HTML}{3D3D3D}
\definecolor{scfioh2}{HTML}{D0D0D0}
\definecolor{scfiotd}{HTML}{D8D8D8}
\definecolor{sccabecalho}{HTML}{808080}   % o fio do cabecalho (0,5; 0,5; 0,5)
\definecolor{sccodigo}{HTML}{F0F0F0}
\definecolor{scnota}{HTML}{4A4A4A}
\definecolor{scnotafio}{HTML}{AAAAAA}
% destaque: cor de grafico e de fio de titulo
\definecolor{scdestaque}{HTML}{1F4E79}

% --- fonte ------------------------------------------------------------
\usepackage{fontspec}
\setmainfont{Verdana}
\setsansfont{Verdana}
\setmonofont{Courier New}
\renewcommand{\normalsize}{\fontsize{9.5pt}{16.15pt}\selectfont}
\normalsize
\setlength{\parindent}{0pt}
\setlength{\parskip}{0.75em}
% folga para o texto justificado nao vazar a margem quando a linha termina
% num trecho que nao quebra (valor em R$, \codigo{...})
\setlength{\emergencystretch}{3em}
\AtBeginDocument{\color{texkitto}}
% negrito preto puro (CSS: strong #000000). O \leavevmode vem ANTES da cor:
% sem ele, numa celula de coluna X a cor entra antes do paragrafo e empurra
% o texto meia linha para baixo (medido na 1a coluna das tabelas).
\renewcommand{\textbf}[1]{{\leavevmode\bfseries\color{black}#1}}

\usepackage[brazilian]{babel}
\usepackage{csquotes}

% --- titulos (h1 a h3 do CSS), todos sem numeracao ---------------------
\usepackage{titlesec}
\setcounter{secnumdepth}{0}
% \titulodoc = h1: 15 pt, preto, espacamento -0,3 pt
\newcommand{\titulodoc}[1]{%
  {\fontsize{15pt}{18pt}\selectfont\bfseries\color{black}%
   \addfontfeatures{LetterSpace=-2}#1\par}\vspace{0.6em}}
% \section = h2: 11,5 pt, fio cinza claro embaixo
\titleformat{\section}
  {\fontsize{11.5pt}{14pt}\selectfont\bfseries\color{texkitto}}
  {}{0pt}{}[{\color{scfioh2}\vspace{1pt}\titlerule[0.75pt]}]
\titlespacing*{\section}{0pt}{1.8em}{0.4em}
% \subsection = h3: 10 pt
\titleformat{\subsection}
  {\fontsize{10pt}{13pt}\selectfont\bfseries\color{sch3}}{}{0pt}{}
\titlespacing*{\subsection}{0pt}{1.4em}{0.3em}
% \subsubsection = h4: 9,5 pt
\titleformat{\subsubsection}
  {\fontsize{9.5pt}{12pt}\selectfont\bfseries\color{sch4}}{}{0pt}{}
\titlespacing*{\subsubsection}{0pt}{1.1em}{0.2em}

% --- cabecalho: logo e fio em TODA pagina, em posicao absoluta ---------
\usepackage{graphicx}
\usepackage{eso-pic}
\providecommand{\arquivologo}{estilo/logo}   % sem estilo/logo.png, sem logo
\AddToShipoutPictureBG{%
  \AtPageUpperLeft{%
    \IfFileExists{\arquivologo.png}{\put(62bp,-60bp){\includegraphics[height=50bp]{\arquivologo}}}{}%
    \put(62bp,-62bp){{\color{sccabecalho}\rule{\dimexpr\paperwidth-124bp\relax}{0.6bp}}}%
  }%
}

% --- tabelas: largura total, 8,5 pt, filete duplo no cabecalho ---------
\usepackage{tabularx}
\usepackage{booktabs}
\newcolumntype{L}{>{\raggedright\arraybackslash}X}
\newcolumntype{N}{r}
\setlength{\tabcolsep}{6.75pt}            % 9 px de preenchimento lateral
\renewcommand{\arraystretch}{1.9}           % linha de ~20 pt, como no visual padrao
% \cab: fecha a linha de cabecalho com o filete de baixo (1,2 px)
\newcommand{\cab}{\\\specialrule{0.9pt}{0pt}{0pt}}
% \lin: fecha uma linha de dado com o filete cinza claro (1 px)
\newcommand{\lin}{\\\arrayrulecolor{scfiotd}\specialrule{0.75pt}{0pt}{0pt}\arrayrulecolor{texkitto}}
% ambiente tabela: \begin{tabela}{L N N} ... \end{tabela}
% Monta linha a linha (tabular comum), e nao pelo tabularx, que le a
% tabela inteira antes de montar: com o tabularx o duplo clique no PDF
% levava toda linha da tabela para o \end{tabela}. A coluna L continua
% ocupando o que sobra da largura: a largura dela vem do .aux da
% compilacao anterior (o latexmk recompila sozinho quando ela muda), e
% e o mesmo calculo que o tabularx fazia.
\newcounter{sctabela}
\newlength{\sctabL}
\newsavebox{\sctabcaixa}
\newcount\sctabnL
\makeatletter
\newcommand{\sctabregistra}[2]{\expandafter\gdef\csname sctab@w@#1\endcsname{#2}}
\newcommand{\sctab@contaL}[1]{\global\sctabnL=0
  \@tfor\sctab@t:=#1\do{\if L\sctab@t\global\advance\sctabnL by 1 \fi}%
  \ifnum\sctabnL=0 \global\sctabnL=1 \fi}
\newenvironment{tabela}[1]
  {\par\vspace{0.3em}\noindent\fontsize{8.5pt}{11pt}\selectfont
   \stepcounter{sctabela}\sctab@contaL{#1}%
   \@ifundefined{sctab@w@\thesctabela}
     {\setlength{\sctabL}{0.3\textwidth}}
     {\setlength{\sctabL}{\csname sctab@w@\thesctabela\endcsname}}%
   \newcolumntype{L}{>{\raggedright\arraybackslash}p{\sctabL}}%
   \begin{lrbox}{\sctabcaixa}\begin{tabular}{#1}\specialrule{1.35pt}{0pt}{0pt}}
  {\end{tabular}\end{lrbox}%
   \dimen@=\dimexpr\sctabL+(\textwidth-\wd\sctabcaixa)/\sctabnL\relax
   \immediate\write\@auxout{\string\sctabregistra{\thesctabela}{\the\dimen@}}%
   \usebox{\sctabcaixa}\par\vspace{0.6em}}
\makeatother

% --- figura com a largura toda da area util ---------------------------
\newcommand{\figura}[1]{%
  \par\vspace{0.4em}\noindent\includegraphics[width=\textwidth]{#1}\par\vspace{0.6em}}

% --- codigo em linha (fundo #f0f0f0, Courier New 8,5 pt) ----------------
\newcommand{\codigo}[1]{{\setlength{\fboxsep}{1pt}%
  \colorbox{sccodigo}{\ttfamily\fontsize{8.5pt}{10pt}\selectfont\color{sch3}#1}}}

% --- listas mais justas -----------------------------------------------
\usepackage{enumitem}
\setlist{itemsep=0.25em, topsep=0.2em, leftmargin=1.4em}

\usepackage[hidelinks]{hyperref}
`````

#### `extrair_texto_pdf.bat`
`````texto crlf
@echo off
rem =====================================================================
rem extrair_texto_pdf.bat : tira o texto de um PDF para reaproveitar
rem Arraste um ou mais PDFs para cima deste arquivo. Para cada um sai
rem <nome>.txt na mesma pasta do PDF, em UTF-8, mantendo o layout.
rem PDF escaneado (imagem) nao tem texto: sai .txt vazio.
rem =====================================================================
chcp 65001 >nul
if "%~1"=="" (
  echo Arraste um PDF para cima deste arquivo.
  pause
  exit /b 1
)
:proximo
if "%~1"=="" goto fim
pdftotext -layout -enc UTF-8 "%~1" "%~dpn1.txt"
if errorlevel 1 (echo FALHOU: %~nx1) else (echo OK: %~dpn1.txt)
shift
goto proximo
:fim
pause
`````

#### `novo_documento.bat`
`````texto crlf
@echo off
rem =====================================================================
rem novo_documento.bat : cria um documento novo a partir de um template
rem Copia o template para documentos\<nome>, troca o estilo\ da copia
rem pelo estilo\ atual do kit e abre a pasta no VS Code.
rem Documentos ja existentes nunca sao tocados.
rem Sem "chcp 65001" aqui de proposito: ele faz o set /p ler vazio.
rem =====================================================================
cd /d "%~dp0"

echo Templates disponiveis:
echo   1  memo   (memo / relatorio de trabalho)
echo   2  relatorio-simples    (relatorio curto com capa)
echo   3  relatorio-tecnico    (capitulos, sumario, referencias)
echo   4  apresentacao-interna (visual padrao do kit)
set /p "N=Numero do template: "
if "%N%"=="1" set "T=memo"
if "%N%"=="2" set "T=relatorio-simples"
if "%N%"=="3" set "T=relatorio-tecnico"
if "%N%"=="4" set "T=apresentacao-interna"
if not defined T (
  echo Opcao invalida.
  pause
  exit /b 1
)

set /p "NOME=Nome da pasta do documento (sem espacos, ex: memo_recuperacao_agosto): "
if "%NOME%"=="" (
  echo Nome vazio.
  pause
  exit /b 1
)
if exist "documentos\%NOME%" (
  echo Ja existe documentos\%NOME%. Nada foi alterado.
  pause
  exit /b 1
)

robocopy "templates\%T%" "documentos\%NOME%" /E /XD build >nul
robocopy "estilo" "documentos\%NOME%\estilo" /E /PURGE >nul
echo Criado: documentos\%NOME%
code "documentos\%NOME%" "documentos\%NOME%\main.tex"
`````

#### `publicar_pdf.ps1`
`````texto
# =====================================================================
# publicar_pdf.ps1 : copia build\main.pdf para a pasta do projeto
# ---------------------------------------------------------------------
# O .latexmkrc chama este script toda vez que a compilacao termina sem
# erro. O destino fica em destino.txt (UTF-8, uma linha, caminho completo
# do PDF no projeto). Sem destino.txt nada acontece.
# A copia e feita aqui, e nao no Perl do latexmk, porque o Perl le o
# acento do usuario do Windows errado e o caminho nunca resolve.
# Nunca derruba a compilacao: qualquer falha vira aviso e sai com 0.
# Grava tambem <nome>.texkit ao lado do PDF: o atalho de edicao.
# Este arquivo e ASCII de proposito (o PowerShell 5.1 le .ps1 como ANSI).
# =====================================================================
$aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$arqDestino = Join-Path $aqui 'destino.txt'
if (-not (Test-Path -LiteralPath $arqDestino)) { exit 0 }

$destino = ([IO.File]::ReadAllText($arqDestino, [Text.Encoding]::UTF8)).Trim()
$pdf = Join-Path $aqui 'build\main.pdf'
if (-not $destino) { Write-Host 'publicar: destino.txt vazio, nada copiado'; exit 0 }
if (-not (Test-Path -LiteralPath $pdf)) { Write-Host 'publicar: build\main.pdf nao existe, nada copiado'; exit 0 }
if ([IO.Path]::GetExtension($destino).ToLower() -ne '.pdf') {
  Write-Host "publicar: o destino tem de terminar em .pdf, nada copiado: $destino"; exit 0 }
$pasta = [IO.Path]::GetDirectoryName($destino)
if (-not [IO.Directory]::Exists($pasta)) {
  # nao cria pasta: caminho errado no destino.txt viraria pasta perdida no projeto
  Write-Host "publicar: a pasta de destino nao existe, nada copiado: $pasta"; exit 0 }

# --- atalho de edicao (.texkit) ao lado do PDF -------------------------
# Duplo clique no .texkit abre este main.tex no VS Code com o PDF ao lado
# (ver latex-kit\abrir\). Gravado ANTES da copia: se o PDF do projeto
# estiver travado em outro programa, o atalho continua valendo.
$texkit = [IO.Path]::ChangeExtension($destino, '.texkit')
$conteudo = "# Atalho de edicao LaTeX (latex-kit). Duplo clique abre o documento no VS Code.`r`n" +
            'documento=' + (Join-Path $aqui 'main.tex') + "`r`n"
try {
  $atual = ''
  if (Test-Path -LiteralPath $texkit) { $atual = [IO.File]::ReadAllText($texkit, [Text.Encoding]::UTF8) }
  if ($atual -ne $conteudo) {
    [IO.File]::WriteAllText($texkit, $conteudo, (New-Object Text.UTF8Encoding $false))
    Write-Host "publicar: atalho de edicao gravado em $texkit"
  }
} catch {
  Write-Host "publicar: NAO gravou o atalho de edicao ($($_.Exception.Message))"
}

try {
  [IO.File]::Copy($pdf, $destino, $true)
  Write-Host "publicar: PDF copiado para $destino"
} catch {
  Write-Host "publicar: NAO copiou ($($_.Exception.Message)). Se o PDF estiver aberto em outro programa, feche e salve de novo."
}
exit 0
`````

#### `templates/apresentacao-interna/.vscode/settings.json`
`````texto
{
  // barra lateral enxuta: so figuras/, o main.tex e as secoes.
  // Os arquivos abaixo continuam no disco e a compilacao nao muda.
  "files.exclude": {
    "build": true,
    "estilo": true,
    "preamble.tex": true,
    ".latexmkrc": true,
    "compilar.bat": true,
    "destino.txt": true,
    "publicar_pdf.ps1": true,
    ".vscode": true
  },
  // sem isto o VS Code "revela" na lateral o PDF aberto a direita, e a
  // pasta build reaparece com o main.pdf dentro
  "explorer.autoRevealExclude": {
    "build": true,
    "build/**": true
  }
}
`````

#### `templates/apresentacao-interna/00-abertura.tex`
`````texto
% !TEX root = main.tex
\titulodoc{Nome da carteira: precificação da carteira}

\textbf{Apresentação interna. DD/MM/AAAA.}

Uma ou duas frases dizendo o que é a carteira e o tamanho dela.
`````

#### `templates/apresentacao-interna/01-recomendacao.tex`
`````texto
% !TEX root = main.tex
\section{Recomendação}

\begin{tabela}{L N N N}
  & \textbf{Valor} & \textbf{\% da Face Cobrável} & \textbf{\% do VF} \cab
  Piso de abertura & R\$ 0,00 & 0,00\% & 0,00\% \lin
  \textbf{Valor de aquisição (teto)} & \textbf{R\$ 0,00} & \textbf{0,00\%} & \textbf{0,00\%} \lin
\end{tabela}

Texto comum, justificado. Termo literal da base em \codigo{ASSIM}.
`````

#### `templates/apresentacao-interna/02-secao-com-grafico.tex`
`````texto
% !TEX root = main.tex
\clearpage
\section{Seção com gráfico}

\figura{example-image-a}
`````

#### `templates/apresentacao-interna/main.tex`
`````texto
% =====================================================================
% main.tex : apresentacao interna no visual padrao do kit
% (Verdana 9,5 pt, texto justificado, logo no topo de toda pagina,
%  titulos sem numeracao, tabela com filete duplo no cabecalho)
% Compilar: Ctrl+S no VS Code (em qualquer secao), ou compilar.bat.
% Cada secao mora no seu arquivo NN-assunto.tex; aqui fica so a ordem.
% Secao nova: crie NN-assunto.tex com "% !TEX root = main.tex" na
%   primeira linha e acrescente \input{NN-assunto} abaixo.
%   \section{...}      titulo de secao
%   \textbf{...}       negrito
%   \codigo{...}       texto literal da base (fundo cinza)
%   \figura{figuras/x} grafico na largura toda (png, jpg ou pdf)
%   \clearpage         comeca pagina nova (use antes de secao com grafico)
% Tabela: colunas L (texto, ocupa o que sobra) e N (numero, a direita);
%   \cab fecha a linha de cabecalho e \lin fecha cada linha de dado.
% Cada paragrafo fica numa linha so, sem quebra no meio da frase: o VS Code
%   quebra na tela (editor.wordWrap) e o PDF nao muda com isso.
% Os valores das secoes sao EXEMPLO: substituir.
% =====================================================================
\documentclass{article}
\input{preamble}

\begin{document}

\input{00-abertura}

\input{01-recomendacao}

\input{02-secao-com-grafico}

\end{document}
`````

#### `templates/apresentacao-interna/preamble.tex`
`````texto
% =====================================================================
% preamble.tex : apresentacao interna no visual padrao do kit
% Compila com XeLaTeX (o .latexmkrc desta pasta ja cuida disso).
% =====================================================================
\input{estilo/padrao-pdf}
`````

#### `templates/memo/01-resumo.tex`
`````texto
% !TEX root = main.tex
\section{Resumo}
Conclusão primeiro, em duas ou três frases. O que foi decidido, o número que sustenta a decisão e o que falta.
`````

#### `templates/memo/02-contexto.tex`
`````texto
% !TEX root = main.tex
\section{Contexto}
Texto comum. \textbf{Negrito} para o termo que importa e \emph{ênfase} para o resto. Premissa de cálculo em lista:
\begin{itemize}
  \item Data-base: DD/MM/AAAA.
  \item Universo: descrever de onde vem cada número.
\end{itemize}
`````

#### `templates/memo/03-resultados.tex`
`````texto
% !TEX root = main.tex
\section{Resultados}

\subsection{Tabela}
\begin{table}[H]
  \centering
  \caption{Título da tabela (fonte: arquivo, coluna, data)}
  \begin{tabular}{l S[table-format=5.0] S[table-format=9.2]}
    \toprule
    {Faixa} & {Contratos} & {Valor (R\$)} \\
    \midrule
    Exemplo A & 0 & 0,00 \\
    Exemplo B & 0 & 0,00 \\
    \midrule
    \textbf{Total} & 0 & 0,00 \\
    \bottomrule
  \end{tabular}
\end{table}

\subsection{Gráfico (pgfplots)}
\begin{figure}[H]
  \centering
  \begin{tikzpicture}
    \begin{axis}[ybar, bar width=14pt, width=0.8\textwidth, height=5.5cm,
                 symbolic x coords={Jan,Fev,Mar,Abr}, xtick=data,
                 ylabel={Valor (exemplo)}, ymin=0]
      \addplot[fill=scdestaque, draw=none] coordinates {(Jan,1) (Fev,2) (Mar,3) (Abr,2)};
    \end{axis}
  \end{tikzpicture}
  \caption{Gráfico de exemplo: trocar pelos dados reais}
\end{figure}

\subsection{Imagem}
\begin{figure}[H]
  \centering
  % troque example-image por figuras/nome_do_arquivo (png, jpg ou pdf)
  \includegraphics[width=0.5\textwidth]{example-image}
  \caption{Imagem de exemplo}
\end{figure}
`````

#### `templates/memo/04-proximos-passos.tex`
`````texto
% !TEX root = main.tex
\section{Próximos passos}
\begin{enumerate}
  \item Primeiro passo.
  \item Segundo passo.
\end{enumerate}

% comentário: não aparece no PDF
`````

#### `templates/memo/main.tex`
`````texto
% =====================================================================
% main.tex : memo / relatorio de trabalho
% Compilar: Ctrl+S no VS Code (em qualquer secao), ou compilar.bat.
% Aqui ficam a capa, o cabecalho do memo e a ordem das secoes; cada secao
%   mora no seu arquivo NN-assunto.tex.
% Secao nova: crie NN-assunto.tex com "% !TEX root = main.tex" na
%   primeira linha e acrescente \input{NN-assunto} abaixo.
% Os valores das tabelas e do grafico sao EXEMPLO: substituir.
% =====================================================================
\documentclass[10pt]{article}

\newif\ifcapa
\capafalse            % \capatrue para ligar a capa

\newcommand{\titulocurto}{Memo: título curto}
\input{preamble}

\begin{document}

\ifcapa
  \subtitulocapa{Subtítulo ou recorte do documento}
  \fazcapa{Título do documento}{Seu Nome}{DD/MM/AAAA}
\fi

\cabecalhomemo{Destinatário}{Seu Nome}{DD/MM/AAAA}{Assunto do memo}

\input{01-resumo}

\input{02-contexto}

\input{03-resultados}

\input{04-proximos-passos}

\end{document}
`````

#### `templates/memo/preamble.tex`
`````texto
% =====================================================================
% preamble.tex : memo (compila com XeLaTeX)
% =====================================================================

% --- margens compactas de relatorio de trabalho (nao ABNT) -----------
\newcommand{\margemsuperior}{2.6cm}
\newcommand{\margeminferior}{1.8cm}
\newcommand{\margemesquerda}{1.8cm}
\newcommand{\margemdireita}{1.8cm}

\input{estilo/margens-padrao}
\input{estilo/cores-e-fontes}
\input{estilo/cabecalho-rodape}
\input{estilo/capa-padrao}

\usepackage[brazilian]{babel}

% --- tabelas ---------------------------------------------------------
\usepackage{booktabs}     % \toprule \midrule \bottomrule
\usepackage{tabularx}     % coluna X que ocupa a largura restante
\usepackage{multirow}
\usepackage{siunitx}      % alinhar numeros pela virgula
\sisetup{mode=text, output-decimal-marker={,}, group-separator={.}, group-minimum-digits=4}

% --- graficos e figuras ----------------------------------------------
\usepackage{float}
\usepackage{caption}
\captionsetup{font={small,color=sccinza}, labelfont=bf}
\usepackage{pgfplots}
\pgfplotsset{compat=1.18,
  every axis/.append style={
    axis line style={sccinzaclaro}, tick style={sccinzaclaro},
    grid style={sccinzaclaro!40}, ymajorgrids,
    label style={color=sccinza}, tick label style={color=sccinza, font=\small},
  },
  /pgf/number format/.cd, use comma, 1000 sep={.}
}

% --- listas mais justas ----------------------------------------------
\usepackage{enumitem}
\setlist{itemsep=0.2em, topsep=0.3em}

% --- bloco "Para / De / Data / Assunto" ------------------------------
\newcommand{\cabecalhomemo}[4]{%
  \noindent
  \begin{tabularx}{\textwidth}{@{}>{\bfseries\color{scpreto}}l X@{}}
    Para:    & #1 \\
    De:      & #2 \\
    Data:    & #3 \\
    Assunto: & #4 \\
  \end{tabularx}\par
  {\color{scdestaque}\rule{\textwidth}{1.2pt}}\par\vspace{0.6em}
}
`````

#### `templates/relatorio-simples/01-introducao.tex`
`````texto
% !TEX root = main.tex
\section{Introdução}
Texto comum do relatório.
`````

#### `templates/relatorio-simples/02-desenvolvimento.tex`
`````texto
% !TEX root = main.tex
\section{Desenvolvimento}
\subsection{Primeira parte}
Uma equação numerada:
\begin{equation}
  \mathrm{VP} = \sum_{t=1}^{n} \frac{F_t}{(1+i)^t}
\end{equation}
e matemática na linha, como $i = 2{,}5\%$ ao mês.

\subsection{Segunda parte}
Texto.
`````

#### `templates/relatorio-simples/03-conclusao.tex`
`````texto
% !TEX root = main.tex
\section{Conclusão}
Texto.
`````

#### `templates/relatorio-simples/main.tex`
`````texto
% =====================================================================
% main.tex : relatorio simples
% Compilar: Ctrl+S no VS Code (em qualquer secao), ou compilar.bat.
% Aqui ficam a capa e a ordem das secoes; cada secao mora no seu arquivo
%   NN-assunto.tex.
% Secao nova: crie NN-assunto.tex com "% !TEX root = main.tex" na
%   primeira linha e acrescente \input{NN-assunto} abaixo.
% =====================================================================
\documentclass[11pt]{article}

\newif\ifcapa
\capatrue             % \capafalse para desligar a capa

\newcommand{\titulocurto}{Título curto}
\input{preamble}

\begin{document}

\ifcapa
  \subtitulocapa{Subtítulo opcional}
  \fazcapa{Título do relatório}{Seu Nome}{DD/MM/AAAA}
\fi

\input{01-introducao}

\input{02-desenvolvimento}

\input{03-conclusao}

\end{document}
`````

#### `templates/relatorio-simples/preamble.tex`
`````texto
% =====================================================================
% preamble.tex : relatorio simples (compila com XeLaTeX)
% Margens padrao do kit; para mudar, defina \margemesquerda etc. aqui,
% antes do \input (ver estilo/margens-padrao.tex).
% =====================================================================

\input{estilo/margens-padrao}
\input{estilo/cores-e-fontes}
\input{estilo/cabecalho-rodape}
\input{estilo/capa-padrao}

\usepackage[brazilian]{babel}
\usepackage{booktabs}
\usepackage{float}
\usepackage{caption}
\captionsetup{font={small,color=sccinza}, labelfont=bf}
\usepackage{amsmath}
\usepackage{enumitem}
\setlist{itemsep=0.2em, topsep=0.3em}
`````

#### `templates/relatorio-tecnico/01-introducao.tex`
`````texto
% !TEX root = main.tex
\chapter{Introdução}

Objetivo do documento e o que ele não cobre.

\section{Escopo}
Texto. Citação de exemplo: \textcite{exemplo2020}.
`````

#### `templates/relatorio-tecnico/02-metodologia.tex`
`````texto
% !TEX root = main.tex
\chapter{Metodologia}

\section{Filtros}
Tabela dos filtros aplicados à base, separada das regras de tratamento.

\begin{table}[H]
  \centering
  \caption{Filtros (fonte: arquivo, coluna, data)}
  \begin{tabularx}{\textwidth}{l X}
    \toprule
    Filtro & Regra \\
    \midrule
    Exemplo & Descrever a regra \\
    \bottomrule
  \end{tabularx}
\end{table}

\section{Cálculo}
Qual cálculo foi feito:
\begin{equation}
  \mathrm{VP} = \sum_{t=1}^{n} \frac{F_t}{(1+i)^t}
\end{equation}
`````

#### `templates/relatorio-tecnico/03-apendice.tex`
`````texto
% !TEX root = main.tex
\chapter{Tabelas de apoio}

Material de conferência que não cabe no corpo do documento.
`````

#### `templates/relatorio-tecnico/main.tex`
`````texto
% =====================================================================
% main.tex : relatorio tecnico longo (metodologia, premissas)
% Compilar: Ctrl+S no VS Code (em qualquer capitulo), ou compilar.bat.
% Aqui ficam a capa, o sumario e a ordem dos capitulos; cada capitulo
%   mora no seu arquivo NN-assunto.tex, ao lado deste.
% Capitulo novo: crie NN-assunto.tex com "% !TEX root = main.tex" na
%   primeira linha e acrescente \input{NN-assunto} abaixo.
% =====================================================================
\documentclass[11pt, oneside]{report}

\newif\ifcapa
\capatrue             % \capafalse para desligar a capa

\newcommand{\titulocurto}{Relatório técnico}
\input{preamble}

\begin{document}

\ifcapa
  \subtitulocapa{Metodologia e premissas}
  \fazcapa{Título do relatório técnico}{Seu Nome}{DD/MM/AAAA}
\fi

\tableofcontents

\input{01-introducao}
\input{02-metodologia}

\printbibliography[heading=bibintoc, title={Referências}]

\begin{appendices}
\input{03-apendice}
\end{appendices}

\end{document}
`````

#### `templates/relatorio-tecnico/preamble.tex`
`````texto
% =====================================================================
% preamble.tex : relatorio tecnico longo (capitulos, sumario,
% referencias e apendices). Compila com XeLaTeX + biber.
% =====================================================================

\input{estilo/margens-padrao}
\input{estilo/cores-e-fontes}
\input{estilo/cabecalho-rodape}
\input{estilo/capa-padrao}

\usepackage[brazilian]{babel}
\usepackage{csquotes}

% --- capitulo no mesmo visual das secoes -----------------------------
\titleformat{\chapter}[display]
  {\bfseries\color{scpreto}}
  {\large\color{scdestaque}Capítulo \thechapter}
  {0.3em}
  {\huge}[{\color{scdestaque}\titlerule[1.2pt]}]
\titlespacing*{\chapter}{0pt}{0pt}{1.5em}

% --- tabelas, figuras, matematica ------------------------------------
\usepackage{booktabs}
\usepackage{tabularx}
\usepackage{siunitx}
\sisetup{mode=text, output-decimal-marker={,}, group-separator={.}, group-minimum-digits=4}
\usepackage{float}
\usepackage{caption}
\captionsetup{font={small,color=sccinza}, labelfont=bf}
\usepackage{amsmath, amssymb}
\usepackage{pgfplots}
\pgfplotsset{compat=1.18, /pgf/number format/.cd, use comma, 1000 sep={.}}
\usepackage{enumitem}
\setlist{itemsep=0.2em, topsep=0.3em}

% --- apendices -------------------------------------------------------
\usepackage[titletoc]{appendix}

% --- referencias (biblatex + biber) ----------------------------------
\usepackage[backend=biber, style=authoryear, maxcitenames=2]{biblatex}
\addbibresource{referencias.bib}
`````

#### `templates/relatorio-tecnico/referencias.bib`
`````texto
% Referencias bibliograficas. Uma entrada de exemplo: substituir.
@book{exemplo2020,
  author    = {Sobrenome, Nome},
  title     = {Título do Livro de Exemplo},
  publisher = {Editora},
  year      = {2020}
}
`````

