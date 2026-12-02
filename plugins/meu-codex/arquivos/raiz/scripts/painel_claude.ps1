# Painel do Claude: uma janela com dois botoes por projeto (/inicio e /trabalho). Cada clique abre
# uma aba nova do Windows Terminal rodando o abrir_claude.ps1 com -Projeto e -Modo, sem o menu.
# No fim, o botao "rc" abre uma sessao livre na raiz (nome "sce", sem cor, sem skill).
# O painel fica aberto para a proxima sessao. E o jeito padrao de abrir o Claude (decisao dele, 21/10/2026).
# Projeto novo aparece sozinho: ao ganhar foco, a janela rele o mapa e as skills e troca as linhas se a
# lista mudou (a skill workspace:projeto-novo grava o projeto novo nesses dois lugares).
#
# Chamado pelo atalho "Claude - painel" da Area de Trabalho e da pasta Inicializar do Windows
# (shell:startup), que o abre a cada login:
#   powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File scripts\painel_claude.ps1
#
# A lista de projetos, a ordem e as cores vem do abrir_claude.ps1 (Get-ProjetosClaude), que le do mapa.
# ASCII puro de proposito: o PowerShell 5.1 le .ps1 sem BOM como ANSI e estraga acento.
#
#   -SoFuncoes so carrega as funcoes (dot-source do teste)
#   -Prova     monta a janela, imprime BOTOES=<n> e sai sem mostrar (teste)
#   -Mapa / -DirSkills  de onde vem a lista (padrao: os da loja ~/minhas-skills; so os testes trocam)
param(
    [switch]$SoFuncoes,
    [switch]$Prova,
    [string]$Mapa = (Join-Path $env:USERPROFILE 'minhas-skills\plugins\workspace\skills\encerrar\mapa_dos_projetos.json'),
    [string]$DirSkills = (Join-Path $env:USERPROFILE 'minhas-skills\plugins\inicio\skills')
)

# O dot-source abaixo traz as variaveis do abrir_claude.ps1 para este escopo, inclusive os parametros
# dele ($SoFuncoes, $Mapa e $DirSkills, com os valores dele): sem guardar os daqui antes, o painel
# sairia calado sem abrir a janela ou leria a lista errada.
$soFuncoesDoPainel = [bool]$SoFuncoes
$provaDoPainel = [bool]$Prova
$mapaDoPainel = $Mapa
$skillsDoPainel = $DirSkills
$abrir = Join-Path $PSScriptRoot 'abrir_claude.ps1'
. $abrir -SoFuncoes

# Linha de comando do wt.exe: aba nova na janela do Terminal mais recente (-w 0), na pasta do projeto.
function Get-ArgumentosDoTerminal([string]$Nome, [string]$Pasta, [int]$Modo) {
    return ('-w 0 new-tab --title "Claude - {0}" -d "{1}" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "{2}" -Projeto {0} -Modo {3}' -f $Nome, $Pasta, $abrir, $Modo)
}

# Botao "rc" (pedido dele, 21/10/2026): sessao livre na raiz, nome "sce", sem cor e sem skill.
function Get-ArgumentosDoTerminalLivre([string]$Raiz) {
    return ('-w 0 new-tab --title "Claude - sce" -d "{0}" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "{1}" -Livre' -f $Raiz, $abrir)
}

function Open-SessaoLivre([string]$Raiz) {
    $wt = Get-Command wt.exe -ErrorAction SilentlyContinue
    if ($wt) {
        Start-Process -FilePath $wt.Source -ArgumentList (Get-ArgumentosDoTerminalLivre $Raiz)
    } else {
        Start-Process -FilePath powershell.exe -WorkingDirectory $Raiz -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$abrir`"", '-Livre')
    }
}

# Tons de tela para as cores do /color (so a amostra ao lado do nome; a cor da sessao e a do claude).
$TomDaCor = @{
    'red' = 'Firebrick'; 'blue' = 'RoyalBlue'; 'green' = 'ForestGreen'; 'yellow' = 'Goldenrod'
    'purple' = 'MediumPurple'; 'orange' = 'DarkOrange'; 'pink' = 'HotPink'; 'cyan' = 'DarkCyan'
}

function Open-Sessao([string]$Nome, [string]$Pasta, [int]$Modo) {
    $wt = Get-Command wt.exe -ErrorAction SilentlyContinue
    if ($wt) {
        Start-Process -FilePath $wt.Source -ArgumentList (Get-ArgumentosDoTerminal $Nome $Pasta $Modo)
    } else {
        Start-Process -FilePath powershell.exe -WorkingDirectory $Pasta -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$abrir`"", '-Projeto', $Nome, '-Modo', $Modo)
    }
}

# Resumo da lista (nome, cor e pasta de cada projeto): mudou o resumo, mudou a lista.
function Get-AssinaturaDaLista($Lista) {
    return (@($Lista | ForEach-Object { '{0}|{1}|{2}' -f $_.Nome, $_.Cor, $_.Pasta }) -join ';')
}

# Troca as linhas do painel pela lista dada (nunca soma as novas as antigas) e reposiciona o rodape.
# Tudo o que e linha tem Name 'linha*'; a caixa "Sempre na frente" (Name 'fixo') nasce uma vez so.
function Update-LinhasDoPainel {
    param($Form, $Lista, $SemPar, [string]$Raiz)
    $Lista = @($Lista)
    $SemPar = @($SemPar)
    $Form.SuspendLayout()
    foreach ($c in @($Form.Controls | Where-Object { $_.Name -like 'linha*' })) {
        $Form.Controls.Remove($c)
        $c.Dispose()
    }
    $altura = 38
    $topo = 12
    for ($i = 0; $i -lt $Lista.Count; $i++) {
        $p = $Lista[$i]
        $y = $topo + $i * $altura

        $amostra = New-Object System.Windows.Forms.Panel
        $amostra.Name = 'linha_amostra'
        $amostra.SetBounds(14, $y + 6, 14, 18)
        $tom = if ($p.Cor) { $TomDaCor[$p.Cor] } else { $null }
        $amostra.BackColor = if ($tom) { [System.Drawing.Color]::FromName($tom) } else { [System.Drawing.Color]::LightGray }
        $Form.Controls.Add($amostra)

        $rotulo = New-Object System.Windows.Forms.Label
        $rotulo.Name = 'linha_nome'
        $rotulo.Text = $p.Nome
        $rotulo.SetBounds(36, $y + 5, 150, 22)
        $Form.Controls.Add($rotulo)

        foreach ($m in @(@(1, '/inicio', 190), @(2, '/trabalho', 290))) {
            $b = New-Object System.Windows.Forms.Button
            $b.Name = 'linha_botao'
            $b.Text = $m[1]
            $b.SetBounds($m[2], $y, 92, 30)
            $b.Tag = @{ Nome = $p.Nome; Pasta = $p.Pasta; Modo = $m[0] }
            $b.Add_Click({ param($s, $e) Open-Sessao $s.Tag.Nome $s.Tag.Pasta $s.Tag.Modo })
            $Form.Controls.Add($b)
        }
    }

    $y = $topo + $Lista.Count * $altura + 4
    if ($SemPar.Count -gt 0) {
        $aviso = New-Object System.Windows.Forms.Label
        $aviso.Name = 'linha_aviso'
        $aviso.Text = 'Fora do painel (sem pasta no mapa): ' + ($SemPar -join ', ')
        $aviso.ForeColor = [System.Drawing.Color]::Firebrick
        $aviso.SetBounds(14, $y, 370, 22)
        $Form.Controls.Add($aviso)
        $y += 26
    }
    if ($Raiz) {
        $rotuloRc = New-Object System.Windows.Forms.Label
        $rotuloRc.Name = 'linha_rc_nome'
        $rotuloRc.Text = 'sessao livre (raiz)'
        $rotuloRc.SetBounds(36, $y + 5, 150, 22)
        $Form.Controls.Add($rotuloRc)
        $rc = New-Object System.Windows.Forms.Button
        $rc.Name = 'linha_rc'
        $rc.Text = 'rc'
        $rc.SetBounds(190, $y, 192, 30)
        $rc.Tag = $Raiz
        $rc.Add_Click({ param($s, $e) Open-SessaoLivre $s.Tag })
        $Form.Controls.Add($rc)
        $y += 38
    }
    $fixo = $Form.Controls['fixo']
    if ($null -eq $fixo) {
        $fixo = New-Object System.Windows.Forms.CheckBox
        $fixo.Name = 'fixo'
        $fixo.Text = 'Sempre na frente'
        $fixo.Add_CheckedChanged({ param($s, $e) $s.FindForm().TopMost = $s.Checked })
        $Form.Controls.Add($fixo)
    }
    $fixo.SetBounds(14, $y, 200, 24)
    $Form.ClientSize = New-Object System.Drawing.Size(396, ($y + 34))
    $Form.ResumeLayout()
}

if ($soFuncoesDoPainel) { return }

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$r = Get-ProjetosClaude -Mapa $mapaDoPainel -DirSkills $skillsDoPainel

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Claude'
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox = $false
$form.StartPosition = 'CenterScreen'
$form.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$form.BackColor = [System.Drawing.Color]::White
Update-LinhasDoPainel -Form $form -Lista $r.Projetos -SemPar $r.SemPar -Raiz $r.Raiz
$assinatura = (Get-AssinaturaDaLista $r.Projetos) + '||' + ($r.SemPar -join ',')

if ($provaDoPainel) {
    Write-Output ('BOTOES=' + @($form.Controls | Where-Object { $_ -is [System.Windows.Forms.Button] }).Count)
    exit 0
}

# Ao ganhar foco, rele a lista: projeto novo (ou mudanca de cor/ordem) aparece sem fechar o painel.
# Erro na leitura nunca derruba a janela (fica a lista que ja estava na tela), mas fica no log.
$logDoPainel = Join-Path $env:TEMP 'painel_claude.log'
$form.Add_Activated({
    try {
        $nova = Get-ProjetosClaude -Mapa $mapaDoPainel -DirSkills $skillsDoPainel
        $sig = (Get-AssinaturaDaLista $nova.Projetos) + '||' + ($nova.SemPar -join ',')
        if ($sig -ne $script:assinatura) {
            Update-LinhasDoPainel -Form $form -Lista $nova.Projetos -SemPar $nova.SemPar -Raiz $nova.Raiz
            $script:assinatura = $sig
        }
    } catch {
        Add-Content -LiteralPath $logDoPainel -Value ("{0:yyyy-MM-dd HH:mm:ss} ERRO ao reler a lista: {1}" -f (Get-Date), $_.Exception.Message)
    }
})
[void]$form.ShowDialog()
