# Planejamento do Blooder

Base: Blood 0.0.26, consultado em 28/12/2026. Os itens marcados com **(provar)** ainda são hipóteses e têm um teste na fase 0.

## 1. Objetivo

Um app de desktop para rodar e controlar containers Docker, escrito em Blood e mais leve que o Docker Desktop. A versão 0.1 é para Windows e Linux. O macOS fica para a [fase 6](#fase-6-macos-futura).

### O que "melhor que o Docker Desktop" quer dizer

Um programa dentro de um container usa o kernel Linux. Em cálculo puro, o ganho possível sobre o Docker Desktop é pequeno, porque os dois usam o mesmo tipo de motor. O Blooder pode ganhar em:

- memória e CPU em repouso;
- tempo para abrir o app e para o motor ficar pronto;
- fluidez da interface com muitos containers e muitos logs;
- acesso a arquivos do computador por dentro do container;
- no Linux, rodar sem máquina virtual, que o Docker Desktop usa.

Só vamos dizer que é mais rápido onde houver medição que mostre isso.

### Fora da versão 0.1

Kubernetes, extensões, contas e nuvem, containers Windows, busca de vulnerabilidades e um motor de containers próprio.

## 2. Decisões

Prioridades, nesta ordem: segurança, desempenho e experiência de uso. As regras de tela estão em [`design.md`](design.md).

1. **O motor é o Moby (`dockerd`, containerd e runc).** Garante compatibilidade com imagens, `docker` e Compose. Reescrever isso em Blood seria outro projeto, com risco alto de segurança. A camada `engine` fica isolada, então um motor em Blood continua possível no futuro.
2. **Tudo que é do Blooder é Blood:** interface, cliente da API, ponte, agente e linha de comando. Onde o sistema exigir código nativo, usamos a FFI do Blood e, em último caso, um arquivo C ou Objective-C pequeno.
3. **Primeiro a interface, depois o motor.** A fase 2 funciona com um Docker já instalado e entrega algo usável antes da parte mais difícil.
4. **Nenhuma porta TCP para o motor.** Quem acessa a API do Docker controla a máquina. Usamos socket Unix e named pipe, com permissão só para o usuário.
5. **Versão do Blood fixada** no `workspace.blood`. Atualizar é uma tarefa separada, com a suíte de testes verde.

## 3. O que o Blood já oferece

| Necessidade | Situação |
|---|---|
| Janela, texto e controles | `ui` e `ui.app`: Metal no macOS, Direct3D 12 no Windows, Vulkan no Linux |
| HTTP, JSON e concorrência | `http`, `std.json`, `std.tasks` |
| Socket Unix | macOS e Linux. **No Windows, falha com `ENOSYS`** |
| Named pipe do Windows | Não encontrado em `std`. Fazer pela FFI |
| Processos filhos | `std.sys.Process` |
| Terminal embutido | `ui.terminal`, `vt` e `pty` **(provar)** |
| Ícone na bandeja | Não encontrado em `ui`. Fazer pela FFI |
| Notificações | Só macOS |
| Diálogo de arquivos | macOS e Windows |

### Plataformas

| Sistema | Suporte no Blood | Alvo do Blooder 0.1 |
|---|---|---|
| macOS | 15 ou mais novo, Apple Silicon. Intel só por compilação cruzada | Apple Silicon |
| Linux | x86-64 e arm64, glibc 2.27+. `ui` pede Vulkan e `wgpu-native` v29 | x86-64 |
| Windows | 10 e 11 x86-64, **experimental** | x86-64 |

Os testes do `ui` no Windows passaram num compilador anterior e não foram repetidos depois, segundo o guia oficial. É a primeira coisa a provar.

## 4. Arquitetura

```text
 blooder.app (interface)      blooder.cli
          \                      /
           blooder.docker (cliente da API)
                     |
           blooder.transport
      socket Unix  |  named pipe
                     |
           blooder.engine (liga, desliga, saúde)
        /            |             \
     Linux        Windows          macOS
    dockerd        WSL2         máquina virtual
    do sistema   + agente         + agente
```

### Pacotes

| Pacote | Responsabilidade |
|---|---|
| `blooder.docker` | Tipos e chamadas da API do Docker. Não conhece sistema operacional nem interface |
| `blooder.transport` | Abre a conexão: socket Unix ou named pipe |
| `blooder.engine` | Instala, liga, desliga e vigia o motor em cada sistema |
| `blooder.agent` | Programa Linux dentro do WSL2 ou da máquina virtual: ponte, saúde, relógio e memória |
| `blooder.app` | Janela, estado e telas |
| `blooder.cli` | `blooder start`, `stop`, `status` e `doctor` |

Cada `package.blood` declara `caps` com o mínimo necessário. O `blooder.docker` recebe a conexão pronta e pode ser testado sem rede e sem Docker.

### Cliente da API

- Negociar a versão com `/_ping`, sem fixar uma versão única.
- Listar uma vez e depois acompanhar `/events`. Sem consulta repetida em intervalo curto. Se a conexão cair, reconectar com espera crescente e listar de novo.
- Logs e estatísticas em fluxo contínuo, só para o que está visível na tela.
- Separar stdout e stderr pelo cabeçalho de 8 bytes do Docker, tratando quadros partidos entre leituras.
- `exec` e `attach` precisam assumir a conexão HTTP nos dois sentidos **(provar)**.
- Cancelar a tarefa e fechar a conexão ao sair da tela.

### Interface

- A interface nunca espera a rede: tarefas mandam mensagens e o estado muda em `on`.
- Eventos são agrupados por quadro, para uma rajada não travar a janela.
- Listas e logs desenham só as linhas visíveis.
- O log em memória tem limite de tamanho; o histórico completo fica com o Docker.
- Sem mudança na tela, sem redesenho.

## 5. Motor em cada sistema

### Linux

Usa o `dockerd` do sistema pelo socket Unix, ou o modo rootless. Sem máquina virtual. Se não houver Docker, o app mostra como instalar; não instala nada como root por conta própria.

### Windows

- Distribuição WSL2 chamada `blooder`, criada com `wsl --import`, separada das distribuições do usuário.
- `blooder.agent` roda dentro dela e fala com o app pela entrada e saída de um processo `wsl.exe`, com várias conexões num canal só **(provar a velocidade)**.
- O app publica o named pipe `\\.\pipe\blooder_engine`, com acesso só para o usuário atual, e cria um `docker context` chamado `blooder`.
- As distribuições WSL2 dividem a mesma máquina virtual. O `.wslconfig` vale para todas, então só muda com autorização do usuário.
- Arquivos em `C:\` são lentos por dentro do WSL2. O app avisa e sugere volumes ou arquivos dentro do Linux.

### macOS

- Máquina virtual Linux com o Virtualization.framework, chamado pelo pacote `objc` do Blood **(provar)**.
- Pastas compartilhadas com virtiofs e canal com o agente por vsock.
- Socket em `~/.blooder/run/docker.sock` e um `docker context` chamado `blooder`.
- O programa precisa ser assinado com a permissão `com.apple.security.virtualization`.
- Imagens x86-64 no Apple Silicon: avaliar Rosetta e QEMU na fase 3.

### Regras comuns

- Imagem do sistema com versão fixa e SHA-256 conferido antes de instalar.
- Atualizar o motor preserva o disco de dados. Apagar dados pede confirmação explícita.
- Desligamento automático só sem containers rodando, com opção de desativar.
- Portas publicadas ficam em `localhost`, a menos que o usuário peça outro endereço.

## 6. Telas da versão 0.1

1. **Containers:** lista agrupada por projeto Compose, com iniciar, parar, reiniciar e remover.
2. **Detalhe:** logs com busca, estatísticas, variáveis, portas, volumes e terminal.
3. **Imagens:** listar, baixar com progresso, rodar e remover.
4. **Volumes e redes:** listar, inspecionar e remover.
5. **Disco:** quanto cada coisa ocupa e limpeza com prévia.
6. **Ajustes:** motor, memória, CPU, início automático e tema.

Valores de variáveis de ambiente aparecem escondidos por padrão, porque costumam ter senhas. No Compose, o Blooder lê os labels dos containers e chama `docker compose` para subir e derrubar projetos.

## 7. Desempenho

A fase 0 mede o Docker Desktop na mesma máquina. As metas abaixo são pontos de partida, não resultados.

| Medida | Meta inicial |
|---|---|
| Memória do app, janela aberta e 50 containers | Até 100 MB |
| CPU do app em repouso | Perto de 0% |
| Abrir o app até a lista aparecer, motor ligado | Até 500 ms |
| Motor desligado até responder `/_ping` | Menor que o Docker Desktop |
| Memória total em repouso, com o motor | Menor que o Docker Desktop |
| Log com 10 mil linhas por segundo | Janela fluida e memória estável |
| Leitura e escrita em pasta compartilhada | Igual ou melhor que o Docker Desktop |

Cada medição registra máquina, sistema, versões, número de repetições e mediana. Os scripts ficam no repositório.

## 8. Fases

### Fase 0: provas técnicas

Resultados em [`fase-0.md`](fase-0.md).

- [x] Instalar o Blood 0.0.26 no Windows e no Linux.
- [x] Criar `workspace.blood`, com arquivos em LF e `.blood/` fora do Git.
- [x] Abrir uma janela do `ui` com uma lista de 1.000 linhas no Windows.
- [x] Abrir a mesma janela no Linux.
- [x] Chamar `/_ping` por socket Unix no Linux.
- [x] Chamar `/_ping` por named pipe no Windows, pela FFI.
- [x] Ler `/events` em fluxo e cancelar sem vazar conexão.
- [x] Abrir um `exec` interativo.
- [x] Medir o canal `wsl.exe` com vários fluxos ao mesmo tempo.
- [ ] Medir o Docker Desktop: memória anotada, falta o tempo de partida.

**Pronto quando:** cada prova tem um resultado escrito em `docs/`. Se a janela no Windows falhar, a fase 2 começa por macOS e Linux.

### Fase 1: cliente da API

- [x] Conexão, versão e erros tipados.
- [x] Containers, imagens, volumes, redes e uso de disco.
- [x] Eventos, logs, estatísticas e `exec`.
- [x] Comando `blooder status`.

**Pronto quando:** a suíte passa com respostas gravadas e contra um `dockerd` real no Linux.

### Fase 2: app com Docker já instalado

- [x] Definir o design e montar a tela de containers com dados de exemplo.
- [x] Ligar a tela de containers ao Docker (`pkg/docker_api` e `pkg/transport`).
- [x] Encontrar o motor pelo `docker context`.
- [x] Telas de containers, detalhe, imagens, volumes e redes.
- [x] Atualização por eventos e reconexão.
- [x] Teclado, leitor de tela, temas claro e escuro.

**Pronto quando:** dá para passar um dia de trabalho sem abrir a interface do Docker Desktop.

### Fase 3: motor próprio

- [x] Linux: detectar, ligar e diagnosticar.
- [x] Windows: distribuição WSL2, agente e named pipe.
- [x] Portas, DNS e acesso ao Windows por `host.docker.internal`, com prova em `tools/motor.sh`.
- [ ] Suspender o computador e trocar de rede com o motor ligado.
- [x] `blooder doctor`.
- [x] Windows: login sem o Docker Desktop, imagem privada pelo app e `blooder import`.
- [ ] Linux: testar o login de imagem privada pelo app. O código é o mesmo, mas só foi provado no Windows.

**Pronto quando:** `docker run`, `docker build` e `docker compose up` funcionam no Windows e no Linux sem o Docker Desktop.

### Fase 4: desempenho

- [x] Medições da seção 7 no Windows, em [`medicoes.md`](medicoes.md).
- [ ] Tempo de partida do Docker Desktop, para comparar.
- [ ] As mesmas medições num Linux com placa de vídeo.
- [x] Desligamento automático e devolução de memória.
- [x] Comparar o compartilhamento de arquivos com o Docker Desktop: empate.
- [ ] Teste de 24 horas para achar vazamentos.

**Pronto quando:** as metas foram atingidas ou corrigidas com o motivo escrito, e a comparação está publicada.

### Fase 5: versão 0.1

- [x] Instalador no Windows.
- [x] `.tar.gz` e `.deb` no Linux.
- [ ] Assinatura do instalador do Windows. Pendente: exige comprar um certificado. Até lá, o aviso do Windows está explicado em [`instalar.md`](instalar.md#o-aviso-do-windows).
- [x] Desinstalar sem deixar restos e sem apagar dados em silêncio.
- [x] SHA-256 de cada arquivo e guia de instalação.

**Pronto quando:** uma pessoa de fora instala e roda `hello-world` só com o guia.

### Fase 6: macOS (futura)

Fora da versão 0.1, que é só para Windows e Linux. Nada do macOS foi testado.

O que exige:

- Um Mac com Apple Silicon e macOS 15 ou mais novo.
- Conta paga de desenvolvedor Apple, para assinar e notarizar.

O que fazer:

- [ ] Instalar o Blood no macOS e abrir a janela.
- [ ] Chamar `/_ping` por socket Unix.
- [ ] Ligar uma máquina virtual mínima a partir do Blood.
- [ ] Motor: máquina virtual, agente, virtiofs e socket.
- [ ] `.dmg` assinado e notarizado.

**Pronto quando:** `docker run`, `docker build` e `docker compose up` funcionam no Mac sem o Docker Desktop, e uma pessoa de fora instala só com o guia.

## 9. Testes

- **Unidade:** quadros de log partidos, JSON com campos desconhecidos, versões da API e transições de estado.
- **Propriedade:** cortar um fluxo em qualquer ponto dá o mesmo resultado que lê-lo inteiro.
- **Interface:** janela sem tela com `ui.Window.headless`.
- **Integração:** `dockerd` real no CI Linux. Windows e macOS precisam de máquina com virtualização; confirmar o que o CI permite.
- **Falhas:** motor caindo, disco cheio, computador suspenso e conexão cortada no meio.
- **Limites:** 1.000 containers listados com uma chamada, e nunca uma chamada por container.

## 10. Riscos

| Risco | Resposta |
|---|---|
| Blood em pré-alpha, com quebras entre versões | Versão fixada, pacotes pequenos e atualização isolada |
| Falhas conhecidas no verificador de memória do Blood | Testes longos, pouco código FFI e aviso claro até a 1.0 |
| TLS e criptografia do Blood sem auditoria | O Blooder não usa: imagens são baixadas pelo `dockerd`, e a API é local |
| `ui` experimental no Windows | Provar na fase 0 antes de construir telas |
| Máquina virtual no macOS pelo Blood | Provar na fase 0. Alternativa: um auxiliar pequeno em Objective-C |
| Dependências gráficas no Linux | Empacotar `wgpu-native`, com licença conferida |
| Ganho menor que o esperado | Medir cedo e não prometer sem número |
| Semelhança com a marca do Docker | Desenho próprio, sem baleia, e aviso de projeto independente |

## 11. Marca

- **Nome:** Blooder.
- **Mascote:** arraia-manta dentro de uma gota de sangue vermelha.
- **Diferença do Docker:** outro animal e outro desenho. As [regras de marca da Docker](https://www.docker.com/legal/trademark-guidelines/) restringem versões alteradas da baleia deles.
- **Arquivo oficial:** [`src/assets/Blooder-Manta.svg`](../src/assets/Blooder-Manta.svg).

## 12. Em aberto

- [x] Licença: proprietária, grátis para instalar e usar, sem copiar, redistribuir, modificar nem vender. Ver [`LICENSE`](../LICENSE).
- [ ] Conta de desenvolvedor Apple usada para assinar o app.
- [ ] Certificado de assinatura no Windows.
- [ ] Idioma da interface: português, inglês ou os dois.

## Fontes

- [Blood](https://github.com/anomalyco/blood), [plataformas](https://github.com/anomalyco/blood/blob/dev/docs/targets.md), [Windows](https://github.com/anomalyco/blood/blob/dev/docs/windows-bootstrap.md) e [segurança](https://github.com/anomalyco/blood/blob/dev/.github/SECURITY.md)
- [`ui`](https://github.com/anomalyco/blood/blob/dev/pkg/ui/README.md) e [`http`](https://github.com/anomalyco/blood/blob/dev/pkg/http/README.md)
- [API do Docker Engine](https://docs.docker.com/reference/api/engine/)
- [WSL](https://learn.microsoft.com/windows/wsl/) e [Virtualization.framework](https://developer.apple.com/documentation/virtualization)
