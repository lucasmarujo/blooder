# Resultados da fase 0

> Provas do começo do projeto. Os números do app pronto estão em [medicoes.md](medicoes.md).

Medido em 28/12/2026 num Windows 11 com Intel Core 7 150U, 32 GB de memória, Blood 0.0.26, Clang 23.1.7 e Docker Desktop 4.94.0 (motor 29.8.2).

## Resumo

O caminho escolhido funciona no Windows: janela nativa, conversa com o Docker por named pipe, fluxo de eventos e terminal interativo, sem arquivo C no Blooder. No Linux, a janela abre e o cliente funciona por socket Unix. O macOS ainda não foi testado.

## Provas

| Prova | Resultado |
|---|---|
| Janela com 1.000 linhas no Windows | Passou. Executável de cerca de 1,3 MB |
| `/_ping` por named pipe | Passou. 6 a 12 ms em 5 chamadas, com uma conexão nova em cada |
| `/events` em fluxo, com cancelamento | Passou |
| 500 conexões a `/events` abertas e canceladas | Sem vazamento: handles de 54 para 52, memória parada em 2.224 KB |
| `exec` interativo | Passou. Status 101, comando enviado e resposta lida |
| `/_ping` por socket Unix no Linux | Passou num container Debian 13, contra o motor do Docker Desktop |
| Janela com 1.000 linhas no Linux | Passou num container Debian 13, com X11 virtual e Vulkan por software. Falta testar com placa de vídeo e Wayland |
| Tudo no macOS | Não testado. Precisa de um Mac |

## Janela no Windows

Mediana de 3 execuções. "Abrir" vai do início do processo até a janela existir, não até o primeiro desenho.

| Linhas | ClearType ligado | ClearType desligado | Abrir, com ele desligado |
|---|---|---|---|
| 50 | 122 MB | 73 MB | 648 ms |
| 1.000 | 160 MB | 112 MB | 647 ms |

Parada por 10 segundos, com 1.000 linhas e ClearType ligado, a janela usou 31 ms de CPU.

**A meta de 100 MB com 50 containers foi atingida nesta janela de teste. A de 500 ms, não.** O tempo variou entre rodadas, de cerca de 600 a 1.600 ms.

### De onde vem a memória

- **ClearType:** perto de 48 MB. A biblioteca `ui` guarda cópias de uma imagem de letras de 2048 x 2048 com 4 bytes por ponto.
- **Direct3D 12:** cerca de 32 MB num programa mínimo com a placa Intel, e 88 MB com a NVIDIA. A `ui` já escolhe a placa mais econômica.
- **Linhas:** 950 linhas a mais custam cerca de 39 MB. O app deve usar a lista virtual (`v.list`).

**Decisão:** desligar o ClearType no Blooder com `BLOOD_UI_CLEARTYPE=0`, definido pelo próprio programa antes de abrir a janela. O texto continua suavizado, em tons de cinza. Essa variável é um detalhe interno da `ui`, então precisa ser conferida a cada atualização do Blood.

### Tempo para abrir

Criar só o dispositivo Direct3D 12 na placa Intel levou de 193 a 240 ms, quase metade da meta. O resto ainda precisa ser investigado na fase 4.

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
- [ ] Janela no Linux num computador real, com placa de vídeo e Wayland.
- [ ] Tempo de partida do Docker Desktop.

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
