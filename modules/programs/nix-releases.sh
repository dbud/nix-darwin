# Report the newest published release branch for each pinned flake input, and
# whether it is newer than the pin in flake.nix.
#
# Usage: nix-releases [path/to/flake.nix]

set -u

flake="${1:-$HOME/.config/nix-darwin/flake.nix}"

if [ ! -r "$flake" ]; then
  printf 'cannot read %s\n' "$flake" >&2
  exit 1
fi

version_of() {
  grep -oE '[0-9]+\.[0-9]+' | head -n 1
}

# Version of the newest branch that matches the glob and ends in a version
# number, such as nixpkgs-26.11 but not nixpkgs-26.11-darwin.
newest_release() {
  git ls-remote --heads "https://github.com/$1" "refs/heads/$2" |
    sed 's|.*refs/heads/||' |
    grep -E '[0-9]+\.[0-9]+$' |
    grep -oE '[0-9]+\.[0-9]+$' |
    sort -V |
    tail -n 1
}

report() {
  repo=$1
  glob=$2
  regex=$3
  release_glob=${4:-}

  current=$(grep -oE "$regex" "$flake" | head -n 1)
  newest=$(
    git ls-remote --heads "https://github.com/$repo" "refs/heads/$glob" |
      sed 's|.*refs/heads/||' |
      sort -V |
      tail -n 1
  )

  name=${repo##*/}
  if [ -z "$current" ]; then
    printf '%-14s no pin found\n' "$name"
  elif [ "$current" = "$newest" ]; then
    pending=""
    if [ -n "$release_glob" ]; then
      current_version=$(printf '%s\n' "$current" | version_of)
      released=$(newest_release "$repo" "$release_glob")
      top=$(printf '%s\n%s\n' "$current_version" "$released" | sort -V | tail -n 1)
      if [ -n "$released" ] && [ "$top" != "$current_version" ]; then
        pending=", $released released, darwin branch pending"
      fi
    fi
    printf '%-14s %s (up to date%s)\n' "$name" "$current" "$pending"
  else
    printf '%-14s %s -> %s (new release)\n' "$name" "$current" "$newest"
  fi
}

report NixOS/nixpkgs 'nixpkgs-*-darwin' 'nixpkgs-[0-9][0-9.]*-darwin' 'nixpkgs-[0-9]*'
report nix-darwin/nix-darwin 'nix-darwin-*' 'nix-darwin-[0-9][0-9.]*'
report nix-community/home-manager 'release-*' 'release-[0-9][0-9.]*'
