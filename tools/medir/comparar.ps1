param(
    [Parameter(Mandatory)][ValidateSet('blooder', 'docker')][string]$qual,
    [Parameter(Mandatory)][int]$rodada,
    [Parameter(Mandatory)][string]$saida,
    [int[]]$amostras = @(45, 90),
    [string]$pastaBlooder = "$env:LOCALAPPDATA\Programs\Blooder",
    [string]$pastaDocker = "$env:ProgramFiles\Docker\Docker"
)
. "$PSScriptRoot\janela.ps1"
$cli = "$pastaBlooder\bin\blooder.exe"
$exe = @{ blooder = "$pastaBlooder\Blooder.exe"; docker = "$pastaDocker\Docker Desktop.exe" }[$qual]
$contexto = @{ blooder = 'blooder'; docker = 'desktop-linux' }[$qual]
$distro = @{ blooder = 'blooder'; docker = 'docker-desktop' }[$qual]
$tubo = @{ blooder = 'blooder_engine'; docker = 'dockerDesktopLinuxEngine' }[$qual]
$nome = "$qual-$rodada"
$frente = Add-Type -Name Frente -Namespace Medir -PassThru -MemberDefinition '[DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f);
[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);'
Add-Type -AssemblyName System.Windows.Forms
$beirada = [Windows.Forms.Screen]::PrimaryScreen.Bounds.Width - 40
$semTamanhoNemFoco = 0x11
$naFrente = [IntPtr](-1); $normal = [IntPtr](-2)
$quadros = New-Item -ItemType Directory -Force "$saida\$nome"

function Raizes([string]$de) {
    Get-CimInstance Win32_Process | Where-Object {
        if ($de -eq 'blooder') { $_.ExecutablePath -like "$pastaBlooder\*" }
        else { $_.Name -eq 'Docker Desktop.exe' -or $_.Name -like 'com.docker.*' }
    }
}

function Familia([string]$de) {
    $todos = @(Get-CimInstance Win32_Process)
    $dentro = @{}
    foreach ($r in Raizes $de) { $dentro[[int]$r.ProcessId] = $r }
    do {
        $novos = @($todos | Where-Object {
            !$dentro.ContainsKey([int]$_.ProcessId) -and $dentro.ContainsKey([int]$_.ParentProcessId) -and
            $_.CreationDate -ge $dentro[[int]$_.ParentProcessId].CreationDate
        })
        foreach ($n in $novos) { $dentro[[int]$n.ProcessId] = $n }
    } while ($novos.Count)
    $dentro.Values
}

function Desligar-Tudo {
    Get-Process Blooder -ErrorAction SilentlyContinue | Where-Object MainWindowHandle -ne 0 | ForEach-Object { $null = $_.CloseMainWindow() }
    Start-Sleep 2
    $null = & $cli stop
    if (Raizes 'docker') { $null = docker desktop stop }
    $limite = (Get-Date).AddSeconds(60)
    while ((@(Raizes 'docker').Count + @(Raizes 'blooder').Count) -gt 0 -and (Get-Date) -lt $limite) { Start-Sleep 1 }
    if ((@(Raizes 'docker').Count + @(Raizes 'blooder').Count) -gt 0) { throw 'sobrou processo aberto' }
    wsl --shutdown
    while ((Get-Process vmmemWSL -ErrorAction SilentlyContinue) -and (Get-Date) -lt $limite) { Start-Sleep 1 }
    if (Get-Process vmmemWSL -ErrorAction SilentlyContinue) { throw 'o WSL nao desligou' }
    Start-Sleep 8
}

function Vigiar-Motor($relogio) {
    $ps = [PowerShell]::Create()
    $null = $ps.AddScript({
        param($tubo, $relogio)
        while ($relogio.Elapsed.TotalSeconds -lt 60) {
            try {
                $c = New-Object IO.Pipes.NamedPipeClientStream '.', $tubo, ([IO.Pipes.PipeDirection]::InOut)
                $c.Connect(100)
                $b = [Text.Encoding]::ASCII.GetBytes("GET /containers/json HTTP/1.1`r`nHost: docker`r`nConnection: close`r`n`r`n")
                $c.Write($b, 0, $b.Length)
                $linha = (New-Object IO.StreamReader $c).ReadLineAsync()
                if ($linha.Wait(1000) -and $linha.Result -like '* 200 *') { return $relogio.ElapsedMilliseconds }
            } catch { } finally { if ($c) { $c.Dispose() } }
            Start-Sleep -Milliseconds 100
        }
    }).AddArgument($tubo).AddArgument($relogio)
    [pscustomobject]@{ ps = $ps; fim = $ps.BeginInvoke() }
}

function Amostra([int]$segundo) {
    $familia = @(Familia $qual)
    $perf = @{}
    foreach ($p in Get-CimInstance Win32_PerfRawData_PerfProc_Process) { $perf[[int]$p.IDProcess] = $p }
    $linhas = foreach ($p in $familia) {
        $c = $perf[[int]$p.ProcessId]
        if ($c) { [pscustomobject]@{ nome = $p.Name; pid = $p.ProcessId; privada_mb = [math]::Round($c.PrivateBytes / 1MB, 1); ws_privado_mb = [math]::Round($c.WorkingSetPrivate / 1MB, 1); ws_total_mb = [math]::Round($c.WorkingSet / 1MB, 1) } }
    }
    $vm = $perf.Values | Where-Object Name -eq 'vmmemWSL'
    $mem = @{}
    if ($vm) { wsl -d $distro --exec cat /proc/meminfo | ForEach-Object { if ($_ -match '^(\w+):\s+(\d+)') { $mem[$matches[1]] = [int64]$matches[2] } } }
    [pscustomobject]@{
        segundo = $segundo
        minimizada = $frente::IsIconic($janela)
        privada_mb = [math]::Round(($linhas | Measure-Object privada_mb -Sum).Sum, 1)
        ws_privado_mb = [math]::Round(($linhas | Measure-Object ws_privado_mb -Sum).Sum, 1)
        ws_total_mb = [math]::Round(($linhas | Measure-Object ws_total_mb -Sum).Sum, 1)
        processos = @($linhas).Count
        vm_windows_mb = if ($vm) { [math]::Round($vm.WorkingSetPrivate / 1MB, 1) } else { 0 }
        vm_linux_usada_mb = if ($mem.MemTotal) { [math]::Round(($mem.MemTotal - $mem.MemAvailable) / 1024, 1) } else { 0 }
        detalhe = @($linhas | Sort-Object privada_mb -Descending)
    }
}

Desligar-Tudo
$relogio = [Diagnostics.Stopwatch]::StartNew()
$null = Start-Process $exe -PassThru
$motor = Vigiar-Motor $relogio
$nomeJanela = @{ blooder = 'Blooder'; docker = 'Docker Desktop' }[$qual]
$janela = [IntPtr]::Zero; $janelaMs = $null; $fotos = @()
while ($relogio.Elapsed.TotalSeconds -lt 40) {
    if ($janela -eq [IntPtr]::Zero) {
        $dono = Get-Process $nomeJanela -ErrorAction SilentlyContinue | Where-Object MainWindowHandle -ne 0 | Select-Object -First 1
        if ($dono) {
            $janela = $dono.MainWindowHandle
            $janelaMs = $relogio.ElapsedMilliseconds
            $null = $frente::SetWindowPos($janela, $naFrente, $beirada, 100, 0, 0, $semTamanhoNemFoco)
        }
    }
    if ($janela -ne [IntPtr]::Zero) {
        $ms = $relogio.ElapsedMilliseconds
        $foto = [Janela]::Foto($janela)
        if ($foto) {
            $fotos += [pscustomobject]@{ ms = $ms; imagem = New-Object Drawing.Bitmap $foto, ([int]($foto.Width / 2)), ([int]($foto.Height / 2)) }
            $foto.Dispose()
        }
    }
    Start-Sleep -Milliseconds 150
}
foreach ($f in $fotos) { $f.imagem.Save("$quadros\$('{0:D6}' -f [int]$f.ms).png"); $f.imagem.Dispose() }
$medidas = foreach ($s in $amostras) {
    while ($relogio.Elapsed.TotalSeconds -lt $s) { Start-Sleep -Milliseconds 100 }
    Amostra $s
}
$null = $frente::SetWindowPos($janela, $normal, 100, 100, 0, 0, $semTamanhoNemFoco)
$motorMs = if ($motor.fim.IsCompleted) { @($motor.ps.EndInvoke($motor.fim))[0] }
$rodando = @(docker --context $contexto ps -q).Count
$parados = @(docker --context $contexto ps -aq).Count - $rodando
[pscustomobject]@{ app = $qual; rodada = $rodada; inicio = (Get-Date).AddMilliseconds(-$relogio.ElapsedMilliseconds).ToString('s'); janela_ms = $janelaMs; motor_ms = $motorMs; rodando = $rodando; parados = $parados; medidas = @($medidas) } |
    ConvertTo-Json -Depth 6 | Out-File "$saida\$nome.json" -Encoding utf8
"$nome janela=$janelaMs ms motor=$motorMs ms rodando=$rodando parados=$parados"
$medidas | Format-Table segundo, minimizada, privada_mb, ws_privado_mb, ws_total_mb, processos, vm_windows_mb, vm_linux_usada_mb -AutoSize
