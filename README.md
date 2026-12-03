## Overview
This repository explores maximizing the use of [XMonad](https://xmonad.org/) for window management,
[Nix](https://nixos.org/learn/) for declarative package management and
[GNU Shepherd](https://shepherding.services/) for user service supervision
on [Ubuntu](https://ubuntu.com/) and [NixOS](https://nixos.org/) with the [fish shell](https://fishshell.com/)

## Install
```sh
curl -fsSL https://raw.githubusercontent.com/gapry/LinuxSetup/main/utils/install.sh | sh
```

## Usage

### System
```sh
make ubuntu                         # update apt, install Ubuntu packages, and configure group membership
make nixos                          # deploy etc/nixos to /etc/nixos and run nixos-rebuild switch
```

#### Packages 
```sh
make snap                           # install packages from the Snap list
make flatpak                        # configure Flathub and install packages from the Flatpak list
make curl                           # install coursier and the Temurin JVM
make pip                            # install Python CLI tools with pipx
make npm                            # install global npm packages
```

### Home Manager
```sh
make nixpkgs-init                   # initialize Home Manager
make nixpkgs-update                 # update flake inputs and apply Home Manager configuration
make nixpkgs-gc                     # remove unreferenced Nix store paths
make nixpkgs-remove-all-generations # delete old generations and collect garbage
make nixpkgs-channel-version        # show the configured nixpkgs version
make nixpkgs-show-generations       # list Home Manager generations
make nixpkg-bytehound               # build Bytehound and link it at ~/.local/share/bytehound
make nixpkg-graphite                # build Graphite with nixGL and link it at ~/.local/share/graphite-app
```

### Development
```sh
make local                          # back up and sync local home/ changes to $HOME for quick testing
make format                         # format *.nix with nixpkgs-fmt
make flake-lock                     # refresh both flake.lock files
make xmonad-test                    # recompile and test XMonad in Xephyr
```

### QEMU
```sh
make qemu-ubuntu                    # boot the Ubuntu QEMU environment
make qemu-ubuntu-test               # boot the Ubuntu VM and run install.sh against the working tree
make qemu-nixos                     # boot the NixOS QEMU environment
make qemu-nixos-test                # boot the NixOS VM and run install.sh against the working tree
```

## Architecture

### Ubuntu

```mermaid
flowchart TB
  Ubuntu["Ubuntu"] --> Desktop["X11 desktop<br/>~/.xsession"]
  Ubuntu --> Systemd["systemd --user"]
  Desktop --> XMonad["XMonad"]
  XMonad --> Apps["xmobar + GUI apps"]
  XMonad --> Alacritty["Alacritty"]
  Alacritty --> Fish["Fish"]
  Fish -.->|optional| Zellij["Zellij"]
  Systemd --> Shepherd["GNU Shepherd"]
  Shepherd --> Services["Auto-start: DNS, glances<br/>DNS uses cloudflared<br/>Other: PostgreSQL, MySQL,<br/>Redis, LiteLLM, OpenClaw"]

  classDef system fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px
  classDef tool fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px
  class Ubuntu,Desktop,Systemd,XMonad,Shepherd system
  class Apps,Alacritty,Fish,Zellij,Services tool
```

### NixOS

```mermaid
flowchart TB
  Repository["Repository<br/>etc/nixos/"] --> SystemConfig["/etc/nixos/"]
  Machine["Machine-specific<br/>configuration.nix +<br/>hardware-configuration.nix"] --> SystemConfig
  SystemConfig --> Rebuild["nixos-rebuild switch<br/>--flake /etc/nixos#linuxsetup"]
  Rebuild --> Flake["flake.nix<br/>imports configuration.nix<br/>and &lt;subdir&gt;/*.nix modules"]
  Flake --> Core["nix/: nix.nix, nix-ld.nix<br/>shell/: fish.nix<br/>network/: network.nix<br/>(NetworkManager +<br/>nm-applet)<br/>container/: docker.nix<br/>packages/: *.nix per tool"]
  Flake --> Desktop["wm/: xmonad.nix<br/>(XMonad + LightDM)<br/>desktop/: flatpak.nix<br/>input/: fcit5.nix<br/>audio/: audio.nix<br/>(PipeWire + volumeicon)<br/>font/: fonts.nix"]

  classDef tool fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px
  classDef config fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  classDef result fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  class Repository,Machine,Flake,Core,Desktop config
  class Rebuild tool
  class SystemConfig result
```

### Shared Home Layer

```mermaid
flowchart TB
  Install["utils/install.sh<br/>reads /etc/os-release"] --> Sync["sync home/ to $HOME<br/>back up existing files"]
  Sync --> OS{"Operating system"}
  OS --> Ubuntu["utils/os/ubuntu.sh<br/>apt, Snap, Flatpak"]
  OS --> NixOS["utils/os/nixos.sh<br/>/etc/nixos + nixos-rebuild"]
  Ubuntu --> Curl["pkgs/curl/curl.sh<br/>Coursier, Temurin<br/>+ CLI tools"]
  NixOS --> Curl
  Curl --> Switch["home-manager switch<br/>--impure"]
  Switch --> IsNixOS{"builtins.pathExists /etc/NIXOS"}
  IsNixOS -->|false| GenericLinux["targets.genericLinux<br/>nixGL (NVIDIA or Mesa)"]
  IsNixOS -->|true| Plain["Home Manager on NixOS<br/>no nixGL wrapping"]

  classDef tool fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px
  classDef config fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  classDef result fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  class Install,Sync,Ubuntu,NixOS,Curl,Switch tool
  class OS,IsNixOS config
  class GenericLinux,Plain result
```

### Package Management

```mermaid
flowchart TB
  Fish["Fish<br/>nixpkg_* functions"]
  Fish --> SwitchCmd["nixpkg_init: switch<br/>nixpkg_update:<br/>flake update + switch"]
  Fish --> GC["nixpkg_gc<br/>nix store gc"]
  GC --> Cleanup["collect unreachable paths<br/>(preserve GC roots)"]
  SwitchCmd -->|uses| Flake["flake.nix + flake.lock<br/>home.nix: root + free/<br/>+ unfree/<br/>nixpkgs, nixGL, unstable"]
  Flake -->|evaluated by| HomeManager["Home Manager<br/>switch"]
  HomeManager --> Nix["Nix<br/>build / fetch"]
  Nix --> Generation["Generation<br/>packages + files"]
  Generation --> Activate["activate"]
  Activate --> Profile["~/.nix-profile<br/>CLI tools"]
  Activate --> Config["config + units<br/>Redis / DB / Shepherd"]

  classDef system fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px
  classDef tool fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px
  classDef config fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  classDef result fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  class Fish,HomeManager,Nix system
  class SwitchCmd,GC,Activate tool
  class Flake config
  class Cleanup,Generation,Profile,Config result
```

## Testing

```mermaid
flowchart TB
  Make["Host<br/>make qemu-&lt;os&gt;-test"] --> Sync["sync_shared.sh<br/>worktree -><br/>tests/qemu/shared/<br/>LinuxSetup/ + test.log"]
  Sync --> QEMU["QEMU<br/>KVM + 9p shared directory"]
  QEMU --> Boot["Guest<br/>boot + autologin"]
  Boot --> Mount["mount 9p shared<br/>at /mnt/shared"]
  Mount --> Env["LINUXSETUP_DIR =<br/>/mnt/shared/LinuxSetup"]
  Env --> Install["run utils/install.sh<br/>from shared worktree"]
  Install --> Verify["verify fish, XMonad, Nix,<br/>Home Manager, Coursier<br/>and JVM"]
  Verify --> Result["LINUXSETUP TEST<br/>PASSED / FAILED<br/>tee /mnt/shared/test.log"]
  Result --> Log["Host<br/>tests/qemu/shared/test.log"]

  classDef system fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px
  classDef tool fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px
  classDef config fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  classDef result fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  class QEMU,Boot system
  class Make,Sync,Mount,Install,Verify tool
  class Env config
  class Result,Log result
```

### Ubuntu VM

```mermaid
flowchart TB
  Image["Default Ubuntu cloud image<br/>downloads/<br/>ubuntu-26.04-server-cloudimg-amd64.img"]
  Image -->|backing file| Disk[".cache/qemu/<br/>ubuntu-test.qcow2"]
  Config["tests/qemu/ubuntu/<br/>cloud-init-test.yaml"] -->|xorriso| Seed["ubuntu-test-seed.iso<br/>(cidata)"]
  Disk --> QEMU["QEMU<br/>-nographic"]
  Seed --> QEMU
  QEMU --> CloudInit["cloud-init (first boot only)<br/>sudoers, ttyS0 autologin,<br/>test trigger, 9p mount"]
  CloudInit --> Test["tests/qemu/ubuntu/<br/>guest-test.sh"]

  classDef system fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px
  classDef tool fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px
  classDef config fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  classDef result fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  class QEMU system
  class CloudInit,Test tool
  class Image,Config config
  class Disk,Seed result
```

### NixOS VM

```mermaid
flowchart TB
  Run["run.sh<br/>GTK + xterm login"] --> Build["tests/qemu/nixos/build.sh"]
  Test["test.sh<br/>linuxsetup.test + xterm test"] --> Build
  Build --> Flake["Prepare VM flake<br/>etc/nixos/ + test configs<br/>configuration.nix and<br/>hardware-configuration.nix"]
  Flake --> HomeManager["Prebuild Home Manager<br/>for tester"]
  HomeManager --> Paths["activation package +<br/>flake inputs<br/>LINUXSETUP_VM_PATHS -><br/>virtualisation.additionalPaths"]
  Paths --> NixBuild["nix build VM<br/>nixosConfigurations.linuxsetup<br/>.config.system.build.vm"]
  NixBuild --> VM[".cache/qemu/nixos/vm/bin/<br/>run-linuxsetup-qemu-vm"]
  VM --> Storage["Host kernel + initrd<br/>/nix/store via 9p (read-only)<br/>qcow2: guest writes<br/>no bootloader"]

  classDef system fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px
  classDef tool fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px
  classDef config fill:#161b22,stroke:#f0883e,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  classDef result fill:#0d1117,stroke:#58a6ff,color:#c9d1d9,stroke-width:2px,stroke-dasharray:6 3
  class Storage system
  class Run,Test,Build,HomeManager,NixBuild tool
  class Flake,Paths config
  class VM result
```

### VM Storage
Both VMs keep their disk between runs.
Delete the qcow2 under `.cache/qemu/` to start from a clean machine.
Shut the guest down with `sudo poweroff` so the Nix SQLite caches are flushed.

## Configuration
```
nvim ~/.env
```
```
ANTHROPIC_AUTH_TOKEN=<Your Key>

LITELLM_MASTER_KEY=<Same Key as ANTHROPIC_AUTH_TOKEN>

OPENCLAW_GATEWAY_TOKEN=
OPENCLAW_AGENTS_DEFAULTS_WORKSPACE=
OPENCLAW_CHANNELS_TELEGRAM_BOT_TOKEN=
OPENCLAW_CHANNELS_TELEGRAM_ALLOW_USERS_ID=
```

### GNU Shepherd

#### List all services
```fish
herd status
```

#### Usage
```text
herd [status | start | restart | stop] <service name>
```

#### Example
```
herd status glances
herd start glances
herd restart glances
herd stop glances
```

#### Restart Shepherd
```fish
systemctl --user restart shepherd
```

### XMonad

| Shortcut        | Description                         |
| --------------- | ----------------------------------- |
| `Super`         | X11 Mod4: left or right Windows key |
| `Super+W`       | Focus screen 0                      |
| `Super+E`       | Focus screen 1                      |
| `Super+Shift+W` | Move the focused window to screen 0 |
| `Super+Shift+E` | Move the focused window to screen 1 |
| `Super+S`       | Open Firefox                        |
| `Super+Enter`   | Open Alacritty                      |
| `Super+Space`   | Switch to the next layout           |
| `Super+Q`       | Recompile and restart XMonad        |
| `Super+P`       | Open the Rofi application launcher  |
| `Super+Shift+X` | Open the system menu                |

