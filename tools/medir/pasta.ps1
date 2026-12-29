param([Parameter(Mandatory)][string]$pasta, [int]$mb = 256, [int]$arquivos = 2000)
$null = New-Item -ItemType Directory -Force $pasta
docker run --rm -v "${pasta}:/p" -v "$PSScriptRoot\pasta.sh:/medir.sh:ro" alpine:3 sh /medir.sh $mb $arquivos
