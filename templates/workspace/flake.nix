{
  description = "Blood workspace";

  inputs.blood-nix.url = "github:averagechris/blood-nix";
  inputs.nixpkgs.follows = "blood-nix/nixpkgs";

  outputs = {
    self,
    nixpkgs,
    blood-nix,
  }: let
    forAllSystems = nixpkgs.lib.genAttrs (builtins.attrNames blood-nix.packages);
  in {
    packages = forAllSystems (system: {
      default = blood-nix.lib.${system}.buildBloodPackage {
        pname = "app";
        version = "0.1.0";
        src = blood-nix.lib.${system}.projectSource ./.;
        entry = "app.main";
        doLint = true;
      };
    });

    checks = forAllSystems (system: {
      inherit (self.packages.${system}) default;
    });

    devShells = forAllSystems (system: {
      default = blood-nix.lib.${system}.mkDevShell {src = ./.;};
    });
  };
}
