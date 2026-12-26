{ pkgs, ... }:

{
  programs.steam.enable = true;
  programs.kdeconnect.enable = true;

  environment.systemPackages = with pkgs; [
    ghostty
    lutris
    keepassxc
    signal-desktop
    discord
    obsidian
    libreoffice
    qbittorrent
    pavucontrol
    gimp

    # The nixpkgs build of proton-vpn stops at its metadata check, because the
    # package is called proton-vpn and the wheel proton_vpn_gtk_app. Go back to
    # plain proton-vpn once that builds.
    (proton-vpn.overrideAttrs { dontCheckPythonMetadata = true; })

    # Zen is not in nixpkgs, so it stays a Flatpak. Mod+B in the Umbriel config
    # runs zen-browser, and this gives that name to the Flatpak.
    (writeShellScriptBin "zen-browser" ''
      exec flatpak run app.zen_browser.zen "$@"
    '')
  ];
}
