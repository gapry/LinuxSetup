{ pkgs, config, ... }:

let
  fcitxGtkCache = pkgs.runCommand "firefox-fcitx5-gtk-immodules.cache" { } ''
    ${pkgs.gtk3.dev}/bin/gtk-query-immodules-3.0 \
      ${pkgs.fcitx5-gtk}/lib/gtk-3.0/3.0.0/immodules/im-fcitx5.so > "$out"
  '';
  firefox = pkgs.firefox.overrideAttrs (old: {
    makeWrapperArgs = (old.makeWrapperArgs or [ ]) ++ [
      "--set"
      "GTK_IM_MODULE"
      "fcitx"
      "--set"
      "GTK_IM_MODULE_FILE"
      "${fcitxGtkCache}"
    ];
  });
in
{
  imports = [ ../../driver/gpu-driver.nix ];

  home.packages = [
    (config.lib.gpuDriver.wrap firefox)
  ];
}
