{
  homebrew = {
    enable = true;
    brews = [
      "mas"
      "displayplacer"
      "elixir"
      "node"
      "imagemagick"
      "poppler"
      "uv"
      "jordond/tap/dfdu"
      "acsandmann/tap/rift"
    ];
    taps = [
      "jordond/tap"
      "acsandmann/tap"
    ];
    casks = [
      "readdle-spark"
      "karabiner-elements"
      "displaperture"
      "font-iosevka-ss05"
      "ilya-birman-typography-layout"
      "telegram"
      "stats"
      "steam"
      "fliqlo"
      "raycast"
      "ghostty"
      "firefox"
      "google-chrome"
      "font-zed-mono-nerd-font"
      "font-maple-mono-nf"
      "font-computer-modern"
      "font-ibm-plex-mono"
      "font-playfair"
      "font-playfair-display"
      "font-prata"
      "font-roboto"
      "font-roboto-condensed"
      "font-public-sans"
      "font-lato"
      "font-libre-bodoni"
      "font-quicksand"
      "font-fira-code-nerd-font"
      "spotify"
      "basictex"
      "thaw@beta"
      "lulu"
      "linear"
      "claude-code@latest"
      "libreoffice"
      "onedrive"
    ];
    onActivation = {
      cleanup = "zap";
      autoUpdate = true;
      upgrade = true;
    };
  };

  nix-homebrew = {
    enable = true;
    enableRosetta = true;
    user = "dbud";
  };
}
