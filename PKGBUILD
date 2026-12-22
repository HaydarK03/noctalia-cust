
# Maintainer: Muhammad Haydar Ilham Kamil <kamilhaydar03@gmail.com>
# Based on the official Arch Linux noctalia PKGBUILD
# (Peter Jung, Robin Candau, Noctalia Team)

pkgname=noctalia
_upstream=noctalia
pkgver=5.7.0
pkgrel=1
pkgdesc='Noctalia desktop shell for Wayland with Radova branding and custom setup wizard'
arch=('x86_64')
url='https://github.com/noctalia-dev/noctalia'
license=('MIT')

depends=(
    'bash'
    'cairo'
    'curl'
    'fontconfig'
    'freetype2'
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
    'gpu-screen-recorder'
)

makedepends=(
    'meson'
    'nlohmann-json'
    'stb'
    'wayland-protocols'
	'git'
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

_configs=(
    settings.toml
    dock.toml
    bar.toml
    shell.toml
    lockscreen.toml
    plugins.toml
)

source=(
    "git+${url}.git#tag=v${pkgver}?signed"
    "official-plugins::git+https://github.com/noctalia-dev/official-plugins.git${_plugins_ref}"
)

sha256sums=('8d637d4e053f56fc20a5373b219bf11006740b6b55fbeb85874fc69a41ede956'
            'SKIP')

validpgpkeys=(
    5ED4FA03AA76CA17D2D50CEC19AE90196D0BA986
    4F5283A4B2B96ED8FE4E3E38C07C158BA51C22AA
)

backup=(
    'etc/xdg/noctalia/settings.toml'
    'etc/xdg/noctalia/dock.toml'
    'etc/xdg/noctalia/bar.toml'
    'etc/xdg/noctalia/shell.toml'
    'etc/xdg/noctalia/lockscreen.toml'
    'etc/xdg/noctalia/plugins.toml'
)


prepare() {
    local src="${srcdir}/${_upstream}"
    local custom="${startdir}/customization"

    echo "==> Applying Radova customization"

    # Setup wizard
    install -Dm644 "${custom}/wizard/setup_wizard_panel.cpp" \
        "${src}/src/shell/setup_wizard/setup_wizard_panel.cpp"

    install -Dm644 "${custom}/wizard/setup_wizard_panel.h" \
        "${src}/src/shell/setup_wizard/setup_wizard_panel.h"

    # Assets
    install -Dm644 "${custom}/assets/noctalia.svg" \
        "${src}/assets/noctalia.svg"

    install -Dm644 "${custom}/assets/noctalia-wallpaper.png" \
        "${src}/assets/noctalia-wallpaper.png"

    # Translation branding
    find "${src}/assets/translations" -type f \
        -exec sed -i \
        -e 's/Noctalia/Radova/g' \
        -e 's/NOCTALIA/RADOVA/g' {} +

    echo "==> Radova customization applied"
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

    XDG_CONFIG_DIRS=/nonexistent XDG_DATA_DIRS=/nonexistent meson test -C build --print-errorlogs
}

package() {
    meson install -C build --destdir "${pkgdir}"

    # Rebrand desktop entries
    if [[ -d "${pkgdir}/usr/share/applications" ]]; then
        find "${pkgdir}/usr/share/applications" -name '*.desktop' \
            -exec sed -i \
            -e '/^\(Name\|GenericName\|Comment\)\(\[[^]]*\]\)\?=/s/Noctalia/Radova/g' \
            -e '/^\(Name\|GenericName\|Comment\)\(\[[^]]*\]\)\?=/s/NOCTALIA/RADOVA/g' {} +
    fi

    # Shell completions
    install -Dm644 bash-completion \
        "${pkgdir}/usr/share/bash-completion/completions/${_upstream}"

    install -Dm644 fish-completion \
        "${pkgdir}/usr/share/fish/vendor_completions.d/${_upstream}.fish"

    install -Dm644 zsh-completion \
        "${pkgdir}/usr/share/zsh/site-functions/_${_upstream}"

    # Documentation
    install -Dm644 "${_upstream}/LICENSE" \
        "${pkgdir}/usr/share/licenses/${pkgname}/LICENSE"

    install -Dm644 "${_upstream}/README.md" \
        "${pkgdir}/usr/share/doc/${pkgname}/README.md"

    # Install hanya plugin screen_recorder dari repo resmi
    install -d "${pkgdir}/usr/share/radova/plugins"

    cp -r --no-preserve=ownership \
        "${srcdir}/official-plugins/screen_recorder" \
        "${pkgdir}/usr/share/radova/plugins/"
        
    # Radova configuration
    local cfg
    for cfg in "${_configs[@]}"; do
        install -Dm644 \
            "${startdir}/customization/config/${cfg}" \
            "${pkgdir}/etc/xdg/noctalia/${cfg}"
    done
}
