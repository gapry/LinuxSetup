{ pkgs, ... }:

let
  settings = ../../settings/prometheus;
  service = pkgs.replaceVars (settings + "/smartctl-exporter.service") {
    smartctlExporter = "${pkgs.prometheus-smartctl-exporter}/bin/smartctl_exporter";
    smartctl = "${pkgs.smartmontools}/bin/smartctl";
  };
in
{
  home.packages = [
    pkgs.prometheus-smartctl-exporter
  ];

  xdg.configFile."smartctl-exporter/smartctl-exporter.service".source = service;
}
