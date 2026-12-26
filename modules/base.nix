{ pkgs, ... }:

{
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_US.UTF-8";

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    channel.enable = false;
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };
  nixpkgs.config.allowUnfree = true;

  zramSwap.enable = true;

  # The IDs match the owner of the existing /home.
  users.groups.mm-2103.gid = 1000;
  users.users.mm-2103 = {
    isNormalUser = true;
    uid = 1000;
    group = "mm-2103";
    description = "Mohsen Menem";
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "kvm"
      "input"
    ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
  programs.ssh.startAgent = true;
  programs.nix-ld.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };

  environment.systemPackages = with pkgs; [
    git
    ripgrep
    restic
    libnotify
    home-manager
  ];
}
