{ pkgs, config, ... }: {
  home.packages = [pkgs.dragon-drop];

  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    keymap.mgr.prepend_keymap = [{
      on = ["<A-d>"];
      run = "shell -- ${pkgs.dragon-drop}/bin/dragon-drop -x -i -T %s";
      desc = "Drag selected files";
    }];

    settings = {
      mgr = {
        ratio = [1 3 4];
        show-hidden = false;
        show-symlink = true;
      };

      preview = {
        max-width = 1000;
        max-height = 1000;
      };

      opener = {
        edit = [{run = "nvim %s"; block = true;}];
        browser = [{run = "xdg-open %s1"; desc = "Open in browser";}];
        open = [{run = "xdg-open %s1";}];
        reveal = [{run = "xdg-open %d1";}];
        extract = [{run = "ya pub extract --list %s"; desc = "Extract here";}];
      };

      open = {
        rules = [
          {mime = "inode/empty"; use = "edit";}
          {url = "*.{html,htm}"; use = ["edit" "browser"];}
          {mime = "text/*"; use = "edit";}
          {url = "*.{7z,zip,rar,tar,gz,gzip,bz2,xz,zst}"; use = ["extract" "reveal"];}
          {
            mime = "application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
            use = ["extract" "reveal"];
          }
          {mime = "application/*"; use = "open";}
          {mime = "image/*"; use = "open";}
          {mime = "video/*"; use = "open";}
          {mime = "audio/*"; use = "open";}
        ];
      };
    };
  };
  # ----- make yazi the default file manager -----
  # yazi is a TUI, so "default" means: register a .desktop entry that
  # launches a terminal running yazi, then point inode/directory at it
  xdg.enable = true; 
  xdg.desktopEntries.yazi = {
    name = "Yazi";
    genericName = "File Manager";
    comment = "Terminal file manager";
    exec = "${pkgs.kitty}/bin/kitty --title yazi -e ${pkgs.yazi}/bin/yazi %U";
    icon = "yazi";
    terminal = false;
    type = "Application";
    categories = ["System" "FileManager"];
    mimeType = ["inode/directory"];
  };

  xdg.mimeApps.defaultApplications = {
    "inode/directory" = "yazi.desktop";
  };
}
