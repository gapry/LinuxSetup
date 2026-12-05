let
  homeDir = builtins.getEnv "HOME";
  user = builtins.getEnv "USER";
  hm = (builtins.getFlake (homeDir + "/.config/home-manager")).homeConfigurations.${user};
  pkgs = hm.pkgs;
  lib = pkgs.lib;

  driverArgs = {
    wrapGL = hm.config.lib.gpuDriver.wrap;
    gpuDriver = hm.config.lib.gpuDriver;
  };

  joinPath = directory: name:
    directory + "/${name}";

  isRegularFile = content: name:
    content.${name} == "regular";

  isDirectory = content: name:
    content.${name} == "directory";

  isNixFile = name:
    lib.hasSuffix ".nix" name;

  isRootDefault = directory: name:
    directory == ./. && name == "default.nix";

  isDerivationFile = directory: content: name:
    isRegularFile content name
    && isNixFile name
    && !(isRootDefault directory name);

  directoryEntryFile = directory:
    "${builtins.baseNameOf (toString directory)}.nix";

  isPackageDirectory = directory: content:
    let
      entryFile = directoryEntryFile directory;
    in
    directory != ./.
    && builtins.hasAttr entryFile content
    && isRegularFile content entryFile;

  makeEntry = directory: name: {
    name = lib.removeSuffix ".nix" name;
    path = joinPath directory name;
  };

  discoverIn = directory:
    let
      content = builtins.readDir directory;
      names = builtins.attrNames content;
      entryFile = directoryEntryFile directory;
      packageEntry = makeEntry directory entryFile;
      files = builtins.filter (isDerivationFile directory content) names;
      subdirs = builtins.filter (isDirectory content) names;
      fileEntries = map (makeEntry directory) files;
      subdirPaths = map (joinPath directory) subdirs;
      subdirEntries = builtins.concatMap discoverIn subdirPaths;
    in
    if isPackageDirectory directory content then
      [ packageEntry ]
    else
      fileEntries ++ subdirEntries;

  loadDerivation = path:
    let
      fn = import path;
      extraArgs = builtins.intersectAttrs (builtins.functionArgs fn) driverArgs;
    in
    pkgs.callPackage fn extraArgs;

  toNamedPackage = entry: {
    inherit (entry) name;
    value = loadDerivation entry.path;
  };
in
lib.pipe ./. [
  discoverIn
  (map toNamedPackage)
  lib.listToAttrs
]
