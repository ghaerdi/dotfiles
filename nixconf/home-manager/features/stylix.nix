{pkgs, ...}: {
  stylix.enable = true;
  stylix.autoEnable = true;
  # Stylix's release check compares its hardcoded `stylix.release` against
  # Home Manager's release marker. On nixos-unstable, Stylix master targets the
  # latest *released* NixOS (currently 26.11) while Home Manager master has
  # already bumped to the next dev cycle (27.05), so the two markers are out of
  # phase even though the inputs are in sync. Opt out here; revisit if you move
  # both to matching release branches.
  stylix.enableReleaseChecks = false;
  stylix.image = ../../../wallpapers/Wallpapers/genshin-impact_raiden-shogun_1440p-2K.webp;
  stylix.polarity = "dark";
  stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-material-dark-hard.yaml";
  stylix.cursor = {
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
  };
  stylix.fonts = {
    serif = {
      package = pkgs.dejavu_fonts;
      name = "DejaVu Serif";
    };
    sansSerif = {
      package = pkgs.dejavu_fonts;
      name = "DejaVu Sans";
    };
    monospace = {
      package = pkgs.nerd-fonts.fira-code;
      name = "FiraCode Nerd Font";
    };
    emoji = {
      package = pkgs.noto-fonts-color-emoji;
      name = "Noto Color Emoji";
    };
  };
  stylix.icons = {
    enable = true;
    package = pkgs.gruvbox-plus-icons;
    dark = "Gruvbox-Plus-Dark";
    light = "Gruvbox-Plus-Light";
  };
  stylix.targets = {
    firefox.enable = false;
    fish.enable = false;
    vim.enable = false;
    helix.enable = false;
    kitty.enable = false;
    foot.enable = false;
    spicetify.enable = false;
  };
}
