# Introduction
This projects is to store my flake config for my local development machine so that I can have
a version controlled system for my local tools
The intended workflow is to update here (controlled with git), then run the system update workflow:

`./update-system.nu`

This syncs the repo config to `/etc/nixos`, runs `sudo nixos-rebuild switch --flake /etc/nixos#excalibur`, removes old NixOS generations, and sets the current system as the next boot configuration.

To also update the flake inputs in `nixos/` before rebuilding:

`./update-system.nu --update-flake`

## NixOS hosts

`nixos/hosts/excalibur/` contains this machine's hardware scan, boot and GPU
settings, and hostname. Shared settings remain in `nixos/configuration.nix` and
`nixos/modules/`. The flake exposes this machine as `nixosConfigurations.excalibur`.

For another machine, generate its own `hardware-configuration.nix`, add a new
directory under `nixos/hosts/`, and give it a separate `nixosConfigurations`
entry in `nixos/flake.nix`.

## Separate Codex accounts

Run `./update-system.nu` to install Codex through Nix and copy the shell
wrappers from `dotfiles/.local/bin/` to `~/.local/bin/`.
The wrappers are installed directly by Nushell, without a Nix package.
The dotfile installers also include it. Keep `~/.local/bin` on your shell's
`PATH`.

```bash
codex-personal login    # Sign in to your personal account.
codex-work login        # Sign in to your work account.
codex-personal login status
codex-work login status
```

Use `codex-personal` for personal work and `codex-work` for work. Both wrappers
explicitly set `CODEX_HOME` (`~/.codex` and `~/.codex-work`, respectively) and
`cli_auth_credentials_store="file"`. Credentials are saved in each directory's
`auth.json`. Keep these files private.
Both commands use the same Codex package with NixOS audio support.
Plain `codex` inherits `CODEX_HOME`, so running it from a work session can select
the work account. Use the explicit wrappers to keep account selection reliable.
The work directory starts with its own settings, login, and session history;
personal credentials and configuration are not copied. Work-specific settings
belong in `~/.codex-work/config.toml`. Run `codex-work logout` to sign out of
the work account independently.

## Terminal workflow shortcuts

Install the executable helper scripts into `~/.local/bin`:

```bash
nu scripts/utils/sync-local-bin.nu
```

The `work` command provides short, memorable entry points for the remote
development and local VM workflows:

```text
work codespace connect [owner/repository]
work codespace setup
work tt build
work vm list
work vm start <name>
work vm stop <name>
work vm console <name>
```

Run `work help` to see the available commands.

## Remote dotfile install without Nix

For a non-Nix remote machine, install the dotfiles with:

```bash
curl -fsSL https://raw.githubusercontent.com/mert-kurttutan/nixos/main/scripts/utils/install-dotfiles-remote.nu \
  | nu -c 'source /dev/stdin; main'
```

The script clones this repo into a temporary directory, copies `dotfiles/` into `$HOME`, skips `dotfiles/backups/`, downloads the Zellij sidebar plugin, patches the plugin path for the remote user's home directory, and removes the temporary clone afterward.

Required remote commands:

```bash
git curl nu
```

## GitHub Codespace user environment

The Codespace connection workflow is provided by:

```bash
nu scripts/connect-github-codespace.nu mert-kurttutan/codespace-tools
```

After connecting to the standard Codespace image, run:

```bash
bash scripts/utils/install-nushell.sh
```

The same setup can be run without copying repository files into the target
project after the scripts are published:

```bash
curl -fsSL https://raw.githubusercontent.com/mert-kurttutan/nixos/main/scripts/utils/install-nushell.sh | bash
curl -fsSL https://raw.githubusercontent.com/mert-kurttutan/nixos/main/scripts/setup-remote-vm.nu | nu -c 'source /dev/stdin; main'
exec bash -l
nix --version
nu --version
codex --version
agy --version
```

The setup installs single-user Nix, enables flakes, and installs the shared
tools from `nixos/common/flake.nix`, including Codex and the Antigravity CLI
(`agy`). It does not modify
the Tenstorrent project.

The remote VM setup also installs the repository dotfiles and copies the
Codex skills from `.agents/skills/` into the user's Codex skills directory.
By default it removes the inherited global `LD_LIBRARY_PATH` from future Bash
and Nushell sessions; pass `--preserve-project-environment` when running locally
inside a project-specific environment.

Override the source repo or branch if needed:

```bash
curl -fsSL https://raw.githubusercontent.com/mert-kurttutan/nixos/main/scripts/utils/install-dotfiles-remote.nu \
  | NIXOS_CONF_REPO_URL=https://github.com/mert-kurttutan/nixos.git NIXOS_CONF_REPO_REF=main nu
```
