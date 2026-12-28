# Resultados da fase 0

Medido em 28/12/2026 num Windows 11 com Intel Core 7 150U, 32 GB de memória, Blood 0.0.26, Clang 23.1.7 e Docker Desktop 4.94.0 (motor 29.8.2).

## Resumo

O caminho escolhido funciona no Windows: janela nativa, conversa com o Docker por named pipe, fluxo de eventos e terminal interativo, sem arquivo C no Blooder. No Linux, o cliente funciona por socket Unix. O macOS ainda não foi testado.

## Provas

| Prova | Resultado |
|---|---|
| Janela com 1.000 linhas no Windows | Passou. Executável de cerca de 1,3 MB |
| `/_ping` por named pipe | Passou. 6 a 12 ms em 5 chamadas, com uma conexão nova em cada |
| `/events` em fluxo, com cancelamento | Passou |
| 500 conexões a `/events` abertas e canceladas | Sem vazamento: handles de 54 para 52, memória parada em 2.224 KB |
| `exec` interativo | Passou. Status 101, comando enviado e resposta lida |
| `/_ping` por socket Unix no Linux | Passou num container Debian 13, contra o motor do Docker Desktop |
| Janela no Linux | Não testada |
| Tudo no macOS | Não testado. Precisa de um Mac |

## Janela no Windows

Mediana de 3 execuções. "Abrir" vai do início do processo até a janela existir, não até o primeiro desenho.

| Linhas | Memória privada | Abrir |
|---|---|---|
| 10 | 119 MB | 643 ms |
| 50 | 122 MB | 677 ms |
| 1.000 | 160 MB | 597 ms |

Parada por 10 segundos, com 1.000 linhas, a janela usou 31 ms de CPU.

**As metas de 100 MB e 500 ms ainda não foram atingidas.** Quase toda a memória aparece já com 10 linhas, então vem da base da biblioteca `ui` e do Direct3D 12. A lista desta prova cria todas as linhas; o app deve usar a lista virtual (`v.list`).

## Docker Desktop

Uma leitura, com 5 containers do usuário rodando. Não é uma comparação justa com a janela de teste, que ainda não faz quase nada.

| Parte | Memória privada |
|---|---|
| Processos do Docker Desktop no Windows | 602 MB |
| Máquina virtual do WSL2, com os containers | 3.524 MB |

O tempo de partida não foi medido, porque exigiria parar os containers em uso.

## Canal `wsl.exe`

Medido com ferramentas comuns do Linux nas pontas, sem o agente do Blooder.

| Medida | Resultado |
|---|---|
| 1 fluxo | 135 MB/s |
| 4 fluxos ao mesmo tempo, um processo para cada | 266 MB/s no total |
| Ida e volta de 64 bytes | 0,34 ms na mediana, 0,51 ms no p95 |
| Abrir um processo `wsl.exe` | 152 ms na mediana |

Serve para comandos, logs e terminal. Como abrir um processo custa 152 ms, o agente deve manter o canal aberto. Falta medir várias conexões dentro de um canal só.

## Falta para fechar a fase

- [ ] Num Mac com Apple Silicon e macOS 15 ou mais novo: janela, socket Unix e máquina virtual.
- [ ] Janela no Linux, com Vulkan e `wgpu-native`.
- [ ] Tempo de partida do Docker Desktop.
- [ ] Descobrir quanto da memória da janela pode ser reduzido.

## Como repetir

Precisa do Blood 0.0.26, do LLVM e, no Windows, do Visual Studio Build Tools.

```sh
blood test
blood run window.main
blood run docker.main -- ping
blood run docker.main -- events 5
blood run docker.main -- exec NOME_DO_CONTAINER
blood run unix.main
```

`unix.main` funciona só no Linux e no macOS. Os endereços podem ser trocados com `BLOODER_PIPE` e `BLOODER_SOCKET`.
