{
  description = "NixOS configuration";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

  outputs =
    { nixpkgs, ... }:
    {
      nixosConfigurations."MM-2103-Laptop" = nixpkgs.lib.nixosSystem {
        modules = [ ./hosts/laptop ];
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
    };
}
