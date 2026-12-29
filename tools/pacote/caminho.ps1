param([string]$acao, [string]$bin, [string]$cli, [string]$onde = 'Environment')
$chave = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($onde)
$atual = [string]$chave.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
$tipo = if ($atual) { $chave.GetValueKind('Path') } else { [Microsoft.Win32.RegistryValueKind]::ExpandString }
$partes = @($atual -split ';' | Where-Object { $_ -ne $bin -and $_ -ne $cli })
if ($acao -eq 'por') { $partes = @($partes | Where-Object { $_ }) + $bin + $cli }
$novo = $partes -join ';'
if ($novo -ne $atual) {
    $chave.SetValue('Path', $novo, $tipo)
    [Environment]::SetEnvironmentVariable('BLOODER_AVISO', $null, 'User')
}
$chave.Close()
