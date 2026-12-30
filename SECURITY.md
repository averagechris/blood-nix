# Security

Contact [the fork maintainer](https://github.com/averagechris) privately about packaging issues. Keep details out of public issues and pull requests.

Report vulnerabilities in the Blood compiler, standard library or packages to [anomalyco/blood](https://github.com/anomalyco/blood).

Only the latest commit on `main` gets fixes.

Each Blood release is pinned in `pkgs/releases.json` by commit and SHA-256 hash. Before the updater writes an entry, `gh release verify` checks GitHub's signed attestation for the release. The commit and archive hashes come from that attestation. This detects a tag or download that changed after publication, but not a release that was compromised before it.

The scheduled job automatically adds release records after checking the compiler, grammar and managed skill on each platform. This checks packaging and version consistency. It does not audit upstream code, review the skill's instructions or run the optional compiler rebuild. A maintainer changes the default and security floor separately.

Review the flake revision, nixpkgs input and project lock before allowing direnv. The compiler, standard library and raw skill come from the same upstream release. Read the skill before enabling it for an agent. The managed variant replaces installation instructions and adds local guidance. It still contains upstream instructions.

The [source comparison](README.md#rebuild-a-release-from-source) tests compiler output using a pinned seed. It does not reproduce the distributed archive or verify its bundled tools. Nix also relies on the configured substituters and signing keys. This flake adds none.

Review third-party Git URLs and commits in `package.lock`. Nix can fetch them during evaluation. Offline compilation assumes those inputs are already available. Entering a development shell can populate the local package cache. Set `seedDeps = false` to skip that step.
