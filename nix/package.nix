{
  lib,
  stdenvNoCC,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeBinaryWrapper,
  dbus,
  fontconfig,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  postgresql_18,
}:

let
  runtimeLibraries = [
    dbus
    fontconfig
    libxkbcommon
    vulkan-loader
    wayland
  ];
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "tavolo";
  # Pin a published release: Cargo.toml may already name an unreleased version.
  version = "0.3.0";

  src = fetchurl {
    url = "https://github.com/SigmaUno/tavolo/releases/download/v${finalAttrs.version}/Tavolo-${finalAttrs.version}-ubuntu-amd64.deb";
    hash = lib.fakeHash;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    makeBinaryWrapper
  ];
  buildInputs = runtimeLibraries ++ [
    stdenv.cc.cc.lib
    libxcb
  ];
  runtimeDependencies = map lib.getLib runtimeLibraries;
  strictDeps = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" source
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -a source/usr/. "$out/"

    # Keep the bundled, patched language servers private to Tavolo.
    mkdir -p "$out/libexec/tavolo"
    mv "$out/bin/postgres-language-server" "$out/bin/sqls" "$out/libexec/tavolo/"
    substituteInPlace "$out/share/applications/tavolo.desktop" \
      --replace-fail "Exec=tavolo" "Exec=$out/bin/tavolo"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/tavolo" \
      --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib:${lib.makeLibraryPath runtimeLibraries}" \
      --prefix PATH : "${lib.makeBinPath [ postgresql_18 ]}" \
      --set-default TAVOLO_PG_BIN "${lib.getBin postgresql_18}/bin" \
      --set-default TAVOLO_PGLS "$out/libexec/tavolo/postgres-language-server" \
      --set-default TAVOLO_SQLS "$out/libexec/tavolo/sqls"
  '';

  meta = {
    description = "Native GPU-rendered database client with bundled SQL language servers";
    homepage = "https://github.com/SigmaUno/tavolo";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "tavolo";
  };
})
