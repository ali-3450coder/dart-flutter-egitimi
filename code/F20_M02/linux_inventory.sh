#!/usr/bin/env bash
# Geliştirme ortamını salt okunur yöntemlerle sorgula.
set -u

if [[ "$(uname -s)" != Linux ]]; then
  printf '%s\n' 'Linux çekirdeği gerekli.' >&2
  exit 2
fi

printf 'Mimari: %s\n' "$(uname -m)"
for tool in flutter clang cmake ninja pkg-config; do
  if path=$(command -v "$tool"); then
    printf '%s: %s\n' "$tool" "$path"
  else
    printf '%s: bulunamadı\n' "$tool"
  fi
done

if version=$(pkg-config --modversion gtk+-3.0 2>/dev/null); then
  printf 'GTK 3 geliştirme metadatası: %s\n' "$version"
else
  printf '%s\n' 'GTK 3 geliştirme metadatası: saptanamadı'
fi
