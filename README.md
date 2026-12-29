<div align="center">

<img src="src/assets/Blooder-Manta.svg" alt="Blooder: uma arraia em uma gota vermelha" width="180">

# Blooder

**Containers Docker num app nativo e leve, escrito em [Blood](https://github.com/anomalyco/blood).**

Windows · macOS · Linux

[Instalar](docs/instalar.md) · [Medições](docs/medicoes.md) · [Planejamento](docs/planejamento.md) · [Design](docs/design.md)

<img src="docs/assets/tela-escura.png" alt="Tela de containers do Blooder no tema escuro, com dados de exemplo" width="820">

</div>

> [!WARNING]
> **O Blooder ainda está em teste.** Funciona no Windows e no Linux. No macOS ainda não.
> A linguagem Blood está em pré-alpha e muda sem compatibilidade entre versões.

## O que é

Uma alternativa ao Docker Desktop: uma janela para ver e controlar containers, imagens, volumes, redes e projetos Compose, com um motor Docker que sobe só quando é necessário.

## Objetivos

- **Leve:** sem Electron e sem navegador embutido. A janela é desenhada na GPU pela biblioteca `ui` do Blood.
- **Rápido:** abrir, listar e ler logs sem espera, com [medição publicada](docs/medicoes.md).
- **Compatível:** usa a API do Docker. `docker` e `docker compose` continuam funcionando.
- **Discreto:** com a janela fechada e nenhum container rodando, o motor dorme e devolve a memória. Ele acorda sozinho quando alguém chama.

## Como funciona

| Sistema | Onde os containers rodam |
|---|---|
| Linux | Direto no sistema, sem máquina virtual |
| Windows | Numa distribuição WSL2 própria do Blooder |
| macOS | A fazer: numa máquina virtual Linux leve, com o Virtualization.framework da Apple |

O app, a ponte com o motor e a linha de comando são escritos em Blood. Os containers são executados pelo motor open source do Docker ([Moby](https://github.com/moby/moby)), com containerd e runc.

## Estado

| Fase | Entrega | Windows | Linux | macOS |
|---|---|---|---|---|
| 0 | Provas técnicas, [resultados](docs/fase-0.md) | Pronta | Pronta, falta placa de vídeo real | Falta um Mac |
| 1 | Cliente da API, provado do Docker 20.10 ao 29 | Pronta | Pronta | Falta um Mac |
| 2 | App completo | Pronta | Pronta | Falta um Mac |
| 3 | Motor | Próprio, em WSL2 | O do sistema, com diagnóstico | Falta um Mac |
| 4 | Desempenho | [Medido](docs/medicoes.md) | A medir numa máquina real | Falta um Mac |
| 5 | [Instaladores](docs/instalar.md) | Pronto, sem assinatura paga | `.deb` e `.tar.gz` | Falta um Mac |

Detalhes, riscos e critérios de pronto em [docs/planejamento.md](docs/planejamento.md).

## Licença

**Todos os direitos reservados.** Ninguém pode copiar, usar, modificar, distribuir ou vender nada deste projeto, nem pagando. Não há licença comercial. Leia a [LICENSE](LICENSE).

## Aviso

Projeto independente, sem vínculo com a Docker, Inc. Docker e Docker Desktop são marcas da Docker, Inc.
