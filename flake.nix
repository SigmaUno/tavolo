{
  description = "Tavolo database client for Nix and NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      tavolo = pkgs.callPackage ./nix/package.nix { };
    in
    {
      packages.${system} = {
        inherit tavolo;
        default = tavolo;
      };

      apps.${system}.default = {
        type = "app";
        program = "${tavolo}/bin/tavolo";
        meta.description = tavolo.meta.description;
      };

      # Nixpkgs already has an unrelated Evernote client named "tavolo".
      overlays.default = final: _prev: {
        tavolo-database = final.callPackage ./nix/package.nix { };
      };

      checks.${system} = {
        package = tavolo;
        runtime = pkgs.callPackage ./nix/check.nix { inherit tavolo; };
        formatting = pkgs.runCommand "tavolo-nix-formatting" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
          nixfmt --check ${./flake.nix} ${./nix/package.nix} ${./nix/check.nix}
          touch "$out"
        '';
      };

      formatter.${system} = pkgs.nixfmt-tree;
    };
}
