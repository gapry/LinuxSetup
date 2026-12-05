let
  homeDir = builtins.getEnv "HOME";
  user = builtins.getEnv "USER";
  hm = (builtins.getFlake (homeDir + "/.config/home-manager")).homeConfigurations.${user};
  pkgs = hm.pkgs;
  lib = pkgs.lib;

  derivationsIn = directory:
    let
      content = builtins.readDir directory;
      names = builtins.attrNames content;
      files = builtins.filter
        (name: content.${name} == "regular" && lib.hasSuffix ".nix" name && !(directory == ./. && name == "default.nix"))
        names;
      directories = builtins.filter
        (name: content.${name} == "directory")
        names;
    in
    map
      (name: {
        name = lib.removeSuffix ".nix" name;
        path = directory + "/${name}";
      })
      files ++
    builtins.concatLists
      (map (name: derivationsIn (directory + "/${name}")) directories);

  driverArgs = {
    wrapGL = hm.config.lib.gpuDriver.wrap;
    gpuDriver = hm.config.lib.gpuDriver;
  };

  loadDerivation = path:
    let
      fn = import path;
      extraArgs = builtins.intersectAttrs (builtins.functionArgs fn) driverArgs;
    in
    pkgs.callPackage fn extraArgs;
in
lib.listToAttrs (map
  (item: {
    inherit (item) name;
    value = loadDerivation item.path;
  })
  (derivationsIn ./.))
