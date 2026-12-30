## Nix

Blood comes from `github:averagechris/blood-nix`. Use it in every repository instead of bare `blood new`, an install script, or a custom fetcher.

- **New repository:** run `git init`, then `nix flake init -t github:averagechris/blood-nix#app` (or `#lib`, `#workspace`), and rename `app`.
- **Existing `flake.nix`:** add `inputs.blood-nix = { url = "github:averagechris/blood-nix"; inputs.nixpkgs.follows = "nixpkgs"; };`, build with `blood-nix.lib.${system}.buildBloodPackage`, and set `devShells.default = blood-nix.lib.${system}.mkDevShell { src = ./.; };`.

Run `blood` as `nix develop -c blood` so the project's pinned compiler wins on `PATH`, and finish with `nix flake check`. Both follow the project's `toolchain:` pin, then its `package.lock`, then the default release. Change the pin with `blood toolchain use X.Y.Z`, and get newer releases with `nix flake update blood-nix`; the wrapper refuses `blood update`, `blood toolchain install`, and `blood toolchain default` (`BLOOD_TOOLCHAIN` defaults to `local`). After `blood pkg add`, commit `package.lock`; `buildBloodPackage` gets the packages from it without a hash. Workspaces, C libraries, WebAssembly, compiler versions, and external packages: [nix.md](references/nix.md).

Before a compiler upgrade, run `nix run github:averagechris/blood-nix#versions -- X.Y.Z` with the current version. Review each release and follow the [project upgrade guide](https://github.com/averagechris/blood-nix#upgrade-a-project).
