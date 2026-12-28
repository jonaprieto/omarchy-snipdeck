#!/bin/bash
set -eu
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_CONFIG_HOME="$tmp" PATH="$tmp:$PATH"
cat > "$tmp/snipdeck-editor" <<'END'
#!/bin/sh
echo "$*" > "$XDG_CONFIG_HOME/result"
END
chmod +x "$tmp/snipdeck-editor"
for mode in smart fullscreen; do
  args=smart
  if [[ $mode == fullscreen ]]; then args=--capture-fullscreen; fi
  for setting in off on; do
    echo "$setting" > "$tmp/snipdeck-edit-first"
    : > "$tmp/result"
    "$1" --quick "$mode"
    for i in {1..100}; do
      [[ -s "$tmp/result" ]] && break
      sleep 0.01
    done
    expected="$args"
    if [[ $setting == on ]]; then expected+=" --editor overlay"; fi
    [[ $(cat "$tmp/result") == "$expected" ]]
  done
done
