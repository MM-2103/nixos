{ config, pkgs, ... }:

{
  programs.umbriel.enable = true;

  # Umbriel's autostart launches the shell, so the systemd unit stays off.
  # The recommended services are NetworkManager, Bluetooth, UPower and
  # power-profiles-daemon.
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    cursorTheme = {
      package = pkgs.kdePackages.breeze;
      name = "breeze_cursors";
    };
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  hardware.bluetooth.enable = true;
  # bluez ships this unit, but NixOS ignores the [Install] section.
  systemd.user.services.mpris-proxy.wantedBy = [ "default.target" ];

  services.thermald.enable = true;
  services.udisks2.enable = true;
  services.flatpak.enable = true;

  # NixOS turns this on for every graphical session, and it pulls in 650 MB of
  # speech synthesis voices.
  services.speechd.enable = false;

  # Loads the Plasma platform theme, so Qt apps follow ~/.config/kdeglobals.
  qt = {
    enable = true;
    platformTheme = "kde";
  };
  # That theme draws its own file dialog unless this is set. With it, Qt apps
  # ask the portal, which hands the request to Luciole.
  environment.sessionVariables.PLASMA_INTEGRATION_USE_PORTAL = "1";

  # Mod+Return runs footclient, which needs the server socket.
  programs.foot.enable = true;
  systemd.packages = [ config.programs.foot.package ];
  systemd.user.sockets.foot-server.wantedBy = [ "graphical-session.target" ];

  # KWallet, unlocked with the login password. greetd checks passwords through
  # the login PAM service, so the rule goes there.
  security.pam.services.login.kwallet.enable = true;
  # The PAM module starts ksecretd, which then waits for the session
  # environment before it unlocks the wallet. Plasma sends it from a unit that
  # kwallet-pam keeps in share/, where systemd.packages does not look, so this
  # is a copy of that unit.
  systemd.user.services.kwallet-pam-init = {
    description = "Unlock KWallet with the login password";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init";
      Slice = "background.slice";
    };
  };

  # Luciole is the file manager, and its portal draws the file dialogs.
  # Umbriel's portal config picks it for the file chooser once it is installed.
  # Listing it as a portal also puts the app itself on the system path.
  xdg.portal.extraPortals = [ pkgs.luciole ];

  fonts.packages = [ pkgs.noto-fonts ];

  environment.systemPackages = with pkgs; [
    # Breeze supplies the Qt style and icons for the Plasma platform theme, the
    # matching GTK theme, and the cursor theme named in the Umbriel config.
    kdePackages.breeze
    kdePackages.breeze-icons
    kdePackages.breeze-gtk

    # ksecretd also serves the Secret Service, where Proton VPN, Signal and
    # the other apps keep their logins.
    kdePackages.kwallet
    kdePackages.kwalletmanager

    # Called by the Umbriel config: autostart, the media keys and bar-peek.sh.
    udiskie
    playerctl
    jq

    wl-clipboard
  ];
}
