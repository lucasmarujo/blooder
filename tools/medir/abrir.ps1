param([Parameter(Mandatory)][string]$app, [int]$vezes = 10, [int]$parado = 20)
. "$PSScriptRoot\janela.ps1"
$criada = @(); $lista = @()
for ($i = 0; $i -lt $vezes; $i++) {
    $a = Abrir-App $app
    while (![Janela]::TemTexto($a.Janela, 246, 224, 150, 24) -and $a.Relogio.ElapsedMilliseconds -lt 10000) { }
    $criada += $a.Criada; $lista += $a.Relogio.ElapsedMilliseconds
    if ($i -lt $vezes - 1) { Fechar-App $a.Processo; Start-Sleep -Milliseconds 700 }
}
"janela criada: mediana $(Mediana $criada) ms, de $(($criada | Measure-Object -Minimum).Minimum) a $(($criada | Measure-Object -Maximum).Maximum)"
"lista na tela: mediana $(Mediana $lista) ms, de $(($lista | Measure-Object -Minimum).Minimum) a $(($lista | Measure-Object -Maximum).Maximum)"
Start-Sleep 5; $a.Processo.Refresh(); $antes = $a.Processo.TotalProcessorTime.TotalMilliseconds
Start-Sleep $parado; $a.Processo.Refresh()
"memoria: $([math]::Round($a.Processo.PrivateMemorySize64 / 1MB, 1)) MB"
"processador parado: $([math]::Round(($a.Processo.TotalProcessorTime.TotalMilliseconds - $antes) / $parado / 10, 2))% de um nucleo"
Fechar-App $a.Processo
