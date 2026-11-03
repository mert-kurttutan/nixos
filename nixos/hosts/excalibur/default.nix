{
  imports = [
    ../../configuration.nix
    ./hardware-configuration.nix
    ./boot.nix
    ./gpu.nix
    ./hardware.nix
  ];

  networking.hostName = "excalibur";
}
