# List Homebrew formulae and casks that are installed but not in the Brewfile
# of the current nix-darwin system. With cleanup = "zap", the next activation
# uninstalls them.
#
# Usage: brew-extras

set -u

brewfile=$(grep -o "/nix/store/[^' ]*Brewfile" /run/current-system/activate | head -n 1)

if [ -z "$brewfile" ] || [ ! -r "$brewfile" ]; then
  printf 'cannot find the Brewfile of the current system\n' >&2
  exit 1
fi

# Brewfile entries can be tap-qualified (owner/tap/name), installed names are not.
listed() {
  sed -nE "s/^$1 \"([^\"]+)\".*/\1/p" "$brewfile" | sed 's#.*/##' | sort -u
}

extras() {
  comm -23 <(sort -u) <(listed "$1")
}

export HOMEBREW_NO_AUTO_UPDATE=1

formulae=$(brew leaves --installed-on-request | sed 's#.*/##' | extras brew)
casks=$(brew list --cask -1 | extras cask)

if [ -z "$formulae" ] && [ -z "$casks" ]; then
  printf 'everything installed is listed in %s\n' "$brewfile"
  exit 0
fi

if [ -n "$formulae" ]; then
  printf 'formulae:\n%s\n' "$formulae" | sed '2,$s/^/  /'
fi
if [ -n "$casks" ]; then
  printf 'casks:\n%s\n' "$casks" | sed '2,$s/^/  /'
fi
