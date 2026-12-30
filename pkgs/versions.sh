#!/usr/bin/env bash
read -ra versions <<< "$BLOOD_VERSIONS"
latest="${versions[-1]}"
current="${1-$BLOOD_DEFAULT}"
current="${current#v}"
if (( $# > 1 )) || [[ -z "$current" || "$current" == *[[:space:]]* || " $BLOOD_VERSIONS " != *" $current "* ]]; then
  echo "Pass your current Blood version. Available versions: $BLOOD_VERSIONS" >&2
  exit 2
fi

echo "Available: $BLOOD_VERSIONS"
echo "Default: $BLOOD_DEFAULT    Minimum without opt-in: $BLOOD_MINIMUM"
if [[ "$current" == "$latest" ]]; then
  echo "Blood $current is the newest version in this catalog."
  exit 0
fi

repo=https://github.com/anomalyco/blood
echo
echo "Changes from $current to $latest"
echo "$repo/compare/v$current...v$latest"
echo "For skipped versions or missing migration and API files, see $repo/releases"
found=false
for version in "${versions[@]}"; do
  if [[ "$version" == "$current" ]]; then
    found=true
  elif [[ "$found" == true ]]; then
    echo
    echo "Blood $version"
    echo "  Release notes   $repo/releases/tag/v$version"
    echo "  Migration guide $repo/releases/download/v$version/UPGRADE.md"
    echo "  API changes     $repo/releases/download/v$version/api-diff.txt"
  fi
done

echo
echo "Review breaking changes before switching. Skip upstream's blood update command."
echo "Refresh the catalog with nix flake update blood-nix."
echo "To select $latest in a project using the templates, run:"
echo "  nix develop \"git+file://\$PWD\" -c blood toolchain use $latest"
echo "Reopen the shell, check package.lock and run nix flake check."
echo "Editor plugins, the grammar and blood-ui follow the fork default ($BLOOD_DEFAULT)."
echo "https://github.com/averagechris/blood-nix#upgrade-a-project"
