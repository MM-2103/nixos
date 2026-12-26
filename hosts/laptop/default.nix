{ pkgs, ... }:

let
  btrfsOptions = [
    "compress=zstd:1"
    "noatime"
  ];
in
{
  imports = [
    ./hardware-configuration.nix
    ./nvidia.nix
    ../../modules/base.nix
    ../../modules/desktop.nix
    ../../modules/apps.nix
    ../../modules/containers.nix
  ];

  networking.hostName = "MM-2103-Laptop";

  # The newest kernel instead of the LTS one NixOS picks by default. When the
  # NVIDIA driver does not support a new kernel yet, nixpkgs marks it broken
  # and the rebuild stops with an error before anything changes.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # nixos-generate-config only records the subvolume, so the rest is added here.
  fileSystems."/".options = btrfsOptions;
  fileSystems."/nix".options = btrfsOptions;
  fileSystems."/home".options = btrfsOptions;

  # btrfs can only trim if LUKS passes discards through.
  boot.initrd.luks.devices.crypt.allowDiscards = true;

  # Fedora mounted /home at /var/home. Podman's database and a few old configs
  # still hold that path.
  systemd.tmpfiles.rules = [ "L /var/home - - - - /home" ];

  # The range Fedora assigned. The existing rootless container storage is owned
  # by these IDs.
  users.users.mm-2103 = {
    autoSubUidGidRange = false;
    subUidRanges = [
      {
        startUid = 524288;
        count = 65536;
      }
    ];
    subGidRanges = [
      {
        startGid = 524288;
        count = 65536;
      }
    ];
  };

  # Debris in the headphone jack makes the codec report headphones as plugged
  # in, which mutes the speakers. Marking pin 0x21 as not connected stops that.
  systemd.services.alc295-disable-headphone-jack = {
    description = "Retask ALC295 pin 0x21 (headphone jack) as not-connected";
    wantedBy = [ "multi-user.target" ];
    wants = [ "sound.target" ];
    after = [ "sound.target" ];
    before = [ "display-manager.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      for h in /sys/class/sound/hwC*D*; do
        [ -e "$h/vendor_id" ] || continue
        [ "$(cat "$h/vendor_id")" = "0x10ec0295" ] || continue
        echo "0x21 0x411111f0" > "$h/user_pin_configs"
        echo 1 > "$h/reconfig"
        exit 0
      done
    '';
  };

  system.stateVersion = "26.11";
}
