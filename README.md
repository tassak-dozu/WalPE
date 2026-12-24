# WalPE

**Animated wallpapers for your Linux desktop.** WalPE plays Wallpaper Engine wallpapers,
videos, web pages, GIFs and pictures, on X11 and Wayland.

![WalPE playing animated wallpapers on two monitors](docs/demo.gif)

## What it does

- Plays Wallpaper Engine **scene**, **video** and **web** wallpapers, plus your own videos,
  GIFs and pictures.
- Finds and downloads wallpapers from the **Steam Workshop**. WalPE never sees your Steam
  password.
- Shows a different wallpaper on each monitor.
- Reacts to your music and can show what is playing.
- Pauses by itself when a window covers it, when you go fullscreen or when the screen sleeps.
- Lets you change each wallpaper's options and quality, from a window, a tray icon or the
  command line.

3D model scenes and `application` wallpapers do not work. Most scene wallpapers need your
own copy of Wallpaper Engine for their effects
([what works without it](docs/USAGE.md#wallpaper-engine-assets)).

## Get started

```sh
git clone https://github.com/tassak-dozu/WalPE
cd WalPE
scripts/install-deps.sh
meson setup build
meson compile -C build
./build/walpe
```

That opens the library window: pick a wallpaper and it starts playing. Nothing has to be
installed.

`install-deps.sh` knows Debian, Ubuntu, Fedora, Arch, Alpine, Gentoo and the systems built on
them. On anything else, install the [dependencies](docs/BUILDING.md#dependencies) yourself.

To have WalPE start when you log in, see
[Starting with the session](docs/USAGE.md#starting-with-the-session).

## Good to know

WalPE is young. So far it has been used on one real machine, with an NVIDIA card and X11.
Wayland, AMD, Intel and ARM support has only been tested in software, so expect rough edges
there ([known limitations](docs/LIMITATIONS.md)). If something breaks, please
[report it](docs/BUG-REPORTS.md).

## Learn more

- [Using WalPE](docs/USAGE.md): the Workshop, pausing, the tray and the command line
- [Settings](docs/SETTINGS.md) and [sound](docs/SOUND.md)
- [Building and installing](docs/BUILDING.md)
- [Wayland](docs/WAYLAND.md), with an [add-on for KDE Plasma](contrib/plasma/README.md)
- [Development](docs/DEVELOPMENT.md) and the [changelog](CHANGELOG.md)

Everything else is in [docs/](docs).

## Disclaimer

WalPE is an independent project. It is not affiliated with or endorsed by Wallpaper Engine,
its developers or Valve, and it ships none of Wallpaper Engine's files. You use your own
wallpapers and your own copy of Wallpaper Engine.
