{
  lib,
  inputs,
  pkgs,
  pkgs-unstable,
  ...
}: {
  imports = [./home-manager.nix];

  services.xserver.enable = true;
  services.desktopManager.plasma6.enable = true;
  services.displayManager.ly.enable = false;
  services.displayManager.sddm = {
    enable = true;
    autoNumlock = true;
    wayland.enable = lib.mkDefault true;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable sound with pipewire.
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  programs.noisetorch.enable = true;

  environment.systemPackages =
    (with pkgs; [
      libxcvt
      clinfo
      virtualglLib
      vulkan-tools
      wayland-utils
      pciutils
      aha
      fwupd
      xclip # pipe to clipboard
      wl-clipboard # pipe to clipboard
      alsa-utils # amixer to control volume
      libnotify # notify-send https://specifications.freedesktop.org/icon-naming/latest/#names
      kdocker # put any app in the system tray

      proton-vpn # vpn
      mpv # video player
      harmonoid # audio player
      audacity # audio recorder / editor
      speedcrunch # calculator
      vscode # code editor
      obsidian # markdown editor
      xournalpp # handwritten note taking
      dbeaver-bin # database browser
      variety # wallpapers
      bruno # rest client
      deluge # torrent client
      # pureref # notes with imgaes
      anki # flash cards for learning
    ])
    ++ (with pkgs-unstable; [
      ani-cli # watch anime
      ani-skip # provides intro skipping to ani-cli

      kdePackages.kfind # file finder
      kdePackages.partitionmanager # partition manager
      kdePackages.filelight # disk usage analyzer
      remmina # rdp / vnc client
      anydesk # remote server and cliet
      rustdesk # remote server and cliet
      localsend # LAN file sharing
      kdePackages.kate # text editor
      onlyoffice-desktopeditors # office suite
      libreoffice-qt-stable # office suite
      hunspell # libre office spell check
      hunspellDicts.uk_UA # libre office spell check
      librewolf # browser
      google-chrome # browser
      nextcloud-client # cloud storage
      beeper # messaging app
      discord # messaging app
      # wechat-uos # wechat
      krita # image editor
      kdePackages.kdenlive # video editor
    ]);
  programs.kdeconnect.enable = true; # phone to pc connection
  programs.obs-studio.enable = true; # screen recorder
  programs.obs-studio.enableVirtualCamera = true;
  environment.sessionVariables = {
    PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = "true";
  };
  services.redis.servers."".appendOnly = false;

  systemd.user.services.nextcloud = {
    serviceConfig = {
      ExecStart = "${pkgs-unstable.nextcloud-client}/bin/nextcloud --background";
      Restart = "on-failure";
      RestartSec = 5;
    };
    wantedBy = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    after = ["graphical-session.target"];
  };
  systemd.user.services.discord = {
    serviceConfig = {
      ExecStart = "${pkgs-unstable.discord}/bin/discord --start-minimized";
      Restart = "on-failure";
      RestartSec = 5;
    };
    wantedBy = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    after = ["graphical-session.target"];
  };
  systemd.user.services.beeper = {
    serviceConfig = {
      ExecStart = "${pkgs-unstable.beeper}/bin/beeper --hidden";
      Restart = "on-failure";
      RestartSec = 5;
    };
    wantedBy = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    after = ["graphical-session.target"];
  };
  systemd.services.bins = {
    script = ''
      rm -f /usr/bin/variety;
      ln -s "${pkgs-unstable.variety}/bin/variety" /usr/bin/variety;
      sed -E -i 's/Exec=.+/Exec=\/bin\/sh -c "sleep 20 \&\& \/usr\/bin\/variety --profile \/home\/usama\/.config\/variety\/"/' /home/usama/.config/autostart/variety.desktop;
    '';
    wantedBy = ["multi-user.target"];
  };
}
