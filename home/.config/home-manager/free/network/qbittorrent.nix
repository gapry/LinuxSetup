{ pkgs, ... }:

let
  # https://pirateface.co/
  qbittorrent = pkgs.symlinkJoin {
    name = "${pkgs.qbittorrent.name}-gtk";
    paths = [ pkgs.qbittorrent ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    inherit (pkgs.qbittorrent) meta;
    postBuild = ''
      wrapProgram "$out/bin/qbittorrent" \
        --prefix GTK_PATH : "${pkgs.libcanberra-gtk3}${pkgs.libcanberra-gtk3.gtkModule}"
    '';
  };
in
{
  home.packages = [
    qbittorrent
  ];
}
