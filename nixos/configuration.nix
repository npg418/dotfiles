{ pkgs, ... }:
let
  man-pages-ja = pkgs.stdenvNoCC.mkDerivation {
    pname = "man-pages-ja";
    version = "0.5.0.0.20221215";
    src = pkgs.fetchurl {
      url = "https://deb.debian.org/debian/pool/main/m/manpages-ja/manpages-ja_0.5.0.0.20221215+dfsg-1_all.deb";
      hash = "sha256-TScOmh6Dvk3gwHKhEIkqF9ycqktQElcyQAasKNgsV0M=";
    };
    nativeBuildInputs = [ pkgs.dpkg ];
    unpackPhase = "dpkg-deb -x $src .";
    installPhase = ''
      mkdir -p $out/share
      cp -r usr/share/man $out/share/
    '';
  };
in
{
  i18n.defaultLocale = "ja_JP.UTF-8";
  time.timeZone = "Asia/Tokyo";

  programs = {
    zsh.enable = true;
    nix-ld.enable = true;
    ssh.startAgent = true;
  };

  environment.systemPackages = with pkgs; [
    man-pages
    man-pages-posix
    wget
    man-pages-ja
  ];

  documentation.dev.enable = true;

  users.users.nullp = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
    shell = pkgs.zsh;
  };
  environment.pathsToLink = [ "/share/zsh" ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "nullp"
    ];
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      hackgen-nf-font
      dejavu_fonts
    ];
    fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [
          "Noto Sans CJK JP"
          "DejaVu Sans"
        ];
        serif = [
          "Noto Serif JP"
          "DejaVu Serif"
        ];
        monospace = [
          "HackGen Console NF"
          "DejaVu Sans Mono"
        ];
      };
      subpixel.lcdfilter = "light";
    };
  };

  services.openssh = {
    enable = true;
    settings = {
      PermitTunnel = "yes";
    };
  };
}
