{
  system.defaults = {
    dock.autohide = true;
    WindowManager.StandardHideDesktopIcons = true;

    # Turns off Cmd+Ctrl+Shift+4 (copy selected area to clipboard). Caps lock
    # sends those modifiers too, so caps+4 triggered it. skhd binds caps+p
    # to the same screenshot instead.
    CustomUserPreferences."com.apple.symbolichotkeys".AppleSymbolicHotKeys."31" = {
      enabled = false;
      value = {
        parameters = [
          52
          21
          1441792
        ];
        type = "standard";
      };
    };
  };

  security.pam.services.sudo_local.touchIdAuth = true;
}
