#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

packages=(fzf gh bat eza zoxide starship)
commands=(fzf gh batcat eza zoxide starship)
packages_to_install=()
missing=()

run_apt() {
  if (( EUID == 0 )); then
    apt-get "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo apt-get "$@"
  else
    echo "Error: apt needs root privileges, but sudo is unavailable." >&2
    return 1
  fi
}

if command -v apt-get >/dev/null 2>&1; then
  needs_update=false
  for i in "${!packages[@]}"; do
    if ! command -v "${commands[$i]}" >/dev/null 2>&1; then
      needs_update=true
      break
    fi
  done

  if [[ "$needs_update" == true ]]; then
    run_apt update
  fi

  for i in "${!packages[@]}"; do
    if command -v "${commands[$i]}" >/dev/null 2>&1; then
      continue
    fi

    if apt-cache show "${packages[$i]}" >/dev/null 2>&1; then
      packages_to_install+=("${packages[$i]}")
    else
      missing+=("${packages[$i]}")
      echo "Warning: ${packages[$i]} is unavailable from the configured apt repositories." >&2
    fi
  done

  if ((${#packages_to_install[@]})); then
    run_apt install -y --no-install-recommends "${packages_to_install[@]}"
  fi
else
  echo "Warning: apt-get is unavailable; CLI tools will not be installed." >&2
  missing=("${packages[@]}")
fi

for i in "${!packages[@]}"; do
  if ! command -v "${commands[$i]}" >/dev/null 2>&1; then
    if [[ ! " ${missing[*]} " == *" ${packages[$i]} "* ]]; then
      missing+=("${packages[$i]}")
    fi
  fi
done

copy_config() {
  local source="$1"
  local destination="$2"
  mkdir -p "$destination"
  cp -a "$source/." "$destination/"
}

copy_config "$repo_dir/bash/.config/bash" "$HOME/.config/bash"
copy_config "$repo_dir/bat/.config/bat" "$HOME/.config/bat"
copy_config "$repo_dir/nano/.config/nano" "$HOME/.config/nano"
copy_config "$repo_dir/gh-dash/.config/gh-dash" "$HOME/.config/gh-dash"
copy_config "$repo_dir/fonts/.local/share/fonts" "$HOME/.local/share/fonts"

hook='[ -f "$HOME/.config/bash/init.sh" ] && . "$HOME/.config/bash/init.sh"  # codespaces dotfiles'
touch "$HOME/.bashrc"
if ! grep -Fqx -- "$hook" "$HOME/.bashrc"; then
  printf '%s\n' "$hook" >> "$HOME/.bashrc"
fi

if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f "$HOME/.local/share/fonts"
else
  echo "Warning: fc-cache is unavailable; fonts were copied but the font cache was not refreshed." >&2
fi

if command -v batcat >/dev/null 2>&1; then
  batcat cache --build
elif command -v bat >/dev/null 2>&1; then
  bat cache --build
fi

if ((${#missing[@]})); then
  printf 'Error: the following requested tools are still missing: %s\n' "${missing[*]}" >&2
  exit 1
fi

echo "Codespaces dotfiles installed."
