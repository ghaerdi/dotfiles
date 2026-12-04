{
  config,
  username,
  homeDirectory,
  stateVersion,
  ...
}:
{
  home = {
    username = username;
    homeDirectory = homeDirectory;
    stateVersion = stateVersion;
    file = {
      ".config/kanata".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/kanata/.config/kanata";
      ".config/zellij".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/zellij/.config/zellij";
      "dotfiles/zellij/.config/zellij/themes/pywal.kdl".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/.cache/wal/zellij.kdl";
      "dotfiles/niri/.config/niri/colors.kdl".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/.cache/wal/niri.kdl";
      ".config/ghostty".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/ghostty/.config/ghostty";
      ".config/espanso".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/espanso/.config/espanso";
      ".local/share/fastfetch".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/fastfetch/.local/share/fastfetch";
      ".config/nvim".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/nvim/.config/nvim";
      ".config/starship.toml".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/starship/.config/starship.toml";
      ".config/rofi".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/rofi/.config/rofi";
      ".config/quickshell".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/quickshell/.config/quickshell";
      ".config/opencode".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/opencode/.config/opencode";
      ".agents".source = config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/opencode/.agents";
      "dotfiles/opencode/.config/opencode/themes/pywal.json".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/.cache/wal/opencode.json";
      ".config/television".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/television/.config/television";
      ".config/worktrunk".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/worktrunk/.config/worktrunk";
      ".config/zed".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/zed/.config/zed";

      # wayland
      ".config/hypr".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/hypr/.config/hypr";
      ".config/waybar".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/waybar/.config/waybar";
      ".config/wal".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/wal/.config/wal";
      ".config/swaync".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/swaync/.config/swaync";
      ".config/waypaper".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/waypaper/.config/waypaper";
      ".config/niri".source =
        config.lib.file.mkOutOfStoreSymlink "${homeDirectory}/dotfiles/niri/.config/niri";
    };
  };

  # stylix defines hyprland settings, so this stateVersion-dependent default
  # gets forced while home-manager evaluates its news entries, even though
  # hyprland is not managed here. The real config lives in dotfiles/hypr
  # as hyprlang, so pinning the legacy value keeps both sides consistent.
  wayland.windowManager.hyprland.configType = "hyprlang";
}
