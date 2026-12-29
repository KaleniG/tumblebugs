# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.tumblebugs;
in
{
  options.programs.tumblebugs = {
    enable = lib.mkEnableOption "Tumblebugs (2005) under Wine. The game itself is installed afterwards, with `tumblebugs install`";

    wineFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/Tumblebugs";
      description = "The Wine folder the game is installed in. null means ~/.local/share/tumblebugs/wine.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) wineFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.tumblebugs) wineFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
