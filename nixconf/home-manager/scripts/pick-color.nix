{
  pkgs,
  ...
}: {
  home.packages = [
    (pkgs.writeShellScriptBin "nixconf-pick-color" ''
      #!/usr/bin/env bash
      set -euo pipefail

      # niri's built-in picker; --json keeps the output stable for parsing.
      json="$(${pkgs.niri}/bin/niri msg --json pick-color)"

      # Picker was cancelled (Escape).
      if [ "$json" = "null" ]; then
        exit 0
      fi

      IFS=$'\t' read -r r g b < <(
        ${pkgs.jq}/bin/jq -r '.rgb | map((. * 255) | round) | @tsv' <<<"$json"
      )

      hex="$(printf '#%02x%02x%02x' "$r" "$g" "$b")"
      printf '%s' "$hex" | ${pkgs.wl-clipboard}/bin/wl-copy

      # Drop this block if you want silent copying (matches hyprpicker -n).
      ${pkgs.libnotify}/bin/notify-send -t 3000 -u low \
        -h string:x-canonical-private-synchronous:pick-color \
        "Color picked" "$hex"
    '')
  ];
}
