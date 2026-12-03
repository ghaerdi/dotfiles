{pkgs, ...}: {
  home.packages = with pkgs; [
    uutils-coreutils-noprefix
    worktrunk
    fastfetch
    playerctl
    starship
    ripgrep
    wiremix
    killall
    ollama
    devenv
    neovim
    zoxide
    impala
    zellij
    unzip
    pigz
    cava
    yazi
    btop
    dust
    eza
    bat
    fzf
    fd
    xh
    gh
    libnotify
    television
    asciinema
    jrnl
    jujutsu
    herdr
    jq

    lua-language-server
    rustup
    python3
    nodejs
    deno
    zig
    bun
    gcc
    gopls
    go
    nixd
    nil
  ];
  programs.nix-search-tv = {
    enable = true;
    enableTelevisionIntegration = true;
  };
  programs.fish = {
    enable = true;
    interactiveShellInit =
      /*
      fish
      */
      ''
           # Check if the shell is interactive
               if status is-interactive
               # --- Functions ---
               # Function to display a random fetch prompt using fastfetch
               function random_propmt
               	# List of available fastfetch configurations
               	set -l scripts "nixconf-prompt" "fastfetch --config minimal" "fastfetch --config groups"

               	# Select a random index from the scripts list
               	set -l random_index (math (random) % (count $scripts) + 1)

               	# Execute the randomly selected fastfetch command
               	eval $scripts[$random_index]
               end

               # Function to run when changing directories (chpwd hook)
               function __on_pwd_change --on-variable PWD
               	# Display directory listing
               	eza -a

               	# Show git status if in a git repository
               	if git rev-parse --git-dir >/dev/null 2>&1
               		git status -s .
               	end
               end

               # Disable the default Fish greeting message
               set fish_greeting ""

               # --- Aliases ---
               abbr -a sdn "shutdown now"
               abbr -a c "clear"
               abbr -a ls "eza"
               abbr -a la "eza -a"
               abbr -a ll "eza -l"
               abbr -a lt "eza -aT"
               abbr -a cat "bat"
               abbr -a grep "rg"
               abbr -a find "fd"
               abbr -a gss "git status -s ."
               abbr -a gc "git commit"
               abbr -a gcn "git commit -n"
               abbr -a gcm --set-cursor "git commit -m \"%\""
               abbr -a gcmn --set-cursor "git commit -m \"%\" -n"
               abbr -a gcp "git cherry-pick"

               # Editing aliases
               alias visudo="sudo EDITOR=nvim visudo" # Edit the sudoers file using nvim with sudo privileges

               # --- Environment Variables ---
               set EDITOR nvim
        set TERMINAL ghostty
        set NIXOS_OZONE 1

               # Add ~/.local/bin and the fastfetch binary path to the user's PATH
               # Ensures commands in these directories can be run directly
               set -U fish_user_paths $fish_user_paths /bin/fastfetch ~/.local/bin ~/.bun/bin

               # --- History Wrapper ---
               # Failed commands don't pollute history
               function __fish_history_disable --on-event fish_preexec
                   set -x fish_history ""
               end

               function __fish_history_restore --on-event fish_postexec
                   set -x fish_history "default"
               end

               # --- Integrations (Keep at the end) ---

               # Initialize Starship prompt - provides a customizable prompt
               # Check if starship is available before initializing
               if command -v starship > /dev/null
               		starship init fish | source
               end

               # Initialize zoxide - a smarter cd command
               # Check if zoxide is available before initializing
               if command -v zoxide > /dev/null
               		zoxide init fish | source
               end

               if command -v tv > /dev/null
        	tv init fish | source
               end

        if command -v devenv > /dev/null
        	devenv hook fish | source
        end

               if not set -q IN_NIX_SHELL
               	if command -v pyenv > /dev/null
               	   pyenv init --path | source
               	end
               	random_propmt
               end
                  end
      '';
  };
}
