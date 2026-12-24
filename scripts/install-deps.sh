#!/bin/sh
# install-deps.sh [--tests] [--yes]
# Installs the packages WalPE is built with, every optional part included, on Debian, Ubuntu,
# Fedora, Arch, Alpine, Gentoo and the systems built on them. docs/BUILDING.md says what each is for.
#   --tests   also what the test suite starts: virtual screens, a sound server, ffmpeg ...
#   --yes     do not ask before installing
set -eu

tests=0
yes=0
for a in "$@"; do
	case "$a" in
	--tests) tests=1 ;;
	--yes | -y) yes=1 ;;
	-h | --help) sed -n '2,6s/^# \{0,1\}//p' "$0"; exit 0 ;;
	*) echo "install-deps: unknown option '$a' (--tests, --yes, --help)" >&2; exit 2 ;;
	esac
done

as_root() {
	if [ "$(id -u)" = 0 ]; then "$@"
	elif command -v sudo > /dev/null 2>&1; then sudo "$@"
	elif command -v doas > /dev/null 2>&1; then doas "$@"
	else echo "install-deps: run this as root, or install sudo" >&2; exit 1
	fi
}

ID='' ID_LIKE=''
[ ! -r /etc/os-release ] || . /etc/os-release
family=
for id in $ID $ID_LIKE; do
	case "$id" in
	debian | ubuntu) family=debian ;;
	fedora) family=fedora ;;
	arch) family=arch ;;
	alpine) family=alpine ;;
	gentoo) family=gentoo ;;
	*) continue ;;
	esac
	break
done

case "$family" in
debian)
	set -- build-essential meson ninja-build pkg-config python3 git \
		libglib2.0-dev libjson-glib-dev libgdk-pixbuf-2.0-dev libpango1.0-dev \
		libfontconfig-dev libepoxy-dev libegl-dev liblz4-dev libgtk-4-dev \
		libx11-dev libxext-dev libxinerama-dev libxi-dev libxrandr-dev libxrender-dev \
		libwayland-dev libavcodec-dev libavutil-dev libwebkitgtk-6.0-dev libsoup-3.0-dev \
		libgstreamer1.0-dev libpulse-dev libquickjs ffmpeg librsvg2-common \
		gstreamer1.0-tools gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-libav
	[ $tests = 0 ] || set -- "$@" ca-certificates xvfb xdotool x11-xserver-utils sway grim \
		wl-clipboard dbus dbus-daemon procps unzip fonts-dejavu-core libgl1-mesa-dri \
		libegl-mesa0 pulseaudio pulseaudio-utils
	[ $yes = 0 ] || set -- -y "$@"
	as_root apt-get update
	as_root env DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends "$@"
	;;
fedora)
	# no package has the QuickJS WalPE builds with: scripts in scene wallpapers stay still
	set -- gcc meson ninja-build pkgconf-pkg-config python3 git binutils \
		glib2-devel json-glib-devel gdk-pixbuf2-devel pango-devel fontconfig-devel \
		libepoxy-devel mesa-libEGL-devel lz4-devel gtk4-devel \
		libX11-devel libXext-devel libXinerama-devel libXi-devel libXrandr-devel \
		libXrender-devel wayland-devel libavcodec-free-devel libavutil-free-devel \
		webkitgtk6.0-devel libsoup3-devel gstreamer1-devel pulseaudio-libs-devel \
		/usr/bin/ffmpeg /usr/bin/ffprobe librsvg2 gstreamer1-plugins-base gstreamer1-plugins-good
	[ $tests = 0 ] || set -- "$@" xorg-x11-server-Xvfb xdotool xrandr sway grim wl-clipboard \
		dbus-daemon procps-ng unzip which diffutils dejavu-sans-fonts mesa-dri-drivers \
		mesa-libEGL pulseaudio-utils
	[ $yes = 0 ] || set -- -y "$@"
	as_root dnf install --setopt=install_weak_deps=False "$@"
	;;
arch)
	# QuickJS is in the AUR only (quickjs): without it scripts in scene wallpapers stay still
	set -- base-devel meson ninja python git \
		glib2 json-glib gdk-pixbuf2 pango cairo fontconfig libepoxy libglvnd lz4 gtk4 \
		libx11 libxext libxinerama libxi libxrandr libxrender wayland ffmpeg \
		webkitgtk-6.0 libsoup3 gstreamer libpulse librsvg \
		gst-plugins-base gst-plugins-good gst-libav
	[ $tests = 0 ] || set -- "$@" xorg-server-xvfb xdotool xorg-xrandr sway grim wl-clipboard \
		dbus procps-ng unzip ttf-dejavu mesa
	[ $yes = 0 ] || set -- --noconfirm "$@"
	# (-u: Arch does not support installing against an older system)
	as_root pacman -Syu --needed "$@"
	;;
alpine)
	set -- build-base meson pkgconf python3 git \
		glib-dev json-glib-dev gdk-pixbuf-dev pango-dev fontconfig-dev libepoxy-dev \
		mesa-dev lz4-dev gtk4.0-dev \
		libx11-dev libxext-dev libxinerama-dev libxi-dev libxrandr-dev libxrender-dev \
		wayland-dev ffmpeg-dev webkit2gtk-6.0-dev libsoup3-dev gstreamer-dev \
		pulseaudio-dev quickjs-dev \
		ffmpeg librsvg font-dejavu mesa-dri-gallium mesa-egl mesa-gles gst-plugins-base gst-plugins-good
	[ $tests = 0 ] || set -- "$@" bash xvfb xdotool xrandr sway grim wl-clipboard dbus procps-ng \
		unzip pulseaudio pulseaudio-utils
	[ $yes = 1 ] || set -- -i "$@"
	as_root apk add "$@"
	;;
gentoo)
	# the Gentoo tree has no QuickJS WalPE builds with: without it scripts in scene wallpapers
	# stay still (docs/BUILDING.md, "Dependencies")
	set -- dev-build/meson dev-build/ninja virtual/pkgconfig dev-lang/python dev-vcs/git \
		dev-libs/glib dev-libs/json-glib x11-libs/gdk-pixbuf x11-libs/pango \
		media-libs/fontconfig media-libs/libepoxy media-libs/libglvnd media-libs/mesa \
		app-arch/lz4 gui-libs/gtk:4 \
		x11-libs/libX11 x11-libs/libXext x11-libs/libXinerama x11-libs/libXi \
		x11-libs/libXrandr x11-libs/libXrender dev-libs/wayland dev-util/wayland-scanner \
		media-video/ffmpeg net-libs/webkit-gtk:6 net-libs/libsoup:3.0 media-libs/gstreamer \
		media-libs/libpulse media-libs/gst-plugins-base media-libs/gst-plugins-good \
		media-plugins/gst-plugins-libav
	[ $tests = 0 ] || set -- "$@" x11-base/xorg-server x11-misc/xdotool x11-apps/xrandr \
		gui-wm/sway gui-apps/grim gui-apps/wl-clipboard sys-apps/dbus sys-process/procps \
		app-arch/unzip media-fonts/dejavu media-sound/pulseaudio-daemon
	[ $yes = 1 ] || set -- --ask "$@"
	as_root emerge --noreplace "$@"
	;;
*)
	echo "install-deps: no package list for this system (${ID:-unknown}). What WalPE needs:" >&2
	echo "docs/BUILDING.md, \"Dependencies\"" >&2
	exit 1
	;;
esac
