{ pkgs, ... }:
let
  version = "0.2.0";

  script = pkgs.runCommand "enable-discards" { } ''
    install -Dm755 ${./enable-discards.sh} $out/bin/enable-discards
  '';
in
pkgs.dockerTools.buildLayeredImage {
  name = "ghcr.io/ccwoolf/longhorn-enable-discards";
  tag = version;
  contents = [
    script
    pkgs.bashNonInteractive
    pkgs.cryptsetup
    pkgs.inotify-tools
    pkgs.coreutils
  ];
  config = {
    Entrypoint = [ "/bin/enable-discards" ];
    Env = [ "PATH=/bin" ];
    Labels = {
      "org.opencontainers.image.title" = "longhorn-enable-discards";
      "org.opencontainers.image.description" = "Enables discards on open LUKS2 volumes so Longhorn trim works";
      "org.opencontainers.image.licenses" = "MIT";
      "org.opencontainers.image.source" = "https://github.com/ccwoolf/containers";
      "org.opencontainers.image.version" = version;
      "io.cryptsetup.version" = pkgs.cryptsetup.version;
    };
  };
}
