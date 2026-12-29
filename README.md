<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Tumblebugs</h1>

*Tumblebugs* is a puzzle game by Wildfire Studios from 2005: colorful bugs are pushed
along a path towards a hole in the ground, and you free them by launching others at them
to make groups of three. It was made for Windows 98 to XP. This gets its original trial
version running on today's systems, mainly on Linux with Wine, where it otherwise sits
in a small window in the middle of the screen.

There is a script that sets everything up, a Nix package with modules for NixOS and
Home Manager, an app menu entry and an icon. The game's own files are not changed.

- [What you need](#what-you-need)
- [Windows](#windows) · [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) ·
  [Fedora](#fedora) · [Arch](#arch) · [Other Linux](#other-linux) · [macOS](#macos)
- [Playing](#playing)
- [What the script does, and why](#what-the-script-does-and-why)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game's original installer. It is not in the git repository; the zip version of this
project has it in the folder `Game`.

| File | What it is | SHA-256 |
| --- | --- | --- |
| `TumbleBugsSetup.exe` | The trial version from 2005 (going by its settings, from the disc of *PC Gamer*, September 2005): the whole game, for 60 minutes | `5ff4931182c8a3c44c417dd2846b0990f8acfe6cd4d96ad154cdb4e6d89cc1ae` |

The 60 minutes are playing time; they only go down while the game runs. After that, it
wants a registration code, and the shop that sold those (Reflexive Arcade) is closed. If
you have a code, enter it under **Already Paid**.

**To play without a limit, get the game on Steam:**
[Tumblebugs](https://store.steampowered.com/app/1843880/Tumblebugs/). It is still sold
there. On Linux, Steam runs it with Proton, and you don't need
anything from here.

## Windows

You don't need anything from here except the installer.

1. Run `TumbleBugsSetup.exe`. Windows warns about an unknown publisher, because the file
   is from 2005.
2. Start the game from the Start menu or the desktop.

Not tested here. If it doesn't start, right-click the game's shortcut, then *Properties →
Compatibility*, and try *Windows XP (Service Pack 3)*.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/tumblebugs -- install ~/Downloads/TumbleBugsSetup.exe
nix run github:KaleniG/tumblebugs
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.tumblebugs = {
  url = "github:KaleniG/tumblebugs";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.tumblebugs.nixosModules.default ];
programs.tumblebugs.enable = true;
```

or, with Home Manager:

```nix
imports = [ inputs.tumblebugs.homeManagerModules.default ];
programs.tumblebugs.enable = true;
```

Rebuild, then install the game itself once:

```sh
tumblebugs install ~/Downloads/TumbleBugsSetup.exe
```

After that, *Tumblebugs* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/tumblebugs";`, or
`nix run path:. -- install` and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.tumblebugs = {
  wineFolder = null;  # where the game goes; e.g. "$HOME/Games/Tumblebugs"
                      # null: ~/.local/share/tumblebugs/wine
  package = …;        # another Wine: pkgs.callPackage "${inputs.tumblebugs}/package.nix" { winePackage = …; }
};
```

There is also `overlays.default`, which adds `pkgs.tumblebugs`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386
sudo apt update
sudo apt install wine wine32:i386
```

Then, in the folder with this README:

```sh
./tumblebugs install    # with the installer behind it, if it is not in Game or Downloads
./tumblebugs menu    # adds it to your app menu
./tumblebugs         # starts it
```

Debian 12 and Ubuntu 24.04 have a Wine older than version 10, which can't enlarge the
picture; see [below](#if-something-doesnt-work).

## Fedora

```sh
sudo dnf install wine
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine (version 10 or newer, able to run 32-bit programs), then use the same three
commands as for [Debian](#debian-ubuntu-mint). To use a Wine that isn't the system's, set
`WINE` and `WINESERVER` to its programs. For Lutris, Bottles and the like, follow the
steps [by hand](#what-the-script-does-and-why).

## macOS

Not tested. Homebrew stopped offering Wine in September 2026, so the simplest way is
[CrossOver](https://www.codeweavers.com/crossover) (paid, with a trial): make a bottle and
run the installer in it. If you do have `wine` in your terminal, the script should work as
on Linux, except for `./tumblebugs menu`.

## Playing

| | |
| --- | --- |
| Move the mouse | Aim |
| Left click | Launch the bug |
| Right click | Change to another of the three bugs on Tumble's back |
| Space | Switch between two launching spots, on the rounds that have them |
| P | Pause and menu |

Leave the game with *Exit* in its main menu, or your name and progress aren't saved.

The game normally starts in 800 x 600 with 16-bit color. The script sets it to 1024 x 768
with 32-bit color before the first start; you can change that under *Options*.

The full manual, with all power-ups and how scoring works, is `readme.txt` in the game's
folder (`tumblebugs status` shows where that is).

All commands:

```
tumblebugs                  start the game
tumblebugs install [FILE]   set everything up from TumbleBugsSetup.exe
tumblebugs menu             add the game to the app menu (not needed on NixOS)
tumblebugs status           show what is installed where
tumblebugs remove           delete the game, its progress and everything made here
```

## What the script does, and why

The game itself works in Wine as it is. The script makes a Wine folder just for it, in
`~/.local/share/tumblebugs/wine`, keeps that apart from your own files, and takes care of
the picture. To do the same by hand, for example in Lutris or Bottles:

1. **Create a new Wine folder** (prefix, bottle) and run `TumbleBugsSetup.exe` in it. With
   `/verysilent` behind it, it doesn't ask anything.

2. **Let Wine enlarge the picture.** The game switches the screen to a small, old size,
   which today's desktops don't do. Without help, its Direct3D mode fails, and it falls
   back to a small window in the middle of the screen. In Wine's registry (`wine regedit`),
   under `HKEY_CURRENT_USER\Software\Wine\X11 Driver`, add a string `EmulateModeset` with
   the value `Y`. Needs Wine 10.

3. **Choose the sharper picture**: in the game, *Options*, *1024x768* and *32-bit color*.
   The script writes this into the game's settings file,
   `AppData/Roaming/Wildfire/TBConfig.xml` in the Wine folder, if there is none yet.

4. **Start** `Tumblebugs.exe` in `C:\Program Files (x86)\Tumble Bugs`.

The Nix package uses Wine 11.21 instead of the stable 11.0. With 11.0, there is often a
white bar to the left of the picture instead of a black one.

Tested in December 2026 with Wine 11.21 on NixOS, 10.0 on Debian 13, 11.0 on Fedora 43
and 11.23 on Arch.

## If something doesn't work

- **A small picture in the middle of the screen:** your Wine is older than version 10. Get
  a newer one from [WineHQ](https://gitlab.winehq.org/wine/wine/-/wikis/Download).
- **A white bar next to the picture:** a flaw of some Wine versions, 11.0 among them. It is
  harmless and usually gone after starting the game again; 11.21 doesn't have it.
- **"We tried to start both DirectX 7 and OpenGL video drivers…":** your graphics driver has
  no 32-bit part, which some systems need. On Arch, install the `lib32-` package of your
  driver; on NixOS, the NixOS module takes care of it; with Home Manager or `nix run`, set
  `hardware.graphics.enable32Bit = true;` in your NixOS configuration.
- **To see what Wine says:** `WINEDEBUG=fixme-all ./tumblebugs`. The game's own log is
  `AppData/Roaming/Wildfire/wfdebug.log` in the Wine folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- *Tumblebugs* and its artwork, including the character in `icon.png`: © 2005 Wildfire
  Studios Pty. Ltd. This project has nothing to do with Wildfire Studios, GameHouse or
  Reflexive.
- **The installer** comes without any license that allows passing it on, and the game is
  still sold. Please don't upload it, and don't post registration codes in the issues.

`./make-zip TumbleBugsSetup.exe` packs this project together with the installer into a zip
in `dist/`, for your own computers (needs `zip`).
