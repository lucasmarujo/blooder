<div align="center">

<img src="src/assets/Blooder-Manta.svg" alt="Blooder: a manta ray inside a red drop" width="160">

# Blooder

**A light, native Docker desktop app for Windows and Linux.**

Written in [Blood](https://github.com/anomalyco/blood). No Electron, no webview.

[![Release](https://img.shields.io/github/v/release/lucasmarujo/blooder?color=c52b30)](https://github.com/lucasmarujo/blooder/releases)
![Platforms](https://img.shields.io/badge/platforms-Windows%20%7C%20Linux-555)
![Price](https://img.shields.io/badge/price-free-3fb950)

[Download](https://github.com/lucasmarujo/blooder/releases) · [Get started](#get-started) · [Benchmarks](#how-light-is-it) · [Limits](#good-to-know) · [Português](README.pt-BR.md)

<img src="docs/assets/app-dark.png" alt="The Blooder container list in the dark theme, with sample data" width="820">

</div>

> [!WARNING]
> **Blooder is still in testing.** Expect rough edges.

## Why Blooder

- **Light.** Its Windows processes use 106 MB of memory with no containers running. Docker Desktop's used 747 MB on the same PC. [See how we measured](#how-light-is-it).
- **Small.** The Windows installer is 2.2 MB. The engine is downloaded the first time you turn it on.
- **Works with what you have.** `docker` and `docker compose` keep working. Blooder can also show the containers of a Docker you already use.
- **Quiet.** Close the window with no containers running, and the engine goes to sleep after 10 minutes. It wakes up when something calls it.
- **Easy to try.** `blooder import` copies your volumes and images from Docker Desktop. The originals are not changed.

## What it does

| | |
|---|---|
| **Containers** | Start, stop, restart and remove, with CPU, memory, logs and a terminal |
| **Compose** | Projects grouped in the list. Start one with `blooder up` and take it down with `blooder down` |
| **Images, volumes, networks** | Browse them and see which containers use each one |
| **Cleanup** | See how much space you can free, and choose what goes |
| **Interface** | English and Brazilian Portuguese, light and dark themes, keyboard and screen reader support |

## Get started

### Windows 10 or 11 (64-bit)

1. Download `Blooder-0.4.0-windows-x64.exe` from [Releases](https://github.com/lucasmarujo/blooder/releases) and open it.
2. In Blooder, open **Settings**. Under **Engine**, choose **Blooder engine**.
3. Open a new terminal and run:

```sh
docker context use blooder
docker run hello-world
```

Blooder starts in the language of your Windows. You can change it in **Settings**, under **Language**.

You need WSL 2. If you do not have it, run `wsl --install --no-distribution` as administrator and restart.

The installer is not signed yet, so Windows may show "Unknown publisher". [Check the file](https://github.com/lucasmarujo/blooder/blob/v0.4.0/docs/install.md#check-the-file) before you open it.

### Linux (x86-64)

Blooder uses the Docker already on your computer. Version 0.4.0 has not been tested on Linux yet, so use the `.deb` or `.tar.gz` from [0.1.0](https://github.com/lucasmarujo/blooder/releases/tag/v0.1.0), which is only in Portuguese:

```sh
sudo apt install ./blooder_0.1.0_amd64.deb
```

See the [full install guide](https://github.com/lucasmarujo/blooder/blob/v0.4.0/docs/install.md).

## How light is it?

Same PC, same day, no containers running. Each app was freshly opened with its window open, one at a time, and measured after 90 seconds. Median of 3 rounds:

| | Blooder 0.2.0 | Docker Desktop 4.94.0 |
|---|---:|---:|
| Memory of all its Windows processes | **106 MB** | 747 MB |
| Memory of the WSL virtual machine | **1,078 MB** | 1,964 MB |
| Program folder | **6.1 MB** | 3,335 MB |

The first row leaves out the virtual machine. Docker Desktop's virtual machine shrinks when idle: it was at 882 MB after about 7 minutes.

Blooder's folder does not include its engine and `docker` commands. They are downloaded on first use, up to about 234 MB.

We measured this ourselves, on one PC. The [method, limits and raw numbers](docs/medicao-2026-12-30.md) are in the repo (in Portuguese), and so is [the script](tools/medir/comparar.ps1). [Other measurements](docs/medicoes.md) include the cases where Docker Desktop did better.

## How it works

| System | Where containers run |
|---|---|
| Windows | In Blooder's own WSL 2 distribution |
| Linux | Directly on the system, with no virtual machine |

The app, the engine bridge and the command line are written in Blood, and the window is drawn on the GPU. Containers run on [Moby](https://github.com/moby/moby), Docker's open source engine, with containerd and runc.

## Command line

| Command | What it does |
|---|---|
| `blooder up [file or folder]` | Starts a Compose project |
| `blooder down [file or folder]` | Removes its containers and keeps the volumes |
| `blooder status` | Shows which engine is on |
| `blooder disk` | Shows the space in use |
| `blooder doctor` | Finds problems and says how to fix them |
| `blooder start` / `blooder stop` | Turns the engine on or off (Windows) |
| `blooder import` | Lists what can be copied from Docker Desktop (Windows) |

## Good to know

- **No macOS version yet.** It is a [future phase](docs/planejamento.md#fase-6-macos-futura), with no date.
- **Podman support is new.** It is in the Windows version and was tested with Podman 6.2.1. [How to use it and its limits](https://github.com/lucasmarujo/blooder/blob/v0.4.0/docs/install.md#podman).
- **On Windows, containers cannot reach programs that only listen on `localhost`.** Docker Desktop can do this. [Here is the workaround](https://github.com/lucasmarujo/blooder/blob/v0.4.0/docs/install.md#a-container-talking-to-windows).
- **`blooder import` does not copy containers or networks.** Create them again with `blooder up`.
- **Blood is pre-alpha**, and it changes between versions.

Want Blooder in your language? See [how to add one](docs/languages.md).

Found a problem? [Open an issue](https://github.com/lucasmarujo/blooder/issues).

## License

**Free to install and use**, at home or at work. Blooder is not open source: you may not copy, redistribute, modify or sell it. The [LICENSE](LICENSE) has the full terms, in Portuguese and English. Third-party parts keep [their own licenses](pkg/app/licenses).

Blooder is an independent project with no ties to Docker, Inc. Docker and Docker Desktop are trademarks of Docker, Inc.
