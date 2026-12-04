{ userConfig, ... }:

{
  home.sessionVariables = {
    BSPICE_MODELS = "${userConfig.homeDirectory}/.nix-profile/share/betterspice/models";
  };
}
