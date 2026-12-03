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
  Ubuntu["Ubuntu"] --> Desktop["DESKTOP (X11)"]
  Ubuntu --> Systemd["systemd --user"]
  Desktop --> Xsession["~/.xsession"]
  Xsession --> XMonad["XMonad"]
  XMonad --> Xmobar["xmobar"]
  XMonad --> GUI["GUI"]
  XMonad --> Alacritty["Alacritty"]
  Alacritty --> Fish["Fish"]
  Fish --> Zellij["Zellij"]
  Systemd --> Shepherd["Shepherd"]
  Shepherd --> PostgreSQL["PostgreSQL"]
  Shepherd --> MySQL["MySQL"]
  Shepherd --> Redis["Redis"]
  Shepherd --> Cloudflared["cloudflared"]
  Shepherd --> LiteLLM["LiteLLM"]
```

### NixOS

```mermaid
flowchart TB
  subgraph NixOS["NixOS"]
    Repository["etc/nixos (repository)"] --> SystemConfig["/etc/nixos"]
    SystemConfig --> Rebuild["nixos-rebuild switch --flake #linuxsetup"]
    Rebuild --> Flake["flake.nix<br/>imports every &lt;subdir&gt;/*.nix module"]
    Flake --> Nix["nix/<br/>nix.nix<br/>nix-ld.nix"]
    Flake --> Shell["shell/<br/>fish.nix"]
    Flake --> WM["wm/<br/>xmonad.nix<br/>lightdm"]
    Flake --> Desktop["desktop/<br/>flatpak.nix"]
    Flake --> Input["input/<br/>fcitx5.nix"]
    Flake --> Audio["audio/<br/>pipewire<br/>volumeicon"]
    Flake --> Font["font/<br/>fonts.nix"]
    Flake --> Network["network/<br/>NetworkManager<br/>nm-applet"]
    Flake --> Container["container/<br/>docker.nix"]
    Flake --> Packages["packages/<br/>one *.nix per tool"]
    Flake --> Machine["configuration.nix + hardware-configuration.nix<br/>(machine specific, kept out of the repo)"]
  end
```

### Shared Home Layer

```mermaid
flowchart TB
  Install["utils/install.sh<br/>reads /etc/os-release"]
  Install --> Ubuntu["ubuntu<br/>utils/os/ubuntu.sh<br/>apt / snap / flatpak"]
  Install --> NixOS["nixos<br/>utils/os/nixos.sh<br/>/etc/nixos + nixos-rebuild"]
  Ubuntu --> Curl["pkgs/curl/curl.sh<br/>coursier + Temurin JVM"]
  NixOS --> Curl
  Curl --> Sync["home/ -> $HOME (sync_file)"]
  Sync --> Switch["home-manager switch --impure"]
  Switch --> IsNixOS{"builtins.pathExists /etc/NIXOS"}
  IsNixOS -->|false| GenericLinux["targets.genericLinux<br/>nixGL (nvidia | mesa)"]
  IsNixOS -->|true| Plain["plain Home Manager<br/>no nixGL wrapping"]
```

### Package Management

```mermaid
flowchart TB
  Fish["Fish<br/>nixpkg_* functions"]
  Fish --> Init["nixpkg_init<br/>home-manager switch"]
  Fish --> Update["nixpkg_update<br/>flake update + hm switch"]
  Fish --> GC["nixpkg_gc<br/>nix store gc"]
  GC --> Unreferenced["unreferenced paths<br/>(keeps GC roots)"]
  Init --> HomeManager["Home Manager<br/>switch"]
  Update --> HomeManager
  Flake["flake.nix + flake.lock<br/>home.nix -> *.nix<br/>nixpkgs / nixGL / unstable"] --> HomeManager
  HomeManager --> Nix["Nix<br/>build / fetch"]
  Nix --> Generation["Generation<br/>packages + files"]
  Generation --> Activate["activate"]
  Activate --> Profile["~/.nix-profile<br/>CLI tools"]
  Activate --> Config["config + units<br/>Redis / DB / Shepherd"]
```

## Testing

```mermaid
flowchart LR
  subgraph Host["host"]
    Make["make qemu-&lt;os&gt;-test"] --> Sync["sync_shared.sh<br/>worktree -> tests/qemu/shared/<br/>LinuxSetup/ + test.log"]
    Sync --> QEMU["qemu-system-x86_64<br/>-virtfs shared (9p)<br/>-enable-kvm"]
    Log["tests/qemu/shared/test.log"]
  end
  subgraph Guest["guest"]
    Boot["boot"] --> Login["autologin"]
    Login --> Mount["mount 9p shared -> /mnt/shared"]
    Mount --> Env["LINUXSETUP_DIR=/mnt/shared/LinuxSetup"]
    Env --> Install["sh /mnt/shared/LinuxSetup/utils/install.sh"]
    Install --> Verify["verify fish / nix / HM / cs"]
    Verify --> Result["tee /mnt/shared/test.log<br/>LINUXSETUP TEST PASSED | FAILED"]
  end
  QEMU --> Boot
  Result --> Log
```

### Ubuntu VM

```mermaid
flowchart TB
  Image["downloads/ubuntu-26.04-server-cloudimg-amd64.img"]
  Image -->|backing file| Disk[".cache/qemu/ubuntu-test.qcow2"]
  Config["tests/qemu/ubuntu/cloud-init-test.yaml"] --> Seed["xorriso -> seed.iso (cidata)"]
  Disk --> QEMU["qemu -nographic"]
  Seed --> QEMU
  QEMU --> CloudInit["cloud-init (first boot only)<br/>sudoers, ttyS0 autologin,<br/>/etc/profile.d trigger, fstab 9p"]
  CloudInit --> Test["tests/qemu/ubuntu/guest-test.sh"]
```

### NixOS VM

```mermaid
flowchart TB
  Build["tests/qemu/nixos/build.sh"]
  Build --> Config["etc/nixos + tests/qemu/nixos/{configuration,hardware-configuration}.nix"]
  Config --> NixBuild["nix build .#nixosConfigurations.linuxsetup.config.system.build.vm"]
  Build --> HomeManager["Home Manager for user tester prebuilt on host"]
  HomeManager --> Paths["closure + flake inputs -> LINUXSETUP_VM_PATHS"]
  Paths --> AdditionalPaths["virtualisation.additionalPaths"]
  NixBuild --> VM[".cache/qemu/nixos/vm/bin/run-linuxsetup-qemu-vm"]
  AdditionalPaths --> VM
  VM --> Storage["kernel + initrd from host store, host /nix/store over 9p (ro)<br/>qcow2 holds guest writes only, no bootloader"]
  Storage --> Run["run.sh<br/>GTK window, xterm login shell"]
  Storage --> Test["test.sh<br/>QEMU_KERNEL_PARAMS=linuxsetup.test, xterm runs the test"]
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

