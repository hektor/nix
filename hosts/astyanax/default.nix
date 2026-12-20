{
  inputs,
  pkgs,
  ...
}:

let
  meta = import ./meta.nix;
in
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.nixos-hardware.nixosModules.common-pc
    inputs.nixos-hardware.nixosModules.common-pc-ssd
    # inputs.nixos-hardware.nixosModules.lenovo-thinkpad-e14-intel-gen7 (not available yet?)
    ../../modules
    ../../modules/disko/zfs-encrypted-root.nix
  ];

  inherit (meta) host;

  hardware.facter.reportPath = ./facter.json;

  "ai-tools".enable = true;
  anki.enable = true;
  audio.enable = true;
  bluetooth.enable = true;
  bootloader.enable = true;
  desktop.niri.enable = true;
  git.enable = true;
  graphics = {
    enable = true;
    intel = {
      enable = true;
      model = "arc-140t";
    };
  };
  hardening.enable = true;
  keyboard.enable = true;
  localization.enable = true;
  lynis.enable = true;
  memory = {
    oom.enable = true;
    zram.enable = true;
  };
  my = {
    fonts.enable = true;
    stylix.enable = true;
    users.enable = true;
    yubikey = {
      enable = true;
      pam.enable = false;
    };
  };
  networking.enable = true;
  sandboxing.enable = true;
  secrets.enable = true;
  ssh.enable = true;
  storage.enable = true;
  readings = {
    enable = true;
    peers = [
      "andromache"
      "boox"
    ];
  };
  taskwarrior.enable = true;
  wol.wakes = [ "andromache" ];
  zfs.enable = true;

  disko.devices.disk.root.device = "/dev/disk/by-id/nvme-KBG6AZNT1T02_LA_KIOXIA_7F3PSD56Z35V";

  secrets.nix = [ "signing-key" ];
  restic-backup.enable = true;
  tailscale.enable = true;
  desktop.ly.enable = true;
  docker.enable = true;
  nfc.enable = true;

  hardware.cpu.intel.updateMicrocode = true;

  networking = {
    hostId = "5f0bde3c";
    useDHCP = false;
    useNetworkd = true;
  };

  systemd.network = {
    networks."40-wlan0" = {
      matchConfig.Name = "wlan0";
      networkConfig.DHCP = "yes";
    };
    wait-online.anyInterface = true;
  };

  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  services = {
    fwupd.enable = true;
    locate = {
      enable = true;
      package = pkgs.plocate;
    };
    tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

        CPU_MIN_PERF_ON_AC = 0;
        CPU_MAX_PERF_ON_AC = 100;
        CPU_MIN_PERF_ON_BAT = 0;
        CPU_MAX_PERF_ON_BAT = 20;
      };
    };
  };
}
