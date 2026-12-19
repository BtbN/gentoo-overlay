# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit linux-info xdg

DESCRIPTION="All-in-one voice and text chat for gamers (self-updating bootstrapper)"
HOMEPAGE="https://discord.com/"
S="${WORKDIR}/${PN^}"

LICENSE="all-rights-reserved"
SLOT="0"
RESTRICT="bindist mirror strip test"
PROPERTIES="live"

# Needed by the apps the bootstrapper installs into $HOME:
# the Electron host and Phoenix, which dlopens most of its libraries
RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	dev-libs/expat
	dev-libs/glib:2
	media-libs/gstreamer:1.0
	media-plugins/gst-plugins-meta:1.0
	dev-libs/nspr
	dev-libs/nss
	dev-libs/wayland
	media-libs/alsa-lib
	media-libs/fontconfig
	media-libs/libpulse
	media-libs/libva
	media-libs/mesa[gbm(+)]
	media-libs/vulkan-loader
	media-video/pipewire
	net-print/cups
	sys-apps/dbus
	sys-apps/util-linux
	sys-libs/glibc
	virtual/libudev
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libdrm
	x11-libs/libnotify
	x11-libs/libX11
	x11-libs/libXScrnSaver
	x11-libs/libXcomposite
	x11-libs/libXcursor
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon[X]
	x11-libs/libxshmfence
	x11-libs/pango
"

QA_PREBUILT="*"

# No setuid chrome-sandbox for an app living in $HOME
CONFIG_CHECK="~USER_NS"

src_unpack() {
	wget -O "${T}/${PN}.tar.gz" \
		"https://discord.com/api/downloads/distributions/app/installers/latest?channel=stable&platform=linux&arch=x64&format=tar.gz" || die
	unpack "${T}/${PN}.tar.gz"
}

src_install() {
	# Debian maintainer script
	rm postinst.sh || die

	# Same layout as upstream's .deb, which the launcher expects
	dodir /usr/share/${PN}
	cp -a --no-preserve=ownership . "${ED}/usr/share/${PN}/" || die
	dosym ../share/${PN}/${PN} /usr/bin/${PN}
	dosym ../${PN}/${PN}.desktop /usr/share/applications/${PN}.desktop
	dosym ../${PN}/${PN}.png /usr/share/pixmaps/${PN}.png
}

pkg_postinst() {
	xdg_pkg_postinst

	elog "Discord now installs and updates itself in ~/.config/discord/app-*."
	elog "Earlier ebuilds set SKIP_HOST_UPDATE in ~/.config/discord/settings.json;"
	elog "remove that key (and SKIP_MODULE_UPDATE, if present) to allow updates."
}
