# Instalar o Blooder

[English](install.md)

O Blooder é grátis para instalar e usar. Não pode copiar, redistribuir, modificar nem vender. Leia a [LICENSE](../LICENSE).

## Windows 10 ou 11 (64 bits)

1. Baixe `Blooder-0.4.0-windows-x64.exe` e abra.
2. Se aparecer o aviso azul do Windows, veja [O aviso do Windows](#o-aviso-do-windows).
3. Abra o Blooder e vá em **Ajustes**. Em **Motor**, escolha **Motor do Blooder**. Na primeira vez ele baixa cerca de 83 MB do motor e até 154 MB dos comandos do Blooder (`docker` e Compose).
4. Abra um terminal novo e rode:

```sh
docker context use blooder
docker run hello-world
```

Para ligar um projeto Compose no motor do Blooder:

```sh
blooder up caminho/do/compose.yaml
```

Já usa o Docker Desktop? Não precisa trocar nada. O Blooder mostra os containers dele, e os dois motores vivem separados. Para mudar de vez, veja [Sair do Docker Desktop](#sair-do-docker-desktop).

**Falta o WSL?** Abra o PowerShell como administrador, rode `wsl --install --no-distribution` e reinicie o computador.

### O aviso do Windows

O Windows pode mostrar **"O Windows protegeu o computador"** e **"Fornecedor desconhecido"**. Isso acontece porque o instalador ainda não tem assinatura digital, um certificado pago que diz quem fez o programa. O aviso não quer dizer que achou vírus, mas também não prova que o arquivo é bom. Por isso:

1. [Confira o arquivo](#conferir-o-arquivo).
2. Se a soma for igual, clique em **Mais informações** e **Executar assim mesmo**.
3. Se for diferente, apague o arquivo.

Computadores de empresa podem bloquear programas sem assinatura. Nesse caso, fale com quem cuida deles.

## Linux (x86-64)

O Blooder usa o Docker que já está no computador. Se faltar, ele mostra o comando para instalar.

A 0.4.0 ainda não foi testada no Linux. Por enquanto, use os arquivos da [0.1.0](https://github.com/lucasmarujo/blooder/releases/tag/v0.1.0).

Debian 12, Ubuntu 22.04 ou mais novos:

```sh
sudo apt install ./blooder_0.1.0_amd64.deb
```

Outros sistemas:

```sh
tar xzf blooder-0.1.0-linux-x86_64.tar.gz
./blooder-0.1.0-linux-x86_64/blooder-app
```

A janela precisa de Vulkan. No Debian e no Ubuntu ele vem no pacote `mesa-vulkan-drivers`.

## Podman

O Blooder também funciona com o Podman. Abra **Ajustes** e, em **Motor**, escolha **Podman**. Se não houver Docker e o Podman estiver ligado, a primeira tela também mostra o botão **Usar o Podman**. Nada muda para quem usa o Docker ou o motor do Blooder.

O Blooder acha o endereço sozinho:

| Sistema | Endereço |
|---|---|
| Windows | O pipe da sua `podman machine` |
| Linux, sem root | `$XDG_RUNTIME_DIR/podman/podman.sock` |
| Linux, com root | `/run/podman/podman.sock` |

Se você puser outro endereço local em `CONTAINER_HOST`, o Blooder usa esse. No terminal, `DOCKER_HOST` e `DOCKER_CONTEXT` valem mais que a escolha em **Ajustes**.

Se o Podman estiver desligado, ligue:

```sh
podman machine start
systemctl --user enable --now podman.socket
```

O primeiro é para o Windows, o segundo para o Linux.

**O que foi testado:** Podman 6.2.1. No Windows: containers, Compose, imagens, volumes, redes, logs, terminal, limpeza e login. No Linux, com e sem root: a linha de comando e a parte que fala com o Podman, mas não a janela. Os arquivos de Linux publicados ainda são os da 0.1.0, que não tem Podman. Outras versões do Podman não foram testadas.

**Limites:**

- O Compose precisa do Docker Compose no computador. O motor do Blooder traz ele no Windows. No Windows, `blooder up` e `blooder down` no terminal sempre usam o motor do Blooder. Para usar o Podman, ligue o projeto pelo app.
- Pods não aparecem como pods, só os containers deles.
- Não há cache de build para limpar.
- `blooder import` não copia do Podman.
- O Podman precisa estar neste computador.

**Apareceu "nftables error" ao ligar um container?** Isso vem do Podman, não do Blooder. Vimos com o Podman 6.2.1 no kernel 6.6.87.2 do WSL, que parece não ter uma peça que a rede do Podman pede. Nos testes, passamos por isso com `firewall_driver="none"` em `[network]`, no `containers.conf` da máquina. Isso desliga as regras de rede do Podman, então só use numa máquina de teste.

## macOS

Ainda não existe versão para macOS, e não há data. O que falta está na [fase 6 do planejamento](planejamento.md#fase-6-macos-futura).

## Conferir o arquivo

O resultado precisa ser igual ao desta tabela, que também vem em `SHA256SUMS-windows.txt` e `SHA256SUMS-linux.txt`. Maiúsculas e minúsculas não fazem diferença.

| Arquivo | SHA-256 |
|---|---|
| `Blooder-0.4.0-windows-x64.exe` | `f427e06062331d908f66114c119f5b3359e15d91430bd4be983dda958380d09c` |
| `blooder_0.1.0_amd64.deb` | `63199215dea8fe1bb527ac01eeb811034b47c4d2450dd3a6711ade7a479df78a` |
| `blooder-0.1.0-linux-x86_64.tar.gz` | `1e72a89b07966f62b10a6afc85eecf303e8ae584c93f2b03bb62c83885fefce1` |

```powershell
Get-FileHash .\Blooder-0.4.0-windows-x64.exe
```

```sh
sha256sum -c SHA256SUMS-linux.txt
```

## Idioma

O Blooder começa no idioma do Windows: português ou, nos outros casos, inglês. Quem já usava o Blooder em português continua em português. Para trocar, abra **Ajustes** e escolha em **Idioma**. A linha de comando usa o mesmo idioma.

## Linha de comando

| Comando | O que faz |
|---|---|
| `blooder up [arquivo ou pasta]` | Liga um projeto Compose. No Windows, usa sempre o motor do Blooder e instala se precisar |
| `blooder down [arquivo ou pasta]` | Derruba o projeto e guarda os volumes |
| `blooder status` | Diz qual motor está ligado |
| `blooder disk` | Mostra o espaço usado |
| `blooder start` | Instala, se precisar, e liga o motor (Windows) |
| `blooder import [volumes, images ou um nome]` | Copia do Docker Desktop. Sem nada depois, só mostra a lista (Windows) |
| `blooder stop` | Desliga o motor (Windows) |
| `blooder doctor` | Procura problemas e diz como resolver |
| `blooder remove` | Apaga o motor e tudo que está nele, depois de confirmar (Windows) |

## Sair do Docker Desktop

Com o Docker Desktop aberto e os containers dele parados:

```sh
blooder import
blooder import volumes
blooder import images
```

O primeiro só mostra a lista. Também dá para copiar um por vez: `blooder import NOME`.

- Os originais não são mudados nem apagados.
- O que já existe no Blooder com o mesmo nome é pulado, nunca trocado.
- Volume em uso não é copiado, porque a cópia de um banco ligado pode sair quebrada. Pare o container antes.
- Volumes sem nome ficam de fora de `volumes`. Copie pelo nome comprido que aparece na lista.
- Containers e redes não são copiados. Crie de novo com `blooder up`.
- Se a cópia for interrompida, rode o mesmo comando de novo. A parte que ficou pela metade é apagada.

Confira seus projetos no Blooder. Só depois desinstale o Docker Desktop e rode:

```sh
blooder start
docker context use blooder
```

O `blooder start` também conserta o login: o Docker Desktop deixa o `docker` procurando um guarda-senhas que não existe mais. As senhas continuam no Windows, e não é preciso entrar de novo.

## Um container falando com o Windows

Use o nome `host.docker.internal`. No Compose:

```yaml
services:
  app:
    image: minha-imagem
    extra_hosts:
      - host.docker.internal:host-gateway
```

**Limite:** o container não alcança programas do Windows que só escutam em `localhost` ou `127.0.0.1`. No Docker Desktop isso funciona; aqui, não. A chamada falha ou fica esperando até desistir.

Para funcionar:

1. Faça o programa escutar em `0.0.0.0`. Muitos servidores têm uma opção como `--host 0.0.0.0`.
2. Deixe o programa passar no firewall do Windows. Em `0.0.0.0`, outros aparelhos da sua rede também podem chegar nele se o firewall deixar, então libere só o necessário.

Isso vale para o motor do Blooder no Windows, com o WSL no modo de rede padrão (NAT).

## Desinstalar

- **Windows:** Configurações, Aplicativos, Blooder, Desinstalar. Ele pergunta se você quer apagar também os containers, imagens e volumes. Se você disser que não, tudo fica guardado em `%LOCALAPPDATA%\Blooder`.
- **Linux:** `sudo apt remove blooder`. O Docker e os containers continuam no lugar.

## Onde ficam as coisas no Windows

| Pasta | O que tem |
|---|---|
| `%LOCALAPPDATA%\Programs\Blooder` | O programa |
| `%LOCALAPPDATA%\Blooder` | O motor, com containers, imagens e volumes |
| `%APPDATA%\Blooder` | Os ajustes do app |
