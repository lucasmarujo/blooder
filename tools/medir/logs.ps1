param([Parameter(Mandatory)][string]$app, [int]$segundos = 60)
. "$PSScriptRoot\janela.ps1"
docker rm -f blooder-chuva 2>$null | Out-Null
docker run -d --init --name blooder-chuva --log-opt max-size=20m alpine:3 sh -c 'while :; do yes linha-de-um-log-bem-comum-com-um-texto-medio-para-encher | head -n 1000; usleep 80000; done' | Out-Null
$a = Abrir-App $app
Start-Sleep 3
[Janela]::Clicar($a.Janela, 400, 94); Start-Sleep -Milliseconds 300
foreach ($c in 'blooder-chuva'.ToCharArray()) { $null = [Janela]::Digitar($a.Janela, $c) }
Start-Sleep 1
[Janela]::Clicar($a.Janela, 400, 243); Start-Sleep 1
[Janela]::Clicar($a.Janela, 908, 144); Start-Sleep 3
$antes = $a.Processo.TotalProcessorTime.TotalMilliseconds; $respostas = @(); $memorias = @()
$fim = (Get-Date).AddSeconds($segundos)
while ((Get-Date) -lt $fim) {
    $respostas += [Janela]::Resposta($a.Janela); $a.Processo.Refresh(); $memorias += [math]::Round($a.Processo.PrivateMemorySize64 / 1MB, 1)
    Start-Sleep -Milliseconds 100
}
$foto = [Janela]::Foto($a.Janela); $foto.Save("$env:TEMP\blooder-logs.png"); $foto.Dispose()
$o = @($respostas | Sort-Object)
"janela responde em: mediana $([math]::Round((Mediana $respostas), 1)) ms, 99% ate $([math]::Round($o[[int]($o.Count * 0.99) - 1], 1)) ms, pior $([math]::Round($o[-1], 1)) ms"
"memoria: comeco $($memorias[0]) MB, fim $($memorias[-1]) MB, maior $(($memorias | Measure-Object -Maximum).Maximum) MB"
"processador: $([math]::Round(($a.Processo.TotalProcessorTime.TotalMilliseconds - $antes) / $segundos / 10, 1))% de um nucleo"
$inicio = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() - 10
$linhas = (docker logs --since $inicio --until ($inicio + 5) blooder-chuva | Measure-Object -Line).Lines
"chuva: $([math]::Round($linhas / 5)) linhas por segundo"
Fechar-App $a.Processo
docker rm -f blooder-chuva | Out-Null
