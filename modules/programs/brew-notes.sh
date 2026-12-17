# Show GitHub release notes for outdated Homebrew formulae and casks, from the
# installed version up to the version Homebrew would install.
#
# Usage: brew-notes [name...]
#
# Needs a logged-in gh. Packages without a GitHub repo list their homepage.

set -u

export HOMEBREW_NO_AUTO_UPDATE=1

# Strips a tag prefix such as "v" or "release-", a formula revision ("_1") and
# a cask build number (",1234").
plain_version() {
  sed -E 's/^[^0-9]*//; s/_[0-9]+$//; s/,.*$//'
}

github_repo() {
  grep -oE 'github\.com/[^/]+/[^/#?"]+' |
    head -n 1 |
    sed -E 's|^github\.com/||; s|\.git$||'
}

notes() {
  kind=$1
  name=$2
  installed=$(printf '%s\n' "$3" | plain_version)
  current=$(printf '%s\n' "$4" | plain_version)

  printf '\n== %s %s -> %s\n' "$name" "$installed" "$current"

  if [ "$kind" = cask ]; then
    info=$(brew info --json=v2 --cask "$name" | jq '.casks[0] | {homepage, url}')
  else
    info=$(brew info --json=v2 --formula "$name" |
      jq '.formulae[0] | {homepage, stable: .urls.stable.url, head: .urls.head.url}')
  fi
  homepage=$(printf '%s\n' "$info" | jq -r '.homepage // empty')
  repo=$(printf '%s\n' "$info" | github_repo)

  if [ -z "$repo" ]; then
    printf 'no GitHub repo, see %s\n' "${homepage:-the homepage}"
    return
  fi

  releases=$(gh api "repos/$repo/releases?per_page=30" 2>/dev/null |
    jq '[.[] | select((.draft or .prerelease) | not)]')
  count=$(printf '%s\n' "${releases:-[]}" | jq 'length')

  if [ "$count" -eq 0 ]; then
    printf 'no GitHub releases, see https://github.com/%s\n' "$repo"
    return
  fi

  # Releases are newest first. Skip any newer than what Homebrew would install,
  # then print until the installed version.
  started=false
  printed=0
  i=0
  while [ "$i" -lt "$count" ]; do
    tag=$(printf '%s\n' "$releases" | jq -r ".[$i].tag_name")
    version=$(printf '%s\n' "$tag" | plain_version)

    if [ "$version" = "$installed" ]; then
      break
    fi
    if [ "$version" = "$current" ]; then
      started=true
    fi
    if [ "$started" = true ]; then
      printf '\n-- %s\n\n' "$tag"
      printf '%s\n' "$releases" | jq -r ".[$i].body // \"(no notes)\""
      printed=$((printed + 1))
    fi
    i=$((i + 1))
  done

  if [ "$printed" -eq 0 ]; then
    printf 'no release tagged %s, see https://github.com/%s/releases\n' \
      "$current" "$repo"
  fi
}

main() {
  outdated=$(brew outdated --json=v2)
  rows=$(printf '%s\n' "$outdated" | jq -r '
    (.formulae[] | ["formula", .name, .installed_versions[-1], .current_version]),
    (.casks[] | ["cask", .name, .installed_versions[-1], .current_version])
    | @tsv')

  if [ -z "$rows" ]; then
    printf 'nothing is outdated\n'
    return
  fi

  printf '%s\n' "$rows" | while IFS=$(printf '\t') read -r kind name installed current; do
    if [ "$#" -gt 0 ]; then
      case " $* " in
      *" $name "*) ;;
      *) continue ;;
      esac
    fi
    notes "$kind" "$name" "$installed" "$current"
  done
}

if [ -t 1 ]; then
  main "$@" | less -FRX
else
  main "$@"
fi
