# Looting Glass: Wayland-native Path of Exile 1 & 2 price checker (Rust + Qt 6).
# Built from source: the upstream release binary is built on Arch and linked
# against Arch's Qt, so it does not run on NixOS.
{
  lib,
  fetchFromGitHub,
  rustPlatform,
  cmake,
  pkg-config,
  qt6,
  kdePackages,
  dbus,
  coreutils,
  symlinkJoin,
  writeShellScriptBin,
}:
let
  # Nixpkgs splits Qt 6 into per-module store paths, while qt-build-utils
  # (via cxx-qt-build) reads every module's .prl files and Qt tools from the
  # single prefix `qmake -query` reports. Merge the modules into one prefix and
  # give the build a qmake that answers with those merged paths.
  qtPrefix = symlinkJoin {
    name = "qt6-merged";
    paths = [
      qt6.qtbase
      qt6.qtdeclarative
      qt6.qtwayland
      qt6.qtsvg
    ];
    ignoreCollisions = true;
  };

  qmake = writeShellScriptBin "qmake" ''
    real=${qt6.qtbase}/bin/qmake
    merged=${qtPrefix}
    if [ "$1" = "-query" ]; then
      case "$2" in
        QT_INSTALL_PREFIX|QT_INSTALL_ARCHDATA|QT_INSTALL_DATA|QT_HOST_PREFIX) echo "$merged" ;;
        QT_INSTALL_LIBS|QT_HOST_LIBS) echo "$merged/lib" ;;
        QT_INSTALL_HEADERS|QT_HOST_HEADERS) echo "$merged/include" ;;
        QT_INSTALL_BINS|QT_INSTALL_BINS/get|QT_HOST_BINS|QT_HOST_BINS/get) echo "$merged/bin" ;;
        QT_INSTALL_LIBEXECS|QT_INSTALL_LIBEXECS/get|QT_HOST_LIBEXECS|QT_HOST_LIBEXECS/get) echo "$merged/libexec" ;;
        QT_INSTALL_PLUGINS|QT_HOST_PLUGINS|QT_HOST_PLUGINS/get) echo "$merged/lib/qt-6/plugins" ;;
        QT_INSTALL_QML|QT_HOST_QML) echo "$merged/lib/qt-6/qml" ;;
        QT_VERSION) echo "${qt6.qtbase.version}" ;;
        *) "$real" "$@" | ${coreutils}/bin/sed "s|${qt6.qtbase}|$merged|g" ;;
      esac
      exit 0
    fi
    exec "$real" "$@"
  '';
in
rustPlatform.buildRustPackage rec {
  pname = "looting-glass";
  version = "0.13.3";

  src = fetchFromGitHub {
    owner = "looting-glass";
    repo = "desktop";
    rev = "v0.13.3";
    hash = "sha256-KomigHsWMz9EI70mwc6kP3XN3XGF1FxYl1wVca0Xops=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  # qtbase's setup hook exports QMAKE pointing at qtbase; override it after
  # setup so qt-build-utils sees the merged Qt prefix.
  preBuild = ''
    export QMAKE="${qmake}/bin/qmake"
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    dbus
    kdePackages.kirigami
    kdePackages.layer-shell-qt
    kdePackages.qqc2-desktop-style
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtsvg
    qt6.qtwayland
  ];

  # Upstream's cargo tests include platform/mock integration tests; build only.
  doCheck = false;

  postInstall = ''
    install -Dm644 data/dev.lootingglass.LootingGlass.desktop \
      $out/share/applications/dev.lootingglass.LootingGlass.desktop
    substituteInPlace $out/share/applications/dev.lootingglass.LootingGlass.desktop \
      --replace-fail 'Exec=lootingglass' "Exec=$out/bin/lootingglass"
    install -Dm644 data/icons/dev.lootingglass.LootingGlass.svg \
      $out/share/icons/hicolor/scalable/apps/dev.lootingglass.LootingGlass.svg
  '';

  meta = {
    description = "Wayland-native price checker for Path of Exile 1 and 2";
    homepage = "https://github.com/looting-glass/desktop";
    changelog = "https://github.com/looting-glass/desktop/releases/tag/v${version}";
    license = lib.licenses.gpl3Plus;
    mainProgram = "lootingglass";
    platforms = [ "x86_64-linux" ];
  };
}
