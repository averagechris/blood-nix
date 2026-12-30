{
  self,
  lib,
  nixpkgs,
  runCommand,
  stdenv,
}: let
  inherit (stdenv.hostPlatform) system;

  outputsOf = path: let
    template = import (path + "/flake.nix");
    outputs =
      assert lib.assertMsg (template.inputs.blood-nix.url == "github:averagechris/blood-nix") "wrong blood-nix input in ${toString path}";
      assert lib.assertMsg (template.inputs.nixpkgs.follows == "blood-nix/nixpkgs") "unexpected nixpkgs in ${toString path}";
        template.outputs {
          inherit nixpkgs;
          self = outputs;
          blood-nix = self;
        };
  in
    outputs;

  templates = lib.mapAttrs (_: template: outputsOf template.path) (removeAttrs self.templates ["default"]);
  filtered = self.lib.${system}.projectSource (lib.cleanSource self.templates.app.path);
  packages = lib.mapAttrs (_: outputs: outputs.packages.${system}.default) templates;
  attributes = lib.concatMapAttrsStringSep "\n" (_: outputs: "${outputs.checks.${system}.default} ${outputs.devShells.${system}.default}") templates;
in
  runCommand "blood-templates-check" {inherit attributes;} ''
    test ! -e ${filtered}/flake.nix
    test -f ${filtered}/package.blood
    test "$(${lib.getExe packages.app})" = "hello, app"
    test "$(${lib.getExe packages.workspace})" = "hello, workspace"
    for source in ${lib.concatMapStringsSep " " (package: toString package.src) (lib.attrValues packages)}; do
      for file in AGENTS.md .envrc .gitignore flake.nix flake.lock; do
        test ! -e "$source/$file"
      done
    done
    cmp ${packages.lib}/share/blood/greeting/lib.blood ${self.templates.lib.path}/lib.blood
    for template in ${self.templates.app.path} ${self.templates.lib.path} ${self.templates.workspace.path}; do
      grep -Fxq 'watch_file flake.nix flake.lock workspace.blood package.blood package.lock' "$template/.envrc"
      grep -Fxq 'use flake "git+file://$PWD"' "$template/.envrc"
      grep -Fq 'mkDevShell {src = ./.;}' "$template/flake.nix"
      for instruction in 'github:averagechris/blood-nix#versions' '$BLOOD_NIX_SKILL/SKILL.md' 'nix develop' 'blood check' 'blood test' 'nix flake check' 'nix build --no-link' package.lock; do
        grep -Fq "$instruction" "$template/AGENTS.md"
      done
    done
    touch "$out"
  ''
