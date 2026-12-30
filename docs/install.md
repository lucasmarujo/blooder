# Install Blooder

[Português](instalar.md)

Blooder is free to install and use. You may not copy, redistribute, modify or sell it. Read the [LICENSE](../LICENSE).

## Windows 10 or 11 (64-bit)

1. Download `Blooder-0.4.0-windows-x64.exe` and open it.
2. If the blue Windows warning shows up, see [The Windows warning](#the-windows-warning).
3. Open Blooder and go to **Settings**. Under **Engine**, choose **Blooder engine**. The first time, it downloads about 83 MB for the engine and up to 154 MB for the Blooder commands (`docker` and Compose).
4. Open a new terminal and run:

```sh
docker context use blooder
docker run hello-world
```

To start a Compose project on the Blooder engine:

```sh
blooder up path/to/compose.yaml
```

Already using Docker Desktop? You do not have to change anything. Blooder shows its containers, and the two engines live side by side. To move for good, see [Leave Docker Desktop](#leave-docker-desktop).

**No WSL?** Open PowerShell as administrator, run `wsl --install --no-distribution` and restart the computer.

### The Windows warning

Windows may show **"Windows protected your PC"** and **"Unknown publisher"**. That happens because the installer does not have a digital signature yet, a paid certificate that says who made the program. The warning does not mean a virus was found, but it does not prove the file is good either. So:

1. [Check the file](#check-the-file).
2. If the sum is the same, click **More info** and **Run anyway**.
3. If it is different, delete the file.

Company computers may block unsigned programs. In that case, talk to whoever manages them.

## Linux (x86-64)

Blooder uses the Docker already on your computer. If it is missing, Blooder shows the command to install it.

Version 0.4.0 has not been tested on Linux yet. For now, use the files from [0.1.0](https://github.com/lucasmarujo/blooder/releases/tag/v0.1.0), which is only in Portuguese.

Debian 12, Ubuntu 22.04 or newer:

```sh
sudo apt install ./blooder_0.1.0_amd64.deb
```

Other systems:

```sh
tar xzf blooder-0.1.0-linux-x86_64.tar.gz
./blooder-0.1.0-linux-x86_64/blooder-app
```

The window needs Vulkan. On Debian and Ubuntu it comes in the `mesa-vulkan-drivers` package.

## Podman

Blooder also works with Podman. Open **Settings** and, under **Engine**, choose **Podman**. If Docker is missing and Podman is on, the first screen also shows a **Use Podman** button. Nothing changes if you use Docker or the Blooder engine.

Blooder finds the address by itself:

| System | Address |
|---|---|
| Windows | The pipe of your `podman machine` |
| Linux, without root | `$XDG_RUNTIME_DIR/podman/podman.sock` |
| Linux, with root | `/run/podman/podman.sock` |

If you set `CONTAINER_HOST` to another local address, Blooder uses it. In the terminal, `DOCKER_HOST` and `DOCKER_CONTEXT` win over the choice in **Settings**.

If Podman is off, turn it on:

```sh
podman machine start
systemctl --user enable --now podman.socket
```

The first one is for Windows, the second one for Linux.

**What was tested:** Podman 6.2.1. On Windows: containers, Compose, images, volumes, networks, logs, terminal, cleanup and login. On Linux, with and without root: the command line and the part that talks to Podman, but not the window. The Linux files we publish are still 0.1.0, which does not have Podman. Other Podman versions were not tested.

**Limits:**

- Compose needs Docker Compose on the computer. The Blooder engine brings it on Windows. On Windows, `blooder up` and `blooder down` in the terminal always use the Blooder engine. To use Podman, start the project from the app.
- Pods do not show up as pods, only their containers.
- There is no build cache to clean.
- `blooder import` does not copy from Podman.
- Podman must be on this computer.

**"nftables error" when a container starts?** That comes from Podman, not from Blooder. We saw it with Podman 6.2.1 on WSL kernel 6.6.87.2, which seems to lack a piece Podman's network asks for. In our tests we got past it with `firewall_driver="none"` under `[network]` in the machine's `containers.conf`. That turns off Podman's network rules, so only use it on a test machine.

## macOS

There is no macOS version yet, and no date. What is missing is in [phase 6 of the plan](planejamento.md#fase-6-macos-futura) (in Portuguese).

## Check the file

The result must match this table, which also comes in `SHA256SUMS-windows.txt` and `SHA256SUMS-linux.txt`. Upper and lower case do not matter.

| File | SHA-256 |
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

## Language

Blooder starts in the language of your Windows: Portuguese or, in every other case, English. If you already used Blooder in Portuguese, it stays in Portuguese. To change it, open **Settings** and choose under **Language**. The command line uses the same language.

## Command line

| Command | What it does |
|---|---|
| `blooder up [file or folder]` | Starts a Compose project. On Windows, it always uses the Blooder engine and installs it if needed |
| `blooder down [file or folder]` | Takes the project down and keeps the volumes |
| `blooder status` | Shows which engine is on |
| `blooder disk` | Shows the space in use |
| `blooder start` | Installs the engine if needed, and turns it on (Windows) |
| `blooder import [volumes, images or a name]` | Copies from Docker Desktop. With nothing after it, only shows the list (Windows) |
| `blooder stop` | Turns the engine off (Windows) |
| `blooder doctor` | Looks for problems and says how to fix them |
| `blooder remove` | Deletes the engine and everything in it, after you confirm (Windows) |

## Leave Docker Desktop

With Docker Desktop open and its containers stopped:

```sh
blooder import
blooder import volumes
blooder import images
```

The first one only shows the list. You can also copy one at a time: `blooder import NAME`.

- The originals are not changed or deleted.
- Anything already in Blooder with the same name is skipped, never replaced.
- A volume in use is not copied, because the copy of a running database may come out broken. Stop the container first.
- Volumes with no name are left out of `volumes`. Copy them by the long name shown in the list.
- Containers and networks are not copied. Create them again with `blooder up`.
- If the copy is interrupted, run the same command again. The half-done part is deleted.

Check your projects in Blooder. Only then uninstall Docker Desktop and run:

```sh
blooder start
docker context use blooder
```

`blooder start` also fixes the login: Docker Desktop leaves `docker` looking for a password keeper that is gone. The passwords are still in Windows, and you do not have to sign in again.

## A container talking to Windows

Use the name `host.docker.internal`. In Compose:

```yaml
services:
  app:
    image: my-image
    extra_hosts:
      - host.docker.internal:host-gateway
```

**Limit:** the container cannot reach Windows programs that only listen on `localhost` or `127.0.0.1`. In Docker Desktop this works; here it does not. The call fails or waits until it gives up.

To make it work:

1. Make the program listen on `0.0.0.0`. Many servers have an option such as `--host 0.0.0.0`.
2. Let the program through the Windows firewall. On `0.0.0.0`, other devices on your network can also reach it if the firewall lets them, so allow only what you need.

This applies to the Blooder engine on Windows, with WSL in the default network mode (NAT).

## Uninstall

- **Windows:** Settings, Apps, Blooder, Uninstall. It asks if you also want to delete the containers, images and volumes. If you say no, everything stays in `%LOCALAPPDATA%\Blooder`.
- **Linux:** `sudo apt remove blooder`. Docker and the containers stay in place.

## Where things are on Windows

| Folder | What is in it |
|---|---|
| `%LOCALAPPDATA%\Programs\Blooder` | The program |
| `%LOCALAPPDATA%\Blooder` | The engine, with containers, images and volumes |
| `%APPDATA%\Blooder` | The app settings |
