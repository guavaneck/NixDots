{pkgs, ...}: {
  # Broad fallback coverage for browsers, games, and desktop applications.
  # Keep the profile fonts below as the UI defaults; fontconfig will use these
  # packages when the selected font does not contain a requested glyph.
  home.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    font-awesome
    nerd-fonts.symbols-only
  ];

  fontProfiles = {
    enable = true;
    monospace = {
      name = "FiraMono Nerd Font";
      package = pkgs.nerd-fonts.fira-mono;
    };
    regular = {
      name = "Fira Sans";
      package = pkgs.fira;
    };
  };
}
