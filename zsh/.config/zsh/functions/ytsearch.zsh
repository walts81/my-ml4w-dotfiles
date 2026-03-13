ytsearch() {
  local default_mode="play"
  local prefetch_limit=20
  local prefetch_jobs=6
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/ytsearch-thumbs"
  local sep=$'\x1f'

  if [ "$1" = "-d" ]; then
    default_mode="download"
    shift
  fi

  local query
  if [ "$#" -gt 0 ]; then
    query="$*"
  else
    printf "Search YouTube: "
    IFS= read -r query
  fi
  [ -z "$query" ] && return 1

  command -v yt-dlp jq fzf curl >/dev/null 2>&1 || {
    printf "Missing dependency (need: yt-dlp jq fzf curl)\n" >&2
    return 1
  }

  mkdir -p "$cache_dir" || return 1

  local entries_file
  entries_file="$(mktemp)" || return 1

  yt-dlp --flat-playlist --dump-single-json "ytsearch30:${query}" 2>/dev/null \
    | jq -r '.entries[] | "\(.id)\u001f\(.title // "no title")\u001f\(.uploader // .channel // "unknown")"' \
    > "$entries_file"

  [ ! -s "$entries_file" ] && {
    printf "No results.\n" >&2
    rm -f "$entries_file"
    return 1
  }

  awk -F "$sep" -v limit="$prefetch_limit" 'NR<=limit {print $1}' "$entries_file" \
    | xargs -r -n1 -P "$prefetch_jobs" -I{} sh -c '
      id="$1"
      cache_dir="$2"
      base="$cache_dir/$id"

      for ext in jpg jpeg webp png; do
        [ -s "${base}.${ext}" ] && exit 0
      done

      curl -L -A "Mozilla/5.0" -fsSL "https://i.ytimg.com/vi/${id}/hqdefault.jpg" -o "${base}.jpg" >/dev/null 2>&1 \
        || yt-dlp --skip-download --write-thumbnail -o "$base" "https://www.youtube.com/watch?v=${id}" >/dev/null 2>&1
    ' _ {} "$cache_dir" >/dev/null 2>&1 &

  local out key sel title uploader id url mode fzf_opts
  fzf_opts="${FZF_DEFAULT_OPTS-}"
  fzf_opts="${fzf_opts//--no-clear/}"

  out="$({
    FZF_DEFAULT_OPTS="$fzf_opts" fzf \
      --expect=alt-d \
      --header-lines=0 \
      --delimiter="$sep" \
      --with-nth=2,3 \
      --prompt='YouTube> ' \
      --height=85% \
      --reverse \
      --preview-window='right:60%:wrap' \
      --preview "
        id={1}
        title={2}
        uploader={3}
        base='$cache_dir'/\"\$id\"
        thumb=''

        printf 'Title: %s\\nUploader: %s\\nURL: https://www.youtube.com/watch?v=%s\\n\\n' \"\$title\" \"\$uploader\" \"\$id\"

        for ext in jpg jpeg webp png; do
          f=\"\${base}.\${ext}\"
          if [ -s \"\$f\" ]; then
            thumb=\"\$f\"
            break
          fi
        done

        if [ -n \"\$thumb\" ] && command -v chafa >/dev/null 2>&1; then
          chafa --format symbols --symbols block --dither none --color-space full --size=72x22 \"\$thumb\" 2>/dev/null || chafa \"\$thumb\" 2>/dev/null || printf '[thumbnail render failed]\\n'
        elif [ -n \"\$thumb\" ]; then
          printf '[thumbnail cached: %s]\\n' \"\$thumb\"
        else
          lock=\"\${base}.lock\"
          if [ ! -e \"\$lock\" ]; then
            : > \"\$lock\"
            (
              curl -L -A 'Mozilla/5.0' -fsSL \"https://i.ytimg.com/vi/\${id}/hqdefault.jpg\" -o \"\${base}.jpg\" >/dev/null 2>&1 \
                || yt-dlp --skip-download --write-thumbnail -o \"\$base\" \"https://www.youtube.com/watch?v=\${id}\" >/dev/null 2>&1
              rm -f \"\$lock\"
            ) >/dev/null 2>&1 &
          fi
          printf '[loading thumbnail...]\\n'
        fi
      " \
      < "$entries_file"
  })"

  tput clear 2>/dev/null || true

  [ -z "$out" ] && {
    rm -f "$entries_file"
    return 0
  }

  if printf "%s" "$out" | grep -q $'\n'; then
    key="${out%%$'\n'*}"
    sel="${out#*$'\n'}"
  else
    key=""
    sel="$out"
  fi
  [ -z "$sel" ] && {
    rm -f "$entries_file"
    return 0
  }

  IFS="$sep" read -r id title uploader <<< "$sel"
  url="https://www.youtube.com/watch?v=${id}"

  mode="$default_mode"
  [ "$key" = "alt-d" ] && mode="download"

  if [ "$mode" = "download" ]; then
    yt-dlp -f "bv*+ba/b" "$url"
  else
    nohup mpv --no-terminal --force-window=immediate "$url" >/dev/null 2>&1 &
    disown
    print -Pn '\e]0;%n@%m: %~\a' 2>/dev/null || true
  fi

  rm -f "$entries_file"
}

ytsearch_clear_cache() {
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/ytsearch-thumbs"

  if [ ! -d "$cache_dir" ]; then
    printf "No thumbnail cache found at %s\n" "$cache_dir"
    return 0
  fi

  rm -rf "$cache_dir"/* "$cache_dir"/.[!.]* "$cache_dir"/..?* 2>/dev/null
  printf "Cleared ytsearch thumbnail cache: %s\n" "$cache_dir"
}

ytsearch_cache_clear() {
  ytsearch_clear_cache "$@"
}
