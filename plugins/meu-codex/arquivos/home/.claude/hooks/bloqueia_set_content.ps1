# Hook PreToolUse: recusa "Get-Content ... | ... Set-Content" em arquivo-fonte.
#
# Por que existe: no PowerShell 5.1 esse par le UTF-8 como ANSI e regrava com CRLF.
# Uma mudanca de 7 linhas virou 166 no diff, com todo acento e toda caixa de
# comentario corrompidos, SEM ERRO NENHUM. Reincidiu em 17/09/2026 gravando BOM.
# O conserto e' sempre o mesmo: usar a ferramenta Edit ou Write, que sao
# deterministicas. Decisao dele em 19/09/2026, a partir do relatorio de uso.
#
# Contrato do hook (documentacao oficial): entrada em JSON pelo stdin, com
# tool_input.command; para bloquear, imprimir hookSpecificOutput com
# permissionDecision "deny" e sair com codigo 0.
#
# Fail-open de proposito: qualquer erro aqui deixa o comando passar. Um hook
# quebrado nao pode travar o ambiente inteiro.

try {
    $bruto = [System.Console]::In.ReadToEnd()
    if ([string]::IsNullOrWhiteSpace($bruto)) { exit 0 }

    $entrada = $bruto | ConvertFrom-Json
    $comando = $entrada.tool_input.command
    if ([string]::IsNullOrWhiteSpace($comando)) { exit 0 }

    # Get-Content (ou o alias gc) canalizado para Set-Content (ou sc).
    #
    # Duas exigencias para nao dar falso positivo:
    #  - o cmdlet de leitura precisa INICIAR um comando (inicio da linha, ou apos
    #    ; | ( & { = ). Sem isso, "git gc" casaria.
    #  - Set-Content/sc precisa vir LOGO APOS um pipe. Sem isso, um
    #    "Get-Content a | ForEach-Object { $_ -replace 'sc','x' }" casaria pela
    #    string 'sc' dentro do bloco.
    # Os aliases cat/type ficaram de fora de proposito: sao palavras comuns em
    # codigo (print(type(x))) e o ganho nao paga o falso positivo.
    $padrao = '(?i)(?:^|[;|(&{=]\s*)(Get-Content|gc)\b.*\|\s*(Set-Content|sc)\b'

    if ($comando -match $padrao) {
        $motivo = 'BLOQUEADO: nao use Get-Content | Set-Content em arquivo-fonte. ' +
                  'No PS 5.1 isso le UTF-8 como ANSI, regrava com CRLF e corrompe acento ' +
                  'e BOM em silencio (ja custou 2 retrabalhos). Use a ferramenta Edit para ' +
                  'mudanca pontual ou Write para reescrever o arquivo inteiro. ' +
                  'Se for mesmo um arquivo de dado descartavel e nao um fonte, faca a ' +
                  'transformacao em Python (pandas/pathlib) ou avise o usuario.'

        $resposta = @{
            hookSpecificOutput = @{
                hookEventName            = 'PreToolUse'
                permissionDecision       = 'deny'
                permissionDecisionReason = $motivo
            }
        }
        Write-Output ($resposta | ConvertTo-Json -Compress -Depth 4)
        exit 0
    }

    exit 0
}
catch {
    exit 0
}
