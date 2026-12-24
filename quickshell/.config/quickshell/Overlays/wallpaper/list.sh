#!/bin/bash
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell/wallpaper-widget"
mkdir -p "$CACHE_DIR"

while IFS=$'\t' read -r mtime size path; do
  hash="$(printf 'v1\t%s\t%s\t%s' "$mtime" "$size" "$path" | md5sum | cut -d ' ' -f 1)"
  dest="$CACHE_DIR/$hash.jpg"
  if [[ ! -f $dest ]]; then
    tmp="$dest.$$.jpg"
    if vipsthumbnail "$path" --size 384x384 --smartcrop=centre --path "$tmp[Q=80,strip]" 2>/dev/null; then
      mv -f "$tmp" "$dest"
    else
      rm -f "$tmp"
    fi
  fi
  [[ -f $dest ]] || dest="$path"

  name="${path##*/}"
  printf '%s\t%s\t%s\n' "$path" "${name%.*}" "$dest"
done < <(find "${1:-$HOME/Wallpapers}" -maxdepth 1 -type f -printf '%T@\t%s\t%p\n' | sort -t $'\t' -k1,1 -rn)
