{pkgs, ...}: let
  ocrLanguages = ["eng" "spa"];
  tesseract = pkgs.tesseract.override {enableLanguages = ocrLanguages;};
in {
  home.packages = [
    (pkgs.writeShellScriptBin "nixconf-screenshot" ''
      #!/bin/bash

      [[ -f ~/.config/user-dirs.dirs ]] && source ~/.config/user-dirs.dirs
      OUTPUT_DIR="$HOME/Pictures/screenshots"

      if [[ ! -d "$OUTPUT_DIR" ]]; then
      	${pkgs.coreutils}/bin/mkdir -p "$OUTPUT_DIR"
      fi

      ${pkgs.hyprshot}/bin/hyprshot -m ''${1:-region} --raw |
      	${pkgs.satty}/bin/satty --filename - \
      		--output-filename "$OUTPUT_DIR/screenshot-$(${pkgs.coreutils}/bin/date +'%Y-%m-%d_%H-%M-%S').png" \
      		--early-exit \
      		--actions-on-enter save-to-clipboard \
      		--save-after-copy \
      		--copy-command '${pkgs.wl-clipboard}/bin/wl-copy'
    '')

    (pkgs.writeShellScriptBin "nixconf-screenshot-ocr" ''
      #!/bin/bash

      set -euo pipefail

      notify() {
      	${pkgs.libnotify}/bin/notify-send -t 3000 -u "$1" -h string:x-canonical-private-synchronous:ocr "OCR" "$2"
      }

      geometry=$(${pkgs.slurp}/bin/slurp 2>/dev/null) || exit 0
      [[ -z "$geometry" ]] && exit 0

      image=$(${pkgs.coreutils}/bin/mktemp --suffix=.png)
      trap '${pkgs.coreutils}/bin/rm -f "$image"' EXIT

      if ! ${pkgs.grim}/bin/grim -g "$geometry" "$image"; then
      	notify critical "Could not capture that region"
      	exit 1
      fi

      text=$(${tesseract}/bin/tesseract "$image" - -l ${builtins.concatStringsSep "+" ocrLanguages} 2>/dev/null || true)

      shopt -s extglob
      text="''${text%%+([[:space:]])}"

      if [[ -z "$text" ]]; then
      	notify low "No text found in that region"
      	exit 1
      fi

      printf '%s\n' "$text" | ${pkgs.wl-clipboard}/bin/wl-copy
      notify low "Text copied (''${#text} chars)"
    '')
  ];
}
