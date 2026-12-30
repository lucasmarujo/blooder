<div align="center">

<img src="src/assets/Blooder-Manta.svg" alt="Blooder: uma manta dentro de uma gota vermelha" width="160">

# Blooder

**Um app de Docker leve e nativo para Windows e Linux.**

Feito em [Blood](https://github.com/anomalyco/blood). Sem Electron, sem webview.

[Baixar](https://github.com/lucasmarujo/blooder/releases) · [Guia de instalação](docs/instalar.md) · [English](README.md)

<img src="docs/assets/tela-escura.png" alt="A lista de containers do Blooder no tema escuro, com dados de exemplo" width="820">

</div>

> [!WARNING]
> **O Blooder ainda está em testes.**

## O que ele faz

- **Containers:** ligar, parar, reiniciar e remover, com CPU, memória, logs e terminal.
- **Compose:** projetos agrupados na lista. `blooder up` liga e `blooder down` derruba.
- **Imagens, volumes e redes:** mostra o que existe e quem usa cada um.
- **Limpeza:** mostra quanto espaço dá para liberar, e você escolhe o que sai.
- **Podman:** escolha em **Ajustes**, em **Motor**. Veja [como usar e os limites](docs/instalar.md#podman).
- **Interface:** inglês e português, temas claro e escuro, teclado e leitor de tela.

## Começar no Windows 10 ou 11 (64 bits)

1. Baixe `Blooder-0.4.0-windows-x64.exe` em [Releases](https://github.com/lucasmarujo/blooder/releases) e abra.
2. No Blooder, abra **Ajustes**. Em **Motor**, escolha **Motor do Blooder**.
3. Abra um terminal novo e rode:

```sh
docker context use blooder
docker run hello-world
```

Precisa do WSL 2. Se não tiver, rode `wsl --install --no-distribution` como administrador e reinicie.

O instalador ainda não tem assinatura digital, e o Windows pode avisar. [Confira o arquivo](docs/instalar.md#conferir-o-arquivo) antes de abrir.

Linux, linha de comando, limites e como sair do Docker Desktop estão no [guia de instalação](docs/instalar.md). As medições estão no [README em inglês](README.md#how-light-is-it) e em [medicao-2026-12-30.md](docs/medicao-2026-12-30.md).

## Licença

**Grátis para instalar e usar**, em casa ou no trabalho. O Blooder não é código aberto: não pode copiar, redistribuir, modificar nem vender. Os termos completos estão na [LICENSE](LICENSE).

O Blooder é um projeto independente, sem ligação com a Docker, Inc. Docker e Docker Desktop são marcas da Docker, Inc.
