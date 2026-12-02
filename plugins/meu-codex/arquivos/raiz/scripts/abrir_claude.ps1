# Abre o claude na pasta de um projeto, com nome e cor da sessao, ja disparando /inicio:<Projeto>
# (ou /trabalho:<Projeto>). O uso padrao e pelo painel_claude.ps1, que chama com -Projeto e -Modo.
# Sem esses parametros mostra o menu numerado (o atalho "Claude" que o chamava saiu em 21/10/2026,
# mas o menu segue funcionando direto pelo terminal):
#   wt.exe -d <raiz> powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\abrir_claude.ps1
#
# A lista de projetos NAO mora aqui: vem das skills do plugin inicio
# (~/minhas-skills/plugins/inicio/skills/<Nome>/SKILL.md) juntadas, por nome normalizado, com a pasta
# de ~/minhas-skills/plugins/workspace/skills/encerrar/mapa_dos_projetos.json. Projeto novo = skill no plugin + entrada no mapa.
#
# ASCII puro de proposito: o PowerShell 5.1 le .ps1 sem BOM como ANSI e estraga acento.
#
#   -Simular   mostra a pasta e o comando em vez de abrir o claude (para teste)
#   -SoFuncoes so carrega as funcoes (dot-source do teste)
#   -Projeto <Nome> -Modo <1|2>  pula o menu (chamado pelo painel_claude.ps1). No modo 2 o claude
#              abre sem mensagem e fica escrito "/trabalho:<Projeto> " no prompt, sem enviar.
#   -Projeto <Nome> -Pedido <arquivo>  (21/10/2026) pedido de OUTRA SESSAO do Claude: abre ja com o
#              /trabalho:<Projeto> e a primeira mensagem marcada como pedido de outra sessao, apontando
#              o arquivo. Quem chama e' scripts\pede_a_sessao.ps1.
#   -Livre     (21/10/2026) botao "rc" do painel: sessao na raiz do workspace com nome "sce", sem cor,
#              sem skill e sem mensagem, esperando a instrucao.
param(
    [switch]$Simular,
    [switch]$SoFuncoes,
    [switch]$Livre,
    [string]$Projeto = '',
    [ValidateSet(0, 1, 2)][int]$Modo = 0,
    [string]$Pedido = '',
    [string]$Mapa = (Join-Path $env:USERPROFILE 'minhas-skills\plugins\workspace\skills\encerrar\mapa_dos_projetos.json'),
    [string]$DirSkills = (Join-Path $env:USERPROFILE 'minhas-skills\plugins\inicio\skills')
)

function Get-NomeNormalizado([string]$Nome) {
    return ($Nome.ToLowerInvariant() -replace '[^a-z0-9]', '')
}

function Get-ProjetosClaude {
    param([Parameter(Mandatory)][string]$Mapa, [Parameter(Mandatory)][string]$DirSkills)

    $json = Get-Content -LiteralPath $Mapa -Raw -Encoding UTF8 | ConvertFrom-Json
    $raiz = [IO.Path]::GetFullPath(($json.raiz_workspace -replace '/', '\'))

    # Pasta, cor e ordem de cada projeto moram no mapa (a cor e a ordem foram escolhidas por ele em
    # 21/10/2026). Cores que o /color aceita: red, blue, green, yellow, purple, orange, pink, cyan.
    # Sem "cor" o projeto abre sem cor; sem "ordem" vai para o fim do menu, em ordem alfabetica.
    $pastas = @{}
    $extras = @{}
    foreach ($p in $json.projetos.PSObject.Properties) {
        $rel = ($p.Value.pasta -replace '/', '\')
        $chave = Get-NomeNormalizado $p.Name
        $pastas[$chave] = if ($rel -eq '.') { $raiz } else { [IO.Path]::GetFullPath((Join-Path $raiz $rel)) }
        $extras[$chave] = @{
            Cor = if ($p.Value.PSObject.Properties['cor']) { [string]$p.Value.cor } else { $null }
            Ordem = if ($p.Value.PSObject.Properties['ordem']) { [int]$p.Value.ordem } else { $null }
        }
    }

    $projetos = @()
    $semPar = @()
    $skills = Get-ChildItem -LiteralPath $DirSkills -Directory -Force |
        Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') }
    foreach ($s in $skills) {
        $chave = Get-NomeNormalizado $s.Name
        $pasta = $pastas[$chave]
        if ($pasta -and (Test-Path -LiteralPath $pasta -PathType Container)) {
            $projetos += [pscustomobject]@{ Nome = $s.Name; Pasta = $pasta; Cor = $extras[$chave].Cor; Ordem = $extras[$chave].Ordem }
        } else {
            $semPar += $s.Name
        }
    }

    return [pscustomobject]@{ Projetos = @(Sort-ProjetosClaude $projetos); SemPar = $semPar; Raiz = $raiz }
}

# Quem tem "ordem" no mapa vem primeiro, pela ordem; o resto vai para o fim, em ordem alfabetica.
function Sort-ProjetosClaude($Projetos) {
    $comOrdem = @($Projetos | Where-Object { $null -ne $_.Ordem } | Sort-Object Ordem, Nome)
    $semOrdem = @($Projetos | Where-Object { $null -eq $_.Ordem } | Sort-Object Nome)
    return $comOrdem + $semOrdem
}

# Vale para qualquer projeto N: "N" = projeto N (o modo e perguntado depois); "N.1" ou "N,1" = projeto N
# em /inicio; "N.2" = em /trabalho.
# Devolve $null para entrada invalida; Projeto 0 = sair.
function Get-Escolha([string]$Texto, [int]$Total) {
    $m = [regex]::Match("$Texto".Trim(), '^(\d+)(?:[.,]([12]))?$')
    if (-not $m.Success) { return $null }
    $p = [int]$m.Groups[1].Value
    $modo = if ($m.Groups[2].Success) { [int]$m.Groups[2].Value } else { 0 }
    if ($p -eq 0 -and $modo -eq 0) { return [pscustomobject]@{ Projeto = 0; Modo = 0 } }
    if ($p -lt 1 -or $p -gt $Total) { return $null }
    return [pscustomobject]@{ Projeto = $p; Modo = $modo }
}

function Get-ComandoInicial {
    param([Parameter(Mandatory)][string]$Nome, [Parameter(Mandatory)][int]$Modo, [AllowEmptyString()][string]$Tarefa)
    if ($Modo -eq 1) { return "/inicio:$Nome" }
    if ([string]::IsNullOrWhiteSpace($Tarefa)) { return "/trabalho:$Nome" }
    return "/trabalho:$Nome $($Tarefa.Trim())"
}

# Primeira mensagem de uma sessao aberta a pedido de outra: diz de quem veio (nao e do usuario) e
# aponta o arquivo com o pedido. O texto do pedido nao viaja na linha de comando.
function Get-ComandoDePedido {
    param([Parameter(Mandatory)][string]$Nome, [Parameter(Mandatory)][string]$Arquivo)
    return "/trabalho:$Nome PEDIDO DE OUTRA SESSAO DO CLAUDE (nao e do usuario): leia o arquivo `"$Arquivo`" e trate-o pela regra de pedido entre sessoes do CLAUDE.md global."
}

# Le uma linha; fim da entrada (janela fechada, pipeline vazia) encerra sem fazer nada.
function Read-Linha([string]$Rotulo) {
    Write-Host -NoNewline "  $Rotulo"
    $linha = [Console]::ReadLine()
    if ($null -eq $linha) { exit 0 }
    return $linha
}

# Le a tarefa, que pode vir colada com varias linhas. O ReadLine para na primeira quebra e o resto
# da colagem ficava no buffer do teclado, sendo digitado dentro do claude ja aberto. Colar despeja
# tudo no buffer de uma vez: enquanto ainda houver tecla esperando logo apos uma linha, ela e parte
# da colagem. Digitar a mao e dar Enter nao deixa nada no buffer, e a leitura acaba ali.
# Com a entrada redirecionada (testes), o resto da entrada inteiro e a tarefa.
function Read-Tarefa([string]$Rotulo, [int]$EsperaMs = 150) {
    Write-Host -NoNewline "  $Rotulo"
    if ([Console]::IsInputRedirected) { return [Console]::In.ReadToEnd().Replace("`r`n", "`n").TrimEnd("`r", "`n") }
    $linhas = New-Object System.Collections.Generic.List[string]
    while ($true) {
        $linha = [Console]::ReadLine()
        if ($null -eq $linha) { break }
        $linhas.Add($linha)
        $fim = [DateTime]::UtcNow.AddMilliseconds($EsperaMs)
        while (-not [Console]::KeyAvailable -and [DateTime]::UtcNow -lt $fim) { Start-Sleep -Milliseconds 10 }
        if (-not [Console]::KeyAvailable) { break }
    }
    return ($linhas -join "`n").TrimEnd("`n")
}

# O PowerShell 5.1 nao escapa aspas internas ao chamar um .exe: o argumento chega cortado.
# Barra antes da aspa (e barras que antecedem aspa dobradas) devolve o texto inteiro ao programa.
function Get-ArgumentoNativo([string]$Texto) {
    $t = [regex]::Replace($Texto, '(\\*)"', { param($m) ($m.Groups[1].Value * 2) + '\"' })
    return [regex]::Replace($t, '(\\+)$', { param($m) $m.Groups[1].Value * 2 })
}

# O claude nao tem opcao de linha de comando para a cor: o /color so vale digitado na sessao. Entao
# o texto e escrito direto no buffer de entrada do console (WriteConsoleInput no CONIN$), que nao
# depende de a janela estar em foco, como dependeria simular o teclado.
$codigoDigita = @'
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Runtime.InteropServices;
public static class DigitaNoConsole {
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct KEY_EVENT_RECORD {
        public int bKeyDown; public ushort wRepeatCount; public ushort wVirtualKeyCode;
        public ushort wVirtualScanCode; public char UnicodeChar; public uint dwControlKeyState;
    }
    [StructLayout(LayoutKind.Explicit, CharSet = CharSet.Unicode)]
    public struct INPUT_RECORD { [FieldOffset(0)] public ushort EventType; [FieldOffset(4)] public KEY_EVENT_RECORD KeyEvent; }
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern IntPtr CreateFileW(string nome, uint acesso, uint partilha, IntPtr seg, uint criacao, uint flags, IntPtr modelo);
    [DllImport("kernel32.dll", SetLastError = true)]
    static extern bool WriteConsoleInputW(IntPtr h, INPUT_RECORD[] r, uint n, out uint escritos);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
    [StructLayout(LayoutKind.Sequential)] struct COORD { public short X; public short Y; }
    [StructLayout(LayoutKind.Sequential)] struct SMALL_RECT { public short L, T, R, B; }
    [StructLayout(LayoutKind.Sequential)] struct CSBI { public COORD tam; public COORD cursor; public ushort attr; public SMALL_RECT janela; public COORD max; }
    [DllImport("kernel32.dll")] static extern bool GetConsoleScreenBufferInfo(IntPtr h, out CSBI i);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    static extern bool ReadConsoleOutputCharacterW(IntPtr h, System.Text.StringBuilder sb, uint n, COORD c, out uint lidos);
    // Texto da parte visivel da tela deste console.
    public static string Tela() {
        IntPtr h = CreateFileW("CONOUT$", 0xC0000000, 3, IntPtr.Zero, 3, 0, IntPtr.Zero);
        if (h == new IntPtr(-1)) throw new Win32Exception();
        try {
            CSBI i; if (!GetConsoleScreenBufferInfo(h, out i)) throw new Win32Exception();
            var res = new System.Text.StringBuilder();
            for (short y = i.janela.T; y <= i.janela.B; y++) {
                var sb = new System.Text.StringBuilder(i.tam.X + 1); uint lidos; COORD c; c.X = 0; c.Y = y;
                ReadConsoleOutputCharacterW(h, sb, (uint)i.tam.X, c, out lidos);
                res.AppendLine(sb.ToString().TrimEnd());
            }
            return res.ToString();
        } finally { CloseHandle(h); }
    }
    public static uint Digita(string texto) {
        IntPtr h = CreateFileW("CONIN$", 0xC0000000, 3, IntPtr.Zero, 3, 0, IntPtr.Zero);
        if (h == new IntPtr(-1)) throw new Win32Exception();
        try {
            var lista = new List<INPUT_RECORD>();
            foreach (char c in texto) {
                for (int baixo = 1; baixo >= 0; baixo--) {
                    var r = new INPUT_RECORD(); r.EventType = 1;
                    r.KeyEvent.bKeyDown = baixo; r.KeyEvent.wRepeatCount = 1; r.KeyEvent.UnicodeChar = c;
                    r.KeyEvent.wVirtualKeyCode = (ushort)(c == '\r' ? 0x0D : 0);
                    lista.Add(r);
                }
            }
            uint escritos;
            if (!WriteConsoleInputW(h, lista.ToArray(), (uint)lista.Count, out escritos)) throw new Win32Exception();
            return escritos;
        } finally { CloseHandle(h); }
    }
}
'@

# Em segundo plano, no mesmo processo (e portanto no mesmo console do claude): espera a tela do
# claude ficar de pe (o rodape "bypass permissions" aparece quando a caixa do prompt ja aceita texto),
# digita /color <cor> com Enter e, se houver, deixa o $Rascunho escrito no prompt SEM Enter.
# O Enter vai separado, porque texto e Enter na mesma rajada o claude le como colagem.
# (A transcricao nao serve de sinal: sem mensagem inicial ela so nasce na primeira mensagem.)
$MarcaDaTelaPronta = 'bypass permissions'
function Start-DigitacaoInicial([string]$Cor, [string]$Rascunho, [string]$Log, [int]$TimeoutS = 90) {
    if (-not ('DigitaNoConsole' -as [type])) { Add-Type -TypeDefinition $codigoDigita }
    $ps = [powershell]::Create()
    [void]$ps.AddScript({
        param($Cor, $Rascunho, $Log, $TimeoutS, $Marca)
        $fim = [DateTime]::Now.AddSeconds($TimeoutS)
        try {
            while (-not ([DigitaNoConsole]::Tela()).Contains($Marca) -and [DateTime]::Now -lt $fim) { Start-Sleep -Milliseconds 300 }
            if (-not ([DigitaNoConsole]::Tela()).Contains($Marca)) { throw "a tela do claude nao apareceu em $TimeoutS s" }
            Start-Sleep -Milliseconds 1500
            if ($Cor) {
                [void][DigitaNoConsole]::Digita("/color $Cor")
                Start-Sleep -Milliseconds 400
                [void][DigitaNoConsole]::Digita("`r")
                Start-Sleep -Milliseconds 1000
            }
            if ($Rascunho) { [void][DigitaNoConsole]::Digita($Rascunho) }
            Add-Content -LiteralPath $Log -Value ("{0:yyyy-MM-dd HH:mm:ss} ok cor=[{1}] rascunho=[{2}]" -f (Get-Date), $Cor, $Rascunho)
        } catch {
            Add-Content -LiteralPath $Log -Value ("{0:yyyy-MM-dd HH:mm:ss} ERRO cor=[{1}] rascunho=[{2}]: {3}" -f (Get-Date), $Cor, $Rascunho, $_.Exception.Message)
        }
    }).AddArgument($Cor).AddArgument($Rascunho).AddArgument($Log).AddArgument($TimeoutS).AddArgument($MarcaDaTelaPronta)
    [void]$ps.BeginInvoke()
    return $ps
}

# O powershell -File sai com 0 mesmo quando algo falha, e o Windows Terminal fecha a aba:
# todo erro mostra a mensagem e espera o Enter antes de sair.
function Stop-ComPausa([string]$Mensagem) {
    Write-Host ''
    Write-Host "  $Mensagem" -ForegroundColor Red
    Write-Host -NoNewline '  Enter para fechar: '
    [void][Console]::ReadLine()
    exit 1
}

if ($SoFuncoes) { return }

$r = Get-ProjetosClaude -Mapa $Mapa -DirSkills $DirSkills
$host.UI.RawUI.WindowTitle = 'Claude - escolher projeto'

# Vindo do painel: o projeto e o modo chegam por parametro e o menu nao aparece.
# O -Livre (botao "rc") nao escolhe projeto: abre na raiz, com nome "sce", sem cor e sem comando.
$doPainel = $Livre -or -not [string]::IsNullOrWhiteSpace($Projeto)
if ($Livre) {
    $escolha = [pscustomobject]@{ Nome = 'sce'; Pasta = $r.Raiz; Cor = $null }
} elseif ($doPainel) {
    $escolha = $r.Projetos | Where-Object { (Get-NomeNormalizado $_.Nome) -eq (Get-NomeNormalizado $Projeto) } | Select-Object -First 1
    if ($null -eq $escolha) { Stop-ComPausa "Projeto '$Projeto' nao esta no menu (skill do plugin inicio + pasta no mapa)." }
    $modo = if ($Pedido) { 2 } else { $Modo }
} else {

    Write-Host ''
    Write-Host '  Claude: escolha o projeto' -ForegroundColor Yellow
    Write-Host ''
    for ($i = 0; $i -lt $r.Projetos.Count; $i++) {
        Write-Host ('  {0}  {1}' -f ($i + 1), $r.Projetos[$i].Nome)
    }
    Write-Host '  0  sair'
    if ($r.SemPar.Count -gt 0) {
        Write-Host ''
        Write-Host ('  Fora do menu (skill sem pasta no mapa, ou pasta inexistente): ' + ($r.SemPar -join ', ')) -ForegroundColor Red
    }
    Write-Host ''
    Write-Host ('  Direto, em qualquer projeto: numero.1 abre em /inicio, numero.2 em /trabalho (ex.: 1.1, 4.2, {0}.1)' -f $r.Projetos.Count) -ForegroundColor DarkGray
    Write-Host ''

    $e = $null
    while ($null -eq $e) {
        $e = Get-Escolha -Texto (Read-Linha 'Numero: ') -Total $r.Projetos.Count
        if ($null -eq $e) { Write-Host ('  Opcao invalida: digite de 0 a {0}, ou o numero do projeto seguido de .1 ou .2 (ex.: 4.1).' -f $r.Projetos.Count) -ForegroundColor Red }
    }
    if ($e.Projeto -eq 0) { exit 0 }
    $escolha = $r.Projetos[$e.Projeto - 1]
    $modo = $e.Modo
}

if ($modo -eq 0 -and -not $Livre) {
    Write-Host ''
    Write-Host ('  {0}' -f $escolha.Nome) -ForegroundColor Yellow
    Write-Host '  1  /inicio'
    Write-Host '  2  /trabalho'
    Write-Host ''
    while ($modo -notin 1, 2) {
        $t = (Read-Linha 'Numero: ').Trim()
        if ($t -in '1', '2') { $modo = [int]$t }
        else { Write-Host '  Opcao invalida: digite 1 ou 2.' -ForegroundColor Red }
    }
}

# No /trabalho vindo do painel nada e enviado: o claude abre vazio e o "/trabalho:<Projeto> " fica
# escrito no prompt, para a tarefa ser digitada ali. Pelo menu, a tarefa e perguntada aqui.
$tarefa = ''
$rascunho = ''
if ($Livre) {
    $comando = ''
} elseif ($doPainel -and $Pedido) {
    if (-not (Test-Path -LiteralPath $Pedido -PathType Leaf)) { Stop-ComPausa "O arquivo do pedido nao existe: $Pedido" }
    $comando = Get-ComandoDePedido -Nome $escolha.Nome -Arquivo ([IO.Path]::GetFullPath($Pedido))
} elseif ($modo -eq 2 -and $doPainel) {
    $comando = ''
    $rascunho = "/trabalho:$($escolha.Nome) "
} else {
    if ($modo -eq 2) {
        $tarefa = Read-Tarefa 'Tarefa (pode colar texto com varias linhas): '
        $nLinhas = @($tarefa -split "`n").Count
        if ($nLinhas -gt 1) { Write-Host ('  Tarefa recebida com {0} linhas.' -f $nLinhas) -ForegroundColor DarkGray }
    }
    $comando = Get-ComandoInicial -Nome $escolha.Nome -Modo $modo -Tarefa $tarefa
}
$cor = $escolha.Cor

if ($Simular) {
    Write-Output "PASTA=$($escolha.Pasta)"
    Write-Output "NOME=$($escolha.Nome)"
    Write-Output "COR=$cor"
    Write-Output "RASCUNHO=$rascunho"
    Write-Output "COMANDO=$comando"
    Write-Output "ARGUMENTO=$(Get-ArgumentoNativo $comando)"
    exit 0
}

if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Stop-ComPausa 'claude nao encontrado no PATH (rode "claude doctor" num terminal para ver a instalacao).'
}
try { Set-Location -LiteralPath $escolha.Pasta -ErrorAction Stop }
catch { Stop-ComPausa "Nao consegui entrar na pasta $($escolha.Pasta): $($_.Exception.Message)" }

$host.UI.RawUI.WindowTitle = "Claude - $($escolha.Nome)"
Clear-Host
# Cor e rascunho sao acessorios: se o digitador falhar, o claude abre do mesmo jeito e o motivo fica no log.
if ($cor -or $rascunho) {
    $logCor = Join-Path $env:TEMP 'abrir_claude_cor.log'
    try { $null = Start-DigitacaoInicial -Cor $cor -Rascunho $rascunho -Log $logCor }
    catch { Add-Content -LiteralPath $logCor -Value ("{0:yyyy-MM-dd HH:mm:ss} ERRO ao preparar a digitacao: {1}" -f (Get-Date), $_.Exception.Message) }
}
$argumentos = @('--dangerously-skip-permissions', '--name', $escolha.Nome)
if ($comando) { $argumentos += Get-ArgumentoNativo $comando }
& claude @argumentos
if ($LASTEXITCODE -ne 0) { Stop-ComPausa "claude terminou com codigo $LASTEXITCODE." }
