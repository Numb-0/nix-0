{
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    # ── Build tools ───────────────────────────────────────────────────────────
    gnumake
    gcc
    cmake

    # ── Languages & runtimes ──────────────────────────────────────────────────
    python3
    nodejs
    # npm
    yarn
    typescript
    php
    php83Packages.composer
    ghostscript

    # ── JVM / Android ─────────────────────────────────────────────────────────
    jdk17
    jdk21
    sdkmanager
    android-tools

    # ── .NET ──────────────────────────────────────────────────────────────────
    dotnetCorePackages.dotnet_8.sdk
    icu

    # ── Language servers & formatters ─────────────────────────────────────────
    nixd
    nixfmt
    lua-language-server
    typescript-language-server
    pyright

    # ── Editor & terminal tools ───────────────────────────────────────────────
    # vim, fzf, eza, fastfetch, imv and prismlauncher come from home.nix,
    # thunderbird from programs.thunderbird, so chromix can theme them.
    neovim
    tree-sitter
    fd
    ripgrep

    # ── Creative / 3D ─────────────────────────────────────────────────────────
    blender
    godot_4
    gimp
    gimp3
    obs-studio
    orca-slicer
    lycheeslicer
    # aseprite

    # ── Applications ──────────────────────────────────────────────────────────
    vlc
    pavucontrol
    chromium
    # google-chrome
    # Workaround for https://github.com/NixOS/nixpkgs/issues/587050
    # ("Cannot find module 'discord_desktop_core'"): point the new host at the
    # bundled modules. Go back to plain `discord-canary` once the issue is fixed.
    (discord-canary.override {
      unwrappedDiscord = discord-canary.unwrappedDiscord.overrideAttrs (old: {
        nativeBuildInputs = old.nativeBuildInputs ++ [ jq ];
        postInstall = (old.postInstall or "") + ''
          for app in $out/opt/*/; do
            jq --arg root "''${app}modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$app/resources/build_info.json" > build_info.json
            install -m444 build_info.json "$app/resources/build_info.json"
          done
        '';
      });
    })
    spotify
    melonds
    # Epic Games Launcher: add gnutls to the runtime env. Without it Wine/Proton has
    # no crypto support (bcrypt fails), which breaks Riot's Live.exe bootstrapper.
    (epic-games-launcher.override {
      extraPkgs = p: [ p.gnutls ];
    })
    # lutris
    dbeaver-bin
    # vscodium
    # obsidian
    claude-code
    filezilla

    # ── Office & documents ────────────────────────────────────────────────────
    libreoffice-qt-stable
    hunspell
    hunspellDicts.it_IT
    hunspellDicts.en_US

    # ── File management ───────────────────────────────────────────────────────
    nautilus
    udiskie

    # ── CLI utilities ─────────────────────────────────────────────────────────
    krabby
    tree
    wget
    htop
    lm_sensors
    jq

    # ── Archives & USB ────────────────────────────────────────────────────────
    unzip
    zip
    unrar
    usbutils

    # ── System utilities ──────────────────────────────────────────────────────
    killall
    brightnessctl
    libnotify
    playerctl

    # ── Wayland / Hyprland ────────────────────────────────────────────────────
    grim
    wl-clipboard
    cliphist
    satty
  ];

  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      jetbrains-mono
      roboto
      material-symbols
      nerd-fonts.jetbrains-mono
    ];
    fontconfig = {
      # useEmbeddedBitmaps = true;
      defaultFonts = {
        serif = [ "Noto Serif" "Noto Serif CFK JP" ];
        sansSerif = [ "Roboto" "Noto Sans CJK JP" ];
        monospace = [ "JetBrains Mono" "Noto Sans Mono CJK JP" ];
        emoji = [ "Noto Color Emoji" ];
      };
      hinting = {
        enable = true;
        style = "full";
      };
      antialias = true;
      subpixel = {
        rgba = "rgb";
      };
    };
  };
}
