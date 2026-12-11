# Maintainer: Nama Kamu <email@contoh.com>
# Based on the official Arch Linux noctalia PKGBUILD
# (Peter Jung, Robin Candau, Noctalia Team)

pkgname=lumora-shell
_upstream=noctalia
pkgver=5.7.0
pkgrel=1
pkgdesc='Noctalia desktop shell for Wayland with Lumora branding and custom setup wizard'
arch=('x86_64')
url='https://github.com/noctalia-dev/noctalia'
license=('MIT')
depends=(
	'bash'
	'cairo'
	'curl'
	'fontconfig'
	'freetype2'
	'git'
	'glib2'
	'glibc'
	'harfbuzz'
	'hicolor-icon-theme'
	'jemalloc'
	'libgcc'
	'libglvnd'
	'libical'
	'libjxl'
	'libpipewire'
	'libqalculate'
	'librsvg'
	'libsecret'
	'libsndfile'
	'libsodium'
	'libstdc++'
	'libwebp'
	'libwireplumber'
	'libxkbcommon'
	'libxml2'
	'md4c'
	'pam'
	'polkit'
	'pango'
	'sdbus-cpp'
	'tomlplusplus'
	'wayland'
)
makedepends=(
	'meson'
	'nlohmann-json'
	'stb'
	'wayland-protocols'
)
checkdepends=(
	'pipewire'
	'ttf-dejavu'
)
optdepends=(
	"ddcutil: monitor brightness control"
	"power-profiles-daemon: power profile management"
	"upower: battery and power device integration"
)
provides=("${_upstream}=${pkgver}")
conflicts=("${_upstream}")

_configs=(settings.toml dock.toml bar.toml shell.toml lockscreen.toml)

source=("git+${url}.git#tag=v${pkgver}?signed")

sha256sums=('8d637d4e053f56fc20a5373b219bf11006740b6b55fbeb85874fc69a41ede956')

validpgpkeys=(5ED4FA03AA76CA17D2D50CEC19AE90196D0BA986  # Ly-sec (gh) <itslysec@gmail.com>, retrieved from https://github.com/ly-sec.gpg
              4F5283A4B2B96ED8FE4E3E38C07C158BA51C22AA) # Lemmy <lemmy@noctalia.dev>, retrieved from https://github.com/ItsLemmy.gpg
backup=(
	'etc/xdg/noctalia/settings.toml'
	'etc/xdg/noctalia/dock.toml'
	'etc/xdg/noctalia/bar.toml'
	'etc/xdg/noctalia/shell.toml'
	'etc/xdg/noctalia/lockscreen.toml'
)

prepare() {
	local custom="${startdir}/customization"
	local f

	# Validasi sintaks TOML sebelum build
	for f in "${_configs[@]}"; do
		python -c 'import sys,tomllib; tomllib.load(open(sys.argv[1],"rb"))' "${custom}/config/${f}"
	done

	# Terapkan kustomisasi ke source hasil clone
	bash "${startdir}/scripts/apply-customization.sh" "${srcdir}/${_upstream}" "${custom}"
}

build() {
	arch-meson "${_upstream}" build
	meson compile -C build

	for shell in bash fish zsh; do
		"./build/${_upstream}" completions "${shell}" > "${shell}-completion"
	done
}

check() {
	export NOCTALIA_APP_ASSETS_DIR="${srcdir}/${_upstream}/assets"
	export NOCTALIA_LIBRARY_ASSETS_DIR="${srcdir}/${_upstream}/lib/assets"
	meson test -C build --print-errorlogs
}

package() {
	meson install -C build --destdir "${pkgdir}"
	
	# Rebrand entri desktop (hanya teks tampilan, bukan Exec/Icon/nama file)
	local desktop
	while IFS= read -r -d '' desktop; do
		sed -i -E \
			-e '/^(Name|GenericName|Comment)(\[[^]]+\])?=/ s/Noctalia/Lumora/g' \
			-e '/^(Name|GenericName|Comment)(\[[^]]+\])?=/ s/NOCTALIA/LUMORA/g' \
			"$desktop"
	done < <(find "${pkgdir}/usr/share/applications" -name '*.desktop' -print0)

	install -Dm 644 bash-completion "${pkgdir}/usr/share/bash-completion/completions/${_upstream}"
	install -Dm 644 fish-completion "${pkgdir}/usr/share/fish/vendor_completions.d/${_upstream}.fish"
	install -Dm 644 zsh-completion  "${pkgdir}/usr/share/zsh/site-functions/_${_upstream}"

	install -Dm 644 "${_upstream}/LICENSE"   "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"
	install -Dm 644 "${_upstream}/README.md" "${pkgdir}/usr/share/doc/${pkgname}/README.md"

	local cfg
	for cfg in "${_configs[@]}"; do
		install -Dm 644 "${startdir}/customization/config/${cfg}" "${pkgdir}/etc/xdg/noctalia/${cfg}"
	done
}
