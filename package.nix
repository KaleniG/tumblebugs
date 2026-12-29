{ lib
, stdenvNoCC
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Wine 11.0, the stable one, often leaves a white bar next to the picture; 11.21 doesn't.
  # Not called "wine", or callPackage would fill in the stable one.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, gnugrep
, libnotify
  # Where the game is installed to, e.g. "$HOME/Games/tumblebugs". null: ~/.local/share/tumblebugs/wine
, wineFolder ? null
}:

let
  entry = {
    desktopName = "Tumblebugs";
    comment = "Match and free the captured bugs, from 2005";
    exec = "tumblebugs";
    icon = "tumblebugs";
    categories = [ "Game" ];
  };

  wrapperArgs = [
    "--set" "TUMBLEBUGS_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [ winePackage coreutils gnugrep libnotify ])
  ] ++ lib.optionals (wineFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export TUMBLEBUGS_PREFIX="''${TUMBLEBUGS_PREFIX:-${wineFolder}}"''
  ];
in
stdenvNoCC.mkDerivation {
  pname = "tumblebugs";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./tumblebugs ./icon.png ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem (entry // { name = "tumblebugs"; startupWMClass = "tumblebugs.rwg"; }))
    # The launcher is a window of another program; this hidden entry gives it the same icon.
    (makeDesktopItem (entry // { name = "tumblebugs-launcher"; startupWMClass = "tumblebugs.exe"; noDisplay = true; }))
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 tumblebugs $out/bin/tumblebugs
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/tumblebugs.png
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/tumblebugs ${lib.escapeShellArgs wrapperArgs}
  '';

  meta = {
    description = "Setup and launcher for Tumblebugs (Wildfire Studios, 2005) under Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/tumblebugs";
    license = lib.licenses.mit;
    mainProgram = "tumblebugs";
    platforms = [ "x86_64-linux" ];
  };
}
