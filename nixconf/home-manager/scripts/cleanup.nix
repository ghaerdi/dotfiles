{pkgs, ...}: {
  home.packages = with pkgs; [
    (pkgs.writeShellScriptBin "nixconf-cleanup" ''
       #!/bin/bash

       # Colors
       RED='\033[0;31m'
       GREEN='\033[0;32m'
       YELLOW='\033[1;33m'
       BLUE='\033[0;34m'
       NC='\033[0m' # No Color

       echo -e "''${YELLOW}Starting System Cleanup...''${NC}"

       # Helper function to cleanup a directory
       cleanup_dir() {
         local name=$1
         local path=$2
         local size

         if [ -d "$path" ]; then
           # Get size - handled safely if directory is empty or permission denied
           size=$(du -sh "$path" 2>/dev/null | cut -f1)
           if [ -z "$size" ]; then size="0B"; fi

           echo -ne "Cleaning $name... found ''${RED}$size''${NC}"

           # Remove contents but keep directory
           find "$path" -mindepth 1 -delete 2>/dev/null

           echo -e " ''${GREEN}✓''${NC}"
         fi
       }

       # Helper function to cleanup the standard cache dirs of an Electron/Chromium app
       cleanup_electron() {
         local name=$1
         local base=$2
         local sub

         for sub in Cache "Code Cache" GPUCache DawnGraphiteCache DawnWebGPUCache ShaderCache; do
           if [ -d "$base/$sub" ]; then
             cleanup_dir "$name $sub" "$base/$sub"
           fi
         done
       }

       # Browsers
       cleanup_dir "Brave Browser" "$HOME/.cache/BraveSoftware/Brave-Browser/Default/Cache"
       cleanup_dir "Brave Code" "$HOME/.cache/BraveSoftware/Brave-Browser/Default/Code Cache"
       cleanup_dir "Brave Service Worker" "$HOME/.cache/BraveSoftware/Brave-Browser/Default/Service Worker/CacheStorage"
       cleanup_dir "Zen Browser" "$HOME/.cache/zen"

       # Communication
       cleanup_electron "Slack" "$HOME/.config/Slack"
       cleanup_dir "Slack Service Worker" "$HOME/.config/Slack/Service Worker/CacheStorage"
       cleanup_dir "Telegram" "$HOME/.local/share/TelegramDesktop/tdata/user_data/cache"
       cleanup_dir "Telegram Media" "$HOME/.local/share/TelegramDesktop/tdata/user_data/media_cache"

       # Vesktop (Discord)
       cleanup_electron "Vesktop" "$HOME/.config/vesktop/sessionData"

       # Other Electron apps
       cleanup_electron "Discord" "$HOME/.config/discord"
       cleanup_electron "Obsidian" "$HOME/.config/obsidian"
       cleanup_electron "MongoDB Compass" "$HOME/.config/MongoDB Compass"
       cleanup_electron "Postman" "$HOME/.config/Postman"
       cleanup_electron "WhatsApp" "$HOME/.config/whatsapp-electron"

       # Development
       echo -e "\n''${YELLOW}Cleaning Development Tools...''${NC}"

       if command -v npm &> /dev/null; then
         echo -ne "Running npm cache clean..."
         npm cache clean --force &> /dev/null
         echo -e " ''${GREEN}✓''${NC}"
       fi

       if command -v pip &> /dev/null; then
         echo -ne "Running pip cache purge..."
         pip cache purge &> /dev/null
         echo -e " ''${GREEN}✓''${NC}"
       elif command -v pip3 &> /dev/null; then
         echo -ne "Running pip3 cache purge..."
         pip3 cache purge &> /dev/null
         echo -e " ''${GREEN}✓''${NC}"
       fi

       if command -v go &> /dev/null; then
         echo -ne "Running go clean..."
         go clean -cache -modcache &> /dev/null
         echo -e " ''${GREEN}✓''${NC}"
       fi

       if command -v bun &> /dev/null; then
         echo -ne "Running bun cache rm..."
         bun pm cache rm &> /dev/null
         echo -e " ''${GREEN}✓''${NC}"
       fi

       if command -v uv &> /dev/null; then
         echo -ne "Running uv cache clean..."
         uv cache clean &> /dev/null
         echo -e " ''${GREEN}✓''${NC}"
       fi

       if command -v pnpm &> /dev/null; then
         echo -ne "Running pnpm store prune..."
         pnpm store prune &> /dev/null
         echo -e " ''${GREEN}✓''${NC}"
       fi

       if command -v deno &> /dev/null; then
         echo -ne "Running deno clean..."
         deno clean &> /dev/null
         echo -e " ''${GREEN}✓''${NC}"
       fi

       # System
       cleanup_dir "Thumbnails" "$HOME/.cache/thumbnails"
       cleanup_dir "Trash" "$HOME/.local/share/Trash"

       # Safe tooling / SDK caches (regenerated on demand)
       cleanup_dir "AWS CLI" "$HOME/.cache/aws"
       cleanup_dir "Node GYP" "$HOME/.cache/node-gyp"
       cleanup_dir "TypeScript" "$HOME/.cache/typescript"
       cleanup_dir "NVIDIA Shader" "$HOME/.cache/nvidia"
       cleanup_dir "Mesa Shader" "$HOME/.cache/mesa_shader_cache"
       cleanup_dir "Fontconfig" "$HOME/.cache/fontconfig"

       # Media
       cleanup_dir "Spotify" "$HOME/.cache/spotify"
       cleanup_electron "YouTube Music" "$HOME/.config/YouTube Music"

       # Logs
       cleanup_dir "OBS Logs" "$HOME/.config/obs-studio/logs"
       cleanup_dir "Zed Cache" "$HOME/.cache/zed"
       cleanup_dir "Zed Logs" "$HOME/.local/share/zed/logs"

       # Docker Cleanup
       if command -v docker &> /dev/null; then
         if docker info &> /dev/null; then
           echo -e "\n''${BLUE}Cleaning Docker...''${NC}"
      docker system prune -a --volumes -f
           echo -e "''${GREEN}✓ Docker pruned''${NC}"
         else
           echo -e "\n''${RED}Skipping Docker: Daemon not running''${NC}"
         fi
       fi

       # Home Manager Cleanup
       if command -v home-manager &> /dev/null; then
         echo -e "\n''${BLUE}Expiring Home Manager generations (older than 7 days)...''${NC}"
         home-manager expire-generations "-7 days"
         echo -e "''${GREEN}✓ Home Manager generations expired''${NC}"
       fi

       # Nix Cleanup
       if command -v nix-collect-garbage &> /dev/null; then
         echo -e "\n''${BLUE}Collecting Nix garbage (older than 7 days)...''${NC}"
         nix-collect-garbage --delete-older-than 7d
         echo -e "''${GREEN}✓ Nix garbage collected''${NC}"
       fi

       if command -v nix-store &> /dev/null; then
         echo -e "\n''${BLUE}Optimizing Nix store (deduplicating files)...''${NC}"
         nix-store --optimise
         echo -e "''${GREEN}✓ Nix store optimized''${NC}"
       fi

       echo -e "\n''${GREEN}Cleanup Complete!''${NC}"
    '')
  ];
}
