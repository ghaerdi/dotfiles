{
  pkgs,
  zen-browser,
  quickshell,
  spicePkgs,
  delta,
  ...
}:
{
  programs.home-manager.enable = true;
  programs.brave = {
    enable = true;
    extensions = [
      { id = "hdokiejnpimakedhajhdlcegeplioahd"; }
    ];

    commandLineArgs = [
      "--remote-debugging-port=9222"
      "--remote-allow-origins='*'"
    ];
  };

  home.packages = with pkgs; [
    # GUI
    swaynotificationcenter
    veracrypt
    gnome-calculator
    gnome-disk-utility
    libreoffice
    quickshell
    telegram-desktop
    kdePackages.kdenlive
    whatsapp-electron
    brightnessctl
    pavucontrol
    zen-browser
    obs-studio
    obsidian
    # Discord 1.0.171 moved native-module loading to a path declared in
    # resources/build_info.json. The pinned nixpkgs rev predates the upstream
    # fix, so the fields it needs are missing and the client dies with
    # "Cannot find module 'discord_desktop_core'". Upstream fix:
    # https://github.com/NixOS/nixpkgs/pull/580512
    (discord.override {
      unwrappedDiscord = discord.unwrappedDiscord.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.jq ];
        postInstall = (old.postInstall or "") + ''
          for app in $out/opt/*/; do
            jq --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$app/resources/build_info.json" > build_info.json
            install -m444 build_info.json "$app/resources/build_info.json"
          done
        '';
      });
    })
    ghostty
    zed-editor
    delta
    postman
    vlc

    # TOOLS
    bluetui # bluetooth

    # Fonts
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    jetbrains-mono
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    noto-fonts
  ];

  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.turntable;
    enabledExtensions = with spicePkgs.extensions; [
      hidePodcasts
      fullAppDisplay
    ];
    enabledSnippets = with spicePkgs.snippets; [
      pointer
    ];
    enabledCustomApps = with spicePkgs.apps; [
      marketplace
      ncsVisualizer
    ];
  };

  fonts.fontconfig = {
    enable = true;
  };

  home.sessionVariables = {
    EDITOR = "neovim";
  };
}
