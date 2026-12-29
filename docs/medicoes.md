# Medições

Medido em 28/12/2026 num Windows 11 com Intel Core 7 150U, 32 GB de memória e placa Intel. Blooder 0.1.0 com Blood 0.0.26 e motor 29.10.2, contra Docker Desktop 4.94.0.

## Resumo

| Medida | Meta | Resultado |
|---|---|---|
| Abrir até a lista aparecer, 1 container | 500 ms | **160 ms** |
| Abrir até a lista aparecer, 90 containers | 500 ms | **469 ms**, pior caso 846 ms |
| Memória do app, 90 containers | 100 MB | **96 MB** |
| Processador com a janela parada | perto de 0% | **0,23% de um núcleo** |
| Log com 12 mil linhas por segundo | fluido, memória estável | **resposta em até 1,3 ms, 99 MB** |
| Do instalador até o motor ligado, na primeira vez | sem meta | **17,5 s**, com internet rápida |
| Ligar o motor | menor que o Docker Desktop | **2,1 a 2,6 s**; o Docker Desktop não foi medido |
| Pasta compartilhada | igual ao Docker Desktop | **empate** |

Abrir é a mediana de 10 vezes, com o motor ligado. O relógio para quando o texto da lista está desenhado na janela.

## Memória parada

| | Blooder | Docker Desktop |
|---|---|---|
| Programas no Windows | 103 MB | 841 MB |
| Motor dentro do Linux | 69 MB | não medido |

O Docker Desktop estava com containers do usuário rodando, então a comparação não é perfeita.

## Pasta compartilhada

Mediana de 3 rodadas alternadas, numa pasta do Windows vista por um container.

| Trabalho | Blooder | Docker Desktop |
|---|---|---|
| Escrever 256 MB | 2.090 ms | 2.450 ms |
| Ler 256 MB | 1.410 ms | 1.180 ms |
| Criar 2.000 arquivos | 7.180 ms | 5.950 ms |
| Listar 2.000 arquivos | 2.090 ms | 1.390 ms |
| Ler 2.000 arquivos | 4.780 ms | 4.440 ms |

Os dois usam o mesmo caminho do WSL (`9p`). As rodadas do mesmo motor variaram até 65%, mais que a diferença entre eles. Projetos com muitos arquivos ficam mais rápidos num volume do Docker.

## Vazamento de memória

Uma hora trocando de tela a cada 5 segundos, com uns 640 containers criados e apagados no caminho:

| | Começo | Fim | Maior valor |
|---|---|---|---|
| Memória | 94,1 MB | 95,6 MB | 95,6 MB |
| Handles do Windows | 301 | 327 | 329 |

O processador somou 10,5 segundos em 60 minutos. O teste de 24 horas ainda não foi feito.

## Como repetir

Com o motor ligado, uma medição por vez:

```powershell
tools\medir\abrir.ps1 CAMINHO\Blooder.exe
tools\medir\logs.ps1 CAMINHO\Blooder.exe
tools\medir\pasta.ps1 CAMINHO\PASTA_VAZIA
tools\medir\vazamento.ps1 CAMINHO\Blooder.exe -horas 24
```
