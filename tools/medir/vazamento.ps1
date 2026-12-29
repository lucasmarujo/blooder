param([Parameter(Mandatory)][string]$app, [double]$horas = 24, [string]$saida = "$env:TEMP\blooder-vazamento.csv")
. "$PSScriptRoot\janela.ps1"
$a = Abrir-App $app
[Janela]::Esconder($a.Janela)
$telas = 84, 122, 160, 198, 236, 664
'minuto,memoria_mb,handles,threads,cpu_s' | Set-Content $saida
$fim = (Get-Date).AddHours($horas); $inicio = Get-Date; $volta = 0
while ((Get-Date) -lt $fim -and !$a.Processo.HasExited) {
    [Janela]::Clicar($a.Janela, 100, $telas[$volta % $telas.Count])
    docker run --rm --name blooder-vai-e-vem alpine:3 true 2>$null | Out-Null
    $volta++
    if ($volta % 10 -eq 0) {
        $a.Processo.Refresh()
        "$([math]::Round(((Get-Date) - $inicio).TotalMinutes, 1)),$([math]::Round($a.Processo.PrivateMemorySize64 / 1MB, 1)),$($a.Processo.HandleCount),$($a.Processo.Threads.Count),$([math]::Round($a.Processo.TotalProcessorTime.TotalSeconds, 1))" | Add-Content $saida
    }
    Start-Sleep 5
}
if ($a.Processo.HasExited) { "o app fechou sozinho, codigo $($a.Processo.ExitCode)" } else { Fechar-App $a.Processo }
Get-Content $saida | Select-Object -First 3
Get-Content $saida | Select-Object -Last 3
