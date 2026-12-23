#!/usr/bin/env nu

const flake_dir = path self nixos
const codex_wrapper_dir = path self "dotfiles/.local/bin"
const target_dir = "/etc/nixos"
const host = "excalibur"

def main [
  --update-flake # Update flake inputs before syncing and rebuilding.
] {
  if $update_flake {
    print $"Updating flake inputs in ($flake_dir)"
    nix flake update --flake $flake_dir
  } else {
    print "Skipping flake input update"
  }

  print $"Formatting Nix files in ($flake_dir)"
  cd $flake_dir
  nix fmt .

  print $"Syncing ($flake_dir) to ($target_dir)"
  sudo rsync -a --delete $"($flake_dir)/" $"($target_dir)/"
  # --exclude='flake.lock'

  print $"Rebuilding ($host) from ($target_dir)"
  sudo nixos-rebuild switch --flake $"($target_dir)#($host)"

  let bin_dir = ($env.HOME | path join ".local" "bin")
  mkdir $bin_dir
  for wrapper in ["codex-personal" "codex-work"] {
    let source = ($codex_wrapper_dir | path join $wrapper)
    let target = ($bin_dir | path join $wrapper)
    print $"Installing ($target)"
    cp --force $source $target
    chmod 755 $target
  }

  print "Removing old NixOS generations"
  sudo nix-collect-garbage -d

  print "Setting the current system as the next boot configuration"
  sudo /run/current-system/bin/switch-to-configuration boot
}
