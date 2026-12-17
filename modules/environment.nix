{ pkgs, ... }:
{
  environment.shellAliases = {
    ls = "ls --color=auto";
    l = "ls -la";
    ".." = "cd ..";
    upflake = "(cd ~/.config/nix-darwin && nix flake update)";
    reflake = "sudo darwin-rebuild switch --flake ~/.config/nix-darwin -v $@";
    "nix-clean" = "sudo nix-collect-garbage -d && nix-collect-garbage -d && nix-store --gc";
    nq = "networkQuality";
    nix-releases = "${pkgs.writeShellScriptBin "nix-releases" (builtins.readFile ./programs/nix-releases.sh)}/bin/nix-releases";
    brew-extras = "${pkgs.writeShellScriptBin "brew-extras" (builtins.readFile ./programs/brew-extras.sh)}/bin/brew-extras";
    brew-notes = "${pkgs.writeShellScriptBin "brew-notes" (builtins.readFile ./programs/brew-notes.sh)}/bin/brew-notes";
  };

  environment.variables = {
    PKG_CONFIG_PATH = "${pkgs.openssl.dev}/lib/pkgconfig:${pkgs.libressl.dev}/lib/pkgconfig";
    LANG = "en_US.UTF-8";
    TERM = "xterm-256color";
  };
}
