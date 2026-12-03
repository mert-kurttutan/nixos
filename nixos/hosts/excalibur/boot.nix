{ pkgs, ... }:

let
  commonKernelParams = [
    "acpi_backlight=native"
    "nvidia-drm.fbdev=1"
  ];
in

{
  boot.kernelPackages = pkgs.linuxPackages;

  # Known-good workaround for freezes on this 13th gen Intel system. It limits
  # deep idle states and may reduce battery life; keep it on the normal boot.
  boot.kernelParams = commonKernelParams ++ [
    "intel_idle.max_cstate=1"
    # "nvidia-drm.modeset=0"
    # "nvidia.NVreg_TemporaryFilePath=/var/tmp"
    # "nvidia.NVreg_PreserveVideoMemoryAllocations=1"
    # "initcall_blacklist=simpledrm_platform_driver_init"
  ];

  boot.kernel.sysctl = {
    "vm.dirty_writeback_centisecs" = 1500;
    "kernel.nmi_watchdog" = 0;
  };

  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=1
  '';

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
}
