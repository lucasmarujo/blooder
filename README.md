<div align="center">

<img src="src/assets/Blooder-Manta.svg" alt="Blooder: uma arraia em uma gota vermelha" width="180">

# Blooder

**Containers Docker num app nativo e leve, escrito em [Blood](https://github.com/anomalyco/blood).**

Windows · macOS · Linux

[Planejamento](docs/planejamento.md) · [Design](docs/design.md)

<img src="docs/assets/tela-escura.png" alt="Tela de containers do Blooder no tema escuro, com dados de exemplo" width="820">

</div>

> [!WARNING]
> **O Blooder está na fase de provas técnicas. Ainda não há nada para instalar.**
> A linguagem Blood também está em pré-alpha e muda sem compatibilidade entre versões.

## O que é

Uma alternativa ao Docker Desktop: uma janela para ver e controlar containers, imagens, volumes, redes e projetos Compose, com um motor Docker que sobe só quando é necessário.

## Objetivos

- **Leve:** sem Electron e sem navegador embutido. A janela é desenhada na GPU pela biblioteca `ui` do Blood.
- **Rápido:** abrir, listar e ler logs deve ser mais rápido que no Docker Desktop, com medição publicada.
- **Compatível:** usa a API do Docker. `docker` e `docker compose` continuam funcionando.
- **Discreto:** com a janela fechada e nenhum container rodando, o motor pode desligar e devolver a memória.

## Como vai funcionar

| Sistema | Onde os containers rodam |
|---|---|
| Linux | Direto no sistema, sem máquina virtual |
| Windows | Numa distribuição WSL2 própria do Blooder |
| macOS | Numa máquina virtual Linux leve, com o Virtualization.framework da Apple |

O app, a ponte com o motor e a linha de comando são escritos em Blood. Os containers são executados pelo motor open source do Docker ([Moby](https://github.com/moby/moby)), com containerd e runc.

## Estado

| Fase | Entrega | Estado |
|---|---|---|
| 0 | Provas técnicas e medição inicial | Em andamento, [resultados](docs/fase-0.md) |
| 1 | Cliente da API do Docker em Blood | Em andamento: listar, medir, iniciar, parar, reiniciar e remover containers |
| 2 | App usando um Docker já instalado | Em andamento: tela de containers ligada ao Docker |
| 3 | Motor próprio nos três sistemas | A fazer |
| 4 | Desempenho | A fazer |
| 5 | Instaladores e versão 0.1 | A fazer |

Detalhes, riscos e critérios de pronto em [docs/planejamento.md](docs/planejamento.md).

## Licença

**Todos os direitos reservados.** Ninguém pode copiar, usar, modificar, distribuir ou vender nada deste projeto, nem pagando. Não há licença comercial. Leia a [LICENSE](LICENSE).

## Aviso

Projeto independente, sem vínculo com a Docker, Inc. Docker e Docker Desktop são marcas da Docker, Inc.
