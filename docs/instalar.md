# Instalar o Blooder

## Windows 10 ou 11 (64 bits)

1. Baixe `Blooder-0.1.0-windows-x64.exe` e abra.
2. O Windows pode avisar que não conhece o programa, porque ele ainda não tem assinatura paga. Antes de seguir, [confira o arquivo](#conferir-o-arquivo). Depois clique em **Mais informações** e **Executar assim mesmo**.
3. Abra o Blooder e vá em **Ajustes**. Em **Motor**, escolha **Motor do Blooder**. Na primeira vez ele baixa cerca de 83 MB, e mais 151 MB se o computador não tiver o comando `docker`.
4. Abra um terminal novo e rode:

```sh
docker context use blooder
docker run hello-world
```

Já usa o Docker Desktop? Não precisa trocar nada. O Blooder mostra os containers dele, e os dois motores vivem separados.

**Falta o WSL?** Abra o PowerShell como administrador, rode `wsl --install --no-distribution` e reinicie o computador.

## Linux (x86-64)

O Blooder usa o Docker que já está no computador. Se faltar, ele mostra o comando para instalar.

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

## macOS

Ainda não existe. Falta provar o motor num Mac.

## Conferir o arquivo

O resultado precisa ser igual ao que está em `SHA256SUMS-windows.txt` ou `SHA256SUMS-linux.txt`.

```powershell
Get-FileHash .\Blooder-0.1.0-windows-x64.exe
```

```sh
sha256sum -c SHA256SUMS-linux.txt
```

## Linha de comando

| Comando | O que faz |
|---|---|
| `blooder status` | Diz se o Docker está ligado |
| `blooder disk` | Mostra o espaço usado |
| `blooder start` | Instala, se precisar, e liga o motor (Windows) |
| `blooder stop` | Desliga o motor (Windows) |
| `blooder doctor` | Procura problemas e diz como resolver |
| `blooder remove` | Apaga o motor e tudo que está nele, depois de confirmar (Windows) |

## Um container falando com o Windows

Use o nome `host.docker.internal`. No Compose:

```yaml
services:
  app:
    image: minha-imagem
    extra_hosts:
      - host.docker.internal:host-gateway
```

O programa no Windows precisa escutar em `0.0.0.0`, não só em `localhost`, e o firewall precisa deixar passar. No Docker Desktop, `localhost` também funciona; aqui, não.

## Desinstalar

- **Windows:** Configurações, Aplicativos, Blooder, Desinstalar. Ele pergunta se você quer apagar também os containers, imagens e volumes. Se você disser que não, tudo fica guardado em `%LOCALAPPDATA%\Blooder`.
- **Linux:** `sudo apt remove blooder`. O Docker e os containers continuam no lugar.

## Onde ficam as coisas no Windows

| Pasta | O que tem |
|---|---|
| `%LOCALAPPDATA%\Programs\Blooder` | O programa |
| `%LOCALAPPDATA%\Blooder` | O motor, com containers, imagens e volumes |
| `%APPDATA%\Blooder` | Os ajustes do app |
