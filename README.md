<div align="center">

<img src="src/assets/Blooder-Manta.svg" alt="Blooder: uma arraia em uma gota vermelha" width="180">

# Blooder

**Containers Docker num app nativo e leve, escrito em [Blood](https://github.com/anomalyco/blood).**

Windows · Linux

[Instalar](docs/instalar.md) · [Medições](docs/medicoes.md) · [Planejamento](docs/planejamento.md) · [Design](docs/design.md)

<img src="docs/assets/tela-escura.png" alt="Tela de containers do Blooder no tema escuro, com dados de exemplo" width="820">

</div>

> [!WARNING]
> **O Blooder ainda está em teste.** Funciona no Windows e no Linux.
> **Não existe versão para macOS.** Ela está no [planejamento](docs/planejamento.md#fase-6-macos-futura) como fase futura, sem data.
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

O app, a ponte com o motor e a linha de comando são escritos em Blood. Os containers são executados pelo motor open source do Docker ([Moby](https://github.com/moby/moby)), com containerd e runc.

## Estado

| Fase | Entrega | Windows | Linux |
|---|---|---|---|
| 0 | Provas técnicas, [resultados](docs/fase-0.md) | Pronta | Pronta, falta placa de vídeo real |
| 1 | Cliente da API, provado do Docker 20.10 ao 29 | Pronta | Pronta |
| 2 | App completo | Pronta | Pronta |
| 3 | Motor | Próprio, em WSL2 | O do sistema, com diagnóstico |
| 4 | Desempenho | [Medido](docs/medicoes.md) | A medir numa máquina real |
| 5 | [Instaladores](docs/instalar.md) | Pronto, sem assinatura paga | `.deb` e `.tar.gz` |

A fase 6, o macOS, é futura: exige um Mac com Apple Silicon e uma conta paga de desenvolvedor Apple.

Detalhes, riscos e critérios de pronto em [docs/planejamento.md](docs/planejamento.md).

## Licença

**Grátis para instalar e usar**, em casa ou no trabalho. **Não pode copiar, redistribuir, modificar nem vender**, com ou sem pagamento. O Blooder não é código aberto. O que vale é o texto da [LICENSE](LICENSE).

Os componentes de terceiros seguem as próprias licenças, em [`pkg/app/licenses`](pkg/app/licenses).

## Aviso

Projeto independente, sem vínculo com a Docker, Inc. Docker e Docker Desktop são marcas da Docker, Inc.
